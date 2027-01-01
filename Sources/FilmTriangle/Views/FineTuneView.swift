import SwiftUI

struct FineTuneView: View {
    @Environment(AppState.self) private var state

    private var defaults: ProcessingSettings? {
        state.selectedDecade?.settings
    }

    var body: some View {
        @Bindable var state = state
        let accent = state.selectedDecade?.accentColor ?? .orange

        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                // MARK: - 1. Color & LUT
                sectionCard(
                    title: "Color & LUT",
                    systemImage: "swatchpalette",
                    helpTitle: "Color & LUT Pipeline",
                    helpText: "Applies the selected 3D .cube film stock LUT first, followed by sepia matrix mixing, contrast, and saturation adjustments."
                ) {
                    PrecisionParameterSlider(
                        title: "LUT Intensity",
                        helpTitle: "3D LUT Intensity",
                        helpText: "Blends the 3D .cube film stock color table over the original video using normal opacity blending. 0% shows untouched source colors; 100% applies the full film stock transform.",
                        value: $state.settings.lutIntensity,
                        range: 0...1,
                        step: 0.01,
                        displayScale: 100,
                        unitSuffix: "%",
                        decimalPlaces: 0,
                        defaultValue: defaults?.lutIntensity,
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )

                    PrecisionParameterSlider(
                        title: "Contrast",
                        helpTitle: "Luminance Contrast (eq=contrast)",
                        helpText: "Expands or compresses the tonal separation between shadows and highlights around mid-gray. Positive values deepen blacks and punch highlights; negative values flatten the image.",
                        value: $state.settings.contrastBoost,
                        range: -0.3...0.4,
                        step: 0.01,
                        displayScale: 100,
                        unitSuffix: "%",
                        decimalPlaces: 0,
                        signedDisplay: true,
                        defaultValue: defaults?.contrastBoost,
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )

                    PrecisionParameterSlider(
                        title: "Saturation",
                        helpTitle: "Color Saturation (eq=saturation)",
                        helpText: "Multiplies color intensity after the LUT. 0% strips all chroma for pure monochrome; 100% keeps the LUT's native saturation; above 100% pushes colors toward vivid slide or Technicolor stock.",
                        value: $state.settings.saturationAdjust,
                        range: 0...1.6,
                        step: 0.01,
                        displayScale: 100,
                        unitSuffix: "%",
                        decimalPlaces: 0,
                        defaultValue: defaults?.saturationAdjust,
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )

                    PrecisionParameterSlider(
                        title: "Sepia Warmth",
                        helpTitle: "Archival Sepia Matrix (colorchannelmixer)",
                        helpText: "Smoothly mixes RGB channels toward a classic warm sepia tone matrix to emulate aged nitrate prints, tinted silent reels, or warm darkroom toning.",
                        value: $state.settings.sepiaWarmth,
                        range: 0...1,
                        step: 0.01,
                        displayScale: 100,
                        unitSuffix: "%",
                        decimalPlaces: 0,
                        defaultValue: defaults?.sepiaWarmth,
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )
                }

                // MARK: - 2. Film Grain
                sectionCard(
                    title: "Film Grain",
                    systemImage: "sparkles",
                    helpTitle: "Multi-Scale Celluloid Grain",
                    helpText: "Synthesizes organic silver-halide or color-dye grain on a neutral mid-gray layer and blends it with overlay mode so midtones carry the richest texture without washing out pure blacks or whites."
                ) {
                    PrecisionParameterSlider(
                        title: "Grain Amount",
                        helpTitle: "Grain Strength & Opacity",
                        helpText: "Controls both the amplitude of the temporal noise generator and the overlay blend opacity. Higher values emulate pushed high-ISO stocks (800–3200 ASA).",
                        value: $state.settings.filmGrain,
                        range: 0...1,
                        step: 0.01,
                        displayScale: 100,
                        unitSuffix: "%",
                        decimalPlaces: 0,
                        defaultValue: defaults?.filmGrain,
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )

                    VStack(alignment: .leading, spacing: 6) {
                        PrecisionParameterSlider(
                            title: "Grain Clump Scale",
                            helpTitle: "Grain Clump Size (Downscale Factor)",
                            helpText: "Divides the grain layer resolution by this multiplier (1.00× to 3.00×) before generating noise and bilinearly upscaling back. 1.00× produces pixel-fine 65mm/35mm grain; 2.60×–3.00× produces chunky, clumped Super 8 grain. Use the gauge buttons below as quick starting points or dial any exact value.",
                            value: $state.settings.grainSize,
                            range: 1.0...3.0,
                            step: 0.05,
                            displayScale: 1,
                            unitSuffix: "×",
                            decimalPlaces: 2,
                            defaultValue: defaults?.grainSize,
                            accent: accent,
                            onCommit: state.onSettingsChanged
                        )

                        // Quick film-gauge reference snaps
                        HStack(spacing: 5) {
                            ForEach(GrainGaugePreset.allCases) { gauge in
                                let isNear = abs(state.settings.grainSize - gauge.scale) < 0.08
                                Button {
                                    state.settings.grainSize = gauge.scale
                                    state.onSettingsChanged()
                                } label: {
                                    Text(gauge.label)
                                        .font(.system(size: 10, weight: isNear ? .bold : .medium, design: .rounded))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 4)
                                        .foregroundStyle(isNear ? .white : .secondary)
                                        .background(
                                            Capsule().fill(isNear ? accent.opacity(0.35) : Color.white.opacity(0.06))
                                        )
                                        .overlay(
                                            Capsule().strokeBorder(isNear ? accent.opacity(0.75) : Color.white.opacity(0.06), lineWidth: 1)
                                        )
                                }
                                .buttonStyle(.plain)
                                .help("\(gauge.label) (\(String(format: "%.2f×", gauge.scale)))")
                            }
                        }
                    }

                    HStack(spacing: 6) {
                        Text("Color Dye Grain")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                        InfoHelpButton(
                            title: "Color Dye Grain (Chroma Noise)",
                            detail: "Off: generates luminance-only grain like monochrome silver-halide crystals. On: adds subtle chroma noise to U/V color channels to emulate color negative dye clouds."
                        )
                        Spacer()
                        Toggle("", isOn: $state.settings.colorGrain)
                            .toggleStyle(.switch)
                            .controlSize(.small)
                            .labelsHidden()
                            .onChange(of: state.settings.colorGrain) { _, _ in
                                state.onSettingsChanged()
                            }
                    }
                }

