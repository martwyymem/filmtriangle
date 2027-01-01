import Foundation

struct FFmpegFilterGraph: Sendable {
    let filterComplex: String
    let videoMap: String
    let audioMap: String?
}

enum FFmpegFilterBuilder {
    /// Escapes a filesystem path for use inside an FFmpeg filter argument (`lut3d=file='...'`).
    static func escapeFilterPath(_ path: String) -> String {
        path
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: ":", with: "\\:")
            .replacingOccurrences(of: "'", with: "\\'")
            .replacingOccurrences(of: "[", with: "\\[")
            .replacingOccurrences(of: "]", with: "\\]")
    }

    /// Builds a complete `-filter_complex` graph for both video and (optional) audio processing.
    static func buildGraph(
        settings: ProcessingSettings,
        lutURL: URL?,
        hasAudio: Bool,
        isSingleFramePreview: Bool,
        maxPreviewWidth: Int? = nil,
        previewTimestamp: Double = 0,
        isPreviewClip: Bool = false
    ) -> FFmpegFilterGraph {
        var chains: [String] = []
        var currentVideoLabel = "[0:v]"

        let activeVariablePair: (base: Double, expanded: Double)? = {
            guard settings.variableAspect.enabled,
                  let base = settings.aspectRatio.numericRatio,
                  let expanded = settings.variableAspect.expandedRatio.numericRatio,
                  abs(base - expanded) > 0.01 else {
                return nil
            }
            return (base, expanded)
        }()

        // 1. Optional preview downscale (clamps longest edge for both landscape & vertical video) + Aspect Ratio crop
        var preFilters: [String] = []
        if let maxEdge = maxPreviewWidth {
            preFilters.append("scale='if(gte(iw,ih),min(\(maxEdge),iw),-2)':'if(gte(iw,ih),-2,min(\(maxEdge),ih))'")
        }
        // When variable aspect ratio is enabled, crop the container frame to the expanded target ratio
        // so the frame can dynamically open up to it from the masked base ratio.
        let containerRatio = activeVariablePair?.expanded ?? settings.aspectRatio.numericRatio
        if let targetRatio = containerRatio {
            let ratioStr = String(format: "%.5f", targetRatio)
            // Center-crop to target aspect ratio without stretching
            preFilters.append(
                "crop=w='if(gt(iw/ih,\(ratioStr)),trunc(ih*\(ratioStr)/2)*2,trunc(iw/2)*2)':h='if(gt(iw/ih,\(ratioStr)),trunc(ih/2)*2,trunc(iw/\(ratioStr)/2)*2)'"
            )
        }
        if !preFilters.isEmpty {
            chains.append("\(currentVideoLabel)\(preFilters.joined(separator: ","))[vpre]")
            currentVideoLabel = "[vpre]"
        }

        // 2. 3D LUT with intensity blending
        if let lutURL, settings.lutIntensity > 0.005 {
            let escapedPath = escapeFilterPath(lutURL.path)
            if settings.lutIntensity >= 0.99 {
                chains.append("\(currentVideoLabel)lut3d=file='\(escapedPath)'[vlut]")
                currentVideoLabel = "[vlut]"
            } else {
                let opacity = String(format: "%.3f", settings.lutIntensity)
                chains.append("\(currentVideoLabel)format=gbrp,split=2[vorig][vlutin]")
                chains.append("[vlutin]lut3d=file='\(escapedPath)'[vlutout]")
                chains.append("[vlutout][vorig]blend=all_mode=normal:all_opacity=\(opacity)[vlut]")
                currentVideoLabel = "[vlut]"
            }
        }

        // 3. Stylistic film / decade video filters
        var postFilters: [String] = []

        // Sepia warmth tint (blended smoothly)
        if settings.sepiaWarmth > 0.01 {
            let w = min(max(settings.sepiaWarmth, 0), 1)
            let inv = 1.0 - w
            let rr = inv + w * 0.393
            let rg = w * 0.769
            let rb = w * 0.189
            let gr = w * 0.349
            let gg = inv + w * 0.686
            let gb = w * 0.168
            let br = w * 0.272
            let bg = w * 0.534
            let bb = inv + w * 0.131
            postFilters.append(
                String(
                    format: "colorchannelmixer=%.3f:%.3f:%.3f:0:%.3f:%.3f:%.3f:0:%.3f:%.3f:%.3f",
                    rr, rg, rb, gr, gg, gb, br, bg, bb
                )
            )
        }

        // Contrast & Saturation
        if abs(settings.contrastBoost) > 0.005 || abs(settings.saturationAdjust - 1.0) > 0.005 {
            let contrast = String(format: "%.3f", 1.0 + settings.contrastBoost)
            let sat = String(format: "%.3f", max(0.0, settings.saturationAdjust))
            postFilters.append("eq=contrast=\(contrast):saturation=\(sat)")
        }

        // Softness / Halation
        if settings.softness > 0.01 {
            let sigma = String(format: "%.2f", settings.softness * 2.2)
            postFilters.append("gblur=sigma=\(sigma)")
        }

        // Chromatic aberration / VHS chroma bleed
        if settings.chromaticShift > 0.01 {
            let shift = max(1, Int((settings.chromaticShift * 7.0).rounded()))
            postFilters.append("format=rgba,rgbashift=rh=\(shift):bh=-\(shift)")
        }

        // Subtle CRT / VHS scanlines
        if settings.scanlines > 0.01 {
            let alpha = String(format: "%.2f", min(0.45, settings.scanlines * 0.38))
            postFilters.append("drawgrid=w=0:h=4:t=1:c=black@\(alpha)")
        }

        if !postFilters.isEmpty {
            chains.append("\(currentVideoLabel)\(postFilters.joined(separator: ","))[vstyl]")
            currentVideoLabel = "[vstyl]"
        }

        // 4. Authentic Multi-Scale Celluloid Film Grain (clumped silver-halide / dye-cloud overlay)
        if settings.filmGrain > 0.01 {
            let gSize = min(max(settings.grainSize, 1.0), 3.2)
            let sizeStr = String(format: "%.2f", gSize)
            let lumaNoise = max(14, Int((24.0 + settings.filmGrain * 56.0).rounded()))
            let chromaNoise = settings.colorGrain ? max(6, Int((settings.filmGrain * 26.0).rounded())) : 0
            let opacity = String(format: "%.3f", min(0.92, 0.16 + settings.filmGrain * 0.72))

            let noiseFilter = chromaNoise > 0
                ? "noise=c0s=\(lumaNoise):c0f=t+u:c1s=\(chromaNoise):c1f=t+u:c2s=\(chromaNoise):c2f=t+u"
                : "noise=c0s=\(lumaNoise):c0f=t+u"

            chains.append("\(currentVideoLabel)format=yuv420p,split=2[vgbase][vgsrc]")
            if gSize > 1.08 {
                chains.append("[vgsrc]lutyuv=y=128:u=128:v=128,scale=max(16\\,trunc(iw/\(sizeStr)/2)*2):max(16\\,trunc(ih/\(sizeStr)/2)*2),\(noiseFilter)[vglow]")
                chains.append("[vglow][vgbase]scale2ref=flags=bilinear[vgup][vgref]")
                chains.append("[vgref][vgup]blend=all_mode=overlay:all_opacity=\(opacity)[vgrain]")
            } else {
                chains.append("[vgsrc]lutyuv=y=128:u=128:v=128,\(noiseFilter)[vgup]")
                chains.append("[vgbase][vgup]blend=all_mode=overlay:all_opacity=\(opacity)[vgrain]")
            }
            currentVideoLabel = "[vgrain]"
        }

        // 5. Optical Vignette (applied to the image before pure-black cinema mattes)
        if settings.vignette > 0.01 {
            let angle = String(format: "%.3f", 0.35 + settings.vignette * 0.95)
            chains.append("\(currentVideoLabel)vignette=angle=\(angle)[vvig]")
            currentVideoLabel = "[vvig]"
        }

        // 6. Optional Variable Aspect Ratio (IMAX open-matte / dynamic cinema curtain)
        if let pair = activeVariablePair {
            let baseStr = String(format: "%.5f", pair.base)
            let isVerticalOpenMatte = pair.base > pair.expanded

            if isSingleFramePreview {
                let k = settings.variableAspect.expansionFactor(at: previewTimestamp)
                let invK = 1.0 - k
                if invK > 0.002 {
                    let invKStr = String(format: "%.4f", invK)
                    if isVerticalOpenMatte {
                        let barH = "max(0,trunc((ih-iw/\(baseStr))/2*\(invKStr)))"
                        chains.append("\(currentVideoLabel)drawbox=x=0:y=0:w=iw:h='\(barH)':c=black:t=fill,drawbox=x=0:y='ih-\(barH)':w=iw:h='\(barH)':c=black:t=fill[vvar]")
                    } else {
                        let barW = "max(0,trunc((iw-ih*\(baseStr))/2*\(invKStr)))"
                        chains.append("\(currentVideoLabel)drawbox=x=0:y=0:w='\(barW)':h=ih:c=black:t=fill,drawbox=x='iw-\(barW)':y=0:w='\(barW)':h=ih:c=black:t=fill[vvar]")
                    }
                    currentVideoLabel = "[vvar]"
                }
            } else {
                let c = isPreviewClip ? min(settings.variableAspect.cycleSeconds, 2.2) : max(1.0, settings.variableAspect.cycleSeconds)
                let cStr = String(format: "%.3f", c)
                let pStr = String(format: "%.3f", 2.0 * c)
                let kExpr: String
                switch settings.variableAspect.transitionStyle {
                case .hardCut:
                    kExpr = "gte(mod(t,\(pStr)),\(cStr))"
                case .smoothCurtain:
                    let d = min(1.2, c * 0.35)
                    let dStr = String(format: "%.3f", d)
                    let cMinusDStr = String(format: "%.3f", c - d)
                    kExpr = "min(clip((mod(t,\(pStr))-\(cMinusDStr))/\(dStr),0,1),clip((\(pStr)-mod(t,\(pStr)))/\(dStr),0,1))"
                }

                chains.append("\(currentVideoLabel)split=2[vvarin][vvarref]")
                chains.append("[vvarref]drawbox=x=0:y=0:w=iw:h=ih:c=black:t=fill,split=2[vbar1][vbar2]")
                if isVerticalOpenMatte {
                    let barH = "max(0,(H-W/\(baseStr))/2*(1-\(kExpr)))"
                    chains.append("[vvarin][vbar1]overlay=x=0:y='-(H)+\(barH)'[vvar1]")
                    chains.append("[vvar1][vbar2]overlay=x=0:y='H-\(barH)'[vvar]")
                } else {
                    let barW = "max(0,(W-H*\(baseStr))/2*(1-\(kExpr)))"
                    chains.append("[vvarin][vbar1]overlay=x='-(W)+\(barW)':y=0[vvar1]")
                    chains.append("[vvar1][vbar2]overlay=x='W-\(barW)':y=0[vvar]")
                }
                currentVideoLabel = "[vvar]"
            }
        }

        // 7. Finalizing filters: Frame Rate, even dimensions & pixel format
        var finalFilters: [String] = []
        if !isSingleFramePreview, let fps = settings.frameRate.value {
            finalFilters.append("fps=\(fps)")
        }

        let pixelFormat = (!isSingleFramePreview && settings.codec == .proRes422) ? "yuv422p10le" : "yuv420p"
        finalFilters.append("scale=trunc(iw/2)*2:trunc(ih/2)*2")
        finalFilters.append("format=\(pixelFormat)")

        chains.append("\(currentVideoLabel)\(finalFilters.joined(separator: ","))[vout]")

        // 4. Audio Decade Emulation Graph
        var audioMap: String? = nil
        if hasAudio && !isSingleFramePreview {
            if settings.audio.enabled {
                let audio = settings.audio
                var aFilters: [String] = []

                if audio.highpassHz > 25 {
                    aFilters.append(String(format: "highpass=f=%.0f", audio.highpassHz))
                }
                if audio.lowpassHz < 19500 {
                    aFilters.append(String(format: "lowpass=f=%.0f", audio.lowpassHz))
                }

                if audio.forceMono {
                    aFilters.append("pan=mono|c0=0.5*c0+0.5*c1")
                } else if audio.stereoWidth < 0.98 {
                    let slev = String(format: "%.2f", max(0.05, audio.stereoWidth))
                    aFilters.append("stereotools=mlev=1:slev=\(slev)")
                }

                if audio.wowFlutterDepth > 0.02 {
                    let depth = String(format: "%.3f", min(0.45, audio.wowFlutterDepth * 0.35))
                    aFilters.append("vibrato=f=3.1:d=\(depth)")
                }

                if audio.warmthCompression > 0.05 {
                    let ratio = String(format: "%.1f", 1.5 + audio.warmthCompression * 4.5)
                    let makeup = String(format: "%.1f", 1.0 + audio.warmthCompression * 2.5)
                    aFilters.append("acompressor=threshold=-20dB:ratio=\(ratio):attack=15:release=140:makeup=\(makeup)")
                }

                let mainAudioChain = aFilters.isEmpty ? "anull" : aFilters.joined(separator: ",")
                let needsHiss = audio.tapeHissLevel > 0.0008
                let needsCrackle = audio.vinylCrackleLevel > 0.0008

                if needsHiss || needsCrackle {
                    chains.append("[0:a]\(mainAudioChain)[amain]")
                    var mixInputs = "[amain]"
                    var inputCount = 1

                    if needsHiss {
                        let amp = String(format: "%.4f", audio.tapeHissLevel)
                        let hissLP = String(format: "%.0f", min(audio.lowpassHz, 9500))
                        chains.append("anoisesrc=color=pink:sample_rate=48000:amplitude=\(amp),highpass=f=450,lowpass=f=\(hissLP)[ahiss]")
                        mixInputs += "[ahiss]"
                        inputCount += 1
                    }

                    if needsCrackle {
                        let amp = String(format: "%.4f", audio.vinylCrackleLevel)
                        chains.append("anoisesrc=color=white:sample_rate=48000:amplitude=\(amp),highpass=f=1800,lowpass=f=6500,tremolo=f=13:d=0.92[acrackle]")
                        mixInputs += "[acrackle]"
                        inputCount += 1
                    }

                    chains.append("\(mixInputs)amix=inputs=\(inputCount):duration=first:dropout_transition=0:normalize=0,alimiter=limit=0.96[aout]")
                } else {
                    chains.append("[0:a]\(mainAudioChain),alimiter=limit=0.96[aout]")
                }
                audioMap = "[aout]"
            } else {
                audioMap = "0:a?"
            }
        }

        return FFmpegFilterGraph(
            filterComplex: chains.joined(separator: ";"),
            videoMap: "[vout]",
            audioMap: audioMap
        )
    }
}
