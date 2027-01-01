import SwiftUI

struct LUTBrowserView: View {
    @Environment(AppState.self) private var state
    @ViewState private var searchText = ""
    @ViewState private var selectedCategory = "All"

    private var filteredLUTs: [FilmLUT] {
        state.lutManager.combinedLUTs.filter { lut in
            let matchesCategory = selectedCategory == "All" || lut.displayCategory == selectedCategory
            let matchesSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                || lut.name.localizedCaseInsensitiveContains(searchText)
                || lut.displayCategory.localizedCaseInsensitiveContains(searchText)
            return matchesCategory && matchesSearch
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            // Header + actions
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("YahiaAngelo Film-Luts")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                        Text("\(state.lutManager.allLUTs.count) film stocks • \(state.lutManager.cachedLUTIDs.count) cached offline")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()

                    Button {
                        state.importCustomLUTPanel()
                    } label: {
                        Image(systemName: "plus.circle")
                            .help("Import custom .cube LUT")
                    }
                    .buttonStyle(.glass)
                    .controlSize(.small)
                }

                // Search bar
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                    TextField("Search Kodak, Fuji, Polaroid, Ilford…", text: $searchText)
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
                .padding(.vertical, 7)
                .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                // Category filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(state.lutManager.categories, id: \.self) { category in
                            let active = selectedCategory == category
                            Button {
                                selectedCategory = category
                            } label: {
                                Text(category)
                                    .font(.caption.weight(active ? .semibold : .medium))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(
                                        Capsule().fill(
                                            active
                                                ? (state.selectedDecade?.accentColor ?? .orange).opacity(0.32)
                                                : Color.white.opacity(0.07)
                                        )
                                    )
                                    .overlay(
                                        Capsule().strokeBorder(
                                            active ? (state.selectedDecade?.accentColor ?? .orange).opacity(0.7) : Color.clear,
                                            lineWidth: 1
                                        )
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                // Optional "No LUT" + "Download All" bar
                HStack(spacing: 8) {
                    Button {
                        state.selectLUT(nil)
                    } label: {
                        Label("No LUT", systemImage: "nosign")
                            .font(.caption)
                    }
                    .buttonStyle(.glass)
                    .controlSize(.small)

                    Spacer()

                    if state.lutManager.isDownloadingAll {
                        HStack(spacing: 6) {
                            ProgressView(value: state.lutManager.downloadAllProgress)
                                .frame(width: 70)
                            Text("\(Int(state.lutManager.downloadAllProgress * 100))%")
                                .font(.caption2.monospacedDigit())
                            Button("Stop") {
                                state.lutManager.cancelDownloadAll()
                            }
                            .buttonStyle(.glass)
                            .controlSize(.mini)
                        }
                    } else {
                        Button {
                            state.lutManager.downloadAllLUTs()
                        } label: {
                            Label("Cache All Offline", systemImage: "arrow.down.circle")
                                .font(.caption)
                        }
                        .buttonStyle(.glass)
                        .controlSize(.small)
                    }
                }
            }
            .padding([.horizontal, .top], 14)

            // LUT list
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(filteredLUTs) { lut in
                        LUTRowView(
                            lut: lut,
                            isSelected: state.selectedLUT?.id == lut.id,
                            isCached: state.lutManager.isAvailableLocally(lut),
                            accentColor: state.selectedDecade?.accentColor ?? .orange,
                            lutManager: state.lutManager
                        ) {
                            state.selectLUT(lut)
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

private struct LUTRowView: View {
    let lut: FilmLUT
    let isSelected: Bool
    let isCached: Bool
    let accentColor: Color
    let lutManager: LUTManager
    let onSelect: () -> Void

    @ViewState private var thumbnailImage: NSImage?

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.white.opacity(0.08))
                    if let thumbnailImage {
                        Image(nsImage: thumbnailImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } else {
                        Image(systemName: lut.isCustom ? "cube.fill" : "film")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 48, height: 34)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(lut.name)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Text(lut.displayCategory)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(accentColor)
                } else if isCached {
                    Image(systemName: "checkmark.icloud")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .help("Cached locally")
                } else {
                    Image(systemName: "icloud.and.arrow.down")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .help("Downloads automatically on select")
                }
            }
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isSelected ? accentColor.opacity(0.16) : Color.white.opacity(0.035))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(isSelected ? accentColor.opacity(0.65) : Color.white.opacity(0.06), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .task(id: lut.id) {
            if thumbnailImage == nil {
                thumbnailImage = await lutManager.loadThumbnail(for: lut)
            }
        }
    }
}
