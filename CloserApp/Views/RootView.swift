import SwiftUI

struct RootView: View {
    @Environment(JourneyStore.self) private var store
    @State private var selectedTab = ProcessInfo.processInfo.arguments.contains("-closerInsightsMode") ? 1 : 0

    var body: some View {
        @Bindable var store = store

        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView()
            }
            .tag(0)
            .tabItem { Label("Heute", systemImage: "sun.max.fill") }

            NavigationStack {
                HistoryView()
            }
            .tag(1)
            .tabItem { Label("Rückblick", systemImage: "clock.arrow.circlepath") }

            NavigationStack {
                SettingsView()
            }
            .tag(2)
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
