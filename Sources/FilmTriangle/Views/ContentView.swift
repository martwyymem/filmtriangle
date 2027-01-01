import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @Environment(AppState.self) private var state
    @ViewState private var isDropTargeted = false

    var body: some View {
        @Bindable var state = state

        ZStack {
            // Rich cinematic ambient backdrop so Liquid Glass refracts subtly
            ambientBackdrop

            VStack(spacing: 14) {
                topGlassBar

                HStack(spacing: 16) {
                    PreviewCanvasView(isDropTargeted: $isDropTargeted)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                    InspectorPanelView()
                        .frame(width: 390)
                        .frame(maxHeight: .infinity)
                }
            }
            .padding(16)
        }
        .onDrop(of: [.fileURL], isTargeted: $isDropTargeted) { providers in
            handleDrop(providers: providers)
        }
        .sheet(isPresented: $state.showClipPreviewSheet) {
            if let clipURL = state.previewClipURL {
                ClipPreviewSheet(url: clipURL, title: clipTitle)
            }
        }
        .alert("Notice", isPresented: Binding(
            get: { state.errorMessage != nil },
            set: { if !$0 { state.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { state.errorMessage = nil }
        } message: {
            Text(state.errorMessage ?? "")
        }
    }

    private var clipTitle: String {
        if let last = state.lastExportedURL, last == state.previewClipURL {
            return "Exported Film — \(last.lastPathComponent)"
        }
        let decade = state.selectedDecade?.decadeLabel ?? "Custom"
        let lut = state.selectedLUT?.name ?? "No LUT"
        return "5s A/V Preview — \(decade) • \(lut)"
    }

    private var ambientBackdrop: some View {
        let accent = state.selectedDecade?.accentColor ?? .orange
        return ZStack {
            Color(red: 0.055, green: 0.06, blue: 0.075)
                .ignoresSafeArea()

            RadialGradient(
                colors: [accent.opacity(0.24), .clear],
                center: .topLeading,
                startRadius: 40,
                endRadius: 680
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.6), value: state.selectedDecade?.id)

            RadialGradient(
                colors: [Color.indigo.opacity(0.18), .clear],
                center: .bottomTrailing,
                startRadius: 60,
                endRadius: 620
            )
            .ignoresSafeArea()
        }
    }

    private var topGlassBar: some View {
        GlassEffectContainer(spacing: 12) {
            HStack(spacing: 12) {
                // Brand badge
                HStack(spacing: 10) {
                    Image(systemName: "triangle.inset.filled")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(state.selectedDecade?.accentColor ?? .orange)

                    VStack(alignment: .leading, spacing: 1) {
                        Text("FilmTriangle")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                        Text("Native FFmpeg Film & Decade Lab")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .glassEffect(.regular, in: .capsule)

                // Active Look summary pill
                HStack(spacing: 8) {
                    if let decade = state.selectedDecade {
                        Label("\(decade.decadeLabel) • \(decade.title)", systemImage: decade.iconName)
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(decade.accentColor)
                            .lineLimit(1)
                    }
                    if let lut = state.selectedLUT {
                        Text("•")
                            .foregroundStyle(.tertiary)
                        Text(lut.name)
                            .font(.system(size: 12, weight: .medium))
                            .lineLimit(1)
                    }
                    if state.settings.aspectRatio != .original {
                        Text("•")
                            .foregroundStyle(.tertiary)
                        Text(state.settings.aspectSummaryLabel)
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .foregroundStyle(state.settings.variableAspect.enabled ? .cyan : .secondary)
                            .lineLimit(1)
                    }
                    if state.settings.audio.enabled {
                        Text("•")
                            .foregroundStyle(.tertiary)
                        Image(systemName: "waveform")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .glassEffect(.regular, in: .capsule)

                Spacer()

                if !state.ffmpegAvailable {
                    Label("FFmpeg not found", systemImage: "exclamationmark.triangle.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.yellow)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .glassEffect(.regular, in: .capsule)
                }

                // Export progress or completion banner
                if state.isExporting {
                    HStack(spacing: 10) {
                        ProgressView(value: state.exportProgress)
                            .progressViewStyle(.linear)
                            .frame(width: 110)
                        Text("\(Int(state.exportProgress * 100))% • \(state.exportStatusText)")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                        Button("Cancel") {
                            state.cancelExport()
                        }
                        .buttonStyle(.glass)
                        .controlSize(.small)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .glassEffect(.regular, in: .capsule)
                } else if state.lastExportedURL != nil {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text(state.statusBanner ?? "Exported")
                            .font(.caption.weight(.medium))
                            .lineLimit(1)
                        Button("Play") {
                            state.playLastExport()
                        }
                        .buttonStyle(.glass)
                        .controlSize(.small)
                        Button("Finder") {
                            state.revealLastExportInFinder()
                        }
                        .buttonStyle(.glass)
                        .controlSize(.small)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .glassEffect(.regular, in: .capsule)
                }

                Button {
                    state.openVideoPanel()
                } label: {
                    Label("Open Video", systemImage: "film.fill")
                }
                .buttonStyle(.glass)

                Button {
                    state.exportFilm()
                } label: {
                    Label("Export Film", systemImage: "square.and.arrow.up")
                        .fontWeight(.semibold)
                }
                .buttonStyle(.glassProminent)
                .tint(state.selectedDecade?.accentColor ?? .orange)
                .disabled(state.selectedVideoURL == nil || state.isExporting || !state.ffmpegAvailable)
            }
        }
        .padding(.top, 10)
    }

    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first(where: { $0.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) }) else {
            return false
        }
        provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
            guard let data = item as? Data,
                  let url = URL(dataRepresentation: data, relativeTo: nil) else { return }
            let ext = url.pathExtension.lowercased()
            Task { @MainActor in
                if ext == "cube" {
                    let custom = state.lutManager.addCustomLUT(url: url)
                    state.selectLUT(custom)
                } else {
                    state.loadVideo(url: url)
                }
            }
        }
        return true
    }
}
