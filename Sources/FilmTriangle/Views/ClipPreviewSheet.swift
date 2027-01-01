import SwiftUI
import AVKit
import AppKit

struct ClipPreviewSheet: View {
    let url: URL
    let title: String

    @Environment(\.dismiss) private var dismiss
    @ViewState private var player: AVPlayer?

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Label(title, systemImage: "play.rectangle.fill")
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                Button("Done") {
                    player?.pause()
                    dismiss()
                }
                .buttonStyle(.glassProminent)
                .keyboardShortcut(.cancelAction)
            }

            if let player {
                NativeAVPlayerView(player: player)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .frame(minWidth: 720, minHeight: 520)
            } else {
                ProgressView()
                    .frame(minWidth: 720, minHeight: 520)
            }
        }
        .padding(18)
        .onAppear {
            let avPlayer = AVPlayer(url: url)
            self.player = avPlayer
            avPlayer.play()
        }
        .onDisappear {
            player?.pause()
            player = nil
        }
    }
}

/// Native AppKit `AVPlayerView` wrapper to avoid `_AVKit_SwiftUI.VideoPlayer` ABI crashes
/// on newer macOS releases and to handle both vertical (9:16) and horizontal videos smoothly.
private struct NativeAVPlayerView: NSViewRepresentable {
    let player: AVPlayer

    func makeNSView(context: Context) -> AVPlayerView {
        let view = AVPlayerView()
        view.controlsStyle = .floating
        view.showsFullScreenToggleButton = true
        view.videoGravity = .resizeAspect
        view.player = player
        return view
    }

    func updateNSView(_ nsView: AVPlayerView, context: Context) {
        if nsView.player !== player {
            nsView.player = player
        }
    }
}
