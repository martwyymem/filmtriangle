import Foundation
import AppKit

enum FFmpegError: LocalizedError {
    case binaryNotFound(String)
    case processFailed(String)
    case cancelled
    case invalidOutput(String)

    var errorDescription: String? {
        switch self {
        case .binaryNotFound(let name):
            return "Could not find `\(name)`. Please install FFmpeg via Homebrew (`brew install ffmpeg`)."
        case .processFailed(let message):
            return message
        case .cancelled:
            return "Operation was cancelled."
        case .invalidOutput(let message):
            return message
        }
    }
}

final class FFmpegService: @unchecked Sendable {
    static let shared = FFmpegService()

    private let lock = NSLock()
    private var activeExportProcess: Process?

    let ffmpegPath: String?
    let ffprobePath: String?

    init() {
        self.ffmpegPath = Self.locateBinary("ffmpeg")
        self.ffprobePath = Self.locateBinary("ffprobe")
    }

    private static func locateBinary(_ name: String) -> String? {
        let candidates = [
            "/opt/homebrew/bin/\(name)",
            "/usr/local/bin/\(name)",
            "/usr/bin/\(name)"
        ]
        for path in candidates where FileManager.default.isExecutableFile(atPath: path) {
            return path
        }
        if let envPath = ProcessInfo.processInfo.environment["PATH"] {
            for dir in envPath.split(separator: ":") {
                let candidate = "\(dir)/\(name)"
                if FileManager.default.isExecutableFile(atPath: candidate) {
                    return candidate
                }
            }
        }
        return nil
    }

    // MARK: - Probe Video

    func probe(url: URL) async throws -> VideoMetadata {
        guard let ffprobePath else {
            throw FFmpegError.binaryNotFound("ffprobe")
        }

        let args = [
            "-v", "quiet",
            "-print_format", "json",
            "-show_format",
            "-show_streams",
            url.path
        ]

        let (stdout, stderr, status) = try await runProcess(executable: ffprobePath, arguments: args)
        guard status == 0 else {
            let msg = String(data: stderr, encoding: .utf8) ?? "ffprobe failed."
            throw FFmpegError.processFailed(msg)
        }

        guard let json = try JSONSerialization.jsonObject(with: stdout) as? [String: Any] else {
            throw FFmpegError.invalidOutput("Unable to parse ffprobe output.")
        }

        let streams = (json["streams"] as? [[String: Any]]) ?? []
        let format = (json["format"] as? [String: Any]) ?? [:]

        guard let videoStream = streams.first(where: { ($0["codec_type"] as? String) == "video" }) else {
            throw FFmpegError.invalidOutput("No video stream found in this file.")
        }
        let audioStream = streams.first(where: { ($0["codec_type"] as? String) == "audio" })

        var width = (videoStream["width"] as? Int) ?? 1920
        var height = (videoStream["height"] as? Int) ?? 1080
        // Account for vertical iPhone/camera rotation metadata so UI shows true display dimensions
        if let sideData = videoStream["side_data_list"] as? [[String: Any]] {
            for entry in sideData {
                if let rot = entry["rotation"] as? Int, abs(rot) == 90 || abs(rot) == 270 {
                    swap(&width, &height)
                    break
                } else if let rotDouble = entry["rotation"] as? Double, abs(Int(rotDouble.rounded())) == 90 || abs(Int(rotDouble.rounded())) == 270 {
                    swap(&width, &height)
                    break
                }
            }
        }
        let videoCodec = (videoStream["codec_name"] as? String) ?? "unknown"
        let audioCodec = audioStream?["codec_name"] as? String

        let durationStr = (format["duration"] as? String) ?? (videoStream["duration"] as? String) ?? "0"
        let duration = Double(durationStr) ?? 0

        let fpsStr = (videoStream["avg_frame_rate"] as? String) ?? (videoStream["r_frame_rate"] as? String) ?? "24/1"
        let frameRate = Self.parseFraction(fpsStr) ?? 24.0

        let fileSize = (try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? NSNumber)?.int64Value ?? 0

        return VideoMetadata(
            url: url,
            duration: duration,
            width: width,
            height: height,
            frameRate: frameRate,
            hasAudio: audioStream != nil,
            videoCodec: videoCodec,
            audioCodec: audioCodec,
            fileSizeBytes: fileSize
        )
    }

    private static func parseFraction(_ text: String) -> Double? {
        let parts = text.split(separator: "/")
        if parts.count == 2, let num = Double(parts[0]), let den = Double(parts[1]), den > 0 {
            return num / den
        }
        return Double(text)
    }

    // MARK: - Live Frame Preview