                // MARK: - 3. Optics & Texture
                sectionCard(
                    title: "Optics & Texture",
                    systemImage: "camera.aperture",
                    helpTitle: "Lens & Analog Artifacts",
                    helpText: "Simulates vintage lens imperfections and analog display characteristics like corner light falloff, diffusion, color fringing, and CRT scanlines."
                ) {
                    PrecisionParameterSlider(
                        title: "Optical Vignette",
                        helpTitle: "Lens Vignette (vignette)",
                        helpText: "Darkens frame corners radially to mimic vintage lens illumination falloff. Applied to the image before pure-black cinema matte bars so letterbox bars remain crisp.",
                        value: $state.settings.vignette,
                        range: 0...1,
                        step: 0.01,
                        displayScale: 100,
                        unitSuffix: "%",
                        decimalPlaces: 0,
                        defaultValue: defaults?.vignette,
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )

                    PrecisionParameterSlider(
                        title: "Softness / Halation",
                        helpTitle: "Optical Diffusion (gblur)",
                        helpText: "Applies a subtle Gaussian blur (0.0 to 2.2 sigma) to take the clinical edge off modern digital sensors and soften high-contrast transitions like vintage glass.",
                        value: $state.settings.softness,
                        range: 0...1,
                        step: 0.01,
                        displayScale: 100,
                        unitSuffix: "%",
                        decimalPlaces: 0,
                        defaultValue: defaults?.softness,
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )

                    PrecisionParameterSlider(
                        title: "Chroma Bleed / Fringing",
                        helpTitle: "RGB Channel Shift (rgbashift)",
                        helpText: "Shifts the red and blue channels horizontally in opposite directions (up to ±7 px) to emulate anamorphic edge chromatic aberration or analog VHS chroma bleed.",
                        value: $state.settings.chromaticShift,
                        range: 0...1,
                        step: 0.01,
                        displayScale: 100,
                        unitSuffix: "%",
                        decimalPlaces: 0,
                        defaultValue: defaults?.chromaticShift,
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )

                    PrecisionParameterSlider(
                        title: "CRT / VHS Scanlines",
                        helpTitle: "Horizontal Scanlines (drawgrid)",
                        helpText: "Draws translucent dark horizontal lines every 4 pixels across the frame to emulate interlaced CRT television monitors and VHS decks.",
                        value: $state.settings.scanlines,
                        range: 0...1,
                        step: 0.01,
                        displayScale: 100,
                        unitSuffix: "%",
                        decimalPlaces: 0,
                        defaultValue: defaults?.scanlines,
                        accent: accent,
                        onCommit: state.onSettingsChanged
                    )
                }

