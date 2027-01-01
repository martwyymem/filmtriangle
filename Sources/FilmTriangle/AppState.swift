import Foundation
import SwiftUI
import AppKit
import UniformTypeIdentifiers

enum InspectorTab: String, CaseIterable, Identifiable {
    case decades = "Decades"
    case luts = "Film LUTs"
    case tune = "Fine-Tune"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .decades: return "clock.arrow.circlepath"
        case .luts: return "swatchpalette"
        case .tune: return "slider.horizontal.3"
        }
    }
}

@MainActor
@Observable
final class AppState {
    let lutManager = LUTManager()
    let ffmpeg = FFmpegService.shared

    // Input video
    var selectedVideoURL: URL?
    var videoMetadata: VideoMetadata?
    var isProbingVideo = false

    // Active look
    var browsingEra: DecadeEra = .d1970s
    var selectedDecade: DecadePreset?
    var selectedLUT: FilmLUT?
    var settings = ProcessingSettings()

    // Preview state
    var scrubTime: Double = 0
    var originalFrameImage: NSImage?
    var gradedFrameImage: NSImage?
    var isRenderingPreview = false
    var showSplitComparison = true
    var splitPosition: Double = 0.5
    var showOriginalOnly = false

    // 5s A/V Clip preview
    var isRenderingClip = false
    var previewClipURL: URL?
    var showClipPreviewSheet = false

    // Export state
    var isExporting = false
    var exportProgress: Double = 0
    var exportStatusText: String = ""
    var lastExportedURL: URL?

    // UI state
    var activeTab: InspectorTab = .decades
    var errorMessage: String?
    var statusBanner: String?

    private var previewTask: Task<Void, Never>?
    private var originalFrameTask: Task<Void, Never>?

    var ffmpegAvailable: Bool {
        ffmpeg.ffmpegPath != nil && ffmpeg.ffprobePath != nil
    }

    init() {
        // Default to 1970s Super 8 preset on launch
        if let defaultDecade = DecadePreset.allPresets.first(where: { $0.id == "1970s_super8_home" }) {
            applyDecade(defaultDecade, triggerPreview: false)
        }
    }

    // MARK: - Video Selection

    func openVideoPanel() {
        let panel = NSOpenPanel()
        panel.title = "Choose a Film or Video File"
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.allowedContentTypes = [.movie, .mpeg4Movie, .quickTimeMovie, .avi, .video]
        if panel.runModal() == .OK, let url = panel.url {
            loadVideo(url: url)
        }
    }

    func importCustomLUTPanel() {
        let panel = NSOpenPanel()
        panel.title = "Import Custom .cube LUT"
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        if let cubeType = UTType(filenameExtension: "cube") {
            panel.allowedContentTypes = [cubeType]
        }
        if panel.runModal() == .OK, let url = panel.url {
            let custom = lutManager.addCustomLUT(url: url)
            selectLUT(custom)
        }
    }

