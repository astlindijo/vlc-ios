// VLC for iOS. Refer to the COPYING file of the official project for license.

import XCTest
@testable import VLC

final class VideoPlayerControlsTests: XCTestCase {
    func testLinkedIntervalsUseForwardSettingForBothDirections() {
        let intervals = PlayerSeekIntervals(backward: 5, forward: 60, linked: true)
        XCTAssertEqual(intervals.backward, 60)
        XCTAssertEqual(intervals.forward, 60)
    }

    @MainActor
    func testSeekLabelsFollowIndependentIntervalsAndRefresh() {
        let controls = VideoPlayerControls()
        controls.setupAccessibility()
        controls.updateSkipButtons(PlayerSeekIntervals(backward: 5, forward: 30))

        let backward = controls.backwardButton.accessibilityLabel
        let forward = controls.forwardButton.accessibilityLabel
        XCTAssertTrue(backward?.contains(NSLocalizedString("BWD_BUTTON", comment: "")) == true)
        XCTAssertTrue(forward?.contains(NSLocalizedString("FWD_BUTTON", comment: "")) == true)

        controls.updateSkipButtons(PlayerSeekIntervals(backward: 30, forward: 5))
        XCTAssertNotEqual(backward, controls.backwardButton.accessibilityLabel)
        XCTAssertNotEqual(forward, controls.forwardButton.accessibilityLabel)
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = .second
        formatter.unitsStyle = .full
        XCTAssertTrue(controls.backwardButton.accessibilityLabel?.contains(formatter.string(from: 30)!) == true)
        XCTAssertTrue(controls.forwardButton.accessibilityLabel?.contains(formatter.string(from: 5)!) == true)
    }

    @MainActor
    func testSideButtonsAcceptNearMissesAboveAndBelowOnly() {
        let controls = VideoPlayerControls()
        let button = controls.forwardButton
        button.bounds = CGRect(x: 0, y: 0, width: 44, height: 44)
        XCTAssertTrue(button.point(inside: CGPoint(x: 22, y: -5), with: nil))
        XCTAssertTrue(button.point(inside: CGPoint(x: 22, y: 49), with: nil))
        XCTAssertFalse(button.point(inside: CGPoint(x: -5, y: 22), with: nil))
    }
}
