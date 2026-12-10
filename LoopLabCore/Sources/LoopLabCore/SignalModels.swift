import Foundation

public enum ExpressionKind: String, CaseIterable, Codable, Sendable {
    case angry, contempt, disgust, fear, happy, neutral, sad, surprise, unspecified
}

public struct ExpressionScore: Equatable, Sendable {
    public let kind: ExpressionKind
    public let confidence: Double
    public init(kind: ExpressionKind, confidence: Double) {
        self.kind = kind
        self.confidence = confidence
    }
}

public struct ExpressionObservation: Equatable, Sendable {
    public let timestamp: TimeInterval
    public let stable: Bool
    public let scores: [ExpressionScore]
    public init(timestamp: TimeInterval, stable: Bool, scores: [ExpressionScore]) {
        self.timestamp = timestamp
        self.stable = stable
        self.scores = scores
    }
    public var topScore: ExpressionScore? {
        scores
            .filter { $0.confidence.isFinite && (0...100).contains($0.confidence) }
            .max { $0.confidence < $1.confidence }
    }
}

public enum ExpressionCommand: String, Codable, Sendable {
    case lift, spark
}

public struct ExpressionCommandGateConfiguration: Equatable, Sendable {
    public let minimumConfidence: Double
    public let cooldown: TimeInterval
    public init(minimumConfidence: Double, cooldown: TimeInterval) {
        self.minimumConfidence = min(max(minimumConfidence, 0), 100)
        self.cooldown = max(cooldown, 0)
    }
}

/// Converts stable SDK expression classifications into deliberate game commands.
/// Thresholds are configuration, not assumed truths; tune them with physical-device data.
public struct ExpressionCommandGate: Sendable {
    private let configuration: ExpressionCommandGateConfiguration
    private var isArmed = true
    private var lastCommandTime: TimeInterval?
    private var lastTimestamp: TimeInterval = -.infinity

    public init(configuration: ExpressionCommandGateConfiguration) {
        self.configuration = configuration
    }

    public mutating func consume(_ observation: ExpressionObservation) -> ExpressionCommand? {
        guard observation.timestamp.isFinite, observation.timestamp > lastTimestamp else {
            return nil
        }
        lastTimestamp = observation.timestamp
        guard observation.stable,
              let top = observation.topScore,
              top.confidence >= configuration.minimumConfidence else {
            return nil
        }
        if top.kind == .neutral {
            isArmed = true
            return nil
        }
        guard isArmed else { return nil }

        let command: ExpressionCommand
        switch top.kind {
        case .happy: command = .lift
        case .surprise: command = .spark
        default: return nil
        }
        if let lastCommandTime,
           observation.timestamp - lastCommandTime < configuration.cooldown {
            return nil
        }
        isArmed = false
        lastCommandTime = observation.timestamp
        return command
    }
}

public enum GrooveDensity: Int, Codable, Sendable, CaseIterable {
    case sparse = 0, steady = 1, driving = 2
}

public struct TimedSignalSample<Value: Equatable & Sendable>: Equatable, Sendable {
    public let value: Value
    public let timestamp: TimeInterval
    public let confidence: Double?
    public let stable: Bool

    public init(value: Value, timestamp: TimeInterval, confidence: Double? = nil, stable: Bool) {
        self.value = value
        self.timestamp = timestamp
        self.confidence = confidence
        self.stable = stable
    }

    public func isUsable(at now: TimeInterval, maximumAge: TimeInterval, minimumConfidence: Double? = nil) -> Bool {
        guard stable, timestamp.isFinite, now.isFinite, timestamp <= now,
              now - timestamp <= maximumAge else { return false }
        if let confidence {
            guard confidence.isFinite, (0...100).contains(confidence) else { return false }
        }
        if let minimumConfidence {
            guard let confidence, confidence >= minimumConfidence else { return false }
        }
        return true
    }
}

public struct LiveSignalFrame: Equatable, Sendable {
    public let now: TimeInterval
    public let pulseRate: TimedSignalSample<Double>?
    /// Normalized by the SDK adapter into 0...1 after signal-quality checks.
    public let breathingExpression: TimedSignalSample<Double>?
    public init(now: TimeInterval, pulseRate: TimedSignalSample<Double>?, breathingExpression: TimedSignalSample<Double>?) {
        self.now = now
        self.pulseRate = pulseRate
        self.breathingExpression = breathingExpression
    }
}

public struct SignalMappingConfiguration: Equatable, Sendable {
    public let lowerPulseBPM: Double
    public let upperPulseBPM: Double
    public let maximumSampleAge: TimeInterval
    public let minimumPulseConfidence: Double?
    public let minimumBreathingConfidence: Double?

    public init(lowerPulseBPM: Double, upperPulseBPM: Double, maximumSampleAge: TimeInterval,
                minimumPulseConfidence: Double? = nil, minimumBreathingConfidence: Double? = nil) {
        precondition(lowerPulseBPM.isFinite && upperPulseBPM.isFinite && upperPulseBPM > lowerPulseBPM)
        self.lowerPulseBPM = lowerPulseBPM
        self.upperPulseBPM = upperPulseBPM
        precondition(maximumSampleAge.isFinite && maximumSampleAge >= 0)
        self.maximumSampleAge = maximumSampleAge
        self.minimumPulseConfidence = minimumPulseConfidence
        self.minimumBreathingConfidence = minimumBreathingConfidence
    }
}

public struct MusicalInfluence: Equatable, Sendable {
    public let grooveDensity: GrooveDensity?
    public let breathingExpression: Double?
    public init(grooveDensity: GrooveDensity?, breathingExpression: Double?) {
        self.grooveDensity = grooveDensity
        self.breathingExpression = breathingExpression
    }
}

public struct SignalToMusicMapper: Sendable {
    private let configuration: SignalMappingConfiguration
    public init(configuration: SignalMappingConfiguration) {
        self.configuration = configuration
    }

    public func map(_ frame: LiveSignalFrame) -> MusicalInfluence {
        let density: GrooveDensity?
        if let sample = frame.pulseRate, sample.value.isFinite,
           sample.isUsable(at: frame.now, maximumAge: configuration.maximumSampleAge,
                           minimumConfidence: configuration.minimumPulseConfidence) {
            let normalized = min(max(
                (sample.value - configuration.lowerPulseBPM) /
                (configuration.upperPulseBPM - configuration.lowerPulseBPM), 0
            ), 1)
            switch normalized {
            case ..<0.34: density = .sparse
            case ..<0.67: density = .steady
            default: density = .driving
            }
        } else {
            density = nil
        }

        let breath: Double?
        if let sample = frame.breathingExpression, sample.value.isFinite,
           sample.isUsable(at: frame.now, maximumAge: configuration.maximumSampleAge,
                           minimumConfidence: configuration.minimumBreathingConfidence) {
            breath = min(max(sample.value, 0), 1)
        } else {
            breath = nil
        }
        return MusicalInfluence(grooveDensity: density, breathingExpression: breath)
    }
}
