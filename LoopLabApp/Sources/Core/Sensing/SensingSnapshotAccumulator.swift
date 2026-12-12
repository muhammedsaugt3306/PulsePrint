import Foundation
import LoopLabCore

/// Retains the newest SDK samples across incremental metrics payloads.
///
/// SmartSpectra publishes delta payloads: an empty metric array means there is no
/// new sample in that update, not that the previously measured value disappeared.
struct SensingSnapshotAccumulator {
    private enum MetricKey: Hashable {
        case pulseRate
        case breathingRate
        case chestTrace
        case abdomenTrace
        case expression
    }

    private(set) var activeSessionID: UUID?
    private(set) var pulseRate: TimedSignalSample<Double>?
    private(set) var breathingRate: TimedSignalSample<Double>?
    private(set) var chestTrace: TimedSignalSample<Double>?
    private(set) var abdomenTrace: TimedSignalSample<Double>?
    private(set) var expression: ExpressionObservation?

    private var lastTimestamps: [MetricKey: TimeInterval] = [:]

    mutating func beginSession(_ sessionID: UUID) {
        activeSessionID = sessionID
        clearSamples()
    }

    mutating func endSession(_ sessionID: UUID) {
        guard activeSessionID == sessionID else { return }
        activeSessionID = nil
        clearSamples()
    }

    mutating func consume(
        for sessionID: UUID,
        pulseRate: TimedSignalSample<Double>? = nil,
        breathingRate: TimedSignalSample<Double>? = nil,
        chestTrace: TimedSignalSample<Double>? = nil,
        abdomenTrace: TimedSignalSample<Double>? = nil,
        expression: ExpressionObservation? = nil
    ) {
        guard activeSessionID == sessionID else { return }

        if let pulseRate, accepts(pulseRate.timestamp, for: .pulseRate) {
            self.pulseRate = pulseRate
        }
        if let breathingRate, accepts(breathingRate.timestamp, for: .breathingRate) {
            self.breathingRate = breathingRate
        }
        if let chestTrace, accepts(chestTrace.timestamp, for: .chestTrace) {
            self.chestTrace = chestTrace
        }
        if let abdomenTrace, accepts(abdomenTrace.timestamp, for: .abdomenTrace) {
            self.abdomenTrace = abdomenTrace
        }
        if let expression, accepts(expression.timestamp, for: .expression) {
            self.expression = expression
        }
    }

    func snapshot(validation: SensingValidationSnapshot?) -> SensingSignalSnapshot {
        SensingSignalSnapshot(
            pulseRate: pulseRate,
            breathingRate: breathingRate,
            chestTrace: chestTrace,
            abdomenTrace: abdomenTrace,
            expression: expression,
            validation: validation
        )
    }

    private mutating func accepts(_ timestamp: TimeInterval, for key: MetricKey) -> Bool {
        guard timestamp.isFinite, timestamp > 0 else { return false }
        if let previous = lastTimestamps[key], timestamp <= previous {
            return false
        }
        lastTimestamps[key] = timestamp
        return true
    }

    private mutating func clearSamples() {
        pulseRate = nil
        breathingRate = nil
        chestTrace = nil
        abdomenTrace = nil
        expression = nil
        lastTimestamps.removeAll(keepingCapacity: true)
    }
}
