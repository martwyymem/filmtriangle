import Foundation
import SwiftUI

enum DecadeEra: String, CaseIterable, Identifiable, Hashable, Sendable {
    case d1920s = "1920s"
    case d1930s = "1930s"
    case d1940s = "1940s"
    case d1950s = "1950s"
    case d1960s = "1960s"
    case d1970s = "1970s"
    case d1980s = "1980s"
    case d1990s = "1990s"
    case d2000s = "2000s"
    case d2010s = "2010s"
    case d2020s = "2020s"

    var id: String { rawValue }
    var label: String { rawValue }

    var eraTitle: String {
        switch self {
        case .d1920s: return "Silent & Expressionist"
        case .d1930s: return "Studio Gothic & Three-Strip Color"
        case .d1940s: return "Deep Focus & Shadow Noir"
        case .d1950s: return "Silver Noir & Technicolor"
        case .d1960s: return "New Wave & 70mm"
        case .d1970s: return "New Hollywood & Super 8"
        case .d1980s: return "Neon Print & VHS"
        case .d1990s: return "35mm Indie & Cyber"
        case .d2000s: return "Y2K Cinema & MiniDV"
        case .d2010s: return "Modern A24 & Prestige TV"
        case .d2020s: return "Contemporary Digital & Large Format"
        }
    }

    var iconName: String {
        switch self {
        case .d1920s: return "film"
        case .d1930s: return "sparkles"
        case .d1940s: return "moon"
        case .d1950s: return "theatermasks"
        case .d1960s: return "sun.max"
        case .d1970s: return "camera.aperture"
        case .d1980s: return "tv"
        case .d1990s: return "movieclapper"
        case .d2000s: return "sparkles.tv"
        case .d2010s: return "film.stack"
        case .d2020s: return "viewfinder"
        }
    }

    var accentColor: Color {
        let hex: UInt32
        switch self {
        case .d1920s: hex = 0xC8B28E
        case .d1930s: hex = 0xD5A64A
        case .d1940s: hex = 0x8FA0A8
        case .d1950s: hex = 0xA8B5C4
        case .d1960s: hex = 0xE2945B
        case .d1970s: hex = 0xE3A94B
        case .d1980s: hex = 0xD96BB2
        case .d1990s: hex = 0x5CC49A
        case .d2000s: hex = 0x59A8E8
        case .d2010s: hex = 0xF0B27A
        case .d2020s: hex = 0x72B6C7
        }
        return Color(
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0
        )
    }

    var presets: [DecadePreset] {
        DecadePreset.allPresets.filter { $0.era == self }
    }
}

enum PresetBadge: String, Sendable {
    case classic = "Classic"
    case tv = "TV"
    case cult = "Cult"
    case artHouse = "Art House"
    case sciFi = "Sci-Fi"
    case homeFilm = "Home Film"

    var color: Color {
        switch self {
        case .classic: return .orange
        case .tv: return .cyan
        case .cult: return .pink
        case .artHouse: return .purple
        case .sciFi: return .mint
        case .homeFilm: return .yellow
        }
    }
}

struct DecadePreset: Identifiable, Hashable, Sendable {
    let id: String
    let era: DecadeEra
    let badge: PresetBadge
    let title: String
    let reference: String
    let subtitle: String
    let defaultLUTFile: String
    let defaultLUTName: String
    let accentHex: UInt32
    let iconName: String
    let videoSummary: String
    let audioSummary: String
    let settings: ProcessingSettings

    var decadeLabel: String { era.label }
    var isVariableAspect: Bool { settings.variableAspect.enabled }
    var aspectBadgeLabel: String { settings.aspectSummaryLabel }

    var accentColor: Color {
        Color(
            red: Double((accentHex >> 16) & 0xFF) / 255.0,
            green: Double((accentHex >> 8) & 0xFF) / 255.0,
            blue: Double(accentHex & 0xFF) / 255.0
        )
    }

    var safeFileTag: String {
        let cleaned = title.components(separatedBy: CharacterSet.alphanumerics.inverted).joined()
        return "\(era.label)_\(cleaned)"
    }

    static func == (lhs: DecadePreset, rhs: DecadePreset) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static let allPresets: [DecadePreset] = [
        // MARK: - 1920s
        DecadePreset(
            id: "1920s_silent_newsreel",
            era: .d1920s,
            badge: .classic,
            title: "Silent Newsreel",
            reference: "Chaplin / Buster Keaton",
            subtitle: "Orthochromatic nitrate B&W, 18fps, warm sepia & gramophone crackle",
            defaultLUTFile: "luts/bw/rollei_ortho_25.cube",
            defaultLUTName: "Rollei Ortho 25",
            accentHex: 0xC8B28E,
            iconName: "film",
            videoSummary: "Rollei Ortho 25 • 18fps • 4:3 • Heavy Nitrate Grain",
            audioSummary: "Gramophone Mono 320Hz–2.8kHz • Shellac Crackle",
            settings: ProcessingSettings(
                lutIntensity: 1.0,
                filmGrain: 0.78,
                grainSize: 2.5,
                colorGrain: false,
                vignette: 0.68,
                softness: 0.28,
                chromaticShift: 0.0,
                scanlines: 0.0,
                sepiaWarmth: 0.36,
                contrastBoost: 0.16,
                saturationAdjust: 0.15,
                aspectRatio: .academy4x3,
                frameRate: .fps18,
                audio: AudioProfile(
                    enabled: true, highpassHz: 320, lowpassHz: 2800,
                    forceMono: true, stereoWidth: 0.0,
                    tapeHissLevel: 0.015, vinylCrackleLevel: 0.032,
                    wowFlutterDepth: 0.45, warmthCompression: 0.85,
                    summary: "Gramophone Mono (320Hz–2.8kHz + crackle)"
                )
            )
        ),
        DecadePreset(
            id: "1920s_nosferatu",
            era: .d1920s,
            badge: .cult,
            title: "Nosferatu (1922)",
            reference: "German Expressionist Gothic",
            subtitle: "Crushed stark shadows, coarse high-ISO silver grain & haunted phonograph",
            defaultLUTFile: "luts/bw/kodak_t-max_3200.cube",
            defaultLUTName: "Kodak T-Max 3200",
            accentHex: 0x9FA8B3,
            iconName: "moon.stars",
            videoSummary: "Kodak T-Max 3200 • 18fps • 4:3 • Stark Shadow Grain",
            audioSummary: "Hollow Phonograph Mono 380Hz–2.4kHz • Heavy Crackle",
            settings: ProcessingSettings(
                lutIntensity: 1.0,
                filmGrain: 0.88,
                grainSize: 2.8,
                colorGrain: false,
                vignette: 0.82,
                softness: 0.22,
                chromaticShift: 0.0,
                scanlines: 0.0,
                sepiaWarmth: 0.12,
                contrastBoost: 0.28,
                saturationAdjust: 0.0,
                aspectRatio: .academy4x3,
                frameRate: .fps18,
                audio: AudioProfile(
                    enabled: true, highpassHz: 380, lowpassHz: 2400,
                    forceMono: true, stereoWidth: 0.0,
                    tapeHissLevel: 0.020, vinylCrackleLevel: 0.040,
                    wowFlutterDepth: 0.55, warmthCompression: 0.90,
                    summary: "Hollow Phonograph Mono (380Hz–2.4kHz)"
                )
            )
        ),
        DecadePreset(
            id: "1920s_metropolis",
            era: .d1920s,
            badge: .sciFi,
            title: "Metropolis (1927)",
            reference: "Fritz Lang Art-Deco Sci-Fi",
            subtitle: "Luminous metallic highlights, dreamy halation glow & fine silver stock",
            defaultLUTFile: "luts/bw/ilford_pan_f_plus_50.cube",
            defaultLUTName: "Ilford Pan F Plus 50",
            accentHex: 0xB8C6D6,
            iconName: "building.2",
            videoSummary: "Ilford Pan F 50 • 18fps • 4:3 • Metallic Halation",
            audioSummary: "Silent Theater Pipe Mono 260Hz–3.4kHz",
            settings: ProcessingSettings(
                lutIntensity: 1.0,
                filmGrain: 0.52,
                grainSize: 1.9,
                colorGrain: false,
                vignette: 0.55,
                softness: 0.42,
                chromaticShift: 0.0,
                scanlines: 0.0,
                sepiaWarmth: 0.06,
                contrastBoost: 0.22,
                saturationAdjust: 0.0,
                aspectRatio: .academy4x3,
                frameRate: .fps18,
                audio: AudioProfile(
                    enabled: true, highpassHz: 260, lowpassHz: 3400,
                    forceMono: true, stereoWidth: 0.0,
                    tapeHissLevel: 0.012, vinylCrackleLevel: 0.022,
                    wowFlutterDepth: 0.30, warmthCompression: 0.75,
                    summary: "Vintage Theater Mono (260Hz–3.4kHz)"
                )
            )
        ),
        DecadePreset(
            id: "1920s_movie_camera",
            era: .d1920s,
            badge: .artHouse,
            title: "Man with a Movie Camera",
            reference: "Dziga Vertov (1929) Avant-Garde",
            subtitle: "Kinetic crisp documentary contrast, tactile 24fps grit & dry optical mono",
            defaultLUTFile: "luts/bw/rollei_retro_100_tonal.cube",
            defaultLUTName: "Rollei Retro 100 Tonal",
            accentHex: 0xD4A77A,
            iconName: "video.badge.waveform",
            videoSummary: "Rollei Retro 100 • 24fps • 4:3 • Crisp Tonal Grit",
            audioSummary: "Dry Optical Mono 240Hz–3.8kHz",
            settings: ProcessingSettings(
                lutIntensity: 1.0,
                filmGrain: 0.64,
                grainSize: 2.1,
                colorGrain: false,
                vignette: 0.38,
                softness: 0.08,
                chromaticShift: 0.0,
                scanlines: 0.0,
                sepiaWarmth: 0.0,
                contrastBoost: 0.20,
                saturationAdjust: 0.0,
                aspectRatio: .academy4x3,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 240, lowpassHz: 3800,
                    forceMono: true, stereoWidth: 0.0,
                    tapeHissLevel: 0.014, vinylCrackleLevel: 0.014,
                    wowFlutterDepth: 0.22, warmthCompression: 0.75,
                    summary: "Dry Optical Mono (240Hz–3.8kHz)"
                )
            )
        ),

