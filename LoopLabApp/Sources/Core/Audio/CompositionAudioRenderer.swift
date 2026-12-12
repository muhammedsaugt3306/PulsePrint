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
    private static let maximumDuration: TimeInterval = 120

    func render(
        _ composition: Composition,
        sampleRate: Double = Self.defaultSampleRate
    ) throws -> RenderedCompositionAudio {
        guard sampleRate.isFinite, (8_000...192_000).contains(sampleRate) else {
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

        var percussion = Array(repeating: Float.zero, count: frameCount)
        var bass = Array(repeating: Float.zero, count: frameCount)
        var keys = Array(repeating: Float.zero, count: frameCount)

        for (eventIndex, event) in composition.events.enumerated() {
            guard (0..<composition.bars).contains(event.bar),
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

            let requestedDuration = event.track == .percussion
                ? percussionDuration(for: event.midiNote)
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
            ]
        )
    }

    private func percussionDuration(for midiNote: Int) -> TimeInterval {
        switch midiNote {
        case 36: return 0.34
        case 39: return 0.26
        case 46: return 0.38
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
        switch event.track {
        case .percussion:
            return percussionSample(
                midiNote: event.midiNote,
                time: time,
                seed: seed,
                sampleIndex: sampleIndex
            )
        case .bass:
            return bassSample(midiNote: event.midiNote, time: time, duration: duration)
        case .keys:
            return keysSample(midiNote: event.midiNote, time: time, duration: duration)
        }
    }

    private func percussionSample(
        midiNote: Int,
        time: Double,
        seed: UInt64,
        sampleIndex: Int
    ) -> Double {
        switch midiNote {
        case 36:
            let sweep = exp(-time * 27)
            let phase = 2 * Double.pi * (47 * time + (105.0 / 27.0) * (1 - sweep))
            let body = sin(phase) * exp(-time * 7.2)
            let click = sin(2 * Double.pi * 1_850 * time) * exp(-time * 72) * 0.13
            return (body * 0.78) + click

        case 39:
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

        case 42, 46:
            let isOpen = midiNote == 46
            let decay = isOpen ? 10.5 : 54.0
            let envelope = exp(-time * decay)
            let noise = noiseSample(seed: seed, index: sampleIndex)
            let metallic =
                sin(2 * Double.pi * 6_850 * time) * 0.18
                + sin(2 * Double.pi * 8_930 * time) * 0.13
                + sin(2 * Double.pi * 10_370 * time) * 0.09
            return (noise * 0.38 + metallic) * envelope

        default:
            let envelope = exp(-time * 36)
            return sin(2 * Double.pi * 1_900 * time) * envelope * 0.24
        }
    }

    private func bassSample(midiNote: Int, time: Double, duration: TimeInterval) -> Double {
        let frequency = midiFrequency(midiNote)
        let attack = min(time / 0.012, 1)
        let releaseDuration = min(max(duration * 0.25, 0.04), 0.09)
        let release = min(max((duration - time) / releaseDuration, 0), 1)
        let envelope = attack * exp(-time * 2.65) * release
        let fundamental = sin(2 * Double.pi * frequency * time)
        let second = sin(2 * Double.pi * frequency * 2 * time) * 0.31
        let third = sin(2 * Double.pi * frequency * 3 * time) * 0.11
        return (fundamental + second + third) * envelope * 0.38
    }

    private func keysSample(midiNote: Int, time: Double, duration: TimeInterval) -> Double {
        let frequency = midiFrequency(midiNote)
        let attack = min(time / 0.014, 1)
        let releaseDuration = min(max(duration * 0.2, 0.045), 0.12)
        let release = min(max((duration - time) / releaseDuration, 0), 1)
        let envelope = attack * exp(-time * 2.0) * release
        let modulation = sin(2 * Double.pi * frequency * 2.01 * time) * exp(-time * 4.2) * 1.65
        let carrier = sin(2 * Double.pi * frequency * time + modulation)
        let overtone = sin(2 * Double.pi * frequency * 2 * time + modulation * 0.35) * 0.22
        return (carrier + overtone) * envelope * 0.27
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