    func loadVideo(url: URL) {
        selectedVideoURL = url
        videoMetadata = nil
        originalFrameImage = nil
        gradedFrameImage = nil
        lastExportedURL = nil
        errorMessage = nil
        isProbingVideo = true

        Task {
            do {
                let meta = try await ffmpeg.probe(url: url)
                self.videoMetadata = meta
                self.scrubTime = min(max(0, meta.duration * 0.2), max(0, meta.duration - 0.1))
                self.isProbingVideo = false
                self.refreshOriginalFrame()
                self.scheduleGradedPreview(immediate: true)
            } catch {
                self.isProbingVideo = false
                self.errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - Presets & LUTs

    func applyDecade(_ decade: DecadePreset, triggerPreview: Bool = true) {
        browsingEra = decade.era
        selectedDecade = decade
        var newSettings = decade.settings
        newSettings.codec = settings.codec
        settings = newSettings
        if let matchedLUT = lutManager.lut(forRelativePath: decade.defaultLUTFile) {
            selectedLUT = matchedLUT
        }
        if triggerPreview {
            scheduleGradedPreview(immediate: true)
        }
    }

    func selectLUT(_ lut: FilmLUT?) {
        selectedLUT = lut
        scheduleGradedPreview(immediate: true)
    }

    func onScrubChanged() {
        refreshOriginalFrame()
        scheduleGradedPreview(immediate: false)
    }

    func onSettingsChanged() {
        scheduleGradedPreview(immediate: false)
    }

    // MARK: - Live Preview Rendering

    func refreshOriginalFrame() {
        guard let videoURL = selectedVideoURL else { return }
        let time = scrubTime
        originalFrameTask?.cancel()
        originalFrameTask = Task {
            try? await Task.sleep(for: .milliseconds(90))
            guard !Task.isCancelled else { return }
            do {
                let image = try await ffmpeg.renderPreviewFrame(
                    videoURL: videoURL,
                    timestamp: time,
                    lutURL: nil,
                    settings: settings,
                    applyEffects: false
                )
                guard !Task.isCancelled else { return }
                self.originalFrameImage = image
            } catch {
                // Non-fatal for original frame
            }
        }
    }

    func scheduleGradedPreview(immediate: Bool = false) {
        guard let videoURL = selectedVideoURL else { return }
        let time = scrubTime
        let activeSettings = settings
        let activeLUT = selectedLUT

        previewTask?.cancel()
        previewTask = Task {
            if !immediate {
                try? await Task.sleep(for: .milliseconds(160))
            }
            guard !Task.isCancelled else { return }
            self.isRenderingPreview = true
            do {
                var resolvedLUTURL: URL? = nil
                if let activeLUT {
                    resolvedLUTURL = try await lutManager.ensureLocalLUT(activeLUT)
                }
                guard !Task.isCancelled else { return }
                let image = try await ffmpeg.renderPreviewFrame(
                    videoURL: videoURL,
                    timestamp: time,
                    lutURL: resolvedLUTURL,
                    settings: activeSettings,
                    applyEffects: true
                )
                guard !Task.isCancelled else { return }
                self.gradedFrameImage = image
                self.isRenderingPreview = false
            } catch {
                guard !Task.isCancelled else { return }
                self.isRenderingPreview = false
                self.errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - 5-Second Audio + Video Clip Preview

    func renderAndPlayPreviewClip() {
        guard let videoURL = selectedVideoURL, let metadata = videoMetadata, !isRenderingClip else { return }
        isRenderingClip = true
        errorMessage = nil

        let start = scrubTime
        let activeSettings = settings
        let activeLUT = selectedLUT

        Task {
            do {
                var resolvedLUTURL: URL? = nil
                if let activeLUT {
                    resolvedLUTURL = try await lutManager.ensureLocalLUT(activeLUT)
                }
                let clipURL = try await ffmpeg.renderPreviewClip(
                    videoURL: videoURL,
                    startTime: start,
                    duration: 5.0,
                    metadata: metadata,
                    lutURL: resolvedLUTURL,
                    settings: activeSettings
                )
                self.previewClipURL = clipURL
                self.isRenderingClip = false
                self.showClipPreviewSheet = true
            } catch {
                self.isRenderingClip = false
                self.errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - Full Export

    func exportFilm() {
        guard let inputURL = selectedVideoURL, let metadata = videoMetadata, !isExporting else { return }

        let panel = NSSavePanel()
        panel.title = "Export Graded Film"
        let baseName = inputURL.deletingPathExtension().lastPathComponent
        let decadeTag = selectedDecade?.safeFileTag ?? "Graded"
        let ext = settings.codec.fileExtension
        panel.nameFieldStringValue = "\(baseName)_\(decadeTag).\(ext)"
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let outputURL = panel.url else { return }

        isExporting = true
        exportProgress = 0
        exportStatusText = "Preparing LUT & FFmpeg pipeline..."
        errorMessage = nil
        lastExportedURL = nil

        let activeSettings = settings
        let activeLUT = selectedLUT

        Task { [weak self] in
            guard let self else { return }
            do {
                var resolvedLUTURL: URL? = nil
                if let activeLUT {
                    resolvedLUTURL = try await lutManager.ensureLocalLUT(activeLUT)
                }

                try await ffmpeg.exportVideo(
                    inputURL: inputURL,
                    outputURL: outputURL,
                    metadata: metadata,
                    lutURL: resolvedLUTURL,
                    settings: activeSettings
                ) { [weak self] progress, status in
                    Task { @MainActor in
                        self?.exportProgress = progress
                        self?.exportStatusText = status
                    }
                }

                self.isExporting = false
                self.exportProgress = 1.0
                self.exportStatusText = "Export complete"
                self.lastExportedURL = outputURL
                self.statusBanner = "Saved \(outputURL.lastPathComponent)"
            } catch FFmpegError.cancelled {
                self.isExporting = false
                self.exportStatusText = "Cancelled"
            } catch {
                self.isExporting = false
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func cancelExport() {
        ffmpeg.cancelExport()
    }

    func revealLastExportInFinder() {
        guard let url = lastExportedURL else { return }
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    func playLastExport() {
        guard let url = lastExportedURL else { return }
        previewClipURL = url
        showClipPreviewSheet = true
    }
}