                // MARK: - 4. Framing & Motion
                sectionCard(
                    title: "Framing & Motion",
                    systemImage: "aspectratio",
                    helpTitle: "Cinema Aspect Ratios & Cadence",
                    helpText: "Crops to authentic theatrical aspect ratios without stretching, optionally animates IMAX-style variable matte transitions, and sets output frame cadence."
                ) {
                    HStack(spacing: 6) {
                        Text("Aspect Ratio")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                        InfoHelpButton(
                            title: "Base Aspect Ratio (crop)",
                            detail: "Center-crops the video to the selected theatrical ratio without stretching (e.g. 1.50:1 VistaVision, 1.66:1 European Flat, 2.76:1 Ultra Panavision 70). When Variable Aspect is enabled, this acts as the masked starting ratio."
                        )
                        Spacer()
                        Picker("", selection: $state.settings.aspectRatio) {
                            ForEach(AspectRatioOption.allCases) { option in
                                Text(option.menuLabel).tag(option)
                            }
                        }
                        .pickerStyle(.menu)
                        .labelsHidden()
                        .frame(maxWidth: 215, alignment: .trailing)
                        .onChange(of: state.settings.aspectRatio) { _, _ in
                            state.onSettingsChanged()
                        }
                    }

                    // Variable Aspect Ratio (IMAX / Dynamic Matte)
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            Label("Variable Aspect (IMAX)", systemImage: "rectangle.arrowtriangle.2.outward")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(state.settings.variableAspect.enabled ? accent : .secondary)
                            InfoHelpButton(
                                title: "Variable Aspect Ratio Matte",
                                detail: "Crops the output container to the 'Opens To' ratio and dynamically animates pure-black letterbox (vertical IMAX open-matte) or pillarbox (horizontal expand) matte bars between the Base and Expanded ratios."
                            )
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
                            HStack(spacing: 6) {
                                Text("Opens To")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.secondary)
                                InfoHelpButton(
                                    title: "Expanded Target Ratio",
                                    detail: "The full-frame ratio the image opens up into. If taller than Base (e.g. 2.76:1 → 1.43:1), top/bottom bars open vertically like IMAX. If wider than Base (e.g. 1.50:1 → 1.85:1), side bars open horizontally."
                                )
                                Spacer()
                                Picker("", selection: $state.settings.variableAspect.expandedRatio) {
                                    ForEach(AspectRatioOption.explicitRatios) { option in
                                        Text(option.menuLabel).tag(option)
                                    }
                                }
                                .pickerStyle(.menu)
                                .labelsHidden()
                                .frame(maxWidth: 205, alignment: .trailing)
                                .onChange(of: state.settings.variableAspect.expandedRatio) { _, _ in
                                    state.onSettingsChanged()
                                }
                            }