        // MARK: - 1950s
        DecadePreset(
            id: "1950s_film_noir",
            era: .d1950s,
            badge: .classic,
            title: "Classic Film Noir",
            reference: "Sunset Blvd / Touch of Evil",
            subtitle: "Chiaroscuro Tri-X 400 shadows, silver-halide grain & warm tube mono",
            defaultLUTFile: "luts/bw/kodak_tri-x_400.cube",
            defaultLUTName: "Kodak Tri-X 400",
            accentHex: 0xA8B5C4,
            iconName: "theatermasks",
            videoSummary: "Kodak Tri-X 400 • 24fps • 1.37:1 • Noir Silver Grain",
            audioSummary: "Optical Theater Mono 180Hz–4.8kHz",
            settings: ProcessingSettings(
                lutIntensity: 1.0,
                filmGrain: 0.56,
                grainSize: 1.9,
                colorGrain: false,
                vignette: 0.52,
                softness: 0.16,
                chromaticShift: 0.0,
                scanlines: 0.0,
                sepiaWarmth: 0.0,
                contrastBoost: 0.18,
                saturationAdjust: 0.0,
                aspectRatio: .academy137,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 180, lowpassHz: 4800,
                    forceMono: true, stereoWidth: 0.0,
                    tapeHissLevel: 0.012, vinylCrackleLevel: 0.008,
                    wowFlutterDepth: 0.20, warmthCompression: 0.72,
                    summary: "Optical Theater Mono (180Hz–4.8kHz)"
                )
            )
        ),
        DecadePreset(
            id: "1950s_twilight_zone",
            era: .d1950s,
            badge: .tv,
            title: "The Twilight Zone (1959)",
            reference: "Vintage CBS Kinescope Broadcast",
            subtitle: "Crisp HP5 B&W, subtle CRT scanlines & 1950s living-room TV speaker",
            defaultLUTFile: "luts/bw/ilford_hp_5_plus_400.cube",
            defaultLUTName: "Ilford HP5 Plus 400",
            accentHex: 0x8BA8C7,
            iconName: "tv",
            videoSummary: "Ilford HP5 400 • 24fps • 4:3 • Kinescope Scanlines",
            audioSummary: "50s TV Speaker Mono 240Hz–4.2kHz",
            settings: ProcessingSettings(
                lutIntensity: 1.0,
                filmGrain: 0.50,
                grainSize: 2.0,
                colorGrain: false,
                vignette: 0.42,
                softness: 0.18,
                chromaticShift: 0.0,
                scanlines: 0.34,
                sepiaWarmth: 0.0,
                contrastBoost: 0.14,
                saturationAdjust: 0.0,
                aspectRatio: .academy4x3,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 240, lowpassHz: 4200,
                    forceMono: true, stereoWidth: 0.0,
                    tapeHissLevel: 0.014, vinylCrackleLevel: 0.004,
                    wowFlutterDepth: 0.16, warmthCompression: 0.80,
                    summary: "50s CRT TV Mono (240Hz–4.2kHz)"
                )
            )
        ),
        DecadePreset(
            id: "1950s_vertigo",
            era: .d1950s,
            badge: .classic,
            title: "Vertigo (1958)",
            reference: "Hitchcock VistaVision Technicolor",
            subtitle: "Lush hypnotic reds & emeralds, dreamy halation & golden-age score warmth",
            defaultLUTFile: "luts/colorslide/kodak_kodachrome_25.cube",
            defaultLUTName: "Kodak Kodachrome 25",
            accentHex: 0x4EC496,
            iconName: "eye.circle",
            videoSummary: "Kodachrome 25 • 24fps • 1.85:1 • Dreamy Technicolor",
            audioSummary: "Studio Magnetic Mono/Narrow 140Hz–6kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.92,
                filmGrain: 0.34,
                grainSize: 1.5,
                colorGrain: true,
                vignette: 0.34,
                softness: 0.28,
                chromaticShift: 0.06,
                scanlines: 0.0,
                sepiaWarmth: 0.04,
                contrastBoost: 0.08,
                saturationAdjust: 1.20,
                aspectRatio: .flat185,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 140, lowpassHz: 6000,
                    forceMono: false, stereoWidth: 0.25,
                    tapeHissLevel: 0.009, vinylCrackleLevel: 0.003,
                    wowFlutterDepth: 0.14, warmthCompression: 0.60,
                    summary: "VistaVision Magnetic (140Hz–6kHz)"
                )
            )
        ),
        DecadePreset(
            id: "1950s_seven_samurai",
            era: .d1950s,
            badge: .artHouse,
            title: "Seven Samurai (1954)",
            reference: "Akira Kurosawa Toho 35mm",
            subtitle: "Stormy silver rain texture, rich midtone grit & raw optical mono",
            defaultLUTFile: "luts/bw/fuji_neopan_acros_100.cube",
            defaultLUTName: "Fuji Neopan Acros 100",
            accentHex: 0x9BB0A8,
            iconName: "cloud.rain",
            videoSummary: "Fuji Neopan Acros 100 • 24fps • 1.37:1 • Tactile Grit",
            audioSummary: "Raw Optical Mono 190Hz–4.5kHz",
            settings: ProcessingSettings(
                lutIntensity: 1.0,
                filmGrain: 0.66,
                grainSize: 2.2,
                colorGrain: false,
                vignette: 0.36,
                softness: 0.10,
                chromaticShift: 0.0,
                scanlines: 0.0,
                sepiaWarmth: 0.0,
                contrastBoost: 0.16,
                saturationAdjust: 0.0,
                aspectRatio: .academy137,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 190, lowpassHz: 4500,
                    forceMono: true, stereoWidth: 0.0,
                    tapeHissLevel: 0.015, vinylCrackleLevel: 0.006,
                    wowFlutterDepth: 0.18, warmthCompression: 0.72,
                    summary: "Toho Optical Mono (190Hz–4.5kHz)"
                )
            )
        ),

        // MARK: - 1960s
        DecadePreset(
            id: "1960s_kodachrome",
            era: .d1960s,
            badge: .homeFilm,
            title: "Kodachrome 64 Memory",
            reference: "Classic 1960s 16mm & Slide Film",
            subtitle: "Warm iconic Kodachrome reds, organic 16mm grain & magnetic tape audio",
            defaultLUTFile: "luts/colorslide/kodak_kodachrome_64.cube",
            defaultLUTName: "Kodak Kodachrome 64",
            accentHex: 0xE2945B,
            iconName: "sun.max",
            videoSummary: "Kodak Kodachrome 64 • 24fps • 16mm Slide Grain",
            audioSummary: "Magnetic Tape 120Hz–6.5kHz • Narrow Stereo",
            settings: ProcessingSettings(
                lutIntensity: 0.90,
                filmGrain: 0.48,
                grainSize: 1.8,
                colorGrain: true,
                vignette: 0.35,
                softness: 0.14,
                chromaticShift: 0.08,
                scanlines: 0.0,
                sepiaWarmth: 0.08,
                contrastBoost: 0.06,
                saturationAdjust: 1.08,
                aspectRatio: .original,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 120, lowpassHz: 6500,
                    forceMono: false, stereoWidth: 0.35,
                    tapeHissLevel: 0.010, vinylCrackleLevel: 0.004,
                    wowFlutterDepth: 0.18, warmthCompression: 0.55,
                    summary: "Magnetic Tape (120Hz–6.5kHz)"
                )
            )
        ),
        DecadePreset(
            id: "1960s_2001_odyssey",
            era: .d1960s,
            badge: .sciFi,
            title: "2001: A Space Odyssey",
            reference: "Stanley Kubrick (1968) 70mm",
            subtitle: "Clinical crisp 70mm color, ultra-fine grain, 2.20:1 Todd-AO & wide 60s stereo",
            defaultLUTFile: "luts/colorslide/fuji_provia_100f.cube",
            defaultLUTName: "Fuji Provia 100F",
            accentHex: 0xE06050,
            iconName: "sparkles",
            videoSummary: "Fuji Provia 100F • 24fps • 2.20:1 • Ultra-Fine 70mm",
            audioSummary: "70mm 6-Track Stereo 70Hz–11kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.88,
                filmGrain: 0.24,
                grainSize: 1.2,
                colorGrain: false,
                vignette: 0.18,
                softness: 0.04,
                chromaticShift: 0.0,
                scanlines: 0.0,
                sepiaWarmth: 0.0,
                contrastBoost: 0.12,
                saturationAdjust: 1.12,
                aspectRatio: .toddAO220,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 70, lowpassHz: 11000,
                    forceMono: false, stereoWidth: 0.85,
                    tapeHissLevel: 0.005, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.06, warmthCompression: 0.45,
                    summary: "70mm Theatrical Stereo (70Hz–11kHz)"
                )
            )
        ),
        DecadePreset(
            id: "1960s_breathless",
            era: .d1960s,
            badge: .artHouse,
            title: "Breathless (À bout de souffle)",
            reference: "Jean-Luc Godard French New Wave",
            subtitle: "Handheld Parisian daylight B&W, documentary grain & street Nagra mono",
            defaultLUTFile: "luts/bw/ilford_fp_4_plus_125.cube",
            defaultLUTName: "Ilford FP4 Plus 125",
            accentHex: 0xB6C2CC,
            iconName: "figure.walk",
            videoSummary: "Ilford FP4 125 • 24fps • 4:3 • Documentary 35mm",
            audioSummary: "Nagra Field Tape Mono 160Hz–5.8kHz",
            settings: ProcessingSettings(
                lutIntensity: 1.0,
                filmGrain: 0.54,
                grainSize: 1.8,
                colorGrain: false,
                vignette: 0.24,
                softness: 0.06,
                chromaticShift: 0.0,
                scanlines: 0.0,
                sepiaWarmth: 0.0,
                contrastBoost: 0.10,
                saturationAdjust: 0.0,
                aspectRatio: .academy4x3,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 160, lowpassHz: 5800,
                    forceMono: true, stereoWidth: 0.0,
                    tapeHissLevel: 0.012, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.15, warmthCompression: 0.65,
                    summary: "Nagra Street Mono (160Hz–5.8kHz)"
                )
            )
        ),
        DecadePreset(
            id: "1960s_cherbourg",
            era: .d1960s,
            badge: .cult,
            title: "Umbrellas of Cherbourg",
            reference: "Jacques Demy (1964) Eastmancolor",
            subtitle: "Candy-coated jewel-tone saturation, soft romantic glow & warm 60s studio",
            defaultLUTFile: "luts/colorslide/fuji_velvia_50.cube",
            defaultLUTName: "Fuji Velvia 50",
            accentHex: 0xEC6BA9,
            iconName: "umbrella",
            videoSummary: "Fuji Velvia 50 • 24fps • Vivid Eastmancolor Pop",
            audioSummary: "60s Studio Stereo 110Hz–7.8kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.90,
                filmGrain: 0.36,
                grainSize: 1.5,
                colorGrain: true,
                vignette: 0.22,
                softness: 0.22,
                chromaticShift: 0.04,
                scanlines: 0.0,
                sepiaWarmth: 0.0,
                contrastBoost: 0.06,
                saturationAdjust: 1.28,
                aspectRatio: .original,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 110, lowpassHz: 7800,
                    forceMono: false, stereoWidth: 0.55,
                    tapeHissLevel: 0.008, vinylCrackleLevel: 0.002,
                    wowFlutterDepth: 0.12, warmthCompression: 0.52,
                    summary: "60s Studio Stereo (110Hz–7.8kHz)"
                )
            )
        ),

        // MARK: - 1970s
        DecadePreset(
            id: "1970s_taxi_driver",
            era: .d1970s,
            badge: .classic,
            title: "Taxi Driver (1976)",
            reference: "Scorsese / Michael Chapman NYC 35mm",
            subtitle: "Gritty sodium-vapor warmth, pushed nocturnal grain & raw 70s optical audio",
            defaultLUTFile: "luts/colorslide/kodak_ektachrome_100_vs.cube",
            defaultLUTName: "Kodak Ektachrome 100 VS",
            accentHex: 0xE3A94B,
            iconName: "car.fill",
            videoSummary: "Ektachrome 100 VS • 24fps • 1.85:1 • Gritty NYC Pushed Grain",
            audioSummary: "70s Optical Narrow Stereo 110Hz–7.5kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.90,
                filmGrain: 0.64,
                grainSize: 2.2,
                colorGrain: true,
                vignette: 0.44,
                softness: 0.18,
                chromaticShift: 0.14,
                scanlines: 0.0,
                sepiaWarmth: 0.10,
                contrastBoost: 0.10,
                saturationAdjust: 1.12,
                aspectRatio: .flat185,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 110, lowpassHz: 7500,
                    forceMono: false, stereoWidth: 0.38,
                    tapeHissLevel: 0.014, vinylCrackleLevel: 0.002,
                    wowFlutterDepth: 0.20, warmthCompression: 0.65,
                    summary: "70s Optical Narrow Stereo (110Hz–7.5kHz)"
                )
            )
        ),
        DecadePreset(
            id: "1970s_super8_home",
            era: .d1970s,
            badge: .homeFilm,
            title: "Super 8 Home Reel",
            reference: "Nostalgic 1970s Kodak Super 8",
            subtitle: "Golden sun-baked warmth, coarse 18fps Super 8 grain & cassette tape flutter",
            defaultLUTFile: "luts/instant_consumer/polaroid_px-680_warm_++.cube",
            defaultLUTName: "Polaroid PX-680 Warm ++",
            accentHex: 0xF0A04B,
            iconName: "camera.aperture",
            videoSummary: "PX-680 Warm++ • 18fps • 4:3 • Coarse Super 8 Grain",
            audioSummary: "Analog Cassette 100Hz–7.2kHz • Hiss & Flutter",
            settings: ProcessingSettings(
                lutIntensity: 0.88,
                filmGrain: 0.72,
                grainSize: 2.7,
                colorGrain: true,
                vignette: 0.50,
                softness: 0.28,
                chromaticShift: 0.22,
                scanlines: 0.0,
                sepiaWarmth: 0.16,
                contrastBoost: 0.04,
                saturationAdjust: 1.06,
                aspectRatio: .academy4x3,
                frameRate: .fps18,
                audio: AudioProfile(
                    enabled: true, highpassHz: 100, lowpassHz: 7200,
                    forceMono: false, stereoWidth: 0.45,
                    tapeHissLevel: 0.018, vinylCrackleLevel: 0.004,
                    wowFlutterDepth: 0.36, warmthCompression: 0.62,
                    summary: "70s Cassette Tape (100Hz–7.2kHz + flutter)"
                )
            )
        ),
        DecadePreset(
            id: "1970s_suspiria",
            era: .d1970s,
            badge: .cult,
            title: "Suspiria (1977)",
            reference: "Dario Argento Technicolor Giallo",
            subtitle: "Electric hyper-saturated crimson & cobalt, lush halation & Italian synth tape",
            defaultLUTFile: "luts/negative_color/agfa_ultra_color_100.cube",
            defaultLUTName: "Agfa Ultra Color 100",
            accentHex: 0xE84366,
            iconName: "flame.fill",
            videoSummary: "Agfa Ultra 100 • 24fps • 2.39:1 • Neon Giallo Color",
            audioSummary: "70s Synth Tape Stereo 90Hz–8.8kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.95,
                filmGrain: 0.52,
                grainSize: 1.9,
                colorGrain: true,
                vignette: 0.40,
                softness: 0.30,
                chromaticShift: 0.16,
                scanlines: 0.0,
                sepiaWarmth: 0.0,
                contrastBoost: 0.16,
                saturationAdjust: 1.38,
                aspectRatio: .anamorphic239,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 90, lowpassHz: 8800,
                    forceMono: false, stereoWidth: 0.68,
                    tapeHissLevel: 0.014, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.24, warmthCompression: 0.68,
                    summary: "70s Analog Synth Tape (90Hz–8.8kHz)"
                )
            )
        ),
        DecadePreset(
            id: "1970s_stalker",
            era: .d1970s,
            badge: .artHouse,
            title: "Stalker (1979)",
            reference: "Andrei Tarkovsky The Zone",
            subtitle: "Damp poetic sepia-ochre wash, heavy tactile grain & resonant analog mono",
            defaultLUTFile: "luts/fujixtransiii/fuji_xtrans_iii_sepia.cube",
            defaultLUTName: "Fuji X-Trans III Sepia",
            accentHex: 0xB89B6A,
            iconName: "drop.fill",
            videoSummary: "Fuji Sepia • 24fps • 1.37:1 • Poetic Damp Grain",
            audioSummary: "Resonant Analog Mono 95Hz–6.2kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.94,
                filmGrain: 0.66,
                grainSize: 2.3,
                colorGrain: false,
                vignette: 0.48,
                softness: 0.14,
                chromaticShift: 0.0,
                scanlines: 0.0,
                sepiaWarmth: 0.22,
                contrastBoost: 0.12,
                saturationAdjust: 0.65,
                aspectRatio: .academy137,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 95, lowpassHz: 6200,
                    forceMono: true, stereoWidth: 0.0,
                    tapeHissLevel: 0.015, vinylCrackleLevel: 0.005,
                    wowFlutterDepth: 0.18, warmthCompression: 0.65,
                    summary: "Mosfilm Analog Mono (95Hz–6.2kHz)"
                )
            )
        ),

        // MARK: - 1980s
        DecadePreset(
            id: "1980s_blade_runner",
            era: .d1980s,
            badge: .sciFi,
            title: "Blade Runner (1982)",
            reference: "Ridley Scott / Jordan Cronenweth",
            subtitle: "Anamorphic Kodak 2383 teal-amber rain glow, smoky halation & Dolby Stereo",
            defaultLUTFile: "luts/print/kodak_2383_constlmap.cube",
            defaultLUTName: "Kodak 2383 Constlmap",
            accentHex: 0x4BB8D9,
            iconName: "cloud.bolt.rain",
            videoSummary: "Kodak 2383 • 24fps • 2.39:1 • Anamorphic Halation",
            audioSummary: "80s Dolby Stereo 65Hz–12kHz • Warm Tape",
            settings: ProcessingSettings(
                lutIntensity: 0.90,
                filmGrain: 0.42,
                grainSize: 1.7,
                colorGrain: true,
                vignette: 0.36,
                softness: 0.24,
                chromaticShift: 0.14,
                scanlines: 0.0,
                sepiaWarmth: 0.0,
                contrastBoost: 0.14,
                saturationAdjust: 1.12,
                aspectRatio: .anamorphic239,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 65, lowpassHz: 12000,
                    forceMono: false, stereoWidth: 0.85,
                    tapeHissLevel: 0.009, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.12, warmthCompression: 0.55,
                    summary: "80s Dolby Stereo (65Hz–12kHz)"
                )
            )
        ),
        DecadePreset(
            id: "1980s_miami_vhs",
            era: .d1980s,
            badge: .tv,
            title: "Miami Vice / VHS (1984)",
            reference: "80s Broadcast & Home VHS Deck",
            subtitle: "Neon pastel push, chroma bleed, CRT scanlines & VHS wow/flutter tape",
            defaultLUTFile: "luts/colorslide/kodak_elite_chrome_400.cube",
            defaultLUTName: "Kodak Elite Chrome 400",
            accentHex: 0xD96BB2,
            iconName: "tv",
            videoSummary: "Elite Chrome 400 • 30fps • 4:3 • VHS Bleed & Scanlines",
            audioSummary: "VHS Tape 85Hz–9.5kHz • Wow/Flutter & Hiss",
            settings: ProcessingSettings(
                lutIntensity: 0.86,
                filmGrain: 0.50,
                grainSize: 2.3,
                colorGrain: true,
                vignette: 0.30,
                softness: 0.26,
                chromaticShift: 0.62,
                scanlines: 0.42,
                sepiaWarmth: 0.0,
                contrastBoost: 0.08,
                saturationAdjust: 1.22,
                aspectRatio: .academy4x3,
                frameRate: .fps30,
                audio: AudioProfile(
                    enabled: true, highpassHz: 85, lowpassHz: 9500,
                    forceMono: false, stereoWidth: 0.68,
                    tapeHissLevel: 0.020, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.46, warmthCompression: 0.58,
                    summary: "VHS Cassette (85Hz–9.5kHz + flutter & hiss)"
                )
            )
        ),
        DecadePreset(
            id: "1980s_paris_texas",
            era: .d1980s,
            badge: .artHouse,
            title: "Paris, Texas (1984)",
            reference: "Wim Wenders / Robby Müller",
            subtitle: "Luminous neon-motel emerald & crimson desert tones on 35mm",
            defaultLUTFile: "luts/colorslide/fuji_superia_200_xpro.cube",
            defaultLUTName: "Fuji Superia 200 X-Pro",
            accentHex: 0x57C98F,
            iconName: "signpost.right.fill",
            videoSummary: "Superia 200 X-Pro • 24fps • 1.66:1 • Neon Desert 35mm",
            audioSummary: "Warm Analog Stereo 80Hz–10.5kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.86,
                filmGrain: 0.46,
                grainSize: 1.8,
                colorGrain: true,
                vignette: 0.26,
                softness: 0.14,
                chromaticShift: 0.12,
                scanlines: 0.0,
                sepiaWarmth: 0.0,
                contrastBoost: 0.08,
                saturationAdjust: 1.18,
                aspectRatio: .euro166,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 80, lowpassHz: 10500,
                    forceMono: false, stereoWidth: 0.78,
                    tapeHissLevel: 0.011, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.16, warmthCompression: 0.50,
                    summary: "80s Analog Stereo (80Hz–10.5kHz)"
                )
            )
        ),
        DecadePreset(
            id: "1980s_twin_peaks",
            era: .d1980s,
            badge: .cult,
            title: "Twin Peaks (1989)",
            reference: "David Lynch / Frank Byers TV",
            subtitle: "Warm Douglas-fir amber & mahogany glow, dreamy softness & cozy TV tape",
            defaultLUTFile: "luts/negative_old/kodak_portra_400_nc.cube",
            defaultLUTName: "Kodak Portra 400 NC",
            accentHex: 0xC97D4A,
            iconName: "cup.and.saucer.fill",
            videoSummary: "Portra 400 NC • 24fps • 4:3 • Warm Amber Glow",
            audioSummary: "Late-80s Broadcast Stereo 90Hz–10kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.90,
                filmGrain: 0.44,
                grainSize: 1.9,
                colorGrain: true,
                vignette: 0.34,
                softness: 0.26,
                chromaticShift: 0.10,
                scanlines: 0.10,
                sepiaWarmth: 0.18,
                contrastBoost: 0.06,
                saturationAdjust: 1.10,
                aspectRatio: .academy4x3,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 90, lowpassHz: 10000,
                    forceMono: false, stereoWidth: 0.70,
                    tapeHissLevel: 0.012, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.22, warmthCompression: 0.56,
                    summary: "Late-80s TV Tape (90Hz–10kHz)"
                )
            )
        ),

        // MARK: - 1990s
        DecadePreset(
            id: "1990s_pulp_fiction",
            era: .d1990s,
            badge: .classic,
            title: "Pulp Fiction (1994)",
            reference: "Tarantino / Andrzej Sekula 35mm",
            subtitle: "Rich theatrical 3513 print blacks, warm diner skin tones & 90s Dolby SR",
            defaultLUTFile: "luts/print/fuji_3513_constlmap.cube",
            defaultLUTName: "Fuji 3513 Constlmap",
            accentHex: 0xE6B04E,
            iconName: "movieclapper",
            videoSummary: "Fuji 3513 • 24fps • 2.39:1 • Punchy 90s 35mm Print",
            audioSummary: "90s Dolby SR Stereo 60Hz–13.5kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.90,
                filmGrain: 0.40,
                grainSize: 1.6,
                colorGrain: true,
                vignette: 0.24,
                softness: 0.08,
                chromaticShift: 0.06,
                scanlines: 0.0,
                sepiaWarmth: 0.04,
                contrastBoost: 0.12,
                saturationAdjust: 1.10,
                aspectRatio: .anamorphic239,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 60, lowpassHz: 13500,
                    forceMono: false, stereoWidth: 0.88,
                    tapeHissLevel: 0.006, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.08, warmthCompression: 0.48,
                    summary: "90s Dolby SR (60Hz–13.5kHz)"
                )
            )
        ),
        DecadePreset(
            id: "1990s_x_files",
            era: .d1990s,
            badge: .tv,
            title: "The X-Files (1993)",
            reference: "Vancouver Foggy 35mm TV",
            subtitle: "Cool green-slate shadows, moody high-speed grain & 90s network stereo",
            defaultLUTFile: "luts/negative_color/fuji_superia_x-tra_800.cube",
            defaultLUTName: "Fuji Superia X-Tra 800",
            accentHex: 0x5CC49A,
            iconName: "flashlight.on.fill",
            videoSummary: "Superia X-Tra 800 • 24fps • 4:3 • Moody Fog Grain",
            audioSummary: "90s Network Stereo 75Hz–12kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.90,
                filmGrain: 0.50,
                grainSize: 1.9,
                colorGrain: true,
                vignette: 0.36,
                softness: 0.14,
                chromaticShift: 0.10,
                scanlines: 0.0,
                sepiaWarmth: 0.0,
                contrastBoost: 0.08,
                saturationAdjust: 0.92,
                aspectRatio: .academy4x3,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 75, lowpassHz: 12000,
                    forceMono: false, stereoWidth: 0.82,
                    tapeHissLevel: 0.008, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.10, warmthCompression: 0.50,
                    summary: "90s Network Stereo (75Hz–12kHz)"
                )
            )
        ),
        DecadePreset(
            id: "1990s_chungking",
            era: .d1990s,
            badge: .artHouse,
            title: "Chungking Express (1994)",
            reference: "Wong Kar-wai / Christopher Doyle",
            subtitle: "Electric cross-processed Hong Kong neon, dreamy 18fps & coarse pushed grain",
            defaultLUTFile: "luts/colorslide/lomography_x-pro_slide_200.cube",
            defaultLUTName: "Lomography X-Pro Slide 200",
            accentHex: 0x4FE3B5,
            iconName: "bolt.heart.fill",
            videoSummary: "Lomo X-Pro 200 • 18fps • 1.66:1 • Neon Cross-Process Grain",
            audioSummary: "Raw HK Indie Stereo 85Hz–11.5kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.92,
                filmGrain: 0.60,
                grainSize: 2.2,
                colorGrain: true,
                vignette: 0.30,
                softness: 0.20,
                chromaticShift: 0.28,
                scanlines: 0.0,
                sepiaWarmth: 0.0,
                contrastBoost: 0.14,
                saturationAdjust: 1.24,
                aspectRatio: .euro166,
                frameRate: .fps18,
                audio: AudioProfile(
                    enabled: true, highpassHz: 85, lowpassHz: 11500,
                    forceMono: false, stereoWidth: 0.76,
                    tapeHissLevel: 0.011, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.18, warmthCompression: 0.56,
                    summary: "90s HK Indie Stereo (85Hz–11.5kHz)"
                )
            )
        ),
        DecadePreset(
            id: "1990s_matrix",
            era: .d1990s,
            badge: .sciFi,
            title: "The Matrix (1999)",
            reference: "Wachowskis / Bill Pope Cyber Print",
            subtitle: "Crisp green-steel Y2K print, razor contrast, 2.39:1 & punchy digital theater",
            defaultLUTFile: "luts/print/fuji_3510_constlmap.cube",
            defaultLUTName: "Fuji 3510 Constlmap",
            accentHex: 0x3BD671,
            iconName: "chevron.left.forwardslash.chevron.right",
            videoSummary: "Fuji 3510 • 24fps • 2.39:1 • Cyber Green-Steel",
            audioSummary: "Late-90s Digital Theater 45Hz–15kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.92,
                filmGrain: 0.30,
                grainSize: 1.4,
                colorGrain: false,
                vignette: 0.22,
                softness: 0.02,
                chromaticShift: 0.08,
                scanlines: 0.0,
                sepiaWarmth: 0.0,
                contrastBoost: 0.18,
                saturationAdjust: 0.94,
                aspectRatio: .anamorphic239,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 45, lowpassHz: 15000,
                    forceMono: false, stereoWidth: 0.96,
                    tapeHissLevel: 0.002, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.0, warmthCompression: 0.45,
                    summary: "90s Digital Theater (45Hz–15kHz)"
                )
            )
        ),

        // MARK: - 2000s
        DecadePreset(
            id: "2000s_dark_knight",
            era: .d2000s,
            badge: .classic,
            title: "The Dark Knight (2008)",
            reference: "Christopher Nolan / Wally Pfister",
            subtitle: "Kodak 2393 steel-blue IMAX contrast, variable 2.39:1 ↔ 1.43:1 hard-cut & booming mix",
            defaultLUTFile: "luts/print/kodak_2393_constlmap.cube",
            defaultLUTName: "Kodak 2393 Constlmap",
            accentHex: 0x59A8E8,
            iconName: "sparkles.tv",
            videoSummary: "Kodak 2393 • 24fps • 2.39:1 ↔ 1.43:1 IMAX • Crisp Contrast",
            audioSummary: "2000s Theatrical Stereo 40Hz–16kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.88,
                filmGrain: 0.26,
                grainSize: 1.3,
                colorGrain: false,
                vignette: 0.20,
                softness: 0.02,
                chromaticShift: 0.0,
                scanlines: 0.0,
                sepiaWarmth: 0.0,
                contrastBoost: 0.16,
                saturationAdjust: 0.96,
                aspectRatio: .anamorphic239,
                variableAspect: .imax70mm(transition: .hardCut, cycleSeconds: 8.0),
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 40, lowpassHz: 16000,
                    forceMono: false, stereoWidth: 0.98,
                    tapeHissLevel: 0.001, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.0, warmthCompression: 0.42,
                    summary: "2000s Theatrical Mix (40Hz–16kHz)"
                )
            )
        ),
        DecadePreset(
            id: "2000s_sopranos",
            era: .d2000s,
            badge: .tv,
            title: "The Sopranos (2000s HBO)",
            reference: "Early Prestige 35mm Television",
            subtitle: "Naturalistic earthy Portra 160 realism, subtle 35mm texture & warm broadcast",
            defaultLUTFile: "luts/negative_color/kodak_portra_160_nc.cube",
            defaultLUTName: "Kodak Portra 160 NC",
            accentHex: 0xC99E76,
            iconName: "tv.fill",
            videoSummary: "Portra 160 NC • 24fps • 16:9 • Earthy 35mm TV",
            audioSummary: "2000s HBO Broadcast 60Hz–14.5kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.86,
                filmGrain: 0.34,
                grainSize: 1.5,
                colorGrain: true,
                vignette: 0.16,
                softness: 0.06,
                chromaticShift: 0.0,
                scanlines: 0.0,
                sepiaWarmth: 0.04,
                contrastBoost: 0.04,
                saturationAdjust: 0.96,
                aspectRatio: .widescreen16x9,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 60, lowpassHz: 14500,
                    forceMono: false, stereoWidth: 0.92,
                    tapeHissLevel: 0.003, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.0, warmthCompression: 0.38,
                    summary: "2000s HBO Broadcast (60Hz–14.5kHz)"
                )
            )
        ),
        DecadePreset(
            id: "2000s_amelie",
            era: .d2000s,
            badge: .cult,
            title: "Amélie (2001)",
            reference: "Jean-Pierre Jeunet / Bruno Delbonnel",
            subtitle: "Storybook emerald & golden crimson DI grade, velvety glow & crisp studio",
            defaultLUTFile: "luts/negative_color/kodak_ektar_100.cube",
            defaultLUTName: "Kodak Ektar 100",
            accentHex: 0xE65C5C,
            iconName: "heart.circle.fill",
            videoSummary: "Kodak Ektar 100 • 24fps • 2.39:1 • Golden Crimson DI",
            audioSummary: "European Studio Stereo 50Hz–16kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.90,
                filmGrain: 0.28,
                grainSize: 1.4,
                colorGrain: true,
                vignette: 0.26,
                softness: 0.16,
                chromaticShift: 0.0,
                scanlines: 0.0,
                sepiaWarmth: 0.12,
                contrastBoost: 0.08,
                saturationAdjust: 1.24,
                aspectRatio: .anamorphic239,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 50, lowpassHz: 16000,
                    forceMono: false, stereoWidth: 0.95,
                    tapeHissLevel: 0.002, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.0, warmthCompression: 0.32,
                    summary: "European Studio Stereo (50Hz–16kHz)"
                )
            )
        ),
        DecadePreset(
            id: "2000s_28_days_minidv",
            era: .d2000s,
            badge: .cult,
            title: "28 Days Later / MiniDV",
            reference: "Danny Boyle (2002) Canon XL1",
            subtitle: "Raw gritty early-2000s MiniDV digital cast, harsh sensor grit & camcorder mic",
            defaultLUTFile: "luts/instant_consumer/polaroid_px-70_cold.cube",
            defaultLUTName: "Polaroid PX-70 Cold",
            accentHex: 0x7EC8D9,
            iconName: "video.fill",
            videoSummary: "PX-70 Cold • 30fps • 16:9 • Raw MiniDV Grit",
            audioSummary: "MiniDV Camcorder Mic 130Hz–10.5kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.84,
                filmGrain: 0.62,
                grainSize: 2.5,
                colorGrain: true,
                vignette: 0.22,
                softness: 0.12,
                chromaticShift: 0.42,
                scanlines: 0.16,
                sepiaWarmth: 0.0,
                contrastBoost: 0.18,
                saturationAdjust: 0.90,
                aspectRatio: .widescreen16x9,
                frameRate: .fps30,
                audio: AudioProfile(
                    enabled: true, highpassHz: 130, lowpassHz: 10500,
                    forceMono: false, stereoWidth: 0.62,
                    tapeHissLevel: 0.014, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.10, warmthCompression: 0.72,
                    summary: "MiniDV Camcorder Mic (130Hz–10.5kHz)"
                )
            )
        ),

        // MARK: - 2010s
        DecadePreset(
            id: "2010s_her_a24",
            era: .d2010s,
            badge: .artHouse,
            title: "Her / Warm A24 Indie",
            reference: "Spike Jonze / Hoyte van Hoytema",
            subtitle: "Pastel Portra 400+ skin tones, soft sun-kissed halation & intimate stereo",
            defaultLUTFile: "luts/negative_new/kodak_portra_400_+.cube",
            defaultLUTName: "Kodak Portra 400 +",
            accentHex: 0xF09B7A,
            iconName: "sun.haze.fill",
            videoSummary: "Portra 400+ • 24fps • 1.85:1 • Pastel Warm Halation",
            audioSummary: "Intimate Modern Stereo 40Hz–18kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.82,
                filmGrain: 0.28,
                grainSize: 1.4,
                colorGrain: true,
                vignette: 0.14,
                softness: 0.16,
                chromaticShift: 0.0,
                scanlines: 0.0,
                sepiaWarmth: 0.06,
                contrastBoost: 0.02,
                saturationAdjust: 1.06,
                aspectRatio: .flat185,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 40, lowpassHz: 18000,
                    forceMono: false, stereoWidth: 1.0,
                    tapeHissLevel: 0.0, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.0, warmthCompression: 0.25,
                    summary: "Intimate Modern Stereo (40Hz–18kHz)"
                )
            )
        ),
        DecadePreset(
            id: "2010s_drive",
            era: .d2010s,
            badge: .cult,
            title: "Drive (2011)",
            reference: "Nicolas Winding Refn / Newton Thomas Sigel",
            subtitle: "Glossy nocturnal LA magenta & amber highlights, 2.39:1 & deep synth punch",
            defaultLUTFile: "luts/negative_new/kodak_portra_800_hc.cube",
            defaultLUTName: "Kodak Portra 800 HC",
            accentHex: 0xF25CA2,
            iconName: "car.side.fill",
            videoSummary: "Portra 800 HC • 24fps • 2.39:1 • Nocturnal Neon",
            audioSummary: "Deep Modern Synth Stereo 35Hz–18.5kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.88,
                filmGrain: 0.34,
                grainSize: 1.5,
                colorGrain: true,
                vignette: 0.28,
                softness: 0.18,
                chromaticShift: 0.12,
                scanlines: 0.0,
                sepiaWarmth: 0.0,
                contrastBoost: 0.14,
                saturationAdjust: 1.18,
                aspectRatio: .anamorphic239,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 35, lowpassHz: 18500,
                    forceMono: false, stereoWidth: 1.0,
                    tapeHissLevel: 0.0, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.0, warmthCompression: 0.38,
                    summary: "Deep Synth Stereo (35Hz–18.5kHz)"
                )
            )
        ),
        DecadePreset(
            id: "2010s_mr_robot",
            era: .d2010s,
            badge: .tv,
            title: "Mr. Robot (2015)",
            reference: "Sam Esmail / Tod Campbell Prestige TV",
            subtitle: "Cold desaturated Classic Chrome thriller tones, fine grain & crisp stereo",
            defaultLUTFile: "luts/fujixtransiii/fuji_xtrans_iii_classic_chrome.cube",
            defaultLUTName: "Fuji Classic Chrome",
            accentHex: 0x6DB0C9,
            iconName: "terminal.fill",
            videoSummary: "Classic Chrome • 24fps • 16:9 • Cold Thriller Slate",
            audioSummary: "Modern Prestige Broadcast 35Hz–19kHz",
            settings: ProcessingSettings(
                lutIntensity: 0.88,
                filmGrain: 0.24,
                grainSize: 1.2,
                colorGrain: false,
                vignette: 0.22,
                softness: 0.0,
                chromaticShift: 0.0,
                scanlines: 0.0,
                sepiaWarmth: 0.0,
                contrastBoost: 0.12,
                saturationAdjust: 0.84,
                aspectRatio: .widescreen16x9,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 35, lowpassHz: 19000,
                    forceMono: false, stereoWidth: 1.0,
                    tapeHissLevel: 0.0, vinylCrackleLevel: 0.0,
                    wowFlutterDepth: 0.0, warmthCompression: 0.30,
                    summary: "Modern Broadcast Stereo (35Hz–19kHz)"
                )
            )
        ),
        DecadePreset(
            id: "2010s_lighthouse",
            era: .d2010s,
            badge: .artHouse,
            title: "The Lighthouse (2019)",
            reference: "Robert Eggers / Jarin Blaschke",
            subtitle: "Stark 1.19:1 Movietone orthochromatic B&W, heavy coarse silver grain & cavernous mono",
            defaultLUTFile: "luts/bw/ilford_delta_3200.cube",
            defaultLUTName: "Ilford Delta 3200",
            accentHex: 0xA4B3BD,
            iconName: "water.waves",
            videoSummary: "Ilford Delta 3200 • 24fps • 1.19:1 • Storm Silver Grain",
            audioSummary: "Vintage Horn Mono 150Hz–5.2kHz",
            settings: ProcessingSettings(
                lutIntensity: 1.0,
                filmGrain: 0.82,
                grainSize: 2.6,
                colorGrain: false,
                vignette: 0.64,
                softness: 0.10,
                chromaticShift: 0.0,
                scanlines: 0.0,
                sepiaWarmth: 0.0,
                contrastBoost: 0.26,
                saturationAdjust: 0.0,
                aspectRatio: .movietone119,
                frameRate: .fps24,
                audio: AudioProfile(
                    enabled: true, highpassHz: 150, lowpassHz: 5200,
                    forceMono: true, stereoWidth: 0.0,
                    tapeHissLevel: 0.014, vinylCrackleLevel: 0.008,
                    wowFlutterDepth: 0.16, warmthCompression: 0.78,
                    summary: "Cavernous Vintage Mono (150Hz–5.2kHz)"
                )
            )
        )
    ] + popularAndFormatPresets + additionalPresets + deepCutPresets + worldCinemaPresets

    /// Popular landmarks and films famous for pushing cinema aspect ratios & variable IMAX framing.
    private static let popularAndFormatPresets: [DecadePreset] = [
        // MARK: - 1950s Popular & Format Showcases
        catalogPreset(
            id: "1950s_ben_hur", era: .d1950s, badge: .classic,
            title: "Ben-Hur (1959)", reference: "William Wyler • 2.76:1 Ultra Panavision 70",
            subtitle: "Monumental 2.76:1 chariot-race width, sunlit Technicolor warmth & sweeping 6-track sound",
            lutFile: "luts/colorslide/kodak_kodachrome_64.cube", lutName: "Kodak Kodachrome 64",
            accent: 0xDF9E4E, icon: "sun.max.fill", visual: .studioColor, audio: .theatricalStereo,
            aspectRatio: .ultraPanavision276
        ),

        // MARK: - 1960s Popular & Format Showcases
        catalogPreset(
            id: "1960s_lawrence_arabia", era: .d1960s, badge: .classic,
            title: "Lawrence of Arabia (1962)", reference: "David Lean / Freddie Young • 2.20:1 70mm",
            subtitle: "Shimmering Super Panavision 70 desert gold, deep cobalt skies & ultra-fine 65mm grain",
            lutFile: "luts/colorslide/kodak_kodachrome_64.cube", lutName: "Kodak Kodachrome 64",
            accent: 0xE6A756, icon: "sun.horizon.fill", visual: .largeFormat, audio: .theatricalStereo,
            aspectRatio: .toddAO220
        ),
        catalogPreset(
            id: "1960s_good_bad_ugly", era: .d1960s, badge: .classic,
            title: "The Good, the Bad and the Ugly (1966)", reference: "Sergio Leone • 2.39:1 Techniscope",
            subtitle: "Sun-baked ochre dust, rugged 2-perf grain, squint-worthy wide close-ups & dusty mono",
            lutFile: "luts/colorslide/kodak_ektachrome_100_vs.cube", lutName: "Kodak Ektachrome 100 VS",
            accent: 0xD48B45, icon: "sun.dust.fill", visual: .desertVivid, audio: .theatricalMono,
            aspectRatio: .anamorphic239
        ),

        // MARK: - 1970s Popular & Format Showcases
        catalogPreset(
            id: "1970s_jaws", era: .d1970s, badge: .classic,
            title: "Jaws (1975)", reference: "Steven Spielberg / Bill Butler • 2.39:1 Panavision",
            subtitle: "Sunlit Amity ocean blues, warm 70s Kodak 35mm skin tones & crisp coastal optical stereo",
            lutFile: "luts/negative_color/kodak_ektar_100.cube", lutName: "Kodak Ektar 100",
            accent: 0x4EA3C9, icon: "water.waves", visual: .brightColor, audio: .theatricalStereo,
            aspectRatio: .anamorphic239
        ),
        catalogPreset(
            id: "1970s_alien", era: .d1970s, badge: .sciFi,
            title: "Alien (1979)", reference: "Ridley Scott / Derek Vanlint • 2.39:1 Anamorphic",
            subtitle: "Cold Nostromo tungsten-cyan shadows, smoky corridor halation & claustrophobic deep bass",
            lutFile: "luts/print/kodak_2383_constlmap.cube", lutName: "Kodak 2383 Constlmap",
            accent: 0x62A8A1, icon: "sparkles", visual: .coldThriller, audio: .cinemaDark,
            aspectRatio: .anamorphic239
        ),
        catalogPreset(
            id: "1970s_apocalypse_now", era: .d1970s, badge: .classic,
            title: "Apocalypse Now (1979)", reference: "Coppola / Vittorio Storaro • 2.39:1 Technovision",
            subtitle: "Smoky napalm amber, emerald jungle humidity, painterly shadows & immersive 70mm stereo",
            lutFile: "luts/colorslide/kodak_ektachrome_100_vs.cube", lutName: "Kodak Ektachrome 100 VS",
            accent: 0xE07A3B, icon: "flame.fill", visual: .baroqueColor, audio: .wideAction,
            aspectRatio: .anamorphic239
        ),

        // MARK: - 1980s Popular & Format Showcases
        catalogPreset(
            id: "1980s_shining", era: .d1980s, badge: .classic,
            title: "The Shining (1980)", reference: "Stanley Kubrick / John Alcott • 1.85:1 Flat",
            subtitle: "Clinical Overlook tungsten symmetry, uncanny clean 35mm grain & cavernous corridor stereo",
            lutFile: "luts/print/kodak_2383_constlmap.cube", lutName: "Kodak 2383 Constlmap",
            accent: 0xD96A4A, icon: "door.left.hand.closed", visual: .studioColor, audio: .cinemaDark,
            aspectRatio: .flat185
        ),
        catalogPreset(
            id: "1980s_back_to_future", era: .d1980s, badge: .classic,
            title: "Back to the Future (1985)", reference: "Robert Zemeckis / Dean Cundey • 1.85:1",
            subtitle: "Punchy 1985 Kodak primaries, glowing Hill Valley night practicals & energetic Dolby stereo",
            lutFile: "luts/negative_color/kodak_ektar_100.cube", lutName: "Kodak Ektar 100",
            accent: 0xF29F3D, icon: "bolt.fill", visual: .brightColor, audio: .theatricalStereo,
            aspectRatio: .flat185
        ),
        catalogPreset(
            id: "1980s_akira", era: .d1980s, badge: .sciFi,
            title: "Akira (1988)", reference: "Katsuhiro Otomo • Neo-Tokyo 35mm Cel Print",
            subtitle: "Electric crimson tail-lights, emerald-black night shadows, lush halation & analog synth mix",
            lutFile: "luts/colorslide/fuji_velvia_50.cube", lutName: "Fuji Velvia 50",
            accent: 0xE84855, icon: "bicycle", visual: .neonPrint, audio: .wideAction,
            aspectRatio: .flat185
        ),

        // MARK: - 1990s Popular & Format Showcases
        catalogPreset(
            id: "1990s_goodfellas", era: .d1990s, badge: .classic,
            title: "Goodfellas (1990)", reference: "Scorsese / Michael Ballhaus • 1.85:1 35mm",
            subtitle: "Rich nocturnal Copacabana gloss, warm ruby shadows & punchy 90s Dolby theatrical mix",
            lutFile: "luts/print/fuji_3513_constlmap.cube", lutName: "Fuji 3513 Constlmap",
            accent: 0xD15D47, icon: "music.note", visual: .warmNegative, audio: .theatricalStereo,
            aspectRatio: .flat185
        ),
        catalogPreset(
            id: "1990s_jurassic_park", era: .d1990s, badge: .classic,
            title: "Jurassic Park (1993)", reference: "Spielberg / Dean Cundey • 1.85:1 Kodak 35mm",
            subtitle: "Lush Isla Nublar rainforest greens, rain-slicked amber highlights & booming 90s DTS stereo",
            lutFile: "luts/print/kodak_2383_constlmap.cube", lutName: "Kodak 2383 Constlmap",
            accent: 0x62B86A, icon: "leaf.fill", visual: .brightColor, audio: .wideAction,
            aspectRatio: .flat185
        ),
        catalogPreset(
            id: "1990s_heat", era: .d1990s, badge: .classic,
            title: "Heat (1995)", reference: "Michael Mann / Dante Spinotti • 2.39:1",
            subtitle: "Razor-cool cobalt LA midnight clarity, restrained anamorphic grain & taut urban dynamics",
            lutFile: "luts/print/kodak_2393_constlmap.cube", lutName: "Kodak 2393 Constlmap",
            accent: 0x5288C4, icon: "building.2.fill", visual: .coldThriller, audio: .wideAction,
            aspectRatio: .anamorphic239
        ),
        catalogPreset(
            id: "1990s_fight_club", era: .d1990s, badge: .cult,
            title: "Fight Club (1999)", reference: "David Fincher / Jeff Cronenweth • 2.39:1",
            subtitle: "Sickly cyan-emerald fluorescent shadows, crunchy bleach-bypass grit & aggressive stereo",
            lutFile: "luts/print/fuji_3510_constlmap.cube", lutName: "Fuji 3510 Constlmap",
            accent: 0x72A88B, icon: "flame", visual: .grittyNoir, audio: .cinemaDark,
            aspectRatio: .anamorphic239
        ),

        // MARK: - 2000s Popular & Format Showcases
        catalogPreset(
            id: "2000s_in_the_mood_for_love", era: .d2000s, badge: .artHouse,
            title: "In the Mood for Love (2000)", reference: "Wong Kar-wai / Christopher Doyle • 1.66:1",
            subtitle: "Sumptuous Hong Kong crimson & jade velvet, smoky 1.66:1 glow & intimate string stereo",
            lutFile: "luts/negative_color/agfa_ultra_color_100.cube", lutName: "Agfa Ultra Color 100",
            accent: 0xD94E4E, icon: "heart.fill", visual: .baroqueColor, audio: .intimateStereo,
            aspectRatio: .euro166
        ),
        catalogPreset(
            id: "2000s_eternal_sunshine", era: .d2000s, badge: .cult,
            title: "Eternal Sunshine (2004)", reference: "Michel Gondry / Ellen Kuras • 1.85:1",
            subtitle: "Wintry Montauk overcast blues, handheld memory grain & tender lo-fi stereo warmth",
            lutFile: "luts/negative_color/kodak_portra_160_nc.cube", lutName: "Kodak Portra 160 NC",
            accent: 0x6AAED6, icon: "snowflake", visual: .softModern, audio: .intimateStereo,
            aspectRatio: .flat185
        ),
        catalogPreset(
            id: "2000s_no_country", era: .d2000s, badge: .classic,
            title: "No Country for Old Men (2007)", reference: "Coen Brothers / Roger Deakins • 2.39:1",
            subtitle: "Sun-bleached West Texas ochre, razor-clean 35mm contrast & stark wind-swept ambience",
            lutFile: "luts/negative_color/kodak_portra_400_nc.cube", lutName: "Kodak Portra 400 NC",
            accent: 0xC9A06B, icon: "sun.dust.fill", visual: .grittyColor, audio: .locationStereo,
            aspectRatio: .anamorphic239
        ),
        catalogPreset(
            id: "2000s_there_will_be_blood", era: .d2000s, badge: .classic,
            title: "There Will Be Blood (2007)", reference: "Paul Thomas Anderson / Robert Elswit • 2.39:1",
            subtitle: "Oil-black anamorphic shadows, dusty California sepia warmth & weighty theatrical score",
            lutFile: "luts/print/kodak_2383_constlmap.cube", lutName: "Kodak 2383 Constlmap",
            accent: 0x9C6B3B, icon: "drop.fill", visual: .warmNegative, audio: .cinemaDark,
            aspectRatio: .anamorphic239
        ),

        // MARK: - 2010s Popular & Format Showcases
        catalogPreset(
            id: "2010s_interstellar", era: .d2010s, badge: .sciFi,
            title: "Interstellar (2014)", reference: "Nolan / Hoyte van Hoytema • Variable IMAX 70mm",
            subtitle: "Shifts 2.39:1 ↔ 1.43:1 IMAX hard-cut — warm dust-bowl amber & towering cosmic black",
            lutFile: "luts/print/kodak_2383_constlmap.cube", lutName: "Kodak 2383 Constlmap",
            accent: 0xD9A962, icon: "globe.americas.fill", visual: .largeFormat, audio: .wideAction,
            aspectRatio: .anamorphic239,
            variableAspect: .imax70mm(transition: .hardCut, cycleSeconds: 8.0)
        ),
        catalogPreset(
            id: "2010s_grand_budapest", era: .d2010s, badge: .artHouse,
            title: "The Grand Budapest Hotel (2014)", reference: "Wes Anderson • Multi-Era Variable Ratio",
            subtitle: "Shifts 1.37:1 Academy ↔ 2.39:1 Scope — pastel storybook pinks & symmetrical color",
            lutFile: "luts/colorslide/fuji_velvia_50.cube", lutName: "Fuji Velvia 50",
            accent: 0xE685A7, icon: "building.columns.fill", visual: .threeStripColor, audio: .theatricalStereo,
            aspectRatio: .academy137,
            variableAspect: .custom(expandedTo: .anamorphic239, transition: .hardCut, cycleSeconds: 7.0)
        ),
        catalogPreset(
            id: "2010s_mommy", era: .d2010s, badge: .artHouse,
            title: "Mommy (2014)", reference: "Xavier Dolan • 1:1 ↔ 1.85:1 Emotional Expand",
            subtitle: "Intimate 1:1 square frame that opens horizontally to 1.85:1 in euphoric bursts",
            lutFile: "luts/negative_new/kodak_portra_400_+.cube", lutName: "Kodak Portra 400 +",
            accent: 0xE89B5A, icon: "rectangle.arrowtriangle.2.outward", visual: .softModern, audio: .intimateStereo,
            aspectRatio: .square1x1,
            variableAspect: .custom(expandedTo: .flat185, transition: .smoothCurtain, cycleSeconds: 7.0)
        ),
        catalogPreset(
            id: "2010s_hateful_eight", era: .d2010s, badge: .cult,
            title: "The Hateful Eight (2015)", reference: "Tarantino / Robert Richardson • 2.76:1 70mm",
            subtitle: "Extreme 2.76:1 Ultra Panavision 70 width, icy Wyoming snow & glowing amber lantern warmth",
            lutFile: "luts/print/kodak_2383_constlmap.cube", lutName: "Kodak 2383 Constlmap",
            accent: 0xC9884B, icon: "snowflake", visual: .warmNegative, audio: .theatricalStereo,
            aspectRatio: .ultraPanavision276
        ),
        catalogPreset(
            id: "2010s_la_la_land", era: .d2010s, badge: .classic,
            title: "La La Land (2016)", reference: "Damien Chazelle / Linus Sandgren • CinemaScope",
            subtitle: "Twilight LA lavender & Technicolor revival primaries, dreamy halation & lush orchestral mix",
            lutFile: "luts/colorslide/kodak_ektachrome_100_vs.cube", lutName: "Kodak Ektachrome 100 VS",
            accent: 0xA87CE8, icon: "sparkles", visual: .expressionistColor, audio: .theatricalStereo,
            aspectRatio: .anamorphic239
        ),
        catalogPreset(
            id: "2010s_blade_runner_2049", era: .d2010s, badge: .sciFi,
            title: "Blade Runner 2049 (2017)", reference: "Denis Villeneuve / Roger Deakins • 2.39:1",
            subtitle: "Radioactive Las Vegas amber haze, icy slate fog, pristine large-sensor clarity & deep bass",
            lutFile: "luts/print/kodak_2393_constlmap.cube", lutName: "Kodak 2393 Constlmap",
            accent: 0xE88D48, icon: "sun.haze.fill", visual: .desertVivid, audio: .wideAction,
            aspectRatio: .anamorphic239
        ),
        catalogPreset(
            id: "2010s_parasite", era: .d2010s, badge: .classic,
            title: "Parasite (2019)", reference: "Bong Joon-ho / Hong Kyung-pyo • 2.39:1",
            subtitle: "Razor-sharp architectural clarity, cool emerald-neutral separation & crisp modern stereo",
            lutFile: "luts/fujixtransiii/fuji_xtrans_iii_classic_chrome.cube", lutName: "Fuji Classic Chrome",
            accent: 0x6CA88C, icon: "house.fill", visual: .minimalModern, audio: .wideAction,
            aspectRatio: .anamorphic239
        ),
        catalogPreset(
            id: "2010s_inception", era: .d2010s, badge: .sciFi,
            title: "Inception (2010)", reference: "Christopher Nolan / Wally Pfister • 2.39:1",
            subtitle: "Cool architectural steel-blue 65mm/35mm crispness, fine grain & seismic theatrical bass",
            lutFile: "luts/print/kodak_2393_constlmap.cube", lutName: "Kodak 2393 Constlmap",
            accent: 0x6696C4, icon: "cube.transparent", visual: .coldThriller, audio: .wideAction,
            aspectRatio: .anamorphic239
        ),

        // MARK: - 2020s Popular & Format Showcases (VistaVision, Ultra Panavision & Variable IMAX)
        catalogPreset(
            id: "2020s_bugonia", era: .d2020s, badge: .artHouse,
            title: "Bugonia (2025)", reference: "Yorgos Lanthimos / Robbie Ryan • 1.50:1 VistaVision",
            subtitle: "Tall 3:2 (1.50:1) 8-perf VistaVision portrait frame, uncanny clinical greens & ultra-fine grain",
            lutFile: "luts/colorslide/fuji_provia_100f.cube", lutName: "Fuji Provia 100F",
            accent: 0x8BC468, icon: "ant.fill", visual: .vistaVisionCrisp, audio: .intimateStereo,
            aspectRatio: .vistaVision150
        ),
        catalogPreset(
            id: "2020s_digger", era: .d2020s, badge: .artHouse,
            title: "Digger (2026)", reference: "Iñárritu / Emmanuel Lubezki • Variable VistaVision",
            subtitle: "Shifts 1.50:1 VistaVision ↔ 1.85:1 Flat — natural-light 8-perf texture & kinetic scale",
            lutFile: "luts/negative_color/kodak_portra_400_nc.cube", lutName: "Kodak Portra 400 NC",
            accent: 0xD99B52, icon: "globe", visual: .vistaVisionCrisp, audio: .locationStereo,
            aspectRatio: .vistaVision150,
            variableAspect: .custom(expandedTo: .flat185, transition: .smoothCurtain, cycleSeconds: 7.5)
        ),
        catalogPreset(
            id: "2020s_brutalist", era: .d2020s, badge: .artHouse,
            title: "The Brutalist (2024)", reference: "Brady Corbet / Lol Crawley • 1.66:1 VistaVision",
            subtitle: "Monumental 1.66:1 8-perf VistaVision concrete slate, postwar amber glow & archival grain",
            lutFile: "luts/print/kodak_2383_constlmap.cube", lutName: "Kodak 2383 Constlmap",
            accent: 0xB89F7D, icon: "building.columns", visual: .brutalistVista, audio: .theatricalStereo,
            aspectRatio: .euro166
        ),
        catalogPreset(
            id: "2020s_sinners", era: .d2020s, badge: .cult,
            title: "Sinners (2025)", reference: "Ryan Coogler / Autumn Durald • 2.76:1 ↔ 1.43:1 IMAX",
            subtitle: "Ultra Panavision 70 (2.76:1) smoothly opening to 1.43:1 IMAX 70mm — sultry Delta amber & indigo",
            lutFile: "luts/print/kodak_2383_constlmap.cube", lutName: "Kodak 2383 Constlmap",
            accent: 0xD96B43, icon: "guitars.fill", visual: .sinners65mm, audio: .wideAction,
            aspectRatio: .ultraPanavision276,
            variableAspect: .imax70mm(transition: .smoothCurtain, cycleSeconds: 7.5)
        ),
        catalogPreset(
            id: "2020s_28_years_later", era: .d2020s, badge: .cult,
            title: "28 Years Later (2025)", reference: "Danny Boyle / Anthony Dod Mantle • 2.76:1 iPhone",
            subtitle: "Weaponized 2.76:1 ultra-wide iPhone anamorphic, raw British countryside grit & stark contrast",
            lutFile: "luts/fujixtransiii/fuji_xtrans_iii_classic_chrome.cube", lutName: "Fuji Classic Chrome",
            accent: 0xC44949, icon: "iphone", visual: .rawDigitalWide, audio: .locationStereo,
            aspectRatio: .ultraPanavision276
        ),
        catalogPreset(
            id: "2020s_project_hail_mary", era: .d2020s, badge: .sciFi,
            title: "Project Hail Mary (2026)", reference: "Lord & Miller / Greig Fraser • 2.39:1 ↔ 1.43:1 IMAX",
            subtitle: "Claustrophobic 2.39:1 Earth smoothly expanding to 1.43:1 cosmic IMAX with Alexa 65 film-out warmth",
            lutFile: "luts/print/kodak_2393_constlmap.cube", lutName: "Kodak 2393 Constlmap",
            accent: 0x5FB4E3, icon: "sparkles", visual: .largeFormat, audio: .wideAction,
            aspectRatio: .anamorphic239,
            variableAspect: .imax70mm(transition: .smoothCurtain, cycleSeconds: 7.5)
        ),
        catalogPreset(
            id: "2020s_oppenheimer", era: .d2020s, badge: .classic,
            title: "Oppenheimer (2023)", reference: "Nolan / Hoyte van Hoytema • 2.20:1 ↔ 1.43:1 IMAX",
            subtitle: "5-perf 70mm (2.20:1) hard-cutting to 1.43:1 IMAX 70mm — glowing desert skin tones & crisp tungsten",
            lutFile: "luts/colorslide/kodak_kodachrome_64.cube", lutName: "Kodak Kodachrome 64",
            accent: 0xE8823A, icon: "flame.fill", visual: .largeFormat, audio: .wideAction,
            aspectRatio: .toddAO220,
            variableAspect: .imax70mm(transition: .hardCut, cycleSeconds: 8.0)
        ),
        catalogPreset(
            id: "2020s_top_gun_maverick", era: .d2020s, badge: .classic,
            title: "Top Gun: Maverick (2022)", reference: "Kosinski / Claudio Miranda • 2.39:1 ↔ 1.90:1 IMAX",
            subtitle: "Golden-hour aviation warmth shifting 2.39:1 ↔ 1.90:1 Digital IMAX & thunderous cockpit stereo",
            lutFile: "luts/negative_color/kodak_ektar_100.cube", lutName: "Kodak Ektar 100",
            accent: 0xED983E, icon: "airplane", visual: .desertVivid, audio: .wideAction,
            aspectRatio: .anamorphic239,
            variableAspect: .imaxDigital(transition: .hardCut, cycleSeconds: 8.0)
        ),
        catalogPreset(
            id: "2020s_eeaao", era: .d2020s, badge: .sciFi,
            title: "Everything Everywhere (2022)", reference: "Daniels / Larkin Seiple • Multiverse Variable Ratio",
            subtitle: "Jumps between 1.85:1 laundromat reality & 2.39:1 cinema action with vibrant tungsten & neon",
            lutFile: "luts/negative_new/kodak_portra_800_hc.cube", lutName: "Kodak Portra 800 HC",
            accent: 0xE86CA8, icon: "circle.hexagongrid.fill", visual: .expressionistColor, audio: .wideAction,
            aspectRatio: .flat185,
            variableAspect: .custom(expandedTo: .anamorphic239, transition: .hardCut, cycleSeconds: 6.5)
        ),
        catalogPreset(
            id: "2020s_nosferatu_2024", era: .d2020s, badge: .cult,
            title: "Nosferatu (2024)", reference: "Robert Eggers / Jarin Blaschke • 1.66:1 35mm",
            subtitle: "Moonlit cyan-silver Gothic 35mm, near-monochrome shadows, heavy organic grain & dread bass",
            lutFile: "luts/fujixtransiii/fuji_xtrans_iii_classic_chrome.cube", lutName: "Fuji Classic Chrome",
            accent: 0x7A9BB0, icon: "moon.stars.fill", visual: .modernNoir, audio: .cinemaDark,
            aspectRatio: .euro166
        ),
        catalogPreset(
            id: "2020s_anora", era: .d2020s, badge: .artHouse,
            title: "Anora (2024)", reference: "Sean Baker / Drew Daniels • 2.39:1 Lomo Anamorphic",
            subtitle: "Kinetic Brooklyn winter neon, tactile high-speed 35mm grain & punchy club-to-street stereo",
            lutFile: "luts/negative_new/kodak_portra_800_hc.cube", lutName: "Kodak Portra 800 HC",
            accent: 0xE65E9B, icon: "sparkles", visual: .neonPrint, audio: .locationStereo,
            aspectRatio: .anamorphic239
        ),
        catalogPreset(
            id: "2020s_substance", era: .d2020s, badge: .cult,
            title: "The Substance (2024)", reference: "Coralie Fargeat / Benjamin Kracun • 2.39:1",
            subtitle: "Hyper-saturated glossy surgical crimson & Kubrickian neon-yellow pop with razor clarity",
            lutFile: "luts/colorslide/fuji_velvia_50.cube", lutName: "Fuji Velvia 50",
            accent: 0xE8D44D, icon: "eyedropper.halffull", visual: .expressionistColor, audio: .wideAction,
            aspectRatio: .anamorphic239
        )
    ]

    /// Additional looks are built from the same bundled stock library as the original catalogue.
    /// Profiles combine picture treatment and audio texture so every card remains a one-click A/V preset.
    private static let additionalPresets: [DecadePreset] = [
        // MARK: - More 1920s
        catalogPreset(
            id: "1920s_joan_of_arc", era: .d1920s, badge: .artHouse,
            title: "The Passion of Joan of Arc (1928)", reference: "Carl Theodor Dreyer • intimate close-ups",
            subtitle: "Bright ortho silver, stark faces, restrained gate weave and narrow theater mono",
            lutFile: "luts/bw/ilford_delta_3200.cube", lutName: "Ilford Delta 3200",
            accent: 0xD6D0C2, icon: "person.crop.rectangle", visual: .silentSilver, audio: .shellacMono
        ),
        catalogPreset(
            id: "1920s_pandoras_box", era: .d1920s, badge: .cult,
            title: "Pandora's Box (1929)", reference: "Weimar-era portraiture • Louise Brooks",
            subtitle: "Elegant silver tones, soft highlight bloom and lightly worn silent-era texture",
            lutFile: "luts/bw/kodak_tri-x_400.cube", lutName: "Kodak Tri-X 400",
            accent: 0xB7A394, icon: "sparkles.rectangle.stack", visual: .silentPortrait, audio: .shellacMono
        ),

        // MARK: - 1930s
        catalogPreset(
            id: "1930s_frankenstein", era: .d1930s, badge: .cult,
            title: "Frankenstein (1931)", reference: "Universal Gothic • fog and sculpted shadows",
            subtitle: "Coarse silver grain, deep blacks and a narrow, theatrical mono image",
            lutFile: "luts/bw/ilford_delta_3200.cube", lutName: "Ilford Delta 3200",
            accent: 0x91A6A1, icon: "cloud.fog.fill", visual: .gothicMono, audio: .opticalMono,
            aspectRatio: .academy137
        ),
        catalogPreset(
            id: "1930s_wizard_of_oz", era: .d1930s, badge: .classic,
            title: "The Wizard of Oz (1939)", reference: "Three-strip Technicolor fantasy",
            subtitle: "Vivid candy color, soft studio highlights and a gently theatrical finish",
            lutFile: "luts/colorslide/fuji_velvia_50.cube", lutName: "Fuji Velvia 50",
            accent: 0x6CBF74, icon: "rainbow", visual: .threeStripColor, audio: .theatricalStereo,
            aspectRatio: .academy137
        ),
        catalogPreset(
            id: "1930s_m", era: .d1930s, badge: .cult,
            title: "M (1931)", reference: "Fritz Lang • 1.19:1 Movietone urban shadow thriller",
            subtitle: "Tight monochrome contrast, hard-edged grain and dry optical sound",
            lutFile: "luts/bw/rollei_retro_100_tonal.cube", lutName: "Rollei Retro 100 Tonal",
            accent: 0x7E8C8B, icon: "eye.fill", visual: .noirMono, audio: .opticalMono,
            aspectRatio: .movietone119
        ),
        catalogPreset(
            id: "1930s_day_in_country", era: .d1930s, badge: .artHouse,
            title: "A Day in the Country (1936)", reference: "Jean Renoir • impressionist natural light",
            subtitle: "Soft outdoor color, open shadows and fine-grained pastoral warmth",
            lutFile: "luts/colorslide/kodak_kodachrome_25.cube", lutName: "Kodak Kodachrome 25",
            accent: 0x9CC78A, icon: "sun.max.fill", visual: .pastoralColor, audio: .theatricalMono
        ),

        // MARK: - 1940s
        catalogPreset(
            id: "1940s_citizen_kane", era: .d1940s, badge: .classic,
            title: "Citizen Kane (1941)", reference: "Deep focus • 1.37:1 low-key studio photography",
            subtitle: "Crisp silver detail, rich blacks and a broad but vintage theatrical mix",
            lutFile: "luts/bw/kodak_t-max_3200.cube", lutName: "Kodak T-Max 3200",
            accent: 0xA9B2B4, icon: "viewfinder", visual: .deepFocusMono, audio: .theatricalMono,
            aspectRatio: .academy137
        ),
        catalogPreset(
            id: "1940s_casablanca", era: .d1940s, badge: .classic,
            title: "Casablanca (1942)", reference: "Romantic wartime studio noir • 1.37:1 Academy",
            subtitle: "Soft smoky highlights, elegant monochrome and close, warm mono sound",
            lutFile: "luts/bw/ilford_hp_5_plus_400.cube", lutName: "Ilford HP5 Plus 400",
            accent: 0xC2B49A, icon: "cup.and.saucer.fill", visual: .noirMono, audio: .theatricalMono,
            aspectRatio: .academy137
        ),
        catalogPreset(
            id: "1940s_third_man", era: .d1940s, badge: .cult,
            title: "The Third Man (1949)", reference: "Postwar Vienna • tilted expressionist noir",
            subtitle: "Angular contrast, coarse street texture and a narrow, dusty optical track",
            lutFile: "luts/bw/kodak_tri-x_400.cube", lutName: "Kodak Tri-X 400",
            accent: 0x88978D, icon: "building.2.crop.circle", visual: .streetNoir, audio: .agedOptical,
            aspectRatio: .academy137
        ),
        catalogPreset(
            id: "1940s_meshes", era: .d1940s, badge: .artHouse,
            title: "Meshes of the Afternoon (1943)", reference: "Maya Deren • handmade dream logic",
            subtitle: "Fine silver grain, luminous black and white and intimate archival mono",
            lutFile: "luts/bw/fuji_neopan_acros_100.cube", lutName: "Fuji Neopan Acros 100",
            accent: 0xB4B5AF, icon: "arrow.trianglehead.2.clockwise.rotate.90", visual: .avantMono, audio: .agedOptical
        ),

        // MARK: - More 1950s
        catalogPreset(
            id: "1950s_rear_window", era: .d1950s, badge: .classic,
            title: "Rear Window (1954)", reference: "Hitchcock • 1.85:1 jewel-toned studio suspense",
            subtitle: "Polished color, controlled grain and a clean, intimate theater sound",
            lutFile: "luts/colorslide/kodak_kodachrome_25.cube", lutName: "Kodak Kodachrome 25",
            accent: 0x70A8A1, icon: "rectangle.portrait", visual: .studioColor, audio: .theatricalStereo,
            aspectRatio: .flat185
        ),
        catalogPreset(
            id: "1950s_night_hunter", era: .d1950s, badge: .cult,
            title: "The Night of the Hunter (1955)", reference: "Southern Gothic • graphic shadow design",
            subtitle: "Storybook B&W, deep vignette and coarse silver texture",
            lutFile: "luts/bw/ilford_hp_5_plus_400.cube", lutName: "Ilford HP5 Plus 400",
            accent: 0x8497A2, icon: "moon.stars.fill", visual: .gothicMono, audio: .theatricalMono,
            aspectRatio: .euro166
        ),

        // MARK: - More 1960s
        catalogPreset(
            id: "1960s_psycho", era: .d1960s, badge: .classic,
            title: "Psycho (1960)", reference: "Hitchcock • 1.85:1 high-contrast studio thriller",
            subtitle: "Sharp monochrome edges, hard shadows and restrained optical mono",
            lutFile: "luts/bw/kodak_tri-x_400.cube", lutName: "Kodak Tri-X 400",
            accent: 0xA1B3B7, icon: "shower", visual: .deepFocusMono, audio: .theatricalMono,
            aspectRatio: .flat185
        ),
        catalogPreset(
            id: "1960s_persona", era: .d1960s, badge: .artHouse,
            title: "Persona (1966)", reference: "Ingmar Bergman • austere face study",
            subtitle: "Fine-grained luminous silver, lifted highlights and quiet intimate mono",
            lutFile: "luts/bw/fuji_neopan_acros_100.cube", lutName: "Fuji Neopan Acros 100",
            accent: 0xC2C1B8, icon: "person.2", visual: .avantMono, audio: .intimateMono,
            aspectRatio: .academy137
        ),

        // MARK: - More 1970s
        catalogPreset(
            id: "1970s_godfather", era: .d1970s, badge: .classic,
            title: "The Godfather (1972)", reference: "New Hollywood • 1.85:1 warm underexposed interiors",
            subtitle: "Amber shadows, gentle 35mm grain and a full but softened stereo image",
            lutFile: "luts/negative_color/kodak_portra_400_nc.cube", lutName: "Kodak Portra 400 NC",
            accent: 0xB78252, icon: "theatermasks.fill", visual: .warmNegative, audio: .warmStereo,
            aspectRatio: .flat185
        ),
        catalogPreset(
            id: "1970s_barry_lyndon", era: .d1970s, badge: .artHouse,
            title: "Barry Lyndon (1975)", reference: "Kubrick • 1.66:1 candlelit period tableau",
            subtitle: "Soft amber color, fine texture and reduced contrast for candlelit scenes",
            lutFile: "luts/colorslide/kodak_kodachrome_25.cube", lutName: "Kodak Kodachrome 25",
            accent: 0xD2A96E, icon: "flame.fill", visual: .periodColor, audio: .theatricalStereo,
            aspectRatio: .euro166
        ),

        // MARK: - More 1980s
        catalogPreset(
            id: "1980s_the_thing", era: .d1980s, badge: .cult,
            title: "The Thing (1982)", reference: "John Carpenter • 2.39:1 Arctic paranoia",
            subtitle: "Blue-gray shadows, tactile grain and a restrained wide theatrical image",
            lutFile: "luts/fujixtransiii/fuji_xtrans_iii_classic_chrome.cube", lutName: "Fuji Classic Chrome",
            accent: 0x77AAB2, icon: "snowflake", visual: .coldThriller, audio: .theatricalStereo,
            aspectRatio: .anamorphic239
        ),
        catalogPreset(
            id: "1980s_ferris", era: .d1980s, badge: .classic,
            title: "Ferris Bueller's Day Off (1986)", reference: "Bright suburban comedy • 1.85:1 clean 80s color",
            subtitle: "Sunny saturated color, fine grain and open, punchy stereo",
            lutFile: "luts/negative_color/kodak_ektar_100.cube", lutName: "Kodak Ektar 100",
            accent: 0xE2A74F, icon: "sun.max.fill", visual: .brightColor, audio: .broadcastStereo,
            aspectRatio: .flat185
        ),

        // MARK: - More 1990s
        catalogPreset(
            id: "1990s_seven", era: .d1990s, badge: .cult,
            title: "Se7en (1995)", reference: "Rain-soaked neo-noir • distressed print",
            subtitle: "Muted green-gray color, heavy grain and dense, low-key contrast",
            lutFile: "luts/print/fuji_3513_constlmap.cube", lutName: "Fuji 3513 Print",
            accent: 0x829278, icon: "cloud.rain.fill", visual: .grittyNoir, audio: .cinemaDark
        ),
        catalogPreset(
            id: "1990s_fallen_angels", era: .d1990s, badge: .artHouse,
            title: "Fallen Angels (1995)", reference: "Wong Kar-wai • smeared nocturnal city color",
            subtitle: "Green and amber night color, chromatic fringing and restless 35mm texture",
            lutFile: "luts/colorslide/fuji_superia_200_xpro.cube", lutName: "Fuji Superia 200 X-Pro",
            accent: 0x67B59B, icon: "building.2.fill", visual: .neonPrint, audio: .tapeStereo
        ),

        // MARK: - More 2000s
        catalogPreset(
            id: "2000s_children_of_men", era: .d2000s, badge: .sciFi,
            title: "Children of Men (2006)", reference: "Cuarón / Lubezki • 1.85:1 natural-light dystopia",
            subtitle: "Earthy desaturated print, rougher grain and spacious location sound",
            lutFile: "luts/print/kodak_2393_constlmap.cube", lutName: "Kodak 2393 Print",
            accent: 0x9B9A74, icon: "figure.walk.motion", visual: .grittyColor, audio: .locationStereo,
            aspectRatio: .flat185
        ),
        catalogPreset(
            id: "2000s_lost_translation", era: .d2000s, badge: .artHouse,
            title: "Lost in Translation (2003)", reference: "Sofia Coppola • 1.85:1 Tokyo nights",
            subtitle: "Soft Portra color, gentle halation and a warm, close stereo image",
            lutFile: "luts/negative_color/kodak_portra_400_nc.cube", lutName: "Kodak Portra 400 NC",
            accent: 0xD49B82, icon: "building.2.crop.circle", visual: .softModern, audio: .intimateStereo,
            aspectRatio: .flat185
        ),

        // MARK: - More 2010s
        catalogPreset(
            id: "2010s_moonlight", era: .d2010s, badge: .artHouse,
            title: "Moonlight (2016)", reference: "Barry Jenkins • 2.39:1 saturated night portraiture",
            subtitle: "Deep blue-green shadows, rich skin tones and delicate film texture",
            lutFile: "luts/colorslide/fuji_provia_100f.cube", lutName: "Fuji Provia 100F",
            accent: 0x6097BB, icon: "moon.fill", visual: .nightColor, audio: .intimateStereo,
            aspectRatio: .anamorphic239
        ),
        catalogPreset(
            id: "2010s_fury_road", era: .d2010s, badge: .cult,
            title: "Mad Max: Fury Road (2015)", reference: "Desert action • bold warm-cool separation",
            subtitle: "Burnt orange highlights, teal shadows and dense widescreen contrast",
            lutFile: "luts/negative_color/kodak_ektar_100.cube", lutName: "Kodak Ektar 100",
            accent: 0xE17842, icon: "car.side.fill", visual: .desertVivid, audio: .wideAction
        ),

        // MARK: - 2020s
        catalogPreset(
            id: "2020s_batman", era: .d2020s, badge: .cult,
            title: "The Batman (2022)", reference: "Matt Reeves / Greig Fraser • 2.39:1 rainy noir",
            subtitle: "Cool shadow roll-off, restrained saturation and soft anamorphic texture",
            lutFile: "luts/fujixtransiii/fuji_xtrans_iii_classic_chrome.cube", lutName: "Fuji Classic Chrome",
            accent: 0xA24B4B, icon: "cloud.rain", visual: .modernNoir, audio: .wideAction
        ),
        catalogPreset(
            id: "2020s_dune_two", era: .d2020s, badge: .sciFi,
            title: "Dune: Part Two (2024)", reference: "Villeneuve / Greig Fraser • Variable IMAX 1.43:1",
            subtitle: "Shifts 2.39:1 ↔ 1.43:1 IMAX — sculpted desert highlights, broad tonal range & thunderous mix",
            lutFile: "luts/print/kodak_2393_constlmap.cube", lutName: "Kodak 2393 Print",
            accent: 0xD1AA6A, icon: "sparkle", visual: .largeFormat, audio: .wideAction,
            aspectRatio: .anamorphic239,
            variableAspect: .imax70mm(transition: .hardCut, cycleSeconds: 8.0)
        ),
        catalogPreset(
            id: "2020s_euphoria", era: .d2020s, badge: .tv,
            title: "Euphoria (2020s)", reference: "Prestige TV • colored practicals and halation",
            subtitle: "Neon cyan-magenta color, soft bloom and a polished broadcast stereo bed",
            lutFile: "luts/negative_new/kodak_portra_800_hc.cube", lutName: "Kodak Portra 800 HC",
            accent: 0xB26BE0, icon: "sparkles.tv", visual: .neonPrint, audio: .broadcastStereo,
            aspectRatio: .widescreen16x9
        ),
        catalogPreset(
            id: "2020s_poor_things", era: .d2020s, badge: .artHouse,
            title: "Poor Things (2023)", reference: "Yorgos Lanthimos / Robbie Ryan • 1.66:1",
            subtitle: "Bold expressionist color separation, tactile 35mm/VistaVision grain & playful 1.66:1 frame",
            lutFile: "luts/colorslide/fuji_velvia_50.cube", lutName: "Fuji Velvia 50",
            accent: 0x83B99E, icon: "eye", visual: .expressionistColor, audio: .theatricalStereo,
            aspectRatio: .euro166
        )
    ]

    /// Niche and international references emphasize distinct cinematography instead of adding near-duplicates.
    private static let deepCutPresets: [DecadePreset] = [
        // MARK: - 1920s deep cuts
        catalogPreset(
            id: "1920s_aelita", era: .d1920s, badge: .sciFi,
            title: "Aelita: Queen of Mars (1924)", reference: "Yakov Protazanov • constructivist space-age design",
            subtitle: "Hand-tinted color impression, chunky silent-era grain and narrow shellac mono",
            lutFile: "luts/colorslide/fuji_superia_200_xpro.cube", lutName: "Fuji Superia 200 X-Pro",
            accent: 0xD36B65, icon: "sparkles", visual: .handTinted, audio: .shellacMono
        ),
        catalogPreset(
            id: "1920s_last_laugh", era: .d1920s, badge: .artHouse,
            title: "The Last Laugh (1924)", reference: "F. W. Murnau • mobile expressionist camera",
            subtitle: "Softly blooming silver, roving-camera contrast and lightly worn optical mono",
            lutFile: "luts/bw/rollei_retro_100_tonal.cube", lutName: "Rollei Retro 100 Tonal",
            accent: 0x9E9B91, icon: "camera.macro", visual: .dreamMono, audio: .shellacMono
        ),
        catalogPreset(
            id: "1920s_seashell_clergyman", era: .d1920s, badge: .artHouse,
            title: "The Seashell and the Clergyman (1928)", reference: "Germaine Dulac • French surrealist montage",
            subtitle: "Fine silver with hazy highlights and a gently unstable silent-film texture",
            lutFile: "luts/bw/ilford_fp_4_plus_125.cube", lutName: "Ilford FP4 Plus 125",
            accent: 0xB4C0B9, icon: "eye", visual: .dreamMono, audio: .agedOptical
        ),

        // MARK: - 1930s deep cuts
        catalogPreset(
            id: "1930s_vampyr", era: .d1930s, badge: .cult,
            title: "Vampyr (1932)", reference: "Carl Theodor Dreyer • gauzy supernatural dread",
            subtitle: "Fog-softened monochrome, pale silver grain and ghostly optical mono",
            lutFile: "luts/bw/ilford_delta_3200.cube", lutName: "Ilford Delta 3200",
            accent: 0x9CA7A5, icon: "cloud.fog.fill", visual: .gothicMono, audio: .agedOptical
        ),
        catalogPreset(
            id: "1930s_blood_of_poet", era: .d1930s, badge: .artHouse,
            title: "The Blood of a Poet (1930)", reference: "Jean Cocteau • handmade dream imagery",
            subtitle: "Soft, sculptural color with a lightly faded print and intimate mono",
            lutFile: "luts/colorslide/fuji_provia_100f.cube", lutName: "Fuji Provia 100F",
            accent: 0xA7787B, icon: "sparkles.rectangle.stack", visual: .painterlyColor, audio: .theatricalMono
        ),
        catalogPreset(
            id: "1930s_scarlet_empress", era: .d1930s, badge: .cult,
            title: "The Scarlet Empress (1934)", reference: "Josef von Sternberg • ornate studio excess",
            subtitle: "Velvety reds, sculpted sets and lush vintage color with warm theater sound",
            lutFile: "luts/negative_color/kodak_ektar_100.cube", lutName: "Kodak Ektar 100",
            accent: 0xB95D55, icon: "crown.fill", visual: .baroqueColor, audio: .theatricalStereo
        ),

        // MARK: - 1940s deep cuts
        catalogPreset(
            id: "1940s_detour", era: .d1940s, badge: .cult,
            title: "Detour (1945)", reference: "Edgar G. Ulmer • low-budget fatalist noir",
            subtitle: "Rough silver grain, hard street shadows and a narrow, aged optical track",
            lutFile: "luts/bw/kodak_tri-x_400.cube", lutName: "Kodak Tri-X 400",
            accent: 0x818B85, icon: "road.lanes", visual: .streetNoir, audio: .agedOptical
        ),
        catalogPreset(
            id: "1940s_red_shoes", era: .d1940s, badge: .artHouse,
            title: "The Red Shoes (1948)", reference: "Powell & Pressburger • expressionist Technicolor ballet",
            subtitle: "Painterly primaries, glowing stage light and a rich theatrical color image",
            lutFile: "luts/colorslide/kodak_ektachrome_100_vs.cube", lutName: "Kodak Ektachrome 100 VS",
            accent: 0xD85A55, icon: "shoe.fill", visual: .baroqueColor, audio: .theatricalStereo
        ),
        catalogPreset(
            id: "1940s_i_know_where", era: .d1940s, badge: .artHouse,
            title: "I Know Where I'm Going! (1945)", reference: "Powell & Pressburger • island romance",
            subtitle: "Soft mist, luminous coastal tones and restrained location-style mono",
            lutFile: "luts/bw/ilford_fp_4_plus_125.cube", lutName: "Ilford FP4 Plus 125",
            accent: 0x9BAEAB, icon: "water.waves", visual: .pastoralColor, audio: .locationStereo
        ),

        // MARK: - 1950s deep cuts
        catalogPreset(
            id: "1950s_ugetsu", era: .d1950s, badge: .artHouse,
            title: "Ugetsu (1953)", reference: "Kenji Mizoguchi • drifting ghost-story compositions",
            subtitle: "Soft silver, quiet contrast and a restrained, atmospheric mono image",
            lutFile: "luts/bw/fuji_neopan_acros_100.cube", lutName: "Fuji Neopan Acros 100",
            accent: 0xA9B6B0, icon: "water.waves", visual: .dreamMono, audio: .intimateMono
        ),
        catalogPreset(
            id: "1950s_cranes_are_flying", era: .d1950s, badge: .artHouse,
            title: "The Cranes Are Flying (1957)", reference: "Mikhail Kalatozov • restless handheld poetry",
            subtitle: "Expressive silver contrast, coarse movement grain and urgent mono sound",
            lutFile: "luts/bw/kodak_t-max_3200.cube", lutName: "Kodak T-Max 3200",
            accent: 0xA6B4BE, icon: "bird.fill", visual: .grittyNoir, audio: .cinemaDark
        ),
        catalogPreset(
            id: "1950s_earrings_madame_de", era: .d1950s, badge: .classic,
            title: "The Earrings of Madame de... (1953)", reference: "Max Ophüls • elegant camera movement",
            subtitle: "Refined pastel color, soft highlights and smooth vintage theatrical stereo",
            lutFile: "luts/colorslide/kodak_kodachrome_25.cube", lutName: "Kodak Kodachrome 25",
            accent: 0xC6A7A2, icon: "sparkles", visual: .painterlyColor, audio: .theatricalStereo
        ),

        // MARK: - 1960s deep cuts
        catalogPreset(
            id: "1960s_woman_in_dunes", era: .d1960s, badge: .artHouse,
            title: "Woman in the Dunes (1964)", reference: "Hiroshi Teshigahara • tactile sand and bodies",
            subtitle: "Coarse monochrome texture, hard desert contrast and spare location mono",
            lutFile: "luts/bw/ilford_hp_5_plus_400.cube", lutName: "Ilford HP5 Plus 400",
            accent: 0xC1AE8F, icon: "mountain.2.fill", visual: .industrialMono, audio: .locationStereo
        ),
        catalogPreset(
            id: "1960s_seconds", era: .d1960s, badge: .cult,
            title: "Seconds (1966)", reference: "John Frankenheimer • distorted wide-angle paranoia",
            subtitle: "Sharp, uneasy monochrome with pushed grain and hard-edged contrast",
            lutFile: "luts/bw/kodak_t-max_3200.cube", lutName: "Kodak T-Max 3200",
            accent: 0x9BA7A3, icon: "viewfinder", visual: .grittyNoir, audio: .cinemaDark
        ),
        catalogPreset(
            id: "1960s_color_pomegranates", era: .d1960s, badge: .artHouse,
            title: "The Color of Pomegranates (1969)", reference: "Sergei Parajanov • ritual tableaux and saturated textiles",
            subtitle: "Dense jewel color, precise stillness and gently aged print texture",
            lutFile: "luts/colorslide/fuji_velvia_50.cube", lutName: "Fuji Velvia 50",
            accent: 0xA95656, icon: "sparkle", visual: .expressionistColor, audio: .intimateMono
        ),

        // MARK: - 1970s deep cuts
        catalogPreset(
            id: "1970s_holy_mountain", era: .d1970s, badge: .cult,
            title: "The Holy Mountain (1973)", reference: "Alejandro Jodorowsky • surreal color ceremony",
            subtitle: "Unnatural jewel tones, assertive grain and a wide experimental finish",
            lutFile: "luts/colorslide/lomography_x-pro_slide_200.cube", lutName: "Lomo X-Pro Slide 200",
            accent: 0xC3A344, icon: "sparkles", visual: .psychedelicColor, audio: .tapeStereo
        ),
        catalogPreset(
            id: "1970s_picnic_hanging_rock", era: .d1970s, badge: .artHouse,
            title: "Picnic at Hanging Rock (1975)", reference: "Peter Weir • sunlit Australian mystery",
            subtitle: "Veiled highlights, pale greens and delicate Super 8-like softness",
            lutFile: "luts/colorslide/kodak_ektachrome_100_vs.cube", lutName: "Kodak Ektachrome 100 VS",
            accent: 0xA8B47A, icon: "leaf.fill", visual: .dreamColor, audio: .locationStereo
        ),
        catalogPreset(
            id: "1970s_the_devils", era: .d1970s, badge: .cult,
            title: "The Devils (1971)", reference: "Ken Russell • baroque theatrical excess",
            subtitle: "Crimson and cream color, dense print contrast and dramatic theater sound",
            lutFile: "luts/negative_color/agfa_ultra_color_100.cube", lutName: "Agfa Ultra Color 100",
            accent: 0xB44A45, icon: "theatermasks.fill", visual: .baroqueColor, audio: .cinemaDark
        ),

        // MARK: - 1980s deep cuts
        catalogPreset(
            id: "1980s_possession", era: .d1980s, badge: .cult,
            title: "Possession (1981)", reference: "Andrzej Żuławski • Berlin in emotional freefall",
            subtitle: "Cold city color, restless grain and tense, full-range stereo",
            lutFile: "luts/negative_new/kodak_portra_800_hc.cube", lutName: "Kodak Portra 800 HC",
            accent: 0x6E98A2, icon: "figure.run", visual: .coldThriller, audio: .cinemaDark
        ),
        catalogPreset(
            id: "1980s_tetsuo", era: .d1980s, badge: .cult,
            title: "Tetsuo: The Iron Man (1989)", reference: "Shinya Tsukamoto • industrial body-horror",
            subtitle: "Harsh silver grain, jittery video texture and compressed machine-room mono",
            lutFile: "luts/bw/kodak_t-max_3200.cube", lutName: "Kodak T-Max 3200",
            accent: 0x9CA6A1, icon: "gearshape.fill", visual: .industrialMono, audio: .tapeStereo
        ),
        catalogPreset(
            id: "1980s_cook_thief", era: .d1980s, badge: .artHouse,
            title: "The Cook, the Thief, His Wife & Her Lover (1989)", reference: "Peter Greenaway • theatrical color blocks",
            subtitle: "Deep red-green production color, velvety texture and broad theatrical sound",
            lutFile: "luts/negative_color/kodak_ektar_100.cube", lutName: "Kodak Ektar 100",
            accent: 0xB95549, icon: "fork.knife", visual: .baroqueColor, audio: .theatricalStereo
        ),

        // MARK: - 1990s deep cuts
        catalogPreset(
            id: "1990s_safe", era: .d1990s, badge: .artHouse,
            title: "Safe (1995)", reference: "Todd Haynes • cool suburban unease",
            subtitle: "Pale green-gray color, restrained grain and an open, distant atmosphere",
            lutFile: "luts/fujixtransiii/fuji_xtrans_iii_classic_chrome.cube", lutName: "Fuji Classic Chrome",
            accent: 0x91A89B, icon: "house.fill", visual: .minimalModern, audio: .intimateStereo
        ),
        catalogPreset(
            id: "1990s_double_life_veronique", era: .d1990s, badge: .artHouse,
            title: "The Double Life of Véronique (1991)", reference: "Krzysztof Kieślowski • amber-green reverie",
            subtitle: "Soft golden color, gentle halation and fine-grained European 35mm texture",
            lutFile: "luts/colorslide/fuji_provia_100f.cube", lutName: "Fuji Provia 100F",
            accent: 0xB79562, icon: "circle.lefthalf.filled", visual: .dreamColor, audio: .intimateStereo
        ),
        catalogPreset(
            id: "1990s_gummo", era: .d1990s, badge: .cult,
            title: "Gummo (1997)", reference: "Harmony Korine • damaged home-video collage",
            subtitle: "Bleached color, coarse texture and unstable camcorder-era sound",
            lutFile: "luts/instant_consumer/polaroid_px-70_cold.cube", lutName: "Polaroid PX-70 Cold",
            accent: 0xA8A392, icon: "video.fill", visual: .loFiVideo, audio: .tapeStereo
        ),

        // MARK: - 2000s deep cuts
        catalogPreset(
            id: "2000s_the_fall", era: .d2000s, badge: .cult,
            title: "The Fall (2006)", reference: "Tarsem Singh • location-shot visual fable",
            subtitle: "Monumental saturated color, fine grain and an expansive theatrical image",
            lutFile: "luts/negative_color/kodak_ektar_100.cube", lutName: "Kodak Ektar 100",
            accent: 0xD29B54, icon: "mountain.2.fill", visual: .psychedelicColor, audio: .theatricalStereo
        ),
        catalogPreset(
            id: "2000s_inland_empire", era: .d2000s, badge: .artHouse,
            title: "Inland Empire (2006)", reference: "David Lynch • fractured consumer-video nightmare",
            subtitle: "Low-light video grit, rough scan texture and close, narrow-band audio",
            lutFile: "luts/instant_consumer/polaroid_px-70_cold.cube", lutName: "Polaroid PX-70 Cold",
            accent: 0x858C8E, icon: "video.badge.waveform", visual: .loFiVideo, audio: .cinemaDark
        ),
        catalogPreset(
            id: "2000s_jesse_james", era: .d2000s, badge: .artHouse,
            title: "The Assassination of Jesse James (2007)", reference: "Andrew Dominik • hazy western elegy",
            subtitle: "Warm faded negative, soft vignette and spacious location stereo",
            lutFile: "luts/negative_color/kodak_portra_400_nc.cube", lutName: "Kodak Portra 400 NC",
            accent: 0xA98761, icon: "sun.horizon.fill", visual: .dreamColor, audio: .locationStereo
        ),

        // MARK: - 2010s deep cuts
        catalogPreset(
            id: "2010s_love_witch", era: .d2010s, badge: .cult,
            title: "The Love Witch (2016)", reference: "Anna Biller • deliberate 1960s melodrama pastiche",
            subtitle: "Pastel Technicolor, controlled softness and elegant old-school stereo",
            lutFile: "luts/colorslide/fuji_velvia_50.cube", lutName: "Fuji Velvia 50",
            accent: 0xD67D85, icon: "heart.fill", visual: .threeStripColor, audio: .theatricalStereo
        ),
        catalogPreset(
            id: "2010s_ghost_story", era: .d2010s, badge: .artHouse,
            title: "A Ghost Story (2017)", reference: "David Lowery • 4:3 boxed-in compositions",
            subtitle: "Muted warmth, soft texture and a quiet, intimate room-tone profile",
            lutFile: "luts/negative_new/kodak_portra_400_+.cube", lutName: "Kodak Portra 400 +",
            accent: 0xA58F78, icon: "rectangle.portrait", visual: .minimalModern, audio: .intimateStereo,
            aspectRatio: .academy4x3
        ),
        catalogPreset(
            id: "2010s_under_skin", era: .d2010s, badge: .cult,
            title: "Under the Skin (2013)", reference: "Jonathan Glazer • alien Glasgow nightscape",
            subtitle: "Inky night color, cool highlights and a wide, immersive audio image",
            lutFile: "luts/fujixtransiii/fuji_xtrans_iii_classic_chrome.cube", lutName: "Fuji Classic Chrome",
            accent: 0x718C9C, icon: "moon.stars.fill", visual: .nightColor, audio: .wideAction
        ),

        // MARK: - 2020s deep cuts
        catalogPreset(
            id: "2020s_ending_things", era: .d2020s, badge: .artHouse,
            title: "I'm Thinking of Ending Things (2020)", reference: "Charlie Kaufman • 4:3 memory in winter",
            subtitle: "Cold, low-saturation color, soft edges and intimate, close-room sound",
            lutFile: "luts/fujixtransiii/fuji_xtrans_iii_classic_chrome.cube", lutName: "Fuji Classic Chrome",
            accent: 0x99A7AE, icon: "snowflake", visual: .minimalModern, audio: .intimateStereo,
            aspectRatio: .academy4x3
        ),
        catalogPreset(
            id: "2020s_memoria", era: .d2020s, badge: .artHouse,
            title: "Memoria (2021)", reference: "Apichatpong Weerasethakul • slow sensory landscape",
            subtitle: "Quiet color, fine grain and spacious location ambience with gentle dynamics",
            lutFile: "luts/negative_color/kodak_portra_400_nc.cube", lutName: "Kodak Portra 400 NC",
            accent: 0x8FA79E, icon: "waveform", visual: .dreamColor, audio: .locationStereo
        ),
        catalogPreset(
            id: "2020s_green_knight", era: .d2020s, badge: .cult,
            title: "The Green Knight (2021)", reference: "David Lowery • medieval myth in moss and candlelight",
            subtitle: "Dark green shadows, glowing amber highlights and textured widescreen color",
            lutFile: "luts/colorslide/fuji_velvia_50.cube", lutName: "Fuji Velvia 50",
            accent: 0x728957, icon: "leaf.fill", visual: .baroqueColor, audio: .wideAction
        )
    ]

    /// International selections add visual traditions from outside the usual Hollywood-focused canon.
    private static let worldCinemaPresets: [DecadePreset] = [
        // MARK: - 1920s world cinema
        catalogPreset(
            id: "1920s_prince_achmed", era: .d1920s, badge: .artHouse,
            title: "The Adventures of Prince Achmed (1926)", reference: "Lotte Reiniger • German silhouette animation",
            subtitle: "Cut-paper shadow shapes, jewel-tinted backgrounds and a delicate silent-era cadence",
            lutFile: "luts/colorslide/fuji_superia_200_xpro.cube", lutName: "Fuji Superia 200 X-Pro",
            accent: 0xD18B66, icon: "sparkles", visual: .handTinted, audio: .shellacMono
        ),
        catalogPreset(
            id: "1920s_usher_epstein", era: .d1920s, badge: .artHouse,
            title: "The Fall of the House of Usher (1928)", reference: "Jean Epstein • French Impressionist cinema",
            subtitle: "Gauzy monochrome, slow-motion softness and haunted optical-era audio",
            lutFile: "luts/bw/ilford_fp_4_plus_125.cube", lutName: "Ilford FP4 Plus 125",
            accent: 0xA8B4AF, icon: "house.fill", visual: .dreamMono, audio: .agedOptical
        ),

        // MARK: - 1930s world cinema
        catalogPreset(
            id: "1930s_testament_mabuse", era: .d1930s, badge: .cult,
            title: "The Testament of Dr. Mabuse (1933)", reference: "Fritz Lang • German sound-era expressionism",
            subtitle: "Hard monochrome geometry, deep shadow and narrow optical mono",
            lutFile: "luts/bw/kodak_t-max_3200.cube", lutName: "Kodak T-Max 3200",
            accent: 0x8B9696, icon: "eye.fill", visual: .noirMono, audio: .opticalMono
        ),
        catalogPreset(
            id: "1930s_last_chrysanthemum", era: .d1930s, badge: .artHouse,
            title: "The Story of the Last Chrysanthemums (1939)", reference: "Kenji Mizoguchi • Japanese period drama",
            subtitle: "Quiet silver tones, carefully layered interiors and patient mono sound",
            lutFile: "luts/bw/ilford_hp_5_plus_400.cube", lutName: "Ilford HP5 Plus 400",
            accent: 0xA9A89C, icon: "leaf.fill", visual: .deepFocusMono, audio: .intimateMono
        ),

        // MARK: - 1940s world cinema
        catalogPreset(
            id: "1940s_children_watching", era: .d1940s, badge: .artHouse,
            title: "The Children Are Watching Us (1944)", reference: "Vittorio De Sica • Italian neorealism",
            subtitle: "Naturalistic silver, soft daylight and unvarnished location-style mono",
            lutFile: "luts/bw/rollei_retro_100_tonal.cube", lutName: "Rollei Retro 100 Tonal",
            accent: 0xAEB5AE, icon: "figure.2", visual: .dreamMono, audio: .locationStereo
        ),
        catalogPreset(
            id: "1940s_tiger_tail", era: .d1940s, badge: .classic,
            title: "The Men Who Tread on the Tiger's Tail (1945)", reference: "Akira Kurosawa • Japanese Noh-inspired period film",
            subtitle: "Graphic black-and-white staging, coarse silver grain and aged mono",
            lutFile: "luts/bw/kodak_tri-x_400.cube", lutName: "Kodak Tri-X 400",
            accent: 0xB1AAA0, icon: "pawprint.fill", visual: .gothicMono, audio: .agedOptical
        ),

        // MARK: - 1950s world cinema
        catalogPreset(
            id: "1950s_white_reindeer", era: .d1950s, badge: .cult,
            title: "The White Reindeer (1952)", reference: "Erik Blomberg • Finnish folk-horror in Lapland",
            subtitle: "Snow-bright silver, dark folklore shadows and sparse, cold mono",
            lutFile: "luts/bw/fuji_neopan_acros_100.cube", lutName: "Fuji Neopan Acros 100",
            accent: 0xA9BBC0, icon: "snowflake", visual: .gothicMono, audio: .agedOptical
        ),
        catalogPreset(
            id: "1950s_pather_panchali", era: .d1950s, badge: .artHouse,
            title: "Pather Panchali (1955)", reference: "Satyajit Ray • rural Bengal and poetic realism",
            subtitle: "Fine silver texture, open daylight and gentle observational sound",
            lutFile: "luts/bw/ilford_fp_4_plus_125.cube", lutName: "Ilford FP4 Plus 125",
            accent: 0xA8AA82, icon: "leaf.fill", visual: .pastoralColor, audio: .locationStereo
        ),

        // MARK: - 1960s world cinema
        catalogPreset(
            id: "1960s_daisies", era: .d1960s, badge: .cult,
            title: "Daisies (1966)", reference: "Věra Chytilová • Czech New Wave collage",
            subtitle: "Playful cross-process color, jumpy grain and an unruly tape-like texture",
            lutFile: "luts/colorslide/lomography_x-pro_slide_200.cube", lutName: "Lomo X-Pro Slide 200",
            accent: 0xD49D54, icon: "scissors", visual: .psychedelicColor, audio: .tapeStereo
        ),
        catalogPreset(
            id: "1960s_mandabi", era: .d1960s, badge: .artHouse,
            title: "Mandabi (1968)", reference: "Ousmane Sembène • Senegalese social satire",
            subtitle: "Earthy, slightly faded color, tactile grain and grounded location ambience",
            lutFile: "luts/negative_color/agfa_ultra_color_100.cube", lutName: "Agfa Ultra Color 100",
            accent: 0xB68B58, icon: "envelope.fill", visual: .painterlyColor, audio: .locationStereo
        ),

        // MARK: - 1970s world cinema
        catalogPreset(
            id: "1970s_ascent", era: .d1970s, badge: .artHouse,
            title: "The Ascent (1977)", reference: "Larisa Shepitko • Soviet winter-war drama",
            subtitle: "Bleak snowfield silver, deep blacks and weighty, narrow theatrical mono",
            lutFile: "luts/bw/ilford_delta_3200.cube", lutName: "Ilford Delta 3200",
            accent: 0xAAB7B9, icon: "mountain.2.fill", visual: .gothicMono, audio: .cinemaDark
        ),
        catalogPreset(
            id: "1970s_spirit_beehive", era: .d1970s, badge: .artHouse,
            title: "The Spirit of the Beehive (1973)", reference: "Víctor Erice • Spanish rural dreamscape",
            subtitle: "Honeyed daylight, soft edges and restrained 35mm grain",
            lutFile: "luts/colorslide/kodak_ektachrome_100_vs.cube", lutName: "Kodak Ektachrome 100 VS",
            accent: 0xB8A969, icon: "sun.haze.fill", visual: .dreamColor, audio: .intimateStereo
        ),

        // MARK: - 1980s world cinema
        catalogPreset(
            id: "1980s_landscape_mist", era: .d1980s, badge: .artHouse,
            title: "Landscape in the Mist (1988)", reference: "Theo Angelopoulos • Greek road-movie fable",
            subtitle: "Cool fog, faded color and spacious, quiet location sound",
            lutFile: "luts/colorslide/fuji_provia_100f.cube", lutName: "Fuji Provia 100F",
            accent: 0x879BA0, icon: "cloud.fog.fill", visual: .dreamColor, audio: .locationStereo
        ),
        catalogPreset(
            id: "1980s_city_sadness", era: .d1980s, badge: .artHouse,
            title: "A City of Sadness (1989)", reference: "Hou Hsiao-hsien • New Taiwan Cinema",
            subtitle: "Muted period color, patient 35mm texture and restrained stereo width",
            lutFile: "luts/negative_color/kodak_portra_400_nc.cube", lutName: "Kodak Portra 400 NC",
            accent: 0xA87961, icon: "building.2", visual: .warmNegative, audio: .intimateStereo
        ),

        // MARK: - 1990s world cinema
        catalogPreset(
            id: "1990s_cure", era: .d1990s, badge: .cult,
            title: "Cure (1997)", reference: "Kiyoshi Kurosawa • Japanese psychological horror",
            subtitle: "Muted urban color, hard fluorescent shadows and low-key cinema stereo",
            lutFile: "luts/fujixtransiii/fuji_xtrans_iii_classic_chrome.cube", lutName: "Fuji Classic Chrome",
            accent: 0x84968E, icon: "drop.fill", visual: .coldThriller, audio: .cinemaDark
        ),
        catalogPreset(
            id: "1990s_wind_will_carry_us", era: .d1990s, badge: .artHouse,
            title: "The Wind Will Carry Us (1999)", reference: "Abbas Kiarostami • Iranian village poetry",
            subtitle: "Dusty natural color, gentle grain and open countryside ambience",
            lutFile: "luts/negative_color/kodak_portra_400_nc.cube", lutName: "Kodak Portra 400 NC",
            accent: 0xB39A6A, icon: "wind", visual: .dreamColor, audio: .locationStereo
        ),

        // MARK: - 2000s world cinema
        catalogPreset(
            id: "2000s_tropical_malady", era: .d2000s, badge: .artHouse,
            title: "Tropical Malady (2004)", reference: "Apichatpong Weerasethakul • Thai jungle reverie",
            subtitle: "Dense forest greens, soft night color and wide, humid location ambience",
            lutFile: "luts/colorslide/fuji_superia_200_xpro.cube", lutName: "Fuji Superia 200 X-Pro",
            accent: 0x628D62, icon: "leaf.fill", visual: .nightColor, audio: .locationStereo
        ),
        catalogPreset(
            id: "2000s_four_months", era: .d2000s, badge: .artHouse,
            title: "4 Months, 3 Weeks and 2 Days (2007)", reference: "Cristian Mungiu • Romanian New Wave realism",
            subtitle: "Cool desaturated interiors, long-take grain and close, unadorned sound",
            lutFile: "luts/fujixtransiii/fuji_xtrans_iii_classic_chrome.cube", lutName: "Fuji Classic Chrome",
            accent: 0x8E9A91, icon: "clock.fill", visual: .minimalModern, audio: .locationStereo
        ),

        // MARK: - 2010s world cinema
        catalogPreset(
            id: "2010s_embrace_serpent", era: .d2010s, badge: .artHouse,
            title: "Embrace of the Serpent (2015)", reference: "Ciro Guerra • Amazonian memory in monochrome",
            subtitle: "Deep silver blacks, wet foliage texture and expansive river ambience",
            lutFile: "luts/bw/ilford_delta_3200.cube", lutName: "Ilford Delta 3200",
            accent: 0x81958E, icon: "water.waves", visual: .gothicMono, audio: .locationStereo
        ),
        catalogPreset(
            id: "2010s_wailing", era: .d2010s, badge: .cult,
            title: "The Wailing (2016)", reference: "Na Hong-jin • South Korean folk-horror",
            subtitle: "Rainy village greens, stormy contrast and ominous full-range stereo",
            lutFile: "luts/negative_new/kodak_portra_800_hc.cube", lutName: "Kodak Portra 800 HC",
            accent: 0x7C9468, icon: "cloud.bolt.rain.fill", visual: .grittyColor, audio: .cinemaDark
        ),

        // MARK: - 2020s world cinema
        catalogPreset(
            id: "2020s_eo", era: .d2020s, badge: .artHouse,
            title: "EO (2022)", reference: "Jerzy Skolimowski • Polish-Italian sensory road film",
            subtitle: "Luminous 4:3 color, bold shifts in hue and vivid location ambience",
            lutFile: "luts/colorslide/fuji_velvia_50.cube", lutName: "Fuji Velvia 50",
            accent: 0xC17865, icon: "pawprint.fill", visual: .painterlyColor, audio: .locationStereo
        ),
        catalogPreset(
            id: "2020s_faya_dayi", era: .d2020s, badge: .artHouse,
            title: "Faya Dayi (2021)", reference: "Jessica Beshir • Ethiopian highlands and khat ritual",
            subtitle: "Low-light documentary color, soft grain and immersive rural ambience",
            lutFile: "luts/negative_color/kodak_portra_400_nc.cube", lutName: "Kodak Portra 400 NC",
            accent: 0x78966D, icon: "moon.stars.fill", visual: .nightColor, audio: .locationStereo
        )
    ]

    private static func catalogPreset(
        id: String,
        era: DecadeEra,
        badge: PresetBadge,
        title: String,
        reference: String,
        subtitle: String,
        lutFile: String,
        lutName: String,
        accent: UInt32,
        icon: String,
        visual: CatalogVisualStyle,
        audio: CatalogAudioStyle,
        aspectRatio: AspectRatioOption? = nil,
        variableAspect: VariableAspectSettings? = nil,
        frameRate: FrameRateOption? = nil
    ) -> DecadePreset {
        var settings = visual.settings
        settings.audio = audio.profile
        if let aspectRatio {
            settings.aspectRatio = aspectRatio
        }
        if let variableAspect {
            settings.variableAspect = variableAspect
        }
        if let frameRate {
            settings.frameRate = frameRate
        }
        return DecadePreset(
            id: id,
            era: era,
            badge: badge,
            title: title,
            reference: reference,
            subtitle: subtitle,
            defaultLUTFile: lutFile,
            defaultLUTName: lutName,
            accentHex: accent,
            iconName: icon,
            videoSummary: "\(lutName) • \(settings.frameRate.rawValue) • \(settings.aspectSummaryLabel) • \(visual.summary)",
            audioSummary: audio.profile.summary,
            settings: settings
        )
    }
}

