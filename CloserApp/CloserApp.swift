import SwiftUI

@main
struct CloserApp: App {
    @State private var store = JourneyStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
        }
    }
}
