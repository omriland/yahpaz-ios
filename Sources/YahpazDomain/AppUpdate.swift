import Foundation

/// True when the installed build is below the server minimum (hard force update).
public func needsForceUpdate(currentBuild: Int, minBuild: Int) -> Bool {
    currentBuild < minBuild
}

/// True when a newer build is out, the installed one is still allowed, and the user has not
/// already dismissed the prompt for that build. `dismissedBuild` is 0 when never dismissed.
public func offersSoftUpdate(currentBuild: Int, latestBuild: Int?, minBuild: Int, dismissedBuild: Int) -> Bool {
    guard let latest = latestBuild else { return false }
    return currentBuild >= minBuild && currentBuild < latest && dismissedBuild < latest
}
