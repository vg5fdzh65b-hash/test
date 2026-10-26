import SwiftUI

struct RootView: View {
    @Environment(JourneyStore.self) private var store
    @State private var router = AppRouter.shared
    @State private var selectedTab = AppRouter.initialTab

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView()
            }
            .tag(AppRouter.Tab.today)
            .tabItem { Label("Heute", systemImage: "sun.max.fill") }

            NavigationStack {
                PrayerListView()
            }
            .tag(AppRouter.Tab.prayers)
            .tabItem { Label("Gebete", systemImage: "hands.sparkles.fill") }

            NavigationStack {
                HistoryView()
            }
            .tag(AppRouter.Tab.reflect)
            .tabItem { Label("Rückblick", systemImage: "clock.arrow.circlepath") }

            NavigationStack {
                ExploreView()
            }
            .tag(AppRouter.Tab.explore)
            .tabItem { Label("Entdecken", systemImage: "safari.fill") }

            NavigationStack {
                SettingsView()
            }
            .tag(AppRouter.Tab.settings)
            .tabItem { Label("Einstellungen", systemImage: "gearshape") }
        }
        .tint(.closerIndigo)
        .onOpenURL { url in
            if router.handle(url) { selectedTab = .today }
        }
        .onChange(of: router.pendingDestination) { _, destination in
            if destination != nil { selectedTab = .today }
        }
        .sheet(isPresented: Binding(
            get: { !store.hasSeenWelcome },
            set: { if !$0 { store.hasSeenWelcome = true } }
        )) {
            WelcomeView()
                .interactiveDismissDisabled()
        }
    }
}
