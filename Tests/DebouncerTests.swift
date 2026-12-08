import XCTest
@testable import Avro_Keyboard

@MainActor
final class DebouncerTests: XCTestCase {

    func testActionRunsAfterDelay() async throws {
        let debouncer = Debouncer()
        var runs = 0
        debouncer.schedule(after: .milliseconds(30)) { runs += 1 }

        XCTAssertEqual(runs, 0)
        XCTAssertTrue(debouncer.isPending)

        try await Task.sleep(for: .milliseconds(400))
        XCTAssertEqual(runs, 1)
        XCTAssertFalse(debouncer.isPending)
    }

    func testReschedulingRunsOnlyTheLatestAction() async throws {
        let debouncer = Debouncer()
        var ran: [String] = []
        debouncer.schedule(after: .milliseconds(100)) { ran.append("first") }
        debouncer.schedule(after: .milliseconds(30)) { ran.append("second") }

        try await Task.sleep(for: .milliseconds(500))
        XCTAssertEqual(ran, ["second"])
    }

    func testCancelPreventsTheAction() async throws {
        let debouncer = Debouncer()
        var runs = 0
        debouncer.schedule(after: .milliseconds(30)) { runs += 1 }
        debouncer.cancel()

        XCTAssertFalse(debouncer.isPending)
        try await Task.sleep(for: .milliseconds(300))
        XCTAssertEqual(runs, 0)
    }

    func testFlushRunsImmediatelyAndOnlyOnce() async throws {
        let debouncer = Debouncer()
        var runs = 0
        debouncer.schedule(after: .milliseconds(100)) { runs += 1 }

        XCTAssertTrue(debouncer.flush())
        XCTAssertEqual(runs, 1)
        XCTAssertFalse(debouncer.isPending)

        // The original timer must not fire it a second time.
        try await Task.sleep(for: .milliseconds(400))
        XCTAssertEqual(runs, 1)
    }

    func testFlushWithNothingPendingReturnsFalse() {
        XCTAssertFalse(Debouncer().flush())
    }

    func testCanScheduleAgainAfterFiring() async throws {
        let debouncer = Debouncer()
        var runs = 0
        debouncer.schedule(after: .milliseconds(20)) { runs += 1 }
        try await Task.sleep(for: .milliseconds(300))
        debouncer.schedule(after: .milliseconds(20)) { runs += 1 }
        try await Task.sleep(for: .milliseconds(300))
        XCTAssertEqual(runs, 2)
    }
}
