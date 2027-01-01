<img src="assets/icon.svg" width="64" height="64" alt="">

# FilmTriangle

A native macOS SwiftUI **Liquid Glass** film-grading and decade-emulation app powered by **FFmpeg** and the [YahiaAngelo/Film-Luts](https://github.com/YahiaAngelo/Film-Luts) 296-stock `.cube` LUT collection.

## Features
- **Native macOS 26+ Liquid Glass UI** (`GlassEffectContainer`, `.glassEffect`, `.buttonStyle(.glass)` / `.glassProminent`) with a live interactive Before/After split-wipe preview.
- **152 Decade Film & TV Looks (Video + Audio)** — covers every decade from the 1920s through the 2020s, combining iconic popular films, format-pushing showcases (*Bugonia*, *Digger*, *The Brutalist*, *Sinners*, *28 Years Later*, *Project Hail Mary*, *Oppenheimer*, *Interstellar*, *The Grand Budapest Hotel*, *Mommy*), and international/cult deep cuts. Each preset pairs a bundled `.cube` LUT with grain and texture, authentic aspect ratio, frame rate, and an era-inspired audio profile.
- **15 Cinema Aspect Ratios + Variable Aspect Ratio (IMAX)** — supports `1:1`, `1.19:1` Movietone, `4:3`, `1.37:1` Academy, `1.43:1` IMAX 70mm, `1.50:1` VistaVision (3:2), `1.66:1` European Flat, `16:9`, `1.85:1` Flat, `1.90:1` Digital IMAX, `2.00:1` Univisium, `2.20:1` 5-perf 70mm, `2.39:1` CinemaScope, and `2.76:1` Ultra Panavision 70, plus dynamic **Variable Aspect Ratio** transitions (`Smooth Curtain` or `Hard Cut`) for vertical IMAX open-matte and horizontal frame expansion.
- **Full 296-LUT Browser** from `YahiaAngelo/Film-Luts` with search, category filters, cached thumbnails, automatic on-demand download, one-click offline caching, and custom `.cube` LUT import.
- **5-Second A/V Clip Preview** to see motion and hear the decade sound before exporting.
- **Hardware-Accelerated Export** via FFmpeg (`H.264 VideoToolbox`, `x264`, `HEVC VideoToolbox`, `Apple ProRes 422`) with live progress and cancellation.

## Requirements
- macOS 26+
- `ffmpeg` and `ffprobe` (e.g. `brew install ffmpeg`)

## Run & Build
```bash
# Open the packaged native app bundle
open build/FilmTriangle.app

# Or run directly via SwiftPM
swift run

# Rebuild the release .app bundle
./scripts/build_app.sh
```

## License
FilmTriangle is released under the [MIT License](LICENSE). Third-party LUT attributions and dependency notices are in [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md).