    func renderPreviewFrame(
        videoURL: URL,
        timestamp: Double,
        lutURL: URL?,
        settings: ProcessingSettings,
        applyEffects: Bool
    ) async throws -> NSImage {
        guard let ffmpegPath else {
            throw FFmpegError.binaryNotFound("ffmpeg")
        }

        let safeTime = max(0, timestamp)
        var args = [
            "-hide_banner",
            "-loglevel", "error",
            "-ss", String(format: "%.3f", safeTime),
            "-i", videoURL.path
        ]

        if applyEffects {
            let graph = FFmpegFilterBuilder.buildGraph(
                settings: settings,
                lutURL: lutURL,
                hasAudio: false,
                isSingleFramePreview: true,
                maxPreviewWidth: 1280,
                previewTimestamp: safeTime,
                isPreviewClip: false
            )
            args += [
                "-filter_complex", graph.filterComplex,
                "-map", graph.videoMap
            ]
        } else {
            args += [
                "-vf", "scale='if(gte(iw,ih),min(1280,iw),-2)':'if(gte(iw,ih),-2,min(1280,ih))'"
            ]
        }

        args += [
            "-frames:v", "1",
            "-f", "image2pipe",
            "-vcodec", "mjpeg",
            "-q:v", "3",
            "pipe:1"
        ]

        let (stdout, stderr, status) = try await runProcess(executable: ffmpegPath, arguments: args)
        guard status == 0, let image = NSImage(data: stdout) else {
            let errText = String(data: stderr, encoding: .utf8) ?? "Failed to render preview frame."
            throw FFmpegError.processFailed(errText)
        }
        return image
    }

    // MARK: - 5-Second Audio + Video Preview Clip

    func renderPreviewClip(
        videoURL: URL,
        startTime: Double,
        duration: Double = 5.0,
        metadata: VideoMetadata,
        lutURL: URL?,
        settings: ProcessingSettings
    ) async throws -> URL {
        guard let ffmpegPath else {
            throw FFmpegError.binaryNotFound("ffmpeg")
        }

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("FilmTriangle_Preview_\(UUID().uuidString).mp4")

        let safeStart = max(0, min(startTime, max(0, metadata.duration - 1.0)))
        let clipDuration = min(duration, max(1.0, metadata.duration - safeStart))

        let graph = FFmpegFilterBuilder.buildGraph(
            settings: settings,
            lutURL: lutURL,
            hasAudio: metadata.hasAudio,
            isSingleFramePreview: false,
            maxPreviewWidth: 1280,
            previewTimestamp: safeStart,
            isPreviewClip: true
        )

        var args = [
            "-y",
            "-hide_banner",
            "-loglevel", "error",
            "-ss", String(format: "%.3f", safeStart),
            "-t", String(format: "%.3f", clipDuration),
            "-i", videoURL.path,
            "-filter_complex", graph.filterComplex,
            "-map", graph.videoMap
        ]

        if let audioMap = graph.audioMap {
            args += ["-map", audioMap]
        }

        args += [
            "-c:v", "h264_videotoolbox",
            "-b:v", "6000k",
            "-movflags", "+faststart"
        ]

        if metadata.hasAudio {
            args += ["-c:a", "aac", "-b:a", "192k"]
        }

        args.append(tempURL.path)

        let (_, stderr, status) = try await runProcess(executable: ffmpegPath, arguments: args)
        guard status == 0 else {
            let errText = String(data: stderr, encoding: .utf8) ?? "Failed to render preview clip."
            throw FFmpegError.processFailed(errText)
        }
        return tempURL
    }

    // MARK: - Full Video Export with Progress

    func exportVideo(
        inputURL: URL,
        outputURL: URL,
        metadata: VideoMetadata,
        lutURL: URL?,
        settings: ProcessingSettings,
        onProgress: @escaping @Sendable (Double, String) -> Void
    ) async throws {
        guard let ffmpegPath else {
            throw FFmpegError.binaryNotFound("ffmpeg")
        }

        let graph = FFmpegFilterBuilder.buildGraph(
            settings: settings,
            lutURL: lutURL,
            hasAudio: metadata.hasAudio,
            isSingleFramePreview: false,
            maxPreviewWidth: nil
        )

        var args = [
            "-y",
            "-hide_banner",
            "-loglevel", "error",
            "-progress", "pipe:1",
            "-nostats",
            "-i", inputURL.path,
            "-filter_complex", graph.filterComplex,
            "-map", graph.videoMap
        ]

        if let audioMap = graph.audioMap {
            args += ["-map", audioMap]
        }

        switch settings.codec {
        case .h264Hardware:
            args += ["-c:v", "h264_videotoolbox", "-q:v", "65", "-allow_sw", "1", "-movflags", "+faststart"]
        case .h264Quality:
            args += ["-c:v", "libx264", "-crf", "18", "-preset", "medium", "-movflags", "+faststart"]
        case .hevcHardware:
            args += ["-c:v", "hevc_videotoolbox", "-q:v", "65", "-tag:v", "hvc1", "-movflags", "+faststart"]
        case .proRes422:
            args += ["-c:v", "prores_ks", "-profile:v", "2"]
        }

        if metadata.hasAudio {
            if settings.audio.enabled {
                if settings.codec == .proRes422 {
                    args += ["-c:a", "pcm_s16le"]
                } else {
                    args += ["-c:a", "aac", "-b:a", "256k"]
                }
            } else {
                args += ["-c:a", "copy"]
            }
        }

        args.append(outputURL.path)

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: ffmpegPath)
            process.arguments = args

