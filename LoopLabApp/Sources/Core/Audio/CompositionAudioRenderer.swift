import Foundation
import LoopLabCore

struct RenderedTrackAudio: Equatable, Sendable {
    let track: InstrumentTrack
    let samples: [Float]
}

struct RenderedCompositionAudio: Equatable, Sendable {
    let sampleRate: Double
    let frameCount: Int
    let duration: TimeInterval
    let tracks: [RenderedTrackAudio]
}

enum CompositionAudioRenderError: Error, Equatable {
    case invalidSampleRate
    case invalidTempo
    case invalidMeter
    case invalidDuration
}

struct CompositionAudioRenderer: Sendable {
    static let defaultSampleRate = 44_100.0
    private static let maximumDuration: TimeInterval = 60

    func render(
        _ composition: Composition,
        sampleRate: Double = Self.defaultSampleRate,
        tracks requestedTracks: Set<InstrumentTrack> = Set(InstrumentTrack.allCases)
    ) throws -> RenderedCompositionAudio {
        guard sampleRate.isFinite, (8_000...48_000).contains(sampleRate) else {
            throw CompositionAudioRenderError.invalidSampleRate
        }
        guard composition.tempoBPM.isFinite, composition.tempoBPM > 0 else {
            throw CompositionAudioRenderError.invalidTempo
        }
        guard composition.bars > 0,
              composition.meterNumerator > 0,
              composition.meterDenominator > 0 else {
            throw CompositionAudioRenderError.invalidMeter
        }

        let beatsPerBar = Double(composition.meterNumerator) * (4.0 / Double(composition.meterDenominator))
        let secondsPerBeat = 60.0 / composition.tempoBPM
        let secondsPerBar = beatsPerBar * secondsPerBeat
        let duration = Double(composition.bars) * secondsPerBar

        guard duration.isFinite,
              duration > 0,
              duration <= Self.maximumDuration else {
            throw CompositionAudioRenderError.invalidDuration
        }

        let frameCount = Int((duration * sampleRate).rounded())
        guard frameCount > 0 else {
            throw CompositionAudioRenderError.invalidDuration
        }

        let stepsPerBar = Composition.stepsPerBar
        let secondsPerStep = secondsPerBar / Double(stepsPerBar)

        var percussion = Array(repeating: Float.zero, count: requestedTracks.contains(.percussion) ? frameCount : 0)
        var bass = Array(repeating: Float.zero, count: requestedTracks.contains(.bass) ? frameCount : 0)
        var keys = Array(repeating: Float.zero, count: requestedTracks.contains(.keys) ? frameCount : 0)

        for (eventIndex, event) in composition.events.enumerated() {
            guard requestedTracks.contains(event.track),
                  (0..<composition.bars).contains(event.bar),
                  (0..<stepsPerBar).contains(event.step),
                  (0...127).contains(event.midiNote),
                  event.velocity > 0 else {
                continue
            }

            let eventTime = Double(event.bar) * secondsPerBar
                + Double(event.step) * secondsPerStep
            let startFrame = Int((eventTime * sampleRate).rounded())
            guard startFrame >= 0, startFrame < frameCount else {
                continue
            }

            let voice = resolvedVoice(for: event)
            let requestedDuration = event.track == .percussion
                ? percussionDuration(for: voice)
                : max(secondsPerStep * Double(max(event.durationSteps, 1)), 0.04)
            let durationSeconds = min(requestedDuration, secondsPerBar * 4)
            let eventFrames = max(1, Int((durationSeconds * sampleRate).rounded(.up)))
            let seed = composition.seed &+ UInt64(eventIndex + 1) &* 0x9E3779B97F4A7C15

            switch event.track {
            case .percussion:
                render(event, seed: seed, startFrame: startFrame, frameCount: eventFrames,
                       sampleRate: sampleRate, duration: durationSeconds, into: &percussion)
            case .bass:
                render(event, seed: seed, startFrame: startFrame, frameCount: eventFrames,
                       sampleRate: sampleRate, duration: durationSeconds, into: &bass)
            case .keys:
                render(event, seed: seed, startFrame: startFrame, frameCount: eventFrames,
                       sampleRate: sampleRate, duration: durationSeconds, into: &keys)
            }
        }

        applySoftLimit(to: &percussion)
        applySoftLimit(to: &bass)
        applySoftLimit(to: &keys)

        return RenderedCompositionAudio(
            sampleRate: sampleRate,
            frameCount: frameCount,
            duration: Double(frameCount) / sampleRate,
            tracks: [
                RenderedTrackAudio(track: .percussion, samples: percussion),
                RenderedTrackAudio(track: .bass, samples: bass),
                RenderedTrackAudio(track: .keys, samples: keys)
            ].filter { requestedTracks.contains($0.track) }
        )
    }

