import Foundation

enum AspectRatioOption: String, CaseIterable, Identifiable, Codable, Sendable {
    case original = "Original"
    case square1x1 = "1:1"
    case movietone119 = "1.19:1"
    case academy4x3 = "4:3"
    case academy137 = "1.37:1"
    case imax143 = "1.43:1"
    case vistaVision150 = "1.50:1"
    case euro166 = "1.66:1"
    case widescreen16x9 = "16:9"
    case flat185 = "1.85:1"
    case imax190 = "1.90:1"
    case univisium200 = "2.00:1"
    case toddAO220 = "2.20:1"
    case anamorphic239 = "2.39:1"
    case ultraPanavision276 = "2.76:1"

    var id: String { rawValue }

    var numericRatio: Double? {
        switch self {
        case .original: return nil
        case .square1x1: return 1.0
        case .movietone119: return 1.19
        case .academy4x3: return 4.0 / 3.0
        case .academy137: return 1.37
        case .imax143: return 1.43
        case .vistaVision150: return 1.50
        case .euro166: return 1.66
        case .widescreen16x9: return 16.0 / 9.0
        case .flat185: return 1.85
        case .imax190: return 1.90
        case .univisium200: return 2.00
        case .toddAO220: return 2.20
        case .anamorphic239: return 2.39
        case .ultraPanavision276: return 2.76
        }
    }

    var formatName: String {
        switch self {
        case .original: return "Source Frame"
        case .square1x1: return "Square (1:1)"
        case .movietone119: return "Movietone"
        case .academy4x3: return "Silent / 4:3 TV"
        case .academy137: return "Academy Classic"
        case .imax143: return "IMAX 70mm (15-perf)"
        case .vistaVision150: return "VistaVision (3:2)"
        case .euro166: return "European Flat"
        case .widescreen16x9: return "HD Widescreen"
        case .flat185: return "American Flat"
        case .imax190: return "Digital IMAX"
        case .univisium200: return "Univisium"
        case .toddAO220: return "5-Perf 70mm"
        case .anamorphic239: return "CinemaScope / Anamorphic"
        case .ultraPanavision276: return "Ultra Panavision 70"
        }
    }

    var menuLabel: String {
        if self == .original { return "Original (Source Frame)" }
        return "\(rawValue) — \(formatName)"
    }

    /// All non-original ratios that can serve as an expanded target for variable aspect ratio.
    static var explicitRatios: [AspectRatioOption] {
        allCases.filter { $0 != .original }
    }
}

enum VariableAspectTransition: String, CaseIterable, Identifiable, Codable, Sendable {
    case smoothCurtain = "Smooth Curtain"
    case hardCut = "Hard Cut"

    var id: String { rawValue }
}

struct VariableAspectSettings: Equatable, Codable, Sendable {
    var enabled: Bool = false
    var expandedRatio: AspectRatioOption = .imax143
    var transitionStyle: VariableAspectTransition = .smoothCurtain
    var cycleSeconds: Double = 8.0 // Seconds per state before shifting

    static let disabled = VariableAspectSettings()

    static func imax70mm(
        transition: VariableAspectTransition = .hardCut,
        cycleSeconds: Double = 8.0
    ) -> VariableAspectSettings {
        VariableAspectSettings(
            enabled: true,
            expandedRatio: .imax143,
            transitionStyle: transition,
            cycleSeconds: cycleSeconds
        )
    }

    static func imaxDigital(
        transition: VariableAspectTransition = .hardCut,
        cycleSeconds: Double = 8.0
    ) -> VariableAspectSettings {
        VariableAspectSettings(
            enabled: true,
            expandedRatio: .imax190,
            transitionStyle: transition,
            cycleSeconds: cycleSeconds
        )
    }

    static func custom(
        expandedTo ratio: AspectRatioOption,
        transition: VariableAspectTransition = .smoothCurtain,
        cycleSeconds: Double = 8.0
    ) -> VariableAspectSettings {
        VariableAspectSettings(
            enabled: true,
            expandedRatio: ratio,
            transitionStyle: transition,
            cycleSeconds: cycleSeconds
        )
    }

