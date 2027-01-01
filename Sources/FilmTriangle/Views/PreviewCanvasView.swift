import SwiftUI

struct PreviewCanvasView: View {
    @Environment(AppState.self) private var state
    @Binding var isDropTargeted: Bool

    var body: some View {
        @Bindable var state = state

        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.black.opacity(0.45))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(
                            isDropTargeted ? (state.selectedDecade?.accentColor ?? .orange) : .white.opacity(0.10),
                            lineWidth: isDropTargeted ? 2.5 : 1
                        )
                )

            if state.selectedVideoURL == nil {
                emptyDropZone
            } else {
                VStack(spacing: 0) {
                    // Main preview frame stage
                    ZStack {
                        frameStage

                        // Top-left video info overlay
                        if let meta = state.videoMetadata {
                            VStack {
                                HStack {
                                    HStack(spacing: 10) {
                                        Text(meta.url.lastPathComponent)
                                            .font(.caption.weight(.semibold))
                                            .lineLimit(1)
                                        Text(meta.formattedResolution)
                                            .font(.caption2.monospacedDigit())
                                            .foregroundStyle(.secondary)
                                        Text(meta.formattedFrameRate)
                                            .font(.caption2.monospacedDigit())
                                            .foregroundStyle(.secondary)
                                        Label(meta.hasAudio ? "Audio" : "Silent", systemImage: meta.hasAudio ? "speaker.wave.2.fill" : "speaker.slash")
                                            .font(.caption2)
                                            .foregroundStyle(meta.hasAudio ? Color.secondary : Color.orange)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .glassEffect(.regular, in: .capsule)

                                    Spacer()

                                    if state.isRenderingPreview {
                                        HStack(spacing: 6) {
                                            ProgressView()
                                                .controlSize(.small)
                                            Text("Grading…")
                                                .font(.caption2.weight(.medium))
                                        }
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .glassEffect(.regular, in: .capsule)
                                    }
                                }
                                .padding(14)
                                Spacer()
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()

                    // Floating Liquid Glass transport & comparison bar
                    transportBar
                        .padding(14)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var emptyDropZone: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill((state.selectedDecade?.accentColor ?? .orange).opacity(0.16))
                    .frame(width: 84, height: 84)
                Image(systemName: "film.stack")
                    .font(.system(size: 34, weight: .light))
                    .foregroundStyle(state.selectedDecade?.accentColor ?? .orange)
            }

            VStack(spacing: 6) {
                Text("Drop a Film Here")
                    .font(.system(size: 22, weight: .semibold, design: .rounded))
                Text("MP4, MOV, MKV, or drop a custom .cube LUT • Powered by FFmpeg")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            GlassEffectContainer(spacing: 10) {
                HStack(spacing: 12) {
                    Button {
                        state.openVideoPanel()
                    } label: {
                        Label("Choose Video File", systemImage: "folder")
                            .padding(.horizontal, 6)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(state.selectedDecade?.accentColor ?? .orange)

                    Button {
                        state.importCustomLUTPanel()
                    } label: {
                        Label("Import .cube LUT", systemImage: "cube.transparent")
                    }
                    .buttonStyle(.glass)
                }
            }

            if let decade = state.selectedDecade {
                HStack(spacing: 8) {
                    Image(systemName: decade.iconName)
                        .foregroundStyle(decade.accentColor)
                    Text("Ready with \(decade.decadeLabel) \(decade.title) (\(decade.defaultLUTName))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .glassEffect(.regular, in: .capsule)
                .padding(.top, 6)
            }
        }
        .padding(32)
    }

    @ViewBuilder
    private var frameStage: some View {
        if state.isProbingVideo {
            VStack(spacing: 12) {
                ProgressView()
                Text("Analyzing film with ffprobe…")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        } else if let graded = state.gradedFrameImage {
            if state.showOriginalOnly, let original = state.originalFrameImage {
                Image(nsImage: original)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .padding(16)
            } else if state.showSplitComparison, let original = state.originalFrameImage {
                SplitComparisonView(
                    original: original,
                    graded: graded,
                    splitPosition: Binding(
                        get: { state.splitPosition },
                        set: { state.splitPosition = $0 }
                    ),
                    accentColor: state.selectedDecade?.accentColor ?? .orange
                )
                .padding(16)
            } else {
                Image(nsImage: graded)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .padding(16)
            }
        } else if let original = state.originalFrameImage {
            Image(nsImage: original)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .padding(16)
        } else {
            ProgressView("Rendering preview…")
        }
    }

    private var transportBar: some View {
        @Bindable var state = state
        let duration = max(0.1, state.videoMetadata?.duration ?? 1.0)

        return GlassEffectContainer(spacing: 10) {
            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    // Frame-accurate step controls
                    HStack(spacing: 3) {
                        Button {
                            stepScrub(by: -1.0, duration: duration)
                        } label: {
                            Image(systemName: "gobackward")
                                .font(.system(size: 10, weight: .semibold))
                                .frame(width: 22, height: 20)
                        }
                        .buttonStyle(.glass)
                        .controlSize(.mini)
                        .help("Step back 1 second")

                        Button {
                            stepScrub(by: -frameStep, duration: duration)
                        } label: {
                            Image(systemName: "backward.frame.fill")
                                .font(.system(size: 9.5, weight: .semibold))
                                .frame(width: 22, height: 20)
                        }
                        .buttonStyle(.glass)
                        .controlSize(.mini)
                        .help("Step back 1 frame")
                    }

                    Text(formatTime(state.scrubTime))
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.primary)
                        .frame(width: 56, alignment: .center)

                    VStack(spacing: 2) {
                        if state.settings.variableAspect.enabled,
                           state.settings.variableAspect.mode == .keyframes,
                           !state.settings.variableAspect.keyframes.isEmpty {
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    ForEach(state.settings.variableAspect.sortedValidKeyframes) { kf in
                                        let fraction = min(max(kf.time / duration, 0.0), 1.0)
                                        Button {
                                            state.scrubTime = min(max(kf.time, 0), duration)
                                            state.onScrubChanged()
                                        } label: {
                                            Image(systemName: "diamond.fill")
                                                .font(.system(size: 7))
                                                .foregroundStyle(.cyan)
                                        }
                                        .buttonStyle(.plain)
                                        .help("\(kf.ratio.rawValue) at \(formatTime(kf.time))")
                                        .position(x: max(4, min(geo.size.width - 4, geo.size.width * fraction)), y: 5)
                                    }
                                }
                            }
                            .frame(height: 10)
                        }

                        Slider(
                            value: $state.scrubTime,
                            in: 0...duration,
                            onEditingChanged: { editing in
                                if !editing {
                                    state.onScrubChanged()
                                }
                            }
                        )
                        .tint(state.selectedDecade?.accentColor ?? .orange)
                    }

                    Text(formatTime(duration))
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .frame(width: 56, alignment: .center)

                    HStack(spacing: 3) {
                        Button {
                            stepScrub(by: frameStep, duration: duration)
                        } label: {
                            Image(systemName: "forward.frame.fill")
                                .font(.system(size: 9.5, weight: .semibold))
                                .frame(width: 22, height: 20)
                        }
                        .buttonStyle(.glass)
                        .controlSize(.mini)
                        .help("Step forward 1 frame")

                        Button {
                            stepScrub(by: 1.0, duration: duration)
                        } label: {
                            Image(systemName: "goforward")
                                .font(.system(size: 10, weight: .semibold))
                                .frame(width: 22, height: 20)
                        }
                        .buttonStyle(.glass)
                        .controlSize(.mini)
                        .help("Step forward 1 second")
                    }
                }

                HStack(spacing: 10) {
                    // Comparison mode toggles
                    Button {
                        state.showOriginalOnly = false
                        state.showSplitComparison.toggle()
                    } label: {
                        Label(
                            state.showSplitComparison ? "Split Compare" : "Full Graded",
                            systemImage: state.showSplitComparison ? "rectangle.split.2x1" : "rectangle.fill"
                        )
                    }
                    .buttonStyle(.glass)
                    .controlSize(.small)

                    Button {
                        state.showOriginalOnly.toggle()
                    } label: {
                        Label(
                            state.showOriginalOnly ? "Showing Original" : "Hold Original",
                            systemImage: "eye"
                        )
                    }
                    .buttonStyle(.glass)
                    .controlSize(.small)

                    Spacer()

                    Button {
                        state.renderAndPlayPreviewClip()
                    } label: {
                        if state.isRenderingClip {
                            HStack(spacing: 6) {
                                ProgressView()
                                    .controlSize(.small)
                                Text("Rendering 5s A/V…")
                            }
                        } else {
                            Label("Preview 5s (Video + Audio)", systemImage: "play.circle.fill")
                        }
                    }
                    .buttonStyle(.glassProminent)
                    .tint(state.selectedDecade?.accentColor ?? .orange)
                    .controlSize(.small)
                    .disabled(state.isRenderingClip || state.videoMetadata == nil)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .glassEffect(.regular, in: .rect(cornerRadius: 18))
        }
    }

    private var frameStep: Double {
        let fps = max(1.0, state.videoMetadata?.frameRate ?? 24.0)
        return 1.0 / fps
    }

    private func stepScrub(by delta: Double, duration: Double) {
        state.scrubTime = min(max(state.scrubTime + delta, 0), duration)
        state.onScrubChanged()
    }

    private func formatTime(_ seconds: Double) -> String {
        let clamped = max(0, seconds)
        let mins = Int(clamped) / 60
        let secs = Int(clamped) % 60
        let tenths = Int((clamped - floor(clamped)) * 10)
        return String(format: "%d:%02d.%d", mins, secs, tenths)
    }
}

private struct SplitComparisonView: View {
    let original: NSImage
    let graded: NSImage
    @Binding var splitPosition: Double
    let accentColor: Color

    var body: some View {
        GeometryReader { geo in
            let clamped = min(max(splitPosition, 0.05), 0.95)
            let splitX = geo.size.width * clamped

            ZStack {
                Image(nsImage: graded)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: geo.size.width, height: geo.size.height)

                Image(nsImage: original)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .mask(
                        HStack(spacing: 0) {
                            Rectangle()
                                .frame(width: splitX)
                            Spacer(minLength: 0)
                        }
                    )

                // Divider line & draggable glass handle
                Rectangle()
                    .fill(.white.opacity(0.85))
                    .frame(width: 1.5, height: geo.size.height)
                    .position(x: splitX, y: geo.size.height / 2)

                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 30, height: 30)
                    .overlay(
                        Image(systemName: "arrow.left.and.right")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                    )
                    .overlay(Circle().stroke(.white.opacity(0.7), lineWidth: 1))
                    .shadow(radius: 6)
                    .position(x: splitX, y: geo.size.height / 2)

                // Labels
                VStack {
                    Spacer()
                    HStack {
                        Text("ORIGINAL")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .glassEffect(.regular, in: .capsule)

                        Spacer()

                        Text("GRADED")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundStyle(accentColor)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .glassEffect(.regular, in: .capsule)
                    }
                    .padding(10)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let newRatio = value.location.x / max(1, geo.size.width)
                        splitPosition = min(max(newRatio, 0.05), 0.95)
                    }
            )
        }
    }
}
