import SnipCore
import XCTest

final class EditTests: XCTestCase {
    private func edit(_ duration: Double = 300) -> Edit {
        Edit(video: URL(fileURLWithPath: "/tmp/v.mp4"), duration: duration)
    }

    /// The user's example: split at 1:00 and 2:00, delete the middle → minute 1–2 is gone.
    func testRemoveMinuteOneToTwo() {
        var e = edit()
        XCTAssertTrue(e.split(at: 60))
        XCTAssertTrue(e.split(at: 120))
        XCTAssertEqual(e.clips.count, 3)
        XCTAssertTrue(e.delete(1))
        XCTAssertEqual(e.clips, [0..<60, 120..<300])
        XCTAssertEqual(e.resultDuration, 240)
    }

    /// Later splits use edited-video time, so cutting twice removes two different parts.
    func testMultipleCutsUseEditedTime() {
        var e = edit()
        e.split(at: 60); e.split(at: 120); e.delete(1)   // removes 60–120
        e.split(at: 180); e.split(at: 200); e.delete(2)  // edited 180–200 = original 240–260
        XCTAssertEqual(e.clips, [0..<60, 120..<240, 260..<300])
        XCTAssertEqual(e.clipStarts, [0, 60, 180])
    }

    func testEdgesAndLimits() {
        var e = edit(10)
        XCTAssertFalse(e.split(at: 0.05))  // too close to the edge
        XCTAssertFalse(e.split(at: 10))
        XCTAssertFalse(e.delete(0))        // only clip
        e.split(at: 5)
        XCTAssertFalse(e.split(at: 5))     // already a boundary
        XCTAssertEqual(e.clipIndex(at: 4.99), 0)
        XCTAssertEqual(e.clipIndex(at: 5), 1)
        XCTAssertEqual(e.clipIndex(at: 10), 1)  // playhead parked at the very end
        XCTAssertFalse(e.delete(7))
    }
}