    /// Evaluates the expansion factor k in [0, 1] at a given timestamp (0 = base ratio, 1 = expanded ratio).
    func expansionFactor(at timestamp: Double, cycleOverride: Double? = nil) -> Double {
        let c = max(1.0, cycleOverride ?? cycleSeconds)
        let period = 2.0 * c
        let phase = timestamp.truncatingRemainder(dividingBy: period)
        let normalizedPhase = phase < 0 ? phase + period : phase

        switch transitionStyle {
        case .hardCut:
            return normalizedPhase >= c ? 1.0 : 0.0
        case .smoothCurtain:
            let d = min(1.2, c * 0.35)
            let openRamp = min(max((normalizedPhase - (c - d)) / d, 0.0), 1.0)
            let closeRamp = min(max((period - normalizedPhase) / d, 0.0), 1.0)
            return min(openRamp, closeRamp)
        }
    }
}

enum FrameRateOption: String, CaseIterable, Identifiable, Codable, Sendable {
    case original = "Original"
    case fps18 = "18 fps"
    case fps24 = "24 fps"
    case fps30 = "30 fps"

    var id: String { rawValue }

    var value: Int? {
        switch self {
        case .original: return nil
        case .fps18: return 18
        case .fps24: return 24
        case .fps30: return 30
        }
    }
}

enum ExportCodec: String, CaseIterable, Identifiable, Codable, Sendable {
    case h264Hardware = "H.264 (Fast Hardware)"
    case h264Quality = "H.264 (x264 High Quality)"
    case hevcHardware = "HEVC / H.265 (Hardware)"
    case proRes422 = "Apple ProRes 422 (.mov)"

    var id: String { rawValue }

    var fileExtension: String {
        switch self {
        case .proRes422: return "mov"
        default: return "mp4"
        }
    }
}

struct AudioProfile: Equatable, Codable, Sendable {
    var enabled: Bool
    var highpassHz: Double
    var lowpassHz: Double
    var forceMono: Bool
    var stereoWidth: Double // 0.0 (mono) ... 1.0 (original)
    var tapeHissLevel: Double // 0.0 ... 0.06
    var vinylCrackleLevel: Double // 0.0 ... 0.06
    var wowFlutterDepth: Double // 0.0 ... 1.0
    var warmthCompression: Double // 0.0 ... 1.0
    var summary: String
}

struct ProcessingSettings: Equatable, Codable, Sendable {
    var lutIntensity: Double = 0.85        // 0.0 ... 1.0
    var filmGrain: Double = 0.40           // 0.0 ... 1.0
    var grainSize: Double = 1.8            // 1.0 (Fine 35mm) ... 3.0 (Coarse Super 8)
    var colorGrain: Bool = false           // Monochrome silver-halide vs color dye grain
    var vignette: Double = 0.25            // 0.0 ... 1.0
    var softness: Double = 0.10            // 0.0 ... 1.0
    var chromaticShift: Double = 0.0       // 0.0 ... 1.0
    var scanlines: Double = 0.0            // 0.0 ... 1.0
    var sepiaWarmth: Double = 0.0          // 0.0 ... 1.0
    var contrastBoost: Double = 0.0        // -0.3 ... 0.4
    var saturationAdjust: Double = 1.0     // 0.0 ... 1.6
    var aspectRatio: AspectRatioOption = .original
    var variableAspect: VariableAspectSettings = .disabled
    var frameRate: FrameRateOption = .original
    var audio: AudioProfile = AudioProfile(
        enabled: true,
        highpassHz: 60,
        lowpassHz: 16000,
        forceMono: false,
        stereoWidth: 1.0,
        tapeHissLevel: 0.0,
        vinylCrackleLevel: 0.0,
        wowFlutterDepth: 0.0,
        warmthCompression: 0.2,
        summary: "Clean stereo"
    )
    var codec: ExportCodec = .h264Hardware

    var aspectSummaryLabel: String {
        if variableAspect.enabled,
           let base = aspectRatio.numericRatio,
           let expanded = variableAspect.expandedRatio.numericRatio,
           abs(base - expanded) > 0.01 {
            return "\(aspectRatio.rawValue) ↔ \(variableAspect.expandedRatio.rawValue)"
        }
        return aspectRatio.rawValue
    }
}
