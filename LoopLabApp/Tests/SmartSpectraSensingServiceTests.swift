import XCTest
@testable import LoopLab

@MainActor
final class SmartSpectraSensingServiceTests: XCTestCase {
    func testServiceStartsDormantWithPrivacyFirstConfiguration() {
        let service = SmartSpectraSensingService()

        XCTAssertEqual(service.phase, .configured)
        XCTAssertFalse(service.isCaptureActive)
        XCTAssertNil(service.lastFailure)
        XCTAssertEqual(
            service.configurationSummary,
            SensingConfigurationSummary(
                telemetryEnabled: false,
                imageOutputEnabled: false,
                requestedMetrics: [
                    .chestBreathing,
                    .abdomenBreathing,
                    .breathingRate,
                    .pulseRate,
                    .expressions,
                ]
            )
        )
    }

    func testBlankCredentialFailsBeforeAnyCaptureStarts() async {
        let service = SmartSpectraSensingService()

        let started = await service.start(apiKey: "   ")

        XCTAssertFalse(started)
        XCTAssertEqual(service.phase, .failed)
        XCTAssertEqual(service.lastFailure?.code, .missingCredential)
        XCTAssertFalse(service.isCaptureActive)
    }

    func testDormantSnapshotDoesNotInventMetrics() {
        let service = SmartSpectraSensingService()
        let snapshot = service.latestSnapshot()

        XCTAssertNil(snapshot.pulseRate)
        XCTAssertNil(snapshot.breathingRate)
        XCTAssertNil(snapshot.chestTrace)
        XCTAssertNil(snapshot.abdomenTrace)
        XCTAssertNil(snapshot.expression)
    }

    func testRepeatedDormantStopIsSafeAndLeavesServiceConfigured() async {
        let service = SmartSpectraSensingService()

        await service.stop()
        await service.stop()

        XCTAssertEqual(service.phase, .configured)
        XCTAssertFalse(service.isCaptureActive)
        XCTAssertNil(service.lastFailure)
    }
}
