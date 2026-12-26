import Foundation
import LoopLabCore

/// Retains latest samples and a bounded in-memory history for each incremental
/// SmartSpectra metric. No camera frames or signal histories are persisted.
struct SensingSnapshotAccumulator {
    private(set) var activeSessionID: UUID?
    private(set) var pulseRate: TimedSignalSample<Double>?
    private(set) var breathingRate: TimedSignalSample<Double>?
    private(set) var chestTrace: TimedSignalSample<Double>?
    private(set) var abdomenTrace: TimedSignalSample<Double>?
    private(set) var expression: ExpressionObservation?

    private var pulseHistory = BoundedMetricHistory<Double>(capacity: 64)
    private var breathingHistory = BoundedMetricHistory<Double>(capacity: 64)
    private var chestHistory = BoundedMetricHistory<Double>(capacity: 1_350)
    private var abdomenHistory = BoundedMetricHistory<Double>(capacity: 1_350)
    private var expressionHistory = BoundedMetricHistory<[ExpressionScore]>(capacity: 90)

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
        expression: ExpressionObservation? = nil,
        receivedAt: TimeInterval = Date().timeIntervalSince1970
    ) {
        guard activeSessionID == sessionID else { return }

        if let pulseRate,
           pulseHistory.append(
               pulseRate.value,
               timestamp: pulseRate.timestamp,
               receivedAt: receivedAt,
               confidence: pulseRate.confidence,
               stable: pulseRate.stable
           ) {
            self.pulseRate = pulseRate
        }

        if let breathingRate,
           breathingHistory.append(
               breathingRate.value,
               timestamp: breathingRate.timestamp,
               receivedAt: receivedAt,
               confidence: breathingRate.confidence,
               stable: breathingRate.stable
           ) {
            self.breathingRate = breathingRate
        }

        if let chestTrace,
           chestHistory.append(
               chestTrace.value,
               timestamp: chestTrace.timestamp,
               receivedAt: receivedAt,
               confidence: chestTrace.confidence,
               stable: chestTrace.stable
           ) {
            self.chestTrace = chestTrace
        }

        if let abdomenTrace,
           abdomenHistory.append(
               abdomenTrace.value,
               timestamp: abdomenTrace.timestamp,
               receivedAt: receivedAt,
               confidence: abdomenTrace.confidence,
               stable: abdomenTrace.stable
           ) {
            self.abdomenTrace = abdomenTrace
        }

        if let expression,
           expressionHistory.append(
               expression.scores,
               timestamp: expression.timestamp,
               receivedAt: receivedAt,
               confidence: expression.topScore?.confidence,
               stable: expression.stable
           ) {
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

    func historySnapshot() -> SensingSignalHistorySnapshot {
        SensingSignalHistorySnapshot(
            pulseRate: pulseHistory.records,
            breathingRate: breathingHistory.records,
            chestTrace: chestHistory.records,
            abdomenTrace: abdomenHistory.records,
            expression: expressionHistory.records
        )
    }

    func chestTraceSamples(after timestamp: TimeInterval?) -> [TimedSignalSample<Double>] {
        chestHistory.records.compactMap { record in
            if let timestamp, record.timestamp <= timestamp {
                return nil
            }
            return TimedSignalSample(
                value: record.value,
                timestamp: record.timestamp,
                stable: record.stable
            )
        }
    }

    func abdomenTraceSamples(after timestamp: TimeInterval?) -> [TimedSignalSample<Double>] {
        abdomenHistory.records.compactMap { record in
            if let timestamp, record.timestamp <= timestamp {
                return nil
            }
            return TimedSignalSample(
                value: record.value,
                timestamp: record.timestamp,
                stable: record.stable
            )
        }
    }

    func diagnosticsSnapshot(
        at now: TimeInterval,
        sessionStartedAt: TimeInterval?,
        validation: SensingValidationSnapshot?
    ) -> SensingDiagnosticsSnapshot {
        let isActive = activeSessionID != nil
        let elapsed: TimeInterval?
        if let sessionStartedAt, now.isFinite, now >= sessionStartedAt {
            elapsed = now - sessionStartedAt
        } else {
            elapsed = nil
        }

        return SensingDiagnosticsSnapshot(
            isSessionActive: isActive,
            sessionElapsedSeconds: elapsed,
            validation: validation,
            metrics: [
                diagnostics(
                    for: .pulseRate,
                    history: pulseHistory,
                    now: now,
                    isActive: isActive,
                    validation: validation,
                    minimumConfidence: 40,
                    minimumStaleAfter: 2,
                    fallbackStaleAfter: 24,
                    latestValue: pulseRate?.value,
                    expressionKind: nil
                ),
                diagnostics(
                    for: .breathingRate,
                    history: breathingHistory,
                    now: now,
                    isActive: isActive,
                    validation: validation,
                    minimumConfidence: 40,
                    minimumStaleAfter: 3,
                    fallbackStaleAfter: 60,
                    latestValue: breathingRate?.value,
                    expressionKind: nil
                ),
                diagnostics(
                    for: .chestBreathing,
                    history: chestHistory,
                    now: now,
                    isActive: isActive,
                    validation: validation,
                    minimumConfidence: nil,
                    minimumStaleAfter: 1,
                    fallbackStaleAfter: 1,
                    latestValue: chestTrace?.value,
                    expressionKind: nil
                ),
                diagnostics(
                    for: .abdomenBreathing,
                    history: abdomenHistory,
                    now: now,
                    isActive: isActive,
                    validation: validation,
                    minimumConfidence: nil,
                    minimumStaleAfter: 1,
                    fallbackStaleAfter: 1,
                    latestValue: abdomenTrace?.value,
                    expressionKind: nil
                ),
                diagnostics(
                    for: .expressions,
                    history: expressionHistory,
                    now: now,
                    isActive: isActive,
                    validation: validation,
                    minimumConfidence: 75,
                    minimumStaleAfter: 1,
                    fallbackStaleAfter: 1,
                    latestValue: nil,
                    expressionKind: expression?.topScore?.kind
                )
            ]
        )
    }

    private func diagnostics<Value: Equatable & Sendable>(
        for metric: SensingMetric,
        history: BoundedMetricHistory<Value>,
        now: TimeInterval,
        isActive: Bool,
        validation: SensingValidationSnapshot?,
        minimumConfidence: Double?,
        minimumStaleAfter: TimeInterval,
        fallbackStaleAfter: TimeInterval,
        latestValue: Double?,
        expressionKind: ExpressionKind?
    ) -> SensingMetricDiagnostics {
        let latest = history.records.last
        let sampleAge = latest.flatMap { record -> TimeInterval? in
            guard now.isFinite, now >= record.timestamp else { return nil }
            return now - record.timestamp
        }
        let deliveryAge = latest.flatMap { record -> TimeInterval? in
            guard now.isFinite, now >= record.receivedAt else { return nil }
            return now - record.receivedAt
        }
        // Once cadence has been observed, stale age follows three measured
        // sample intervals with a small floor. Before that baseline exists, use
        // a conservative per-metric fallback; these are diagnostics only and
        // must be calibrated on physical iPhones before becoming audio gates.
        let staleAfter: TimeInterval
        if let medianInterval = history.medianSampleInterval {
            staleAfter = max(minimumStaleAfter, medianInterval * 3)
        } else {
            staleAfter = fallbackStaleAfter
        }

        let status: SensingMetricStatus
        if !isActive {
            status = .inactive
        } else if validation == nil {
            status = .awaitingValidation
        } else if validation?.blocks(metric) == true {
            status = .blockedByValidation
        } else if let latest {
            if sampleAge == nil || deliveryAge == nil {
                status = .futureTimestamp
            } else if (sampleAge ?? 0) > staleAfter || (deliveryAge ?? 0) > staleAfter {
                status = .stale
            } else if !latest.stable {
                status = .unstable
            } else if let latestValue, !latestValue.isFinite {
                status = .invalidValue
            } else if let confidence = latest.confidence,
                      (!confidence.isFinite || !(0...100).contains(confidence)) {
                status = .invalidConfidence
            } else if let minimumConfidence,
                      let confidence = latest.confidence,
                      confidence < minimumConfidence {
                status = .lowConfidence
            } else if metric == .expressions && expressionKind == nil {
                status = .invalidValue
            } else {
                status = .ready
            }
        } else {
            status = .waitingForSample
        }

        return SensingMetricDiagnostics(
            metric: metric,
            status: status,
            bufferedSampleCount: history.records.count,
            historyCapacity: history.capacityLimit,
            totalAcceptedSampleCount: history.totalAcceptedSampleCount,
            sampleRateHz: history.sampleRateHz,
            deliveryRateHz: history.deliveryRateHz,
            latestSampleAgeSeconds: sampleAge,
            latestDeliveryAgeSeconds: deliveryAge,
            staleAfterSeconds: latest == nil ? nil : staleAfter,
            latestValue: latestValue,
            confidence: latest?.confidence,
            minimumConfidenceRequired: minimumConfidence,
            stable: latest?.stable,
            latestExpressionKind: expressionKind
        )
    }

    private mutating func clearSamples() {
        pulseRate = nil
        breathingRate = nil
        chestTrace = nil
        abdomenTrace = nil
        expression = nil

        pulseHistory.reset()
        breathingHistory.reset()
        chestHistory.reset()
        abdomenHistory.reset()
        expressionHistory.reset()
    }
}

private struct BoundedMetricHistory<Value: Equatable & Sendable> {
    private let capacity: Int
    private var storage: [SensingSampleRecord<Value>?]
    private var nextWriteIndex = 0
    private var bufferedSampleCount = 0
    private var lastSampleTimestamp = -Double.infinity

    private(set) var totalAcceptedSampleCount = 0

    init(capacity: Int) {
        let boundedCapacity = max(capacity, 1)
        self.capacity = boundedCapacity
        self.storage = Array(repeating: nil, count: boundedCapacity)
    }

    /// Chronological snapshot materialized only when diagnostics/history are read.
    /// The SDK callback write path itself remains O(1), including after the
    /// buffer fills, so 30 Hz traces do not repeatedly shift large arrays.
    var records: [SensingSampleRecord<Value>] {
        guard bufferedSampleCount > 0 else { return [] }
        let startIndex = bufferedSampleCount == capacity ? nextWriteIndex : 0
        return (0..<bufferedSampleCount).compactMap { offset in
            storage[(startIndex + offset) % capacity]
        }
    }

    var count: Int { bufferedSampleCount }
    var capacityLimit: Int { capacity }

    mutating func append(
        _ value: Value,
        timestamp: TimeInterval,
        receivedAt: TimeInterval,
        confidence: Double?,
        stable: Bool
    ) -> Bool {
        guard timestamp.isFinite, timestamp > 0,
              receivedAt.isFinite, receivedAt > 0,
              timestamp > lastSampleTimestamp else {
            return false
        }

        storage[nextWriteIndex] = SensingSampleRecord(
            value: value,
            timestamp: timestamp,
            receivedAt: receivedAt,
            confidence: confidence,
            stable: stable
        )
        nextWriteIndex = (nextWriteIndex + 1) % capacity
        bufferedSampleCount = min(bufferedSampleCount + 1, capacity)
        totalAcceptedSampleCount += 1
        lastSampleTimestamp = timestamp
        return true
    }

    mutating func reset() {
        for index in storage.indices {
            storage[index] = nil
        }
        nextWriteIndex = 0
        bufferedSampleCount = 0
        totalAcceptedSampleCount = 0
        lastSampleTimestamp = -Double.infinity
    }

    var sampleRateHz: Double? {
        let timestamps = records.suffix(12).map(\.timestamp)
        guard let first = timestamps.first,
              let last = timestamps.last,
              timestamps.count > 1,
              last > first else {
            return nil
        }
        return Double(timestamps.count - 1) / (last - first)
    }

    var deliveryRateHz: Double? {
        let orderedRecords = records
        var distinctDeliveryTimes: [TimeInterval] = []
        for record in orderedRecords {
            guard let last = distinctDeliveryTimes.last else {
                distinctDeliveryTimes.append(record.receivedAt)
                continue
            }
            if abs(record.receivedAt - last) < 0.000_001 {
                continue
            }
            // A wall-clock adjustment must not manufacture a negative interval.
            if record.receivedAt > last {
                distinctDeliveryTimes.append(record.receivedAt)
            }
        }

        guard let first = distinctDeliveryTimes.first,
              let last = distinctDeliveryTimes.last,
              distinctDeliveryTimes.count > 1,
              last > first else {
            return nil
        }
        return Double(distinctDeliveryTimes.count - 1) / (last - first)
    }

    var medianSampleInterval: TimeInterval? {
        let timestamps = records.suffix(12).map(\.timestamp)
        let intervals = zip(timestamps, timestamps.dropFirst())
            .map { interval in interval.1 - interval.0 }
            .filter { $0.isFinite && $0 > 0 }
            .sorted()
        guard !intervals.isEmpty else { return nil }

        let middle = intervals.count / 2
        if intervals.count.isMultiple(of: 2) {
            return (intervals[middle - 1] + intervals[middle]) / 2
        }
        return intervals[middle]
    }
}
