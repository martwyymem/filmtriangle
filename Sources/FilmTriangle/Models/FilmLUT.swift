import Foundation

struct FilmLUTCatalog: Codable, Sendable {
    let filmLUTs: [FilmLUT]
}

struct FilmLUT: Identifiable, Hashable, Codable, Sendable {
    let name: String
    let lutFile: String
    let category: String
    let thumbnail: String
    var customLocalPath: String?

    var id: String { customLocalPath ?? lutFile }

    enum CodingKeys: String, CodingKey {
        case name
        case lutFile = "lut_file"
        case category
        case thumbnail
        case customLocalPath
    }

    var fileName: String {
        URL(fileURLWithPath: lutFile).lastPathComponent
    }

    var isCustom: Bool {
        customLocalPath != nil
    }

    static let repoRawBaseURL = URL(string: "https://raw.githubusercontent.com/YahiaAngelo/Film-Luts/main/")!

    var remoteLUTURL: URL? {
        guard !isCustom else { return nil }
        return Self.repoRawBaseURL.appendingPathComponent(lutFile)
    }

    var remoteThumbnailURL: URL? {
        guard !isCustom, !thumbnail.isEmpty else { return nil }
        return Self.repoRawBaseURL.appendingPathComponent(thumbnail)
    }

    var displayCategory: String {
        switch category.lowercased() {
        case "bw": return "B&W"
        case "colorslide": return "Color Slide"
        case "fujixtransiii": return "Fuji X-Trans III"
        case "instant consumer": return "Instant Consumer"
        case "instant pro": return "Instant Pro"
        case "negative color": return "Negative Color"
        case "negative new": return "Negative New"
        case "negative old": return "Negative Old"
        case "print": return "Print"
        case "custom": return "Custom"
        default: return category
        }
    }

    static func custom(url: URL) -> FilmLUT {
        let baseName = url.deletingPathExtension().lastPathComponent
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")
        return FilmLUT(
            name: baseName.isEmpty ? "Custom LUT" : baseName,
            lutFile: url.path,
            category: "Custom",
            thumbnail: "",
            customLocalPath: url.path
        )
    }
}