private enum CatalogVisualStyle {
    case silentSilver, silentPortrait, gothicMono, noirMono, streetNoir, deepFocusMono, avantMono
    case threeStripColor, pastoralColor, studioColor, periodColor, warmNegative
    case coldThriller, brightColor, grittyNoir, neonPrint, grittyColor, softModern
    case nightColor, desertVivid, modernNoir, largeFormat, expressionistColor
    case handTinted, dreamMono, painterlyColor, baroqueColor, psychedelicColor
    case industrialMono, loFiVideo, minimalModern, dreamColor
    case vistaVisionCrisp, brutalistVista, sinners65mm, rawDigitalWide

    var summary: String {
        switch self {
        case .silentSilver: return "Nitrate Silver"
        case .silentPortrait: return "Soft Silent Portrait"
        case .gothicMono: return "Gothic Shadow Grain"
        case .noirMono: return "Studio Noir"
        case .streetNoir: return "Street Noir Grain"
        case .deepFocusMono: return "Deep Focus B&W"
        case .avantMono: return "Fine Silver Minimalism"
        case .threeStripColor: return "Three-Strip Color"
        case .pastoralColor: return "Pastoral Soft Color"
        case .studioColor: return "Polished Studio Color"
        case .periodColor: return "Warm Period Color"
        case .warmNegative: return "Warm 35mm Negative"
        case .coldThriller: return "Cold Thriller Slate"
        case .brightColor: return "Bright 80s Color"
        case .grittyNoir: return "Gritty Neo-Noir"
        case .neonPrint: return "Neon Print & Halation"
        case .grittyColor: return "Documentary Print Grain"
        case .softModern: return "Soft Modern 35mm"
        case .nightColor: return "Saturated Night Color"
        case .desertVivid: return "Desert Widescreen"
        case .modernNoir: return "Modern Rainy Noir"
        case .largeFormat: return "Large-Format Epic"
        case .expressionistColor: return "Expressionist Color"
        case .handTinted: return "Tinted Silent Color"
        case .dreamMono: return "Dreamlike Silver"
        case .painterlyColor: return "Painterly Color"
        case .baroqueColor: return "Baroque Color & Shadow"
        case .psychedelicColor: return "Psychedelic Print"
        case .industrialMono: return "Industrial Silver Grit"
        case .loFiVideo: return "Lo-Fi Video Texture"
        case .minimalModern: return "Cool Minimal 35mm"
        case .dreamColor: return "Dreamy Color Negative"
        case .vistaVisionCrisp: return "8-Perf VistaVision"
        case .brutalistVista: return "Archival VistaVision"
        case .sinners65mm: return "65mm / IMAX Print"
        case .rawDigitalWide: return "Raw Anamorphic Digital"
        }
    }

