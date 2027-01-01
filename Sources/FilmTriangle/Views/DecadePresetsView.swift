import SwiftUI

struct DecadePresetsView: View {
    @Environment(AppState.self) private var state
    @ViewState private var searchText = ""

    private var displayedPresets: [DecadePreset] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            return DecadePreset.allPresets.filter { preset in
                preset.title.localizedCaseInsensitiveContains(query)
                || preset.reference.localizedCaseInsensitiveContains(query)
                || preset.subtitle.localizedCaseInsensitiveContains(query)
                || preset.badge.rawValue.localizedCaseInsensitiveContains(query)
                || preset.era.label.localizedCaseInsensitiveContains(query)
                || preset.defaultLUTName.localizedCaseInsensitiveContains(query)
                || preset.aspectBadgeLabel.localizedCaseInsensitiveContains(query)
                || preset.settings.aspectRatio.formatName.localizedCaseInsensitiveContains(query)
                || (preset.isVariableAspect && ("variable imax dynamic".localizedCaseInsensitiveContains(query)))
            }
        }
        return state.browsingEra.presets
    }

    var body: some View {
        @Bindable var state = state

        VStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Decade Film & TV Catalogue")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                        Text("\(DecadePreset.allPresets.count) curated movie, TV & cult looks (video + audio)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }

                // Quick search across the full catalogue
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                    TextField("Search Sinners, Bugonia, IMAX, 2.76:1…", text: $searchText)
                        .textFieldStyle(.plain)
                        .font(.subheadline)
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                // Horizontal Decade selector pills
                if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(DecadeEra.allCases) { era in
                                let active = state.browsingEra == era
                                let hasActivePreset = state.selectedDecade?.era == era
                                Button {
                                    withAnimation(.snappy(duration: 0.22)) {
                                        state.browsingEra = era
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        Text(era.label)
                                            .font(.system(size: 12, weight: active ? .bold : .medium, design: .rounded))
                                        if hasActivePreset {
                                            Circle()
                                                .fill(era.accentColor)
                                                .frame(width: 5, height: 5)
                                        }
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .foregroundStyle(active ? .white : .secondary)
                                    .background(
                                        Capsule().fill(
                                            active ? era.accentColor.opacity(0.35) : Color.white.opacity(0.07)
                                        )
                                    )
                                    .overlay(
                                        Capsule().strokeBorder(
                                            active ? era.accentColor.opacity(0.8) : Color.clear,
                                            lineWidth: 1
                                        )
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Active Era subtitle header
                    HStack(spacing: 6) {
                        Image(systemName: state.browsingEra.iconName)
                            .font(.caption)
                            .foregroundStyle(state.browsingEra.accentColor)
                        Text("\(state.browsingEra.label) • \(state.browsingEra.eraTitle)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("\(state.browsingEra.presets.count) emulations")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.top, 2)
                }
            }
            .padding([.horizontal, .top], 14)

            // Presets list for the selected decade (or search results)
            ScrollView {
                LazyVStack(spacing: 9) {
                    ForEach(displayedPresets) { preset in
                        let isSelected = state.selectedDecade?.id == preset.id
                        DecadeCard(
                            preset: preset,
                            isSelected: isSelected,
                            showEraTag: !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        ) {
                            withAnimation(.snappy(duration: 0.25)) {
                                state.applyDecade(preset)
                            }
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 14)
            }
            .scrollIndicators(.hidden)
        }
    }
}

private struct DecadeCard: View {
    let preset: DecadePreset
    let isSelected: Bool
    let showEraTag: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .top, spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(preset.accentColor.opacity(isSelected ? 0.30 : 0.16))
                            .frame(width: 36, height: 36)
                        Image(systemName: preset.iconName)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(preset.accentColor)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(preset.title)
                                .font(.system(size: 13.5, weight: .bold, design: .rounded))
                                .foregroundStyle(.primary)
                                .lineLimit(1)

                            Text(preset.badge.rawValue)
                                .font(.system(size: 9.5, weight: .bold, design: .rounded))
                                .foregroundStyle(preset.badge.color)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(preset.badge.color.opacity(0.16), in: Capsule())

                            if preset.isVariableAspect {
                                Text("IMAX VAR")
                                    .font(.system(size: 8.5, weight: .heavy, design: .rounded))
                                    .foregroundStyle(.cyan)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(Color.cyan.opacity(0.16), in: Capsule())
                            } else if preset.settings.aspectRatio != .original {
                                Text(preset.settings.aspectRatio.rawValue)
                                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(.secondary)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(Color.white.opacity(0.08), in: Capsule())
                            }

                            if showEraTag {
                                Text(preset.era.label)
                                    .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Text(preset.reference)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(preset.accentColor.opacity(0.95))
                            .lineLimit(1)

                        Text(preset.subtitle)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }

                    Spacer(minLength: 4)

                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(preset.accentColor)
                    }
                }

                VStack(alignment: .leading, spacing: 3) {
                    Label(preset.videoSummary, systemImage: "film")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    Label(preset.audioSummary, systemImage: "waveform")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .padding(.top, 1)
            }
            .padding(11)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isSelected ? preset.accentColor.opacity(0.15) : Color.white.opacity(0.04))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(
                        isSelected ? preset.accentColor.opacity(0.70) : Color.white.opacity(0.08),
                        lineWidth: isSelected ? 1.5 : 1
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
