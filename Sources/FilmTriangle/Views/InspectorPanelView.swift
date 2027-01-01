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
        }
    }
}