            let outPipe = Pipe()
            let errPipe = Pipe()
            process.standardOutput = outPipe
            process.standardError = errPipe

            let totalDurationUs = max(1.0, metadata.duration * 1_000_000.0)
            let errBuffer = LockedDataBuffer()
            let outBuffer = LockedLineBuffer()

            outPipe.fileHandleForReading.readabilityHandler = { handle in
                let data = handle.availableData
                guard !data.isEmpty else { return }
                let lines = outBuffer.appendAndExtractLines(data)
                for line in lines {
                    if line.hasPrefix("out_time_us="),
                       let us = Double(line.dropFirst("out_time_us=".count)) {
                        let fraction = min(max(us / totalDurationUs, 0.0), 0.995)
                        let currentSec = max(0, us / 1_000_000.0)
                        onProgress(fraction, String(format: "%.1fs / %.1fs", currentSec, metadata.duration))
                    } else if line == "progress=end" {
                        onProgress(1.0, "Finalizing...")
                    }
                }
            }

            errPipe.fileHandleForReading.readabilityHandler = { handle in
                let data = handle.availableData
                guard !data.isEmpty else { return }
                errBuffer.append(data)
            }

            process.terminationHandler = { [weak self] proc in
                outPipe.fileHandleForReading.readabilityHandler = nil
                errPipe.fileHandleForReading.readabilityHandler = nil

                self?.lock.lock()
                let wasCancelled = (self?.activeExportProcess == nil)
                self?.activeExportProcess = nil
                self?.lock.unlock()

                if wasCancelled && proc.terminationStatus != 0 {
                    continuation.resume(throwing: FFmpegError.cancelled)
                } else if proc.terminationStatus == 0 {
                    onProgress(1.0, "Done")
                    continuation.resume(returning: ())
                } else {
                    let errStr = String(data: errBuffer.readAll(), encoding: .utf8)?
                        .trimmingCharacters(in: .whitespacesAndNewlines) ?? "FFmpeg exited with code \(proc.terminationStatus)."
                    continuation.resume(throwing: FFmpegError.processFailed(errStr))
                }
            }

            do {
                self.lock.lock()
                self.activeExportProcess = process
                self.lock.unlock()
                try process.run()
            } catch {
                self.lock.lock()
                self.activeExportProcess = nil
                self.lock.unlock()
                continuation.resume(throwing: error)
            }
        }
    }

    func cancelExport() {
        lock.lock()
        let proc = activeExportProcess
        activeExportProcess = nil
        lock.unlock()
        proc?.terminate()
    }

    // MARK: - Helper

    private func runProcess(executable: String, arguments: [String]) async throws -> (Data, Data, Int32) {
        try await withCheckedThrowingContinuation { continuation in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: executable)
            process.arguments = arguments

            let outPipe = Pipe()
            let errPipe = Pipe()
            process.standardOutput = outPipe
            process.standardError = errPipe

            let outBuf = LockedDataBuffer()
            let errBuf = LockedDataBuffer()

            outPipe.fileHandleForReading.readabilityHandler = { handle in
                let d = handle.availableData
                if !d.isEmpty { outBuf.append(d) }
            }
            errPipe.fileHandleForReading.readabilityHandler = { handle in
                let d = handle.availableData
                if !d.isEmpty { errBuf.append(d) }
            }

            process.terminationHandler = { proc in
                outPipe.fileHandleForReading.readabilityHandler = nil
                errPipe.fileHandleForReading.readabilityHandler = nil
                // Drain any remaining bytes
                let remOut = outPipe.fileHandleForReading.readDataToEndOfFile()
                if !remOut.isEmpty { outBuf.append(remOut) }
                let remErr = errPipe.fileHandleForReading.readDataToEndOfFile()
                if !remErr.isEmpty { errBuf.append(remErr) }
                continuation.resume(returning: (outBuf.readAll(), errBuf.readAll(), proc.terminationStatus))
            }

            do {
                try process.run()
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}

private final class LockedDataBuffer: @unchecked Sendable {
    private let lock = NSLock()
    private var data = Data()

    func append(_ chunk: Data) {
        lock.lock()
        data.append(chunk)
        lock.unlock()
    }

    func readAll() -> Data {
        lock.lock()
        defer { lock.unlock() }
        return data
    }
}

private final class LockedLineBuffer: @unchecked Sendable {
    private let lock = NSLock()
    private var buffer = ""

    func appendAndExtractLines(_ chunk: Data) -> [String] {
        guard let str = String(data: chunk, encoding: .utf8) else { return [] }
        lock.lock()
        defer { lock.unlock() }
        buffer += str
        var lines: [String] = []
        while let newlineIndex = buffer.firstIndex(of: "\n") {
            let line = String(buffer[..<newlineIndex]).trimmingCharacters(in: .whitespacesAndNewlines)
            buffer = String(buffer[buffer.index(after: newlineIndex)...])
            if !line.isEmpty {
                lines.append(line)
            }
        }
        return lines
    }
}
