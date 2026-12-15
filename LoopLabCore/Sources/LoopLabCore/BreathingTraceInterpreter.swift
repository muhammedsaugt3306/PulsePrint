import Foundation

public enum BreathingTraceInterpretationStatus: Equatable, Sendable {
    case warmingUp
    case ready
    case blocked
    case stale
    case invalidSignal
}

/// Tuning for a unitless respiration waveform. The trace is normalized against
/// its own recent robust range; no SDK amplitude units or absolute thresholds
/// are assumed.
public struct BreathingTraceInterpreterConfiguration: Equatable, Sendable {
    public let maximumTraceAge: TimeInterval
    public let maximumBreathingRateAge: TimeInterval
    public let minimumBreathingRateConfidence: Double
    public let minimumSampleCount: Int
    public let minimumWindowSpan: TimeInterval
    public let minimumDynamicRange: Double
    public let breathsPerWindow: Double
    public let minimumWindowDuration: TimeInterval
    public let maximumWindowDuration: TimeInterval
    public let smoothingTimeConstant: TimeInterval

    public init(
        maximumTraceAge: TimeInterval = 1.5,
        maximumBreathingRateAge: TimeInterval = 3,
        minimumBreathingRateConfidence: Double = 40,
        minimumSampleCount: Int = 12,
        minimumWindowSpan: TimeInterval = 1.5,
        minimumDynamicRange: Double = 1e-9,
        breathsPerWindow: Double = 2,
        minimumWindowDuration: TimeInterval = 6,
        maximumWindowDuration: TimeInterval = 20,
        smoothingTimeConstant: TimeInterval = 1.25
    ) {
        self.maximumTraceAge = max(maximumTraceAge, 0)
        self.maximumBreathingRateAge = max(maximumBreathingRateAge, 0)
        self.minimumBreathingRateConfidence = min(max(minimumBreathingRateConfidence, 0), 100)
        self.minimumSampleCount = max(minimumSampleCount, 2)
        self.minimumWindowSpan = max(minimumWindowSpan, 0)
        self.minimumDynamicRange = max(minimumDynamicRange, 0)
        self.breathsPerWindow = max(breathsPerWindow, 1)
        self.minimumWindowDuration = max(minimumWindowDuration, 1)
        self.maximumWindowDuration = max(maximumWindowDuration, self.minimumWindowDuration)
        self.smoothingTimeConstant = max(smoothingTimeConstant, 0.05)
    }
}

/// Interprets a stable, unitless chest waveform into a slow 0...1 musical
/// control. Callers feed only newly received samples; this type retains a
/// bounded recent window and never performs work on the audio render thread.
public struct BreathingTraceInterpreter: Sendable {
    private struct Sample: Sendable {
        let value: Double
        let timestamp: TimeInterval
    }

    private let configuration: BreathingTraceInterpreterConfiguration
    private var samples: [Sample] = []
    private var lastProcessedTimestamp = -Double.infinity
    private var lastOutputTimestamp: TimeInterval?
    private var smoothedValue = 0.5

    public private(set) var status: BreathingTraceInterpretationStatus = .warmingUp

    public init(
        configuration: BreathingTraceInterpreterConfiguration = .init()
    ) {
        self.configuration = configuration
    }

    public var lastProcessedSampleTimestamp: TimeInterval? {
        lastProcessedTimestamp.isFinite ? lastProcessedTimestamp : nil
    }

