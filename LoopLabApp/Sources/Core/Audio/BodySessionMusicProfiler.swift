import Foundation
import LoopLabCore

/// Converts accepted, in-memory SmartSpectra history into one deterministic
/// musical identity for the current sensing session. No UUID, wall-clock time
/// or random number is part of the fingerprint: the identity comes from the
/// accepted body-signal values themselves.
struct BodySessionMusicProfiler: Sendable {
    func makeProfile(
        snapshot: SensingSignalSnapshot,
        history: SensingSignalHistorySnapshot,
        now: TimeInterval = Date().timeIntervalSince1970
    ) -> BodyDrivenMusicalProfile? {
        guard now.isFinite else { return nil }

        let pulse = acceptedMedian(
            history.pulseRate,
            now: now,
            maximumAge: 8,
            minimumConfidence: 40,
            range: 45...150
        ) ?? usableCurrent(
            snapshot.pulseRate,
            blocked: snapshot.validation?.blocks(.pulseRate) != false,
            now: now,
            range: 45...150
        )

        let breath = acceptedMedian(
            history.breathingRate,
            now: now,
            maximumAge: 12,
            minimumConfidence: 40,
            range: 6...30
        ) ?? usableCurrent(
            snapshot.breathingRate,
            blocked: snapshot.validation?.blocks(.breathingRate) != false,
            now: now,
            range: 6...30
        )

        let chest = chestShape(
            history.chestTrace,
            now: now,
            blocked: snapshot.validation?.blocks(.chestBreathing) != false
        )

        guard pulse != nil || breath != nil || chest != nil else { return nil }

        let pulseEnergy = pulse.map { normalize($0, lower: 45, upper: 150) } ?? 0.5
        let breathingEnergy = breath.map { normalize($0, lower: 6, upper: 30) } ?? 0.5
        let chestPosition = chest?.position ?? 0.5
        let chestMotion = chest?.motion ?? 0.0
        let presenceMask = (pulse == nil ? 0 : 1)
            + (breath == nil ? 0 : 2)
            + (chest == nil ? 0 : 4)

        let seed = fingerprintSeed([
            pulseEnergy,
            breathingEnergy,
            chestPosition,
            chestMotion,
            Double(presenceMask) / 7.0
        ])

        return BodyDrivenMusicalProfile(
            pulseEnergy: pulseEnergy,
            breathingEnergy: breathingEnergy,
            chestPosition: chestPosition,
            chestMotion: chestMotion,
            fingerprintSeed: seed
        )
    }

    private func acceptedMedian(
        _ records: [SensingSampleRecord<Double>],
        now: TimeInterval,
        maximumAge: TimeInterval,
        minimumConfidence: Double,
        range: ClosedRange<Double>
    ) -> Double? {
        let values = records.compactMap { record -> Double? in
            guard record.value.isFinite,
                  range.contains(record.value),
                  record.timestamp.isFinite,
                  record.timestamp <= now,
                  now - record.timestamp <= maximumAge,
                  record.stable,
                  (record.confidence ?? 100) >= minimumConfidence else {
                return nil
            }
            return record.value
        }.sorted()
        guard !values.isEmpty else { return nil }
        let middle = values.count / 2
        if values.count.isMultiple(of: 2) {
            return (values[middle - 1] + values[middle]) / 2
        }
        return values[middle]
    }

    private func usableCurrent(
        _ sample: TimedSignalSample<Double>?,
        blocked: Bool,
        now: TimeInterval,
        range: ClosedRange<Double>
    ) -> Double? {
        guard !blocked,
              let sample,
              sample.value.isFinite,
              range.contains(sample.value),
              sample.isUsable(at: now, maximumAge: 3, minimumConfidence: 40) else {
            return nil
        }
        return sample.value
    }

    private func chestShape(
        _ records: [SensingSampleRecord<Double>],
        now: TimeInterval,
        blocked: Bool
    ) -> (position: Double, motion: Double)? {
        guard !blocked else { return nil }
        let values = records.compactMap { record -> Double? in
            guard record.value.isFinite,
                  record.timestamp.isFinite,
                  record.timestamp <= now,
                  now - record.timestamp <= 8,
                  record.stable else {
                return nil
            }
            return record.value
        }
        guard values.count >= 12,
              let minimum = values.min(),
              let maximum = values.max(),
              maximum - minimum > 1e-9 else {
            return nil
        }

        let normalized = values.map { ($0 - minimum) / (maximum - minimum) }
        let tailCount = max(normalized.count / 5, 1)
        let position = normalized.suffix(tailCount).reduce(0, +) / Double(tailCount)
        let mean = normalized.reduce(0, +) / Double(normalized.count)
        let variance = normalized.reduce(0) { partial, value in
            let delta = value - mean
            return partial + delta * delta
        } / Double(normalized.count)
        let motion = min(max(sqrt(variance) * 2.8, 0), 1)
        return (position, motion)
    }

    private func normalize(_ value: Double, lower: Double, upper: Double) -> Double {
        min(max((value - lower) / (upper - lower), 0), 1)
    }

    private func fingerprintSeed(_ values: [Double]) -> UInt64 {
        // FNV-1a over quantized normalized signal values. Quantization prevents
        // insignificant floating-point noise from creating a new melody while
        // still leaving thousands of body-derived combinations.
        var hash: UInt64 = 0xcbf29ce484222325
        for value in values {
            let quantized = UInt64((min(max(value, 0), 1) * 1023).rounded())
            var word = quantized
            for _ in 0..<8 {
                hash ^= word & 0xff
                hash &*= 0x100000001b3
                word >>= 8
            }
        }
        return hash
    }
}