                            HStack(spacing: 6) {
                                Text("Transition")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.secondary)
                                InfoHelpButton(
                                    title: "Matte Transition Style",
                                    detail: "Smooth Curtain glides the matte bars open and closed smoothly (like Sinners, Project Hail Mary, Digger). Hard Cut snaps instantaneously on the beat (like The Dark Knight, Interstellar, Oppenheimer)."
                                )
                                Spacer()
                                Picker("", selection: $state.settings.variableAspect.transitionStyle) {
                                    ForEach(VariableAspectTransition.allCases) { style in
                                        Text(style.rawValue).tag(style)
                                    }
                                }
                                .pickerStyle(.segmented)
                                .frame(width: 205)
                                .onChange(of: state.settings.variableAspect.transitionStyle) { _, _ in
                                    state.onSettingsChanged()
                                }
                            }

                            PrecisionParameterSlider(
                                title: "Shift Interval",
                                helpTitle: "Ratio Hold Duration",
                                helpText: "Seconds spent in each aspect ratio before transitioning to the other during full export. 5-second A/V preview clips automatically shorten this to ~2.2s so you always see the shift live.",
                                value: $state.settings.variableAspect.cycleSeconds,
                                range: 3.0...20.0,
                                step: 0.5,
                                displayScale: 1,
                                unitSuffix: "s",
                                decimalPlaces: 1,
                                defaultValue: defaults?.variableAspect.cycleSeconds,
                                accent: accent,
                                onCommit: state.onSettingsChanged
                            )

                            variableAspectStatusCaption(accent: accent)
                        }
                    }
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(state.settings.variableAspect.enabled ? accent.opacity(0.09) : Color.white.opacity(0.035))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(
                                state.settings.variableAspect.enabled ? accent.opacity(0.35) : Color.white.opacity(0.07),
                                lineWidth: 1
                            )
                    )

                    HStack(spacing: 6) {
                        Text("Frame Rate")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                        InfoHelpButton(
                            title: "Output Frame Rate (fps)",
                            detail: "Re-times motion cadence during 5s A/V preview and export. 18 fps mimics silent reels and Super 8; 24 fps is standard cinema; 30 fps mimics broadcast TV and VHS; Original preserves source cadence."
                        )
                        Spacer()
                        Picker("", selection: $state.settings.frameRate) {
                            ForEach(FrameRateOption.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 215)
                    }
                }

                // MARK: - 5. Decade Sound Emulation
                sectionCard(
                    title: "Decade Sound Emulation",
                    systemImage: "waveform",
                    helpTitle: "Era Audio Emulation",
                    helpText: "Shapes the audio track with bandpass EQ, stereo width/mono summing, analog tape hiss, shellac crackle, pitch wow/flutter, and warm dynamic compression. Hear it via 'Preview 5s (Video + Audio)'.",
                    trailing: {
                        Toggle("", isOn: $state.settings.audio.enabled)
                            .toggleStyle(.switch)
                            .controlSize(.small)
                            .labelsHidden()
                    }
                ) {
                    if state.settings.audio.enabled {
                        HStack(spacing: 6) {
                            Text("Force Mono")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.secondary)
                            InfoHelpButton(
                                title: "Mono Sum (pan=mono)",
                                detail: "Sums left and right channels equally into a single centered mono track, authentic to silent-era optical, classic noir, and vintage TV broadcasts."
                            )
                            Spacer()
                            Toggle("", isOn: $state.settings.audio.forceMono)
                                .toggleStyle(.switch)
                                .controlSize(.small)
                                .labelsHidden()
                        }

                        if !state.settings.audio.forceMono {
                            PrecisionParameterSlider(
                                title: "Stereo Width",
                                helpTitle: "Stereo Side Level (stereotools)",
                                helpText: "Scales the stereo side channel from 0% (narrow center-focused vintage mix) to 100% (full original stereo image).",
                                value: $state.settings.audio.stereoWidth,
                                range: 0...1,
                                step: 0.01,
                                displayScale: 100,
                                unitSuffix: "%",
                                decimalPlaces: 0,
                                defaultValue: defaults?.audio.stereoWidth,
                                accent: accent
                            )
                        }

                        PrecisionParameterSlider(
                            title: "High-Pass Cutoff",
                            helpTitle: "Bass Roll-Off (highpass)",
                            helpText: "Attenuates low frequencies below this Hz threshold. Higher cutoffs (180–380 Hz) emulate small TV speakers, gramophones, or narrow optical film tracks.",
                            value: $state.settings.audio.highpassHz,
                            range: 20...600,
                            step: 10,
                            displayScale: 1,
                            unitSuffix: " Hz",
                            decimalPlaces: 0,
                            defaultValue: defaults?.audio.highpassHz,
                            accent: accent
                        )

                        PrecisionParameterSlider(
                            title: "Low-Pass Cutoff",
                            helpTitle: "Treble Roll-Off (lowpass)",
                            helpText: "Rolls off high frequencies above this kHz threshold. Lower values (2.5–7 kHz) emulate vintage optical film, cassette tape, or AM/CRT bandwidth limits.",
                            value: $state.settings.audio.lowpassHz,
                            range: 2000...20000,
                            step: 250,
                            displayScale: 0.001,
                            unitSuffix: " kHz",
                            decimalPlaces: 1,
                            defaultValue: defaults?.audio.lowpassHz,
                            accent: accent
                        )

                        PrecisionParameterSlider(
                            title: "Analog Tape Hiss",
                            helpTitle: "Pink Noise Floor (anoisesrc)",
                            helpText: "Mixes a band-limited pink noise floor under the audio to emulate magnetic tape or analog optical amplifier hiss.",
                            value: $state.settings.audio.tapeHissLevel,
                            range: 0...0.04,
                            step: 0.0004,
                            displayScale: 2500,
                            unitSuffix: "%",
                            decimalPlaces: 0,
                            defaultValue: defaults?.audio.tapeHissLevel,
                            accent: accent
                        )

                        PrecisionParameterSlider(
                            title: "Vinyl / Optical Crackle",
                            helpTitle: "Surface Crackle (anoisesrc + tremolo)",
                            helpText: "Generates modulated high-frequency white noise impulses (1.8–6.5 kHz) to emulate shellac gramophone records or worn archival optical prints.",
                            value: $state.settings.audio.vinylCrackleLevel,
                            range: 0...0.05,
                            step: 0.0005,
                            displayScale: 2000,
                            unitSuffix: "%",
                            decimalPlaces: 0,
                            defaultValue: defaults?.audio.vinylCrackleLevel,
                            accent: accent
                        )

                        PrecisionParameterSlider(
                            title: "Tape Wow & Flutter",
                            helpTitle: "Pitch Drift (vibrato)",
                            helpText: "Applies subtle 3.1 Hz pitch modulation to emulate unstable VHS tape transport, cassette belts, or hand-cranked projector speed flutter.",
                            value: $state.settings.audio.wowFlutterDepth,
                            range: 0...1,
                            step: 0.01,
                            displayScale: 100,
                            unitSuffix: "%",
                            decimalPlaces: 0,
                            defaultValue: defaults?.audio.wowFlutterDepth,
                            accent: accent
                        )

                        PrecisionParameterSlider(
                            title: "Warmth & Compression",
                            helpTitle: "Analog Dynamics (acompressor)",
                            helpText: "Applies dynamic range compression (-20 dB threshold) with makeup gain to thicken dialogue and smooth transient peaks like broadcast or magnetic tape.",
                            value: $state.settings.audio.warmthCompression,
                            range: 0...1,
                            step: 0.01,
                            displayScale: 100,
                            unitSuffix: "%",
                            decimalPlaces: 0,
                            defaultValue: defaults?.audio.warmthCompression,
                            accent: accent
                        )
                    } else {
                        Text("Original audio track will be copied untouched during export.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                // MARK: - 6. Export Format
                sectionCard(
                    title: "Export Format",
                    systemImage: "arrow.up.doc",
                    helpTitle: "Output Video & Audio Codec",
                    helpText: "H.264/HEVC Hardware use Apple VideoToolbox for fast GPU-accelerated MP4 exports. x264 uses software CRF 18 for maximum H.264 fidelity. Apple ProRes 422 outputs a 10-bit 4:2:2 .mov editing master with uncompressed PCM audio."
                ) {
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
                            Label("Reset All to \(decade.title) Defaults", systemImage: "arrow.counterclockwise")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.glass)
                        .controlSize(.small)
                        .padding(.top, 2)
                    }
                }
            }
            .padding(14)
        }
        .scrollIndicators(.hidden)
    }

    @ViewBuilder
    private func sectionCard<Content: View>(
        title: String,
        systemImage: String,
        helpTitle: String,
        helpText: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        sectionCard(
            title: title,
            systemImage: systemImage,
            helpTitle: helpTitle,
            helpText: helpText,
            trailing: { EmptyView() },
            content: content
        )
    }

    private func sectionCard<Trailing: View, Content: View>(
        title: String,
        systemImage: String,
        helpTitle: String,
        helpText: String,
        @ViewBuilder trailing: () -> Trailing,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 6) {
                Label(title, systemImage: systemImage)
                    .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary)
                InfoHelpButton(title: helpTitle, detail: helpText)
                Spacer()
                trailing()
            }
            content()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.white.opacity(0.035))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.white.opacity(0.07), lineWidth: 1)
        )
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

