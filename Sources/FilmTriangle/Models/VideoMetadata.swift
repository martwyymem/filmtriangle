import Foundation

struct VideoMetadata: Equatable, Sendable {
    let url: URL
    let duration: Double
    let width: Int
    let height: Int
    let frameRate: Double
    let hasAudio: Bool
    let videoCodec: String
    let audioCodec: String?
    let fileSizeBytes: Int64

    var formattedDuration: String {
        guard duration.isFinite, duration >= 0 else { return "0:00" }
        let totalSeconds = Int(duration.rounded())
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%d:%02d", minutes, seconds)
    }

    var formattedResolution: String {
        "\(width)×\(height)"
    }

    var formattedFrameRate: String {
        String(format: "%.2f fps", frameRate)
    }

    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: fileSizeBytes, countStyle: .file)
    }
}
