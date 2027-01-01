import SwiftUI

struct FineTuneView: View {
    @Environment(AppState.self) private var state

    var body: some View {
        @Bindable var state = state
        let accent = state.selectedDecade?.accentColor ?? .orange

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // MARK: - Video Grading Section
                sectionHeader("Video & Film Emulation", systemImage: "film")

                VStack(spacing: 12) {
                    ParameterSlider(
                        title: "LUT Intensity",
                        value: $state.settings.lutIntensity,
                        range: 0...1,
                        displayText: "\(Int(state.settings.lutIntensity * 100))%",
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )

                    ParameterSlider(
                        title: "Film Grain",
                        value: $state.settings.filmGrain,
                        range: 0...1,
                        displayText: "\(Int(state.settings.filmGrain * 100))%",
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )

                    ParameterSlider(
                        title: "Grain Size (35mm → Super 8)",
                        value: $state.settings.grainSize,
                        range: 1.0...3.0,
                        displayText: grainSizeLabel(state.settings.grainSize),
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )

                    HStack {
                        Text("Color Dye Grain")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Toggle("", isOn: $state.settings.colorGrain)
                            .toggleStyle(.switch)
                            .controlSize(.small)
                            .labelsHidden()
                            .onChange(of: state.settings.colorGrain) { _, _ in
                                state.onSettingsChanged()
                            }
                    }

                    ParameterSlider(
                        title: "Optical Vignette",
                        value: $state.settings.vignette,
                        range: 0...1,
                        displayText: "\(Int(state.settings.vignette * 100))%",
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )

                    ParameterSlider(
                        title: "Softness / Halation",
                        value: $state.settings.softness,
                        range: 0...1,
                        displayText: "\(Int(state.settings.softness * 100))%",
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )

                    ParameterSlider(
                        title: "Chroma Bleed / Fringing",
                        value: $state.settings.chromaticShift,
                        range: 0...1,
                        displayText: "\(Int(state.settings.chromaticShift * 100))%",
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )

                    ParameterSlider(
                        title: "CRT / VHS Scanlines",
                        value: $state.settings.scanlines,
                        range: 0...1,
                        displayText: "\(Int(state.settings.scanlines * 100))%",
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )

                    ParameterSlider(
                        title: "Sepia Warmth",
                        value: $state.settings.sepiaWarmth,
                        range: 0...1,
                        displayText: "\(Int(state.settings.sepiaWarmth * 100))%",
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )

                    ParameterSlider(
                        title: "Contrast",
                        value: $state.settings.contrastBoost,
                        range: -0.3...0.4,
                        displayText: String(format: "%+.0f%%", state.settings.contrastBoost * 100),
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )

                    ParameterSlider(
                        title: "Saturation",
                        value: $state.settings.saturationAdjust,
                        range: 0...1.6,
                        displayText: "\(Int(state.settings.saturationAdjust * 100))%",
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )
                }

                // Aspect Ratio, Variable IMAX Matte & Frame Rate
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Aspect Ratio")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Picker("", selection: $state.settings.aspectRatio) {
                            ForEach(AspectRatioOption.allCases) { option in
                                Text(option.menuLabel).tag(option)
                            }
                        }
                        .pickerStyle(.menu)
                        .labelsHidden()
                        .frame(maxWidth: 235, alignment: .trailing)
                        .onChange(of: state.settings.aspectRatio) { _, _ in
                            state.onSettingsChanged()
                        }
                    }

                    // Variable Aspect Ratio (IMAX / Dynamic Matte)
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label("Variable Aspect (IMAX)", systemImage: "rectangle.arrowtriangle.2.outward")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(state.settings.variableAspect.enabled ? accent : .secondary)
                            Spacer()
                            Toggle("", isOn: $state.settings.variableAspect.enabled)
                                .toggleStyle(.switch)
                                .controlSize(.small)
                                .labelsHidden()
                                .onChange(of: state.settings.variableAspect.enabled) { _, enabled in
                                    if enabled && state.settings.aspectRatio == .original {
                                        state.settings.aspectRatio = .anamorphic239
                                    }
                                    state.onSettingsChanged()
                                }
                        }

                        if state.settings.variableAspect.enabled {
                            HStack {
                                Text("Opens To")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Picker("", selection: $state.settings.variableAspect.expandedRatio) {
                                    ForEach(AspectRatioOption.explicitRatios) { option in
                                        Text(option.menuLabel).tag(option)
                                    }
                                }
                                .pickerStyle(.menu)
                                .labelsHidden()
                                .frame(maxWidth: 220, alignment: .trailing)
                                .onChange(of: state.settings.variableAspect.expandedRatio) { _, _ in
                                    state.onSettingsChanged()
                                }
                            }

                            HStack {
                                Text("Transition")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Picker("", selection: $state.settings.variableAspect.transitionStyle) {
                                    ForEach(VariableAspectTransition.allCases) { style in
                                        Text(style.rawValue).tag(style)
                                    }
                                }
                                .pickerStyle(.segmented)
                                .frame(width: 215)
                                .onChange(of: state.settings.variableAspect.transitionStyle) { _, _ in
                                    state.onSettingsChanged()
                                }
                            }

                            ParameterSlider(
                                title: "Shift Interval",
                                value: $state.settings.variableAspect.cycleSeconds,
                                range: 3.0...20.0,
                                displayText: String(format: "%.1fs", state.settings.variableAspect.cycleSeconds),
                                accent: accent,
                                onCommit: state.onSettingsChanged
                            )

                            variableAspectStatusCaption(accent: accent)
                        }
                    }
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(state.settings.variableAspect.enabled ? accent.opacity(0.09) : Color.white.opacity(0.04))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(
                                state.settings.variableAspect.enabled ? accent.opacity(0.35) : Color.white.opacity(0.07),
                                lineWidth: 1
                            )
                    )

                    HStack {
                        Text("Frame Rate")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Picker("", selection: $state.settings.frameRate) {
                            ForEach(FrameRateOption.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 225)
                    }
                }

                Divider().opacity(0.25)

                // MARK: - Decade Audio Emulation Section
                HStack {
                    sectionHeader("Decade Sound Emulation", systemImage: "waveform")
                    Spacer()
                    Toggle("", isOn: $state.settings.audio.enabled)
                        .toggleStyle(.switch)
                        .controlSize(.small)
                        .labelsHidden()
                }

                if state.settings.audio.enabled {
                    VStack(spacing: 12) {
                        HStack {
                            Text("Force Mono")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Toggle("", isOn: $state.settings.audio.forceMono)
                                .toggleStyle(.switch)
                                .controlSize(.small)
                                .labelsHidden()
                        }

                        if !state.settings.audio.forceMono {
                            ParameterSlider(
                                title: "Stereo Width",
                                value: $state.settings.audio.stereoWidth,
                                range: 0...1,
                                displayText: "\(Int(state.settings.audio.stereoWidth * 100))%",
                                accent: accent
                            )
                        }

                        ParameterSlider(
                            title: "High-Pass Cutoff",
                            value: $state.settings.audio.highpassHz,
                            range: 20...600,
                            displayText: "\(Int(state.settings.audio.highpassHz)) Hz",
                            accent: accent
                        )

                        ParameterSlider(
                            title: "Low-Pass Cutoff",
                            value: $state.settings.audio.lowpassHz,
                            range: 2000...20000,
                            displayText: String(format: "%.1f kHz", state.settings.audio.lowpassHz / 1000.0),
                            accent: accent
                        )

                        ParameterSlider(
                            title: "Analog Tape Hiss",
                            value: $state.settings.audio.tapeHissLevel,
                            range: 0...0.04,
                            displayText: "\(Int((state.settings.audio.tapeHissLevel / 0.04) * 100))%",
                            accent: accent
                        )

                        ParameterSlider(
                            title: "Vinyl / Optical Crackle",
                            value: $state.settings.audio.vinylCrackleLevel,
                            range: 0...0.05,
                            displayText: "\(Int((state.settings.audio.vinylCrackleLevel / 0.05) * 100))%",
                            accent: accent
                        )

                        ParameterSlider(
                            title: "Tape Wow & Flutter",
                            value: $state.settings.audio.wowFlutterDepth,
                            range: 0...1,
                            displayText: "\(Int(state.settings.audio.wowFlutterDepth * 100))%",
                            accent: accent
                        )

                        ParameterSlider(
                            title: "Warmth & Compression",
                            value: $state.settings.audio.warmthCompression,
                            range: 0...1,
                            displayText: "\(Int(state.settings.audio.warmthCompression * 100))%",
                            accent: accent
                        )
                    }
                } else {
                    Text("Original audio track will be copied untouched.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Divider().opacity(0.25)

                // MARK: - Export Format
                sectionHeader("Export Format", systemImage: "arrow.up.doc")

                Picker("Codec", selection: $state.settings.codec) {
                    ForEach(ExportCodec.allCases) { codec in
                        Text(codec.rawValue).tag(codec)
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
                .frame(maxWidth: .infinity, alignment: .leading)

                if let decade = state.selectedDecade {
                    Button {
                        state.applyDecade(decade)
                    } label: {
                        Label("Reset to \(decade.decadeLabel) Defaults", systemImage: "arrow.counterclockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glass)
                    .controlSize(.small)
                    .padding(.top, 4)
                }
            }
            .padding(14)
        }
        .scrollIndicators(.hidden)
    }

    private func sectionHeader(_ title: String, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .foregroundStyle(.primary)
    }

    private func grainSizeLabel(_ size: Double) -> String {
        switch size {
        case ..<1.45: return "Fine 35mm"
        case 1.45..<2.15: return "Medium 16mm"
        default: return "Coarse Super 8"
        }
    }

    @ViewBuilder
    private func variableAspectStatusCaption(accent: Color) -> some View {
        if let base = state.settings.aspectRatio.numericRatio,
           let expanded = state.settings.variableAspect.expandedRatio.numericRatio {
            if abs(base - expanded) <= 0.01 {
                Text("Choose two different aspect ratios to animate the matte.")
                    .font(.caption2)
                    .foregroundStyle(.orange)
            } else {
                let direction = base > expanded ? "Vertical IMAX open-matte" : "Horizontal frame expand"
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(state.settings.aspectSummaryLabel) • \(direction)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(accent)
                    Text("Scrub timeline to preview matte state • 5s A/V preview animates live.")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        } else {
            Text("Pick a base Aspect Ratio above to enable dynamic framing.")
                .font(.caption2)
                .foregroundStyle(.orange)
        }
    }
}

private struct ParameterSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let displayText: String
    let accent: Color
    var onCommit: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                Spacer()
                Text(displayText)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.primary)
            }
            Slider(
                value: $value,
                in: range,
                onEditingChanged: { editing in
                    if !editing {
                        onCommit?()
                    }
                }
            )
            .tint(accent)
            .controlSize(.small)
        }
    }
}