private enum GrainGaugePreset: String, CaseIterable, Identifiable {
    case mm65 = "65mm"
    case mm35 = "35mm"
    case mm16 = "16mm"
    case super8 = "Super 8"

    var id: String { rawValue }
    var label: String { rawValue }

    var scale: Double {
        switch self {
        case .mm65: return 1.15
        case .mm35: return 1.45
        case .mm16: return 1.95
        case .super8: return 2.65
        }
    }
}

// MARK: - '?' Info Help Circle Button with Popover

private struct InfoHelpButton: View {
    let title: String
    let detail: String

    @ViewState private var isPresented = false

    var body: some View {
        Button {
            isPresented.toggle()
        } label: {
            Image(systemName: "questionmark.circle")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(isPresented ? .primary : .tertiary)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .popover(isPresented: $isPresented, arrowEdge: .leading) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                Text(detail)
                    .font(.system(size: 11.5))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(12)
            .frame(width: 260, alignment: .leading)
        }
    }
}

// MARK: - Precision Parameter Slider (Help ?, Fine −/+ Steppers, Click-to-Type, Per-Control Reset)

private struct PrecisionParameterSlider: View {
    let title: String
    let helpTitle: String
    let helpText: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let displayScale: Double
    let unitSuffix: String
    let decimalPlaces: Int
    var signedDisplay: Bool = false
    var defaultValue: Double? = nil
    let accent: Color
    var onCommit: (() -> Void)? = nil

