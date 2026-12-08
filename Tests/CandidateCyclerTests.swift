import XCTest
@testable import Avro_Keyboard

final class CandidateCyclerTests: XCTestCase {

    func testForwardAdvancesByOne() {
        XCTAssertEqual(CandidateCycler.next(from: 0, count: 5, backwards: false), 1)
        XCTAssertEqual(CandidateCycler.next(from: 3, count: 5, backwards: false), 4)
    }

    func testForwardWrapsFromLastToFirst() {
        XCTAssertEqual(CandidateCycler.next(from: 4, count: 5, backwards: false), 0)
    }

    func testBackwardsMovesBackByOne() {
        XCTAssertEqual(CandidateCycler.next(from: 4, count: 5, backwards: true), 3)
        XCTAssertEqual(CandidateCycler.next(from: 1, count: 5, backwards: true), 0)
    }

    func testBackwardsWrapsFromFirstToLast() {
        XCTAssertEqual(CandidateCycler.next(from: 0, count: 5, backwards: true), 4)
    }

    func testTwoCandidatesToggleBothWays() {
        XCTAssertEqual(CandidateCycler.next(from: 0, count: 2, backwards: false), 1)
        XCTAssertEqual(CandidateCycler.next(from: 1, count: 2, backwards: false), 0)
        XCTAssertEqual(CandidateCycler.next(from: 0, count: 2, backwards: true), 1)
        XCTAssertEqual(CandidateCycler.next(from: 1, count: 2, backwards: true), 0)
    }

    func testNothingToCycleWithFewerThanTwoCandidates() {
        XCTAssertNil(CandidateCycler.next(from: 0, count: 0, backwards: false))
        XCTAssertNil(CandidateCycler.next(from: 0, count: 1, backwards: false))
        XCTAssertNil(CandidateCycler.next(from: 0, count: 1, backwards: true))
    }

    func testOutOfRangeIndexIsClamped() {
        // A stale index (e.g. left over from a longer previous list) must not crash or skip.
        XCTAssertEqual(CandidateCycler.next(from: 99, count: 3, backwards: false), 0)
        XCTAssertEqual(CandidateCycler.next(from: 99, count: 3, backwards: true), 1)
        XCTAssertEqual(CandidateCycler.next(from: -5, count: 3, backwards: false), 1)
    }
}
