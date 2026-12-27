import XCTest
@testable import LoopLab

final class LiveJamTraceProjectionTests: XCTestCase {
    private func record(_ t: Double, _ value: Double, stable: Bool = true) -> SensingSampleRecord<Double> {
        .init(value: value, timestamp: t, receivedAt: t, confidence: nil, stable: stable)
    }

    func testProjectsOnlyAcceptedMeasurementsUsingActualTimeIntervals() {
        let samples = [
            record(94, 2), record(95, 3), record(95.5, 4),
            record(96, 2), record(98, 3), record(99.5, 2),
            record(100, 100, stable: false), record(101, 100)
        ]
        let points = LiveJamTraceProjection.points(from: samples, now: 100)
        XCTAssertEqual(points.count, 6)
        guard points.count == 6 else { return }
        XCTAssertEqual(Double(points.first?.x ?? -1), 0, accuracy: 1e-6)
        XCTAssertEqual(Double(points[1].x), 1 / 5.5, accuracy: 1e-6)
        XCTAssertEqual(Double(points[2].y), 0, accuracy: 1e-6)
        XCTAssertEqual(Double(points.last?.x ?? -1), 1, accuracy: 1e-6)
        XCTAssertEqual(Double(points.last?.y ?? -1), 1, accuracy: 1e-6)
    }

    func testNoWaveformForStaleFlatOrInvalidInput() {
        let samples = (0..<6).map { record(90 + Double($0), Double($0)) }
        XCTAssertTrue(LiveJamTraceProjection.points(from: samples, now: 100).isEmpty)
        let flat = (0..<6).map { record(94 + Double($0), 2) }
        XCTAssertTrue(LiveJamTraceProjection.points(from: flat, now: 100).isEmpty)
        let invalid = (0..<6).map { record(94 + Double($0), .nan) }
        XCTAssertTrue(LiveJamTraceProjection.points(from: invalid, now: 100).isEmpty)
    }
}
