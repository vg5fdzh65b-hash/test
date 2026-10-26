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
                        Spacer(minLength: 24)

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

                        VStack(alignment: .leading, spacing: 16) {
                            promise(
                                symbol: "text.book.closed",
                                title: "Jeden Tag neu",
                                detail: "Ein Psalm, ein Impuls und ein Gebet – passend zum Kirchenjahr."
                            )
                            promise(
                                symbol: "wind",
                                title: "Auch für volle Tage",
                                detail: "Vorlesen lassen oder eine Minute Stille mit einem Atemgebet."
                            )
                            promise(
                                symbol: "lock.shield",
                                title: "Privat und ohne Druck",
                                detail: "Kein Konto, keine Werbung, keine Serien, die verloren gehen."
                            )
                        }
                        .padding(20)
                        .background(Color.closerCard.opacity(0.7))
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                        Spacer(minLength: 24)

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

    private func promise(symbol: String, title: LocalizedStringKey, detail: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(Color.closerIndigo)
                .frame(width: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
