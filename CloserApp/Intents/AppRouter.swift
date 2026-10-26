import Foundation
import Observation

/// One-shot navigation requests from Siri, Shortcuts and widgets. Each window keeps its own
/// selected tab; a request only asks the window that handles it to show Today.
@MainActor
@Observable
final class AppRouter {
    enum Tab: Int {
        case today, prayers, reflect, explore, settings
    }

    enum Destination: String {
        case journey
        case stillness
        case psalm
    }

    static let shared = AppRouter()

    var pendingDestination: Destination?

    /// The tab a new window opens on. Launch arguments select a tab for store screenshots.
    static var initialTab: Tab {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-closerPrayerMode") { return .prayers }
        if arguments.contains("-closerInsightsMode") { return .reflect }
        if arguments.contains("-closerExploreMode") { return .explore }
        return .today
    }

    private init() {
#if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        // Store screenshots open a specific moment directly.
        if arguments.contains("-closerJourneyMode") {
            pendingDestination = .journey
        } else if arguments.contains("-closerStillnessMode") {
            pendingDestination = .stillness
        }
#endif
    }

    func open(_ destination: Destination) {
        pendingDestination = destination
    }

    /// Accepts `closer://journey`, `closer://stillness` and `closer://psalm` from widgets.
    /// Returns false for links that are not Closer links.
    @discardableResult
    func handle(_ url: URL) -> Bool {
        guard url.scheme == "closer" else { return false }
        if let destination = Destination(rawValue: url.host() ?? "") {
            open(destination)
        }
        return true
    }
}