    private func resolvedVoice(for event: MusicalEvent) -> InstrumentVoice {
        if let voice = event.voice { return voice }
        if let legacyVoice = InstrumentVoice.legacyVoice(for: event.midiNote, track: event.track) {
            return legacyVoice
        }
        switch event.track {
        case .percussion: return .rim
        case .bass: return .bassFoundation
        case .keys: return .keysLead
        }
    }

    private func percussionDuration(for voice: InstrumentVoice) -> TimeInterval {
        switch voice {
        case .kick: return 0.34
        case .clap, .snare: return 0.26
        case .openHat: return 0.38
        case .shaker: return 0.17
        case .congaLow, .congaHigh: return 0.24
        case .rim: return 0.12
        case .metallicAccent: return 0.32
        default: return 0.11
        }
    }

    private func render(
        _ event: MusicalEvent,
        seed: UInt64,
        startFrame: Int,
        frameCount: Int,
        sampleRate: Double,
        duration: TimeInterval,
        into destination: inout [Float]
    ) {
        let velocity = Double(min(max(event.velocity, 0), 127)) / 127.0
        guard velocity > 0 else { return }

        for offset in 0..<frameCount {
            let time = Double(offset) / sampleRate
            let value = sample(
                for: event,
                time: time,
                duration: duration,
                seed: seed,
                sampleIndex: offset
            )
            let destinationFrame = (startFrame + offset) % destination.count
            destination[destinationFrame] += Float(value * velocity)
        }
    }

    private func sample(
        for event: MusicalEvent,
        time: Double,
        duration: TimeInterval,
        seed: UInt64,
        sampleIndex: Int
    ) -> Double {
        let voice = resolvedVoice(for: event)
        switch event.track {
        case .percussion:
            return percussionSample(
                voice: voice,
                time: time,
                seed: seed,
                sampleIndex: sampleIndex
            )
        case .bass:
            return bassSample(voice: voice, midiNote: event.midiNote, time: time, duration: duration)
        case .keys:
            return keysSample(voice: voice, midiNote: event.midiNote, time: time, duration: duration)
        }
    }

    private func percussionSample(
        voice: InstrumentVoice,
        time: Double,
        seed: UInt64,
        sampleIndex: Int
    ) -> Double {
        switch voice {
        case .kick:
            let sweep = exp(-time * 27)
            let phase = 2 * Double.pi * (47 * time + (105.0 / 27.0) * (1 - sweep))
            let body = sin(phase) * exp(-time * 7.2)
            let click = sin(2 * Double.pi * 1_850 * time) * exp(-time * 72) * 0.13
            return (body * 0.78) + click

        case .clap:
            let delays = [0.0, 0.014, 0.029, 0.046]
            let burst = delays.reduce(0.0) { partial, delay in
                guard time >= delay else { return partial }
                return partial + exp(-(time - delay) * 43)
            }
            let noise = noiseSample(seed: seed, index: sampleIndex)
            let previous = noiseSample(seed: seed, index: max(sampleIndex - 1, 0))
            let brightNoise = noise - previous * 0.78
            let body = sin(2 * Double.pi * 1_720 * time) * exp(-time * 22) * 0.08
            return brightNoise * burst * 0.24 + body

        case .snare:
            let envelope = exp(-time * 28)
            let noise = noiseSample(seed: seed, index: sampleIndex)
            let previous = noiseSample(seed: seed, index: max(sampleIndex - 1, 0))
            let snap = noise - previous * 0.62
            let body = sin(2 * Double.pi * 185 * time) * exp(-time * 19) * 0.2
            return (snap * 0.26 + body) * envelope

        case .closedHat, .openHat:
            let isOpen = voice == .openHat
            let decay = isOpen ? 10.5 : 54.0
            let envelope = exp(-time * decay)
            let noise = noiseSample(seed: seed, index: sampleIndex)
            let metallic =
                sin(2 * Double.pi * 6_850 * time) * 0.18
                + sin(2 * Double.pi * 8_930 * time) * 0.13
                + sin(2 * Double.pi * 10_370 * time) * 0.09
            return (noise * 0.38 + metallic) * envelope

        case .shaker:
            let noise = noiseSample(seed: seed, index: sampleIndex)
            let previous = noiseSample(seed: seed, index: max(sampleIndex - 1, 0))
            let highPassed = noise - previous * 0.88
            let envelope = exp(-time * 24) * (0.72 + 0.28 * sin(2 * Double.pi * 17 * time))
            return highPassed * envelope * 0.34

        case .congaLow, .congaHigh:
            let high = voice == .congaHigh
            let baseFrequency = high ? 255.0 : 142.0
            let pitchDrop = exp(-time * (high ? 18 : 13))
            let frequency = baseFrequency + (high ? 110 : 75) * pitchDrop
            let phase = 2 * Double.pi * frequency * time
            let slap = noiseSample(seed: seed, index: sampleIndex) * exp(-time * 90) * 0.12
            let body = sin(phase) * exp(-time * (high ? 15 : 11)) * (high ? 0.42 : 0.52)
            return body + slap

        case .rim:
            let envelope = exp(-time * 68)
            let tone = sin(2 * Double.pi * 1_480 * time) * 0.42
            let click = noiseSample(seed: seed, index: sampleIndex) * exp(-time * 120) * 0.18
            return tone * envelope + click

        case .metallicAccent:
            let envelope = exp(-time * 14)
            let metallic =
                sin(2 * Double.pi * 2_870 * time) * 0.25
                + sin(2 * Double.pi * 4_330 * time) * 0.19
                + sin(2 * Double.pi * 6_120 * time) * 0.12
                + sin(2 * Double.pi * 8_410 * time) * 0.07
            return metallic * envelope

        default:
            let envelope = exp(-time * 36)
            return sin(2 * Double.pi * 1_900 * time) * envelope * 0.24
        }
    }

