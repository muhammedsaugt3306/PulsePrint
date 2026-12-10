import XCTest
@testable import LoopLabCore

final class WorkspaceTests: XCTestCase {
    func testStartingNewSessionReplacesCurrentSession() async {
        let store = JamSessionStore()
        let firstDate = Date(timeIntervalSince1970: 100)
        let secondDate = Date(timeIntervalSince1970: 200)

        let first = await store.startNewSession(at: firstDate)
        let second = await store.startNewSession(at: secondDate)
        let current = await store.currentSession()

        XCTAssertNotEqual(first.id, second.id)
        XCTAssertEqual(first.createdAt, firstDate)
        XCTAssertEqual(second.createdAt, secondDate)
        XCTAssertEqual(current, second)
    }

    func testStaleSessionCannotClearNewerSession() async {
        let store = JamSessionStore()
        let first = await store.startNewSession()
        let second = await store.startNewSession()

        await store.clearCurrentSession(matching: first.id)
        let currentAfterStaleClear = await store.currentSession()
        XCTAssertEqual(currentAfterStaleClear, second)

        await store.clearCurrentSession(matching: second.id)
        let currentAfterMatchingClear = await store.currentSession()
        XCTAssertNil(currentAfterMatchingClear)
    }

    func testSavedLoopSummaryFormatsDurationWithoutNegativeValues() {
        let summary = SavedLoopSummary(
            title: "First groove",
            kitName: "Afro Groove",
            durationSeconds: 125,
            createdAt: Date(timeIntervalSince1970: 100)
        )
        let negativeDuration = SavedLoopSummary(
            title: "Short loop",
            kitName: "Afro Groove",
            durationSeconds: -5,
            createdAt: Date(timeIntervalSince1970: 100)
        )

        XCTAssertEqual(summary.formattedDuration, "2:05")
        XCTAssertEqual(negativeDuration.formattedDuration, "0:00")
    }
}
