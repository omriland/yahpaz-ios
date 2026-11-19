import XCTest
@testable import YahpazDomain

final class AppUpdateTests: XCTestCase {
    func testForceWhenCurrentIsBelowMin() {
        XCTAssertTrue(needsForceUpdate(currentBuild: 1, minBuild: 2))
        XCTAssertTrue(needsForceUpdate(currentBuild: 2, minBuild: 10))
    }

    func testAllowWhenCurrentMeetsOrExceedsMin() {
        XCTAssertFalse(needsForceUpdate(currentBuild: 2, minBuild: 2))
        XCTAssertFalse(needsForceUpdate(currentBuild: 3, minBuild: 2))
    }

    func testSoftUpdateOfferedWhenNewerBuildIsOut() {
        XCTAssertTrue(offersSoftUpdate(currentBuild: 18, latestBuild: 19, minBuild: 16, dismissedBuild: 0))
    }

    func testNoSoftUpdateWhenCurrentOrNoLatest() {
        XCTAssertFalse(offersSoftUpdate(currentBuild: 19, latestBuild: 19, minBuild: 16, dismissedBuild: 0))
        XCTAssertFalse(offersSoftUpdate(currentBuild: 18, latestBuild: nil, minBuild: 16, dismissedBuild: 0))
    }

    func testNoSoftUpdateWhenForceUpdateApplies() {
        XCTAssertFalse(offersSoftUpdate(currentBuild: 15, latestBuild: 19, minBuild: 16, dismissedBuild: 0))
    }

    func testDismissalLastsUntilANewerBuild() {
        XCTAssertFalse(offersSoftUpdate(currentBuild: 18, latestBuild: 19, minBuild: 16, dismissedBuild: 19))
        XCTAssertTrue(offersSoftUpdate(currentBuild: 18, latestBuild: 20, minBuild: 16, dismissedBuild: 19))
    }
}