    public mutating func consume(
        _ incoming: [TimedSignalSample<Double>],
        breathingRate: TimedSignalSample<Double>?,
        now: TimeInterval
    ) -> Double? {
        guard now.isFinite else {
            samples.removeAll(keepingCapacity: true)
            lastOutputTimestamp = nil
            status = .invalidSignal
            return nil
        }

        let ordered = incoming
            .filter { $0.timestamp.isFinite }
            .sorted { $0.timestamp < $1.timestamp }
        var newSamples: [TimedSignalSample<Double>] = []
        for sample in ordered {
            guard sample.timestamp > lastProcessedTimestamp else { continue }
            guard sample.timestamp <= now else {
                samples.removeAll(keepingCapacity: true)
                lastOutputTimestamp = nil
                status = .invalidSignal
                return nil
            }
            lastProcessedTimestamp = sample.timestamp
            newSamples.append(sample)
        }

        guard let breathingRate,
              breathingRate.value.isFinite,
              breathingRate.value > 0,
              breathingRate.isUsable(
                  at: now,
                  maximumAge: configuration.maximumBreathingRateAge,
                  minimumConfidence: configuration.minimumBreathingRateConfidence
              ) else {
            samples.removeAll(keepingCapacity: true)
            lastOutputTimestamp = nil
            smoothedValue = 0.5
            status = .blocked
            return nil
        }

        if let latest = newSamples.last {
            guard latest.stable else {
                samples.removeAll(keepingCapacity: true)
                lastOutputTimestamp = nil
                smoothedValue = 0.5
                status = .blocked
                return nil
            }
            guard latest.value.isFinite else {
                samples.removeAll(keepingCapacity: true)
                lastOutputTimestamp = nil
                status = .invalidSignal
                return nil
            }
        }

        let breathsPerMinute = min(max(breathingRate.value, 6), 30)
        let requestedWindow = configuration.breathsPerWindow * 60 / breathsPerMinute
        let windowDuration = min(
            max(requestedWindow, configuration.minimumWindowDuration),
            configuration.maximumWindowDuration
        )
        let cutoff = now - windowDuration

        for sample in newSamples where
            sample.timestamp >= cutoff &&
            sample.timestamp <= now &&
            sample.stable &&
            sample.value.isFinite {
            samples.append(Sample(value: sample.value, timestamp: sample.timestamp))
        }
        samples.removeAll { $0.timestamp < cutoff }

        guard let latest = samples.last else {
            status = .warmingUp
            return nil
        }
        let latestAge = now - latest.timestamp
        guard latestAge >= 0,
              latestAge <= configuration.maximumTraceAge else {
            samples.removeAll(keepingCapacity: true)
            lastOutputTimestamp = nil
            smoothedValue = 0.5
            status = .stale
            return nil
        }

        guard samples.count >= configuration.minimumSampleCount,
              let first = samples.first,
              latest.timestamp - first.timestamp >= configuration.minimumWindowSpan else {
            status = .warmingUp
            return nil
        }

        let sortedValues = samples.map(\.value).sorted()
        let lower = percentile(0.10, in: sortedValues)
        let upper = percentile(0.90, in: sortedValues)
        let dynamicRange = upper - lower
        guard dynamicRange.isFinite,
              dynamicRange > configuration.minimumDynamicRange else {
            status = .invalidSignal
            return nil
        }

        let normalized = min(max((latest.value - lower) / dynamicRange, 0), 1)
        let elapsed = lastOutputTimestamp.map {
            min(max(now - $0, 0), configuration.smoothingTimeConstant * 4)
        } ?? min(0.5, configuration.smoothingTimeConstant)
        let smoothing = 1 - exp(-elapsed / configuration.smoothingTimeConstant)
        smoothedValue += smoothing * (normalized - smoothedValue)
        smoothedValue = min(max(smoothedValue, 0), 1)
        lastOutputTimestamp = now
        status = .ready
        return smoothedValue
    }

    public mutating func reset(preservingTimestamp: Bool = false) {
        samples.removeAll(keepingCapacity: true)
        if !preservingTimestamp {
            lastProcessedTimestamp = -Double.infinity
        }
        lastOutputTimestamp = nil
        smoothedValue = 0.5
        status = .warmingUp
    }

    private func percentile(_ quantile: Double, in sortedValues: [Double]) -> Double {
        guard sortedValues.count > 1 else { return sortedValues.first ?? 0 }
        let position = Double(sortedValues.count - 1) * quantile
        let lowerIndex = Int(position.rounded(.down))
        let upperIndex = Int(position.rounded(.up))
        let fraction = position - Double(lowerIndex)
        return sortedValues[lowerIndex]
            + (sortedValues[upperIndex] - sortedValues[lowerIndex]) * fraction
    }
}