    var settings: ProcessingSettings {
        switch self {
        case .silentSilver:
            return ProcessingSettings(lutIntensity: 0.96, filmGrain: 0.72, grainSize: 2.5, colorGrain: false, vignette: 0.58, softness: 0.12, sepiaWarmth: 0.06, contrastBoost: 0.22, saturationAdjust: 0, aspectRatio: .academy4x3, frameRate: .fps18)
        case .silentPortrait:
            return ProcessingSettings(lutIntensity: 0.92, filmGrain: 0.61, grainSize: 2.1, colorGrain: false, vignette: 0.38, softness: 0.22, sepiaWarmth: 0.08, contrastBoost: 0.12, saturationAdjust: 0, aspectRatio: .academy4x3, frameRate: .fps18)
        case .gothicMono:
            return ProcessingSettings(lutIntensity: 0.96, filmGrain: 0.78, grainSize: 2.6, colorGrain: false, vignette: 0.68, softness: 0.14, sepiaWarmth: 0.04, contrastBoost: 0.28, saturationAdjust: 0, aspectRatio: .academy4x3, frameRate: .fps24)
        case .noirMono:
            return ProcessingSettings(lutIntensity: 0.96, filmGrain: 0.52, grainSize: 1.9, colorGrain: false, vignette: 0.46, softness: 0.08, sepiaWarmth: 0.02, contrastBoost: 0.24, saturationAdjust: 0, aspectRatio: .academy4x3, frameRate: .fps24)
        case .streetNoir:
            return ProcessingSettings(lutIntensity: 0.94, filmGrain: 0.64, grainSize: 2.2, colorGrain: false, vignette: 0.55, softness: 0.10, contrastBoost: 0.26, saturationAdjust: 0, aspectRatio: .academy4x3, frameRate: .fps24)
        case .deepFocusMono:
            return ProcessingSettings(lutIntensity: 0.94, filmGrain: 0.38, grainSize: 1.5, colorGrain: false, vignette: 0.20, softness: 0.03, contrastBoost: 0.24, saturationAdjust: 0, aspectRatio: .academy4x3, frameRate: .fps24)
        case .avantMono:
            return ProcessingSettings(lutIntensity: 0.92, filmGrain: 0.46, grainSize: 1.6, colorGrain: false, vignette: 0.22, softness: 0.06, contrastBoost: 0.16, saturationAdjust: 0, aspectRatio: .academy4x3, frameRate: .fps24)
        case .threeStripColor:
            return ProcessingSettings(lutIntensity: 0.88, filmGrain: 0.32, grainSize: 1.5, colorGrain: true, vignette: 0.12, softness: 0.10, contrastBoost: 0.12, saturationAdjust: 1.34, aspectRatio: .academy4x3, frameRate: .fps24)
        case .pastoralColor:
            return ProcessingSettings(lutIntensity: 0.86, filmGrain: 0.28, grainSize: 1.4, colorGrain: true, vignette: 0.12, softness: 0.18, sepiaWarmth: 0.06, contrastBoost: 0.04, saturationAdjust: 1.12, aspectRatio: .academy4x3, frameRate: .fps24)
        case .studioColor:
            return ProcessingSettings(lutIntensity: 0.88, filmGrain: 0.30, grainSize: 1.4, colorGrain: true, vignette: 0.12, softness: 0.08, contrastBoost: 0.12, saturationAdjust: 1.20, aspectRatio: .academy4x3, frameRate: .fps24)
        case .periodColor:
            return ProcessingSettings(lutIntensity: 0.90, filmGrain: 0.38, grainSize: 1.7, colorGrain: true, vignette: 0.22, softness: 0.12, sepiaWarmth: 0.08, contrastBoost: 0.10, saturationAdjust: 1.12, aspectRatio: .academy4x3, frameRate: .fps24)
        case .warmNegative:
            return ProcessingSettings(lutIntensity: 0.86, filmGrain: 0.34, grainSize: 1.5, colorGrain: true, vignette: 0.18, softness: 0.06, sepiaWarmth: 0.08, contrastBoost: 0.06, saturationAdjust: 1.04, aspectRatio: .widescreen16x9, frameRate: .fps24)
        case .coldThriller:
            return ProcessingSettings(lutIntensity: 0.88, filmGrain: 0.34, grainSize: 1.5, colorGrain: true, vignette: 0.24, softness: 0.08, chromaticShift: 0.04, contrastBoost: 0.18, saturationAdjust: 0.82, aspectRatio: .widescreen16x9, frameRate: .fps24)
        case .brightColor:
            return ProcessingSettings(lutIntensity: 0.86, filmGrain: 0.26, grainSize: 1.3, colorGrain: true, vignette: 0.10, softness: 0.05, contrastBoost: 0.10, saturationAdjust: 1.30, aspectRatio: .widescreen16x9, frameRate: .fps24)
        case .grittyNoir:
            return ProcessingSettings(lutIntensity: 0.92, filmGrain: 0.58, grainSize: 2.0, colorGrain: true, vignette: 0.44, softness: 0.08, contrastBoost: 0.22, saturationAdjust: 0.72, aspectRatio: .anamorphic239, frameRate: .fps24)
        case .neonPrint:
            return ProcessingSettings(lutIntensity: 0.90, filmGrain: 0.42, grainSize: 1.7, colorGrain: true, vignette: 0.28, softness: 0.12, chromaticShift: 0.16, contrastBoost: 0.14, saturationAdjust: 1.22, aspectRatio: .anamorphic239, frameRate: .fps24)
        case .grittyColor:
            return ProcessingSettings(lutIntensity: 0.86, filmGrain: 0.50, grainSize: 2.1, colorGrain: true, vignette: 0.26, softness: 0.05, contrastBoost: 0.16, saturationAdjust: 0.88, aspectRatio: .widescreen16x9, frameRate: .fps24)
        case .softModern:
            return ProcessingSettings(lutIntensity: 0.84, filmGrain: 0.28, grainSize: 1.4, colorGrain: true, vignette: 0.14, softness: 0.16, sepiaWarmth: 0.04, contrastBoost: 0.02, saturationAdjust: 1.02, aspectRatio: .widescreen16x9, frameRate: .fps24)
        case .nightColor:
            return ProcessingSettings(lutIntensity: 0.88, filmGrain: 0.30, grainSize: 1.5, colorGrain: true, vignette: 0.20, softness: 0.10, contrastBoost: 0.10, saturationAdjust: 1.20, aspectRatio: .widescreen16x9, frameRate: .fps24)
        case .desertVivid:
            return ProcessingSettings(lutIntensity: 0.88, filmGrain: 0.34, grainSize: 1.5, colorGrain: true, vignette: 0.16, softness: 0.04, contrastBoost: 0.24, saturationAdjust: 1.34, aspectRatio: .anamorphic239, frameRate: .fps24)
        case .modernNoir:
            return ProcessingSettings(lutIntensity: 0.88, filmGrain: 0.34, grainSize: 1.5, colorGrain: true, vignette: 0.34, softness: 0.12, chromaticShift: 0.06, contrastBoost: 0.18, saturationAdjust: 0.78, aspectRatio: .anamorphic239, frameRate: .fps24)
        case .largeFormat:
            return ProcessingSettings(lutIntensity: 0.88, filmGrain: 0.26, grainSize: 1.3, colorGrain: true, vignette: 0.10, softness: 0.06, contrastBoost: 0.14, saturationAdjust: 1.06, aspectRatio: .anamorphic239, frameRate: .fps24)
        case .expressionistColor:
            return ProcessingSettings(lutIntensity: 0.90, filmGrain: 0.34, grainSize: 1.6, colorGrain: true, vignette: 0.22, softness: 0.10, chromaticShift: 0.08, contrastBoost: 0.16, saturationAdjust: 1.28, aspectRatio: .widescreen16x9, frameRate: .fps24)
        case .handTinted:
            return ProcessingSettings(lutIntensity: 0.88, filmGrain: 0.52, grainSize: 2.0, colorGrain: true, vignette: 0.34, softness: 0.18, sepiaWarmth: 0.10, contrastBoost: 0.10, saturationAdjust: 1.18, aspectRatio: .academy4x3, frameRate: .fps18)
        case .dreamMono:
            return ProcessingSettings(lutIntensity: 0.92, filmGrain: 0.42, grainSize: 1.8, colorGrain: false, vignette: 0.24, softness: 0.20, sepiaWarmth: 0.02, contrastBoost: 0.12, saturationAdjust: 0, aspectRatio: .academy4x3, frameRate: .fps24)
        case .painterlyColor:
            return ProcessingSettings(lutIntensity: 0.86, filmGrain: 0.30, grainSize: 1.5, colorGrain: true, vignette: 0.14, softness: 0.16, sepiaWarmth: 0.04, contrastBoost: 0.08, saturationAdjust: 1.16, aspectRatio: .academy4x3, frameRate: .fps24)
        case .baroqueColor:
            return ProcessingSettings(lutIntensity: 0.90, filmGrain: 0.40, grainSize: 1.7, colorGrain: true, vignette: 0.26, softness: 0.12, sepiaWarmth: 0.04, contrastBoost: 0.18, saturationAdjust: 1.24, aspectRatio: .widescreen16x9, frameRate: .fps24)
        case .psychedelicColor:
            return ProcessingSettings(lutIntensity: 0.90, filmGrain: 0.38, grainSize: 1.7, colorGrain: true, vignette: 0.20, softness: 0.08, chromaticShift: 0.14, contrastBoost: 0.16, saturationAdjust: 1.38, aspectRatio: .anamorphic239, frameRate: .fps24)
        case .industrialMono:
            return ProcessingSettings(lutIntensity: 0.96, filmGrain: 0.70, grainSize: 2.6, colorGrain: false, vignette: 0.30, softness: 0, chromaticShift: 0.18, scanlines: 0.16, contrastBoost: 0.26, saturationAdjust: 0, aspectRatio: .widescreen16x9, frameRate: .fps24)
        case .loFiVideo:
            return ProcessingSettings(lutIntensity: 0.84, filmGrain: 0.62, grainSize: 2.4, colorGrain: true, vignette: 0.30, softness: 0.10, chromaticShift: 0.24, scanlines: 0.24, contrastBoost: 0.10, saturationAdjust: 0.90, aspectRatio: .academy4x3, frameRate: .fps30)
        case .minimalModern:
            return ProcessingSettings(lutIntensity: 0.82, filmGrain: 0.20, grainSize: 1.2, colorGrain: true, vignette: 0.12, softness: 0.10, contrastBoost: 0.04, saturationAdjust: 0.82, aspectRatio: .widescreen16x9, frameRate: .fps24)
        case .dreamColor:
            return ProcessingSettings(lutIntensity: 0.86, filmGrain: 0.30, grainSize: 1.5, colorGrain: true, vignette: 0.18, softness: 0.18, sepiaWarmth: 0.04, contrastBoost: 0.04, saturationAdjust: 1.10, aspectRatio: .widescreen16x9, frameRate: .fps24)
        case .vistaVisionCrisp:
            return ProcessingSettings(lutIntensity: 0.88, filmGrain: 0.22, grainSize: 1.15, colorGrain: true, vignette: 0.14, softness: 0.05, contrastBoost: 0.12, saturationAdjust: 1.08, aspectRatio: .vistaVision150, frameRate: .fps24)
        case .brutalistVista:
            return ProcessingSettings(lutIntensity: 0.90, filmGrain: 0.36, grainSize: 1.35, colorGrain: true, vignette: 0.24, softness: 0.08, sepiaWarmth: 0.08, contrastBoost: 0.16, saturationAdjust: 0.90, aspectRatio: .euro166, frameRate: .fps24)
        case .sinners65mm:
            return ProcessingSettings(lutIntensity: 0.92, filmGrain: 0.30, grainSize: 1.25, colorGrain: true, vignette: 0.26, softness: 0.12, sepiaWarmth: 0.10, contrastBoost: 0.18, saturationAdjust: 1.14, aspectRatio: .ultraPanavision276, frameRate: .fps24)
        case .rawDigitalWide:
            return ProcessingSettings(lutIntensity: 0.86, filmGrain: 0.44, grainSize: 1.9, colorGrain: true, vignette: 0.20, softness: 0.02, chromaticShift: 0.16, contrastBoost: 0.22, saturationAdjust: 0.86, aspectRatio: .ultraPanavision276, frameRate: .fps24)
        }
    }
}