    private func bassSample(
        voice: InstrumentVoice,
        midiNote: Int,
        time: Double,
        duration: TimeInterval
    ) -> Double {
        let frequency = midiFrequency(midiNote)
        let attack = min(time / 0.012, 1)
        let releaseDuration = min(max(duration * 0.25, 0.04), 0.09)
        let release = min(max((duration - time) / releaseDuration, 0), 1)
        let envelope = attack * exp(-time * 2.65) * release
        let fundamental = sin(2 * Double.pi * frequency * time)
        switch voice {
        case .bassSub:
            return fundamental * envelope * 0.46
        case .bassSynth:
            let second = sin(2 * Double.pi * frequency * 2 * time) * 0.42
            let third = sin(2 * Double.pi * frequency * 3 * time) * 0.2
            let fourth = sin(2 * Double.pi * frequency * 4 * time) * 0.08
            return (fundamental + second + third + fourth) * envelope * 0.32
        default:
            let second = sin(2 * Double.pi * frequency * 2 * time) * 0.31
            let third = sin(2 * Double.pi * frequency * 3 * time) * 0.11
            return (fundamental + second + third) * envelope * 0.38
        }
    }

    private func keysSample(
        voice: InstrumentVoice,
        midiNote: Int,
        time: Double,
        duration: TimeInterval
    ) -> Double {
        let frequency = midiFrequency(midiNote)
        let attackTime: Double
        let decayRate: Double
        let overtoneLevel: Double
        switch voice {
        case .keysChord:
            attackTime = 0.035
            decayRate = 1.35
            overtoneLevel = 0.28
        case .keysPad:
            attackTime = 0.16
            decayRate = 0.72
            overtoneLevel = 0.16
        case .keysPluck:
            attackTime = 0.006
            decayRate = 4.4
            overtoneLevel = 0.42
        default:
            attackTime = 0.014
            decayRate = 2.0
            overtoneLevel = 0.22
        }
        let attack = min(time / attackTime, 1)
        let releaseDuration = min(max(duration * 0.2, 0.045), 0.16)
        let release = min(max((duration - time) / releaseDuration, 0), 1)
        let envelope = attack * exp(-time * decayRate) * release
        let modulation = sin(2 * Double.pi * frequency * 2.01 * time) * exp(-time * 4.2) * 1.65
        let carrier = sin(2 * Double.pi * frequency * time + modulation)
        let overtone = sin(2 * Double.pi * frequency * 2 * time + modulation * 0.35) * overtoneLevel
        let detuned = voice == .keysPad
            ? sin(2 * Double.pi * frequency * 1.003 * time + modulation * 0.2) * 0.12
            : 0
        return (carrier + overtone + detuned) * envelope * 0.27
    }

    private func midiFrequency(_ note: Int) -> Double {
        440 * pow(2, Double(note - 69) / 12)
    }

    private func noiseSample(seed: UInt64, index: Int) -> Double {
        var value = seed &+ UInt64(index + 1) &* 0x9E3779B97F4A7C15
        value = (value ^ (value >> 30)) &* 0xBF58476D1CE4E5B9
        value = (value ^ (value >> 27)) &* 0x94D049BB133111EB
        value ^= value >> 31
        let signed = Int32(truncatingIfNeeded: value >> 32)
        return Double(signed) / Double(Int32.max)
    }

    private func applySoftLimit(to samples: inout [Float]) {
        for index in samples.indices {
            let value = Double(samples[index])
            samples[index] = Float(value / (1 + abs(value) * 0.35))
        }
    }
}
