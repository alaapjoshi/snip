import SnipCore
import XCTest

final class EditTests: XCTestCase {
  private func edit(_ duration: Double = 300) -> Edit {
    Edit(video: URL(fileURLWithPath: "/tmp/v.mp4"), duration: duration)
  }

  /// The user's example: split at 1:00 and 2:00, delete the middle → minute 1–2 is gone.
  func testRemoveMinuteOneToTwo() {
    var edited = edit()
    XCTAssertTrue(edited.split(at: 60))
    XCTAssertTrue(edited.split(at: 120))
    XCTAssertEqual(edited.clips.count, 3)
    XCTAssertTrue(edited.delete(1))
    XCTAssertEqual(edited.clips, [0..<60, 120..<300])
    XCTAssertEqual(edited.resultDuration, 240)
  }

  /// Later splits use edited-video time, so cutting twice removes two different parts.
  func testMultipleCutsUseEditedTime() {
    var edited = edit()
    edited.split(at: 60)
    edited.split(at: 120)
    edited.delete(1)
    edited.split(at: 180)
    edited.split(at: 200)
    edited.delete(2)
    XCTAssertEqual(edited.clips, [0..<60, 120..<240, 260..<300])
    XCTAssertEqual(edited.clipStarts, [0, 60, 180])
  }

  func testEdgesAndLimits() {
    var edited = edit(10)
    XCTAssertFalse(edited.split(at: 0.05))  // too close to the edge
    XCTAssertFalse(edited.split(at: 10))
    XCTAssertFalse(edited.delete(0))  // only clip
    edited.split(at: 5)
    XCTAssertFalse(edited.split(at: 5))  // already a boundary
    XCTAssertEqual(edited.clipIndex(at: 4.99), 0)
    XCTAssertEqual(edited.clipIndex(at: 5), 1)
    XCTAssertEqual(edited.clipIndex(at: 10), 1)  // playhead parked at the very end
    XCTAssertFalse(edited.delete(7))
  }
}