private enum CatalogAudioStyle {
    case shellacMono, opticalMono, agedOptical, theatricalMono, intimateMono
    case theatricalStereo, warmStereo, broadcastStereo, tapeStereo, cinemaDark
    case locationStereo, intimateStereo, wideAction

    var profile: AudioProfile {
        switch self {
        case .shellacMono:
            return AudioProfile(enabled: true, highpassHz: 280, lowpassHz: 3400, forceMono: true, stereoWidth: 0, tapeHissLevel: 0.014, vinylCrackleLevel: 0.026, wowFlutterDepth: 0.38, warmthCompression: 0.82, summary: "Shellac Mono • narrow band • crackle")
        case .opticalMono:
            return AudioProfile(enabled: true, highpassHz: 120, lowpassHz: 7200, forceMono: true, stereoWidth: 0, tapeHissLevel: 0.009, vinylCrackleLevel: 0.008, wowFlutterDepth: 0.16, warmthCompression: 0.62, summary: "Optical Mono • soft hiss")
        case .agedOptical:
            return AudioProfile(enabled: true, highpassHz: 180, lowpassHz: 5800, forceMono: true, stereoWidth: 0, tapeHissLevel: 0.012, vinylCrackleLevel: 0.014, wowFlutterDepth: 0.24, warmthCompression: 0.72, summary: "Aged Optical Mono • flutter")
        case .theatricalMono:
            return AudioProfile(enabled: true, highpassHz: 70, lowpassHz: 9000, forceMono: true, stereoWidth: 0, tapeHissLevel: 0.004, vinylCrackleLevel: 0.002, wowFlutterDepth: 0.04, warmthCompression: 0.42, summary: "Theater Mono • gentle print noise")
        case .intimateMono:
            return AudioProfile(enabled: true, highpassHz: 55, lowpassHz: 11500, forceMono: true, stereoWidth: 0, tapeHissLevel: 0.002, vinylCrackleLevel: 0, wowFlutterDepth: 0.02, warmthCompression: 0.30, summary: "Intimate Mono • open midrange")
        case .theatricalStereo:
            return AudioProfile(enabled: true, highpassHz: 45, lowpassHz: 16000, forceMono: false, stereoWidth: 0.88, tapeHissLevel: 0.002, vinylCrackleLevel: 0, wowFlutterDepth: 0.01, warmthCompression: 0.34, summary: "Theatrical Stereo • warm print")
        case .warmStereo:
            return AudioProfile(enabled: true, highpassHz: 45, lowpassHz: 15500, forceMono: false, stereoWidth: 0.84, tapeHissLevel: 0.004, vinylCrackleLevel: 0, wowFlutterDepth: 0.02, warmthCompression: 0.44, summary: "Warm Stereo • soft tape texture")
        case .broadcastStereo:
            return AudioProfile(enabled: true, highpassHz: 80, lowpassHz: 14500, forceMono: false, stereoWidth: 0.78, tapeHissLevel: 0.003, vinylCrackleLevel: 0, wowFlutterDepth: 0, warmthCompression: 0.58, summary: "Broadcast Stereo • firm compression")
        case .tapeStereo:
            return AudioProfile(enabled: true, highpassHz: 100, lowpassHz: 12800, forceMono: false, stereoWidth: 0.72, tapeHissLevel: 0.010, vinylCrackleLevel: 0.001, wowFlutterDepth: 0.08, warmthCompression: 0.48, summary: "Analog Stereo • tape hiss & flutter")
        case .cinemaDark:
            return AudioProfile(enabled: true, highpassHz: 38, lowpassHz: 15000, forceMono: false, stereoWidth: 0.92, tapeHissLevel: 0.001, vinylCrackleLevel: 0, wowFlutterDepth: 0, warmthCompression: 0.52, summary: "Dark Cinema Stereo • dense dynamics")
        case .locationStereo:
            return AudioProfile(enabled: true, highpassHz: 45, lowpassHz: 17000, forceMono: false, stereoWidth: 0.96, tapeHissLevel: 0.004, vinylCrackleLevel: 0, wowFlutterDepth: 0, warmthCompression: 0.38, summary: "Location Stereo • open ambience")
        case .intimateStereo:
            return AudioProfile(enabled: true, highpassHz: 40, lowpassHz: 17500, forceMono: false, stereoWidth: 0.82, tapeHissLevel: 0.001, vinylCrackleLevel: 0, wowFlutterDepth: 0, warmthCompression: 0.30, summary: "Intimate Stereo • soft room tone")
        case .wideAction:
            return AudioProfile(enabled: true, highpassHz: 32, lowpassHz: 18500, forceMono: false, stereoWidth: 1, tapeHissLevel: 0.001, vinylCrackleLevel: 0, wowFlutterDepth: 0, warmthCompression: 0.44, summary: "Wide Cinema Stereo • punchy dynamics")
        }
    }
}