    @ViewState private var isEditingNumber = false
    @ViewState private var textDraft = ""

    private var formattedValue: String {
        let scaled = value * displayScale
        let formatSpec = signedDisplay ? "%+.\(decimalPlaces)f" : "%.\(decimalPlaces)f"
        return String(format: formatSpec, scaled) + unitSuffix
    }

    private var isModifiedFromDefault: Bool {
        guard let defaultValue else { return false }
        return abs(value - defaultValue) > max(step * 0.45, 0.0001)
    }

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 5) {
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                InfoHelpButton(title: helpTitle, detail: helpText)

                if isModifiedFromDefault, let defaultValue {
                    Button {
                        value = defaultValue
                        onCommit?()
                    } label: {
                        Image(systemName: "arrow.uturn.backward.circle.fill")
                            .font(.system(size: 10.5))
                            .foregroundStyle(accent.opacity(0.85))
                    }
                    .buttonStyle(.plain)
                    .help("Reset \(title) to preset default")
                }

                Spacer(minLength: 4)

                // Fine − / [exact value] / + precision control
                HStack(spacing: 2) {
                    Button {
                        nudge(by: -step)
                    } label: {
                        Image(systemName: "minus")
                            .font(.system(size: 8.5, weight: .bold))
                            .frame(width: 16, height: 16)
                            .foregroundStyle(.secondary)
                            .background(Color.white.opacity(0.06), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(value <= range.lowerBound + 1e-9)

                    Button {
                        let scaled = value * displayScale
                        textDraft = String(format: "%.\(decimalPlaces)f", scaled)
                        isEditingNumber = true
                    } label: {
                        Text(formattedValue)
                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                            .foregroundStyle(.primary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.white.opacity(0.07), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .help("Click to enter exact value")
                    .popover(isPresented: $isEditingNumber, arrowEdge: .top) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Set \(title)")
                                .font(.caption.weight(.semibold))
                            HStack(spacing: 6) {
                                TextField("Value", text: $textDraft)
                                    .textFieldStyle(.roundedBorder)
                                    .font(.caption.monospacedDigit())
                                    .frame(width: 90)
                                    .onSubmit {
                                        applyTextDraft()
                                    }
                                if !unitSuffix.trimmingCharacters(in: .whitespaces).isEmpty {
                                    Text(unitSuffix.trimmingCharacters(in: .whitespaces))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Button("Set") {
                                    applyTextDraft()
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(accent)
                                .controlSize(.small)
                            }
                            Text("Range: \(formatBound(range.lowerBound)) to \(formatBound(range.upperBound))")
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                        .padding(10)
                    }

                    Button {
                        nudge(by: step)
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 8.5, weight: .bold))
                            .frame(width: 16, height: 16)
                            .foregroundStyle(.secondary)
                            .background(Color.white.opacity(0.06), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(value >= range.upperBound - 1e-9)
                }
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

    private func nudge(by delta: Double) {
        let clamped = min(max(value + delta, range.lowerBound), range.upperBound)
        // Snap cleanly to step increments to prevent floating-point drift
        let stepsFromLower = ((clamped - range.lowerBound) / step).rounded()
        value = min(max(range.lowerBound + stepsFromLower * step, range.lowerBound), range.upperBound)
        onCommit?()
    }

    private func applyTextDraft() {
        let cleaned = textDraft
            .replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if let parsed = Double(cleaned), displayScale > 0 {
            let raw = parsed / displayScale
            value = min(max(raw, range.lowerBound), range.upperBound)
            onCommit?()
        }
        isEditingNumber = false
    }

    private func formatBound(_ bound: Double) -> String {
        String(format: "%.\(decimalPlaces)f", bound * displayScale) + unitSuffix
    }
}
