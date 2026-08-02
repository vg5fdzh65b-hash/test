import SwiftUI

struct WelcomeView: View {
    @Environment(JourneyStore.self) private var store

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.closerCream, .closerLavender.opacity(0.7)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: 28) {
                        Spacer(minLength: 32)

                        Image(systemName: "rays")
                            .font(.system(size: 54, weight: .light))
                            .foregroundStyle(Color.closerIndigo)
                            .accessibilityHidden(true)

                        VStack(spacing: 12) {
                            Text("Closer")
                                .font(.system(.largeTitle, design: .serif, weight: .semibold))
                            Text("A Daily Journey with God")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                            Text("Nimm dir jeden Tag ein paar ruhige Minuten, um Gott näherzukommen.")
                                .font(.title3)
                                .multilineTextAlignment(.center)
                                .padding(.top, 8)
                        }

                        Spacer(minLength: 32)

                        Button("Erste Journey beginnen") {
                            store.hasSeenWelcome = true
                        }
                        .buttonStyle(PrimaryButtonStyle())

                        Text("Kein Konto nötig. Deine Reflexionen bleiben auf diesem Gerät.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(32)
                    .frame(maxWidth: 560, minHeight: proxy.size.height)
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }
}
