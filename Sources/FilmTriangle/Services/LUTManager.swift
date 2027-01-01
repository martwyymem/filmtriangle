import Foundation
import AppKit

@MainActor
@Observable
final class LUTManager {
    private(set) var allLUTs: [FilmLUT] = []
    private(set) var customLUTs: [FilmLUT] = []
    private(set) var isDownloadingAll = false
    private(set) var downloadAllProgress: Double = 0
    private(set) var downloadStatusText: String = ""
    private(set) var cachedLUTIDs: Set<String> = []

    private var downloadAllTask: Task<Void, Never>?
    private let fileManager = FileManager.default

    var cacheRootURL: URL {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return appSupport.appendingPathComponent("FilmTriangle/Film-Luts", isDirectory: true)
    }

    var categories: [String] {
        var seen = Set<String>()
        var result: [String] = ["All"]
        if !customLUTs.isEmpty {
            result.append("Custom")
        }
        for lut in allLUTs {
            let cat = lut.displayCategory
            if seen.insert(cat).inserted {
                result.append(cat)
            }
        }
        return result
    }

    var combinedLUTs: [FilmLUT] {
        customLUTs + allLUTs
    }

    init() {
        loadCatalog()
        refreshCachedSet()
    }

    private func loadCatalog() {
        guard let url = Bundle.module.url(forResource: "film_luts", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let catalog = try? JSONDecoder().decode(FilmLUTCatalog.self, from: data) else {
            allLUTs = []
            return
        }
        allLUTs = catalog.filmLUTs.sorted {
            if $0.category == $1.category {
                return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
            return $0.category.localizedCaseInsensitiveCompare($1.category) == .orderedAscending
        }
    }

    func lut(forRelativePath path: String) -> FilmLUT? {
        allLUTs.first { $0.lutFile == path }
    }

    func bundledURL(for lut: FilmLUT) -> URL? {
        guard !lut.isCustom else { return nil }
        guard let bundledDir = Bundle.module.url(forResource: "BundledLUTs", withExtension: nil) else {
            return nil
        }
        let candidate = bundledDir.appendingPathComponent(lut.fileName)
        return fileManager.fileExists(atPath: candidate.path) ? candidate : nil
    }

    func cachedFileURL(for lut: FilmLUT) -> URL {
        cacheRootURL.appendingPathComponent(lut.lutFile)
    }

    func cachedThumbnailURL(for lut: FilmLUT) -> URL {
        cacheRootURL.appendingPathComponent(lut.thumbnail)
    }

    func localURLIfAvailable(for lut: FilmLUT) -> URL? {
        if let custom = lut.customLocalPath {
            let url = URL(fileURLWithPath: custom)
            return fileManager.fileExists(atPath: url.path) ? url : nil
        }
        if let bundled = bundledURL(for: lut) {
            return bundled
        }
        let cached = cachedFileURL(for: lut)
        if fileManager.fileExists(atPath: cached.path) {
            return cached
        }
        return nil
    }

    func isAvailableLocally(_ lut: FilmLUT) -> Bool {
        if lut.isCustom { return true }
        return cachedLUTIDs.contains(lut.id) || localURLIfAvailable(for: lut) != nil
    }

    func refreshCachedSet() {
        var found = Set<String>()
        for lut in allLUTs {
            if localURLIfAvailable(for: lut) != nil {
                found.insert(lut.id)
            }
        }
        cachedLUTIDs = found
    }

    func addCustomLUT(url: URL) -> FilmLUT {
        let lut = FilmLUT.custom(url: url)
        if !customLUTs.contains(lut) {
            customLUTs.insert(lut, at: 0)
        }
        return lut
    }

    /// Ensures the `.cube` file exists locally (bundled, cached, or downloaded from YahiaAngelo/Film-Luts).
    func ensureLocalLUT(_ lut: FilmLUT) async throws -> URL {
        if let existing = localURLIfAvailable(for: lut) {
            cachedLUTIDs.insert(lut.id)
            return existing
        }
        guard let remoteURL = lut.remoteLUTURL else {
            throw NSError(domain: "LUTManager", code: 1, userInfo: [
                NSLocalizedDescriptionKey: "Cannot locate LUT file \(lut.name)."
            ])
        }

        let destination = cachedFileURL(for: lut)
        try fileManager.createDirectory(
            at: destination.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )

        let (data, response) = try await URLSession.shared.data(from: remoteURL)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw NSError(domain: "LUTManager", code: 2, userInfo: [
                NSLocalizedDescriptionKey: "Failed to download \(lut.name) from GitHub."
            ])
        }
        try data.write(to: destination, options: .atomic)
        cachedLUTIDs.insert(lut.id)
        return destination
    }

    func loadThumbnail(for lut: FilmLUT) async -> NSImage? {
        guard !lut.isCustom, !lut.thumbnail.isEmpty else { return nil }
        let localThumb = cachedThumbnailURL(for: lut)
        if let img = NSImage(contentsOf: localThumb) {
            return img
        }
        guard let remoteURL = lut.remoteThumbnailURL else { return nil }
        do {
            let (data, response) = try await URLSession.shared.data(from: remoteURL)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                return nil
            }
            try? fileManager.createDirectory(
                at: localThumb.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try? data.write(to: localThumb, options: .atomic)
            return NSImage(data: data)
        } catch {
            return nil
        }
    }

    func downloadAllLUTs() {
        guard !isDownloadingAll else { return }
        isDownloadingAll = true
        downloadAllProgress = 0
        downloadStatusText = "Preparing download..."

        let targets = allLUTs.filter { localURLIfAvailable(for: $0) == nil }
        if targets.isEmpty {
            isDownloadingAll = false
            downloadAllProgress = 1.0
            downloadStatusText = "All \(allLUTs.count) LUTs are cached locally."
            return
        }

        downloadAllTask = Task {
            var completed = 0
            let total = targets.count
            for lut in targets {
                if Task.isCancelled { break }
                do {
                    _ = try await ensureLocalLUT(lut)
                } catch {
                    // Continue downloading remaining LUTs even if one fails
                }
                completed += 1
                downloadAllProgress = Double(completed) / Double(total)
                downloadStatusText = "Cached \(completed)/\(total) LUTs..."
            }
            isDownloadingAll = false
            downloadStatusText = Task.isCancelled
                ? "Download paused (\(cachedLUTIDs.count)/\(allLUTs.count) cached)"
                : "All \(cachedLUTIDs.count)/\(allLUTs.count) LUTs ready offline"
        }
    }

    func cancelDownloadAll() {
        downloadAllTask?.cancel()
        downloadAllTask = nil
    }
}
