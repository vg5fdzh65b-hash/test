import SwiftUI

struct RootView: View {
    @Environment(JourneyStore.self) private var store
    @State private var selectedTab: Int = {
        if ProcessInfo.processInfo.arguments.contains("-closerPrayerMode") { return 1 }
        if ProcessInfo.processInfo.arguments.contains("-closerInsightsMode") { return 2 }
        if ProcessInfo.processInfo.arguments.contains("-closerExploreMode") { return 3 }
        return 0
    }()

    var body: some View {
        @Bindable var store = store

        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView()
            }
            .tag(0)
            .tabItem { Label("Heute", systemImage: "sun.max.fill") }

            NavigationStack {
                PrayerListView()
            }
            .tag(1)
            .tabItem { Label("Gebete", systemImage: "hands.sparkles.fill") }

            NavigationStack {
                HistoryView()
            }
            .tag(2)
            .tabItem { Label("Rückblick", systemImage: "clock.arrow.circlepath") }

            NavigationStack {
                ExploreView()
            }
            .tag(3)
            .tabItem { Label("Entdecken", systemImage: "safari.fill") }

            NavigationStack {
                SettingsView()
            }
            .tag(4)
            .tabItem { Label("Einstellungen", systemImage: "gearshape") }
        }
        .tint(.closerIndigo)
        .sheet(isPresented: Binding(
            get: { !store.hasSeenWelcome },
            set: { if !$0 { store.hasSeenWelcome = true } }
        )) {
            WelcomeView()
                .interactiveDismissDisabled()
        }
    }
}
