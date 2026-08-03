import SwiftUI

@main
struct CloserWatchApp: App {
    @State private var store = WatchJourneyStore()

    var body: some Scene {
        WindowGroup {
            WatchHomeView()
                .environment(store)
        }
    }
}
