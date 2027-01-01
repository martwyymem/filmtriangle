import SwiftUI

struct InspectorPanelView: View {
    @Environment(AppState.self) private var state
    @Namespace private var tabNamespace

    var body: some View {
        @Bindable var state = state
        let accent = state.selectedDecade?.accentColor ?? .orange

        VStack(spacing: 12) {
            // Segmented Liquid Glass tab switcher
            GlassEffectContainer(spacing: 6) {
                HStack(spacing: 6) {
                    ForEach(InspectorTab.allCases) { tab in
                        let isSelected = state.activeTab == tab
                        Button {
                            withAnimation(.snappy(duration: 0.25)) {
                                state.activeTab = tab
                            }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: tab.icon)
                                    .font(.system(size: 11, weight: .semibold))
                                Text(tab.rawValue)
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .foregroundStyle(isSelected ? .white : .secondary)
                        }
                        .buttonStyle(.plain)
                        .glassEffect(
                            isSelected ? .regular.tint(accent.opacity(0.45)).interactive() : .regular.interactive(),
                            in: .capsule
                        )
                        .glassEffectID(tab.rawValue, in: tabNamespace)
                    }
                }
            }

            // Tab content inside a Liquid Glass card
            Group {
                switch state.activeTab {
                case .decades:
                    DecadePresetsView()
                case .luts:
                    LUTBrowserView()
                case .tune:
                    FineTuneView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .glassEffect(.regular, in: .rect(cornerRadius: 22))

            // Always-visible Quick Film Grain & Look Dock (shown on Decades & Film LUTs tabs)
            if state.activeTab != .tune {
                quickGrainDock(accent: accent)
            }
        }
    }

    private func quickGrainDock(accent: Color) -> some View {
        @Bindable var state = state

        return VStack(spacing: 9) {
            HStack {
                Label("Film Grain & Texture", systemImage: "sparkles")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                Spacer()
                Button {
                    withAnimation(.snappy(duration: 0.22)) {
                        state.activeTab = .tune
                    }
                } label: {
                    Text("More Controls")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(accent)
                }
                .buttonStyle(.plain)
            }

            // Film Grain Amount
            VStack(spacing: 2) {
                HStack {
                    Text("Film Grain")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int(state.settings.filmGrain * 100))%")
                        .font(.caption2.monospacedDigit())
                }
                Slider(
                    value: $state.settings.filmGrain,
                    in: 0...1,
                    onEditingChanged: { editing in
                        if !editing { state.onSettingsChanged() }
                    }
                )
                .tint(accent)
                .controlSize(.mini)
            }

            // Grain Size (35mm -> 16mm -> Super 8)
            VStack(spacing: 2) {
                HStack {
                    Text("Grain Size")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(grainSizeLabel(state.settings.grainSize))
                        .font(.caption2.monospacedDigit())
                }
                Slider(
                    value: $state.settings.grainSize,
                    in: 1.0...3.0,
                    onEditingChanged: { editing in
                        if !editing { state.onSettingsChanged() }
                    }
                )
                .tint(accent)
                .controlSize(.mini)
            }

            // LUT Strength
            VStack(spacing: 2) {
                HStack {
                    Text("LUT Strength")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int(state.settings.lutIntensity * 100))%")
                        .font(.caption2.monospacedDigit())
                }
                Slider(
                    value: $state.settings.lutIntensity,
                    in: 0...1,
                    onEditingChanged: { editing in
                        if !editing { state.onSettingsChanged() }
                    }
                )
                .tint(accent)
                .controlSize(.mini)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .glassEffect(.regular, in: .rect(cornerRadius: 18))
    }

    private func grainSizeLabel(_ size: Double) -> String {
        switch size {
        case ..<1.45: return "Fine 35mm"
        case 1.45..<2.15: return "Medium 16mm"
        default: return "Coarse Super 8"
        }
    }
}
