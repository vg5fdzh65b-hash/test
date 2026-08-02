import SwiftUI

struct HomeView: View {
    @Environment(JourneyStore.self) private var store
    private let journey = SampleJourney.today
    private let season = LiturgicalSeason.current()
    private let naturalSeason = NaturalSeason.current()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.closerIndigo)
                    Text(greeting)
                        .font(.system(.largeTitle, design: .serif, weight: .semibold))
                }

                seasonHero

                journeyCard

            }
            .padding(24)
            .padding(.bottom, 88)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .background(Color.closerCream.opacity(0.45))
        .navigationTitle("Heute")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var seasonHero: some View {
        ZStack(alignment: .bottomLeading) {
            Image(season.imageName)
                .resizable()
                .scaledToFill()
                .frame(height: 220)
                .frame(maxWidth: .infinity)
                .clipped()

            LinearGradient(
                colors: [.clear, .black.opacity(0.72)],
                startPoint: .center,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 5) {
                Text("\(naturalSeason.title) · \(season.title)".uppercased())
                    .font(.caption.weight(.bold))
                    .tracking(1.2)
                Text(season.emotion)
                    .font(.system(.title3, design: .serif, weight: .semibold))
            }
            .foregroundStyle(.white)
            .padding(20)
        }
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(season.title), \(season.emotion)")
    }

    private var journeyCard: some View {
        VStack(alignment: .leading, spacing: 22) {
            Image(systemName: store.hasCompletedToday ? "checkmark.circle.fill" : "sun.horizon.fill")
                .font(.system(size: 38, weight: .light))
                .foregroundStyle(Color.closerIndigo)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 8) {
                Text(store.hasCompletedToday ? "Journey abgeschlossen" : journey.title)
                    .font(.system(.title, design: .serif, weight: .semibold))
                Text(store.hasCompletedToday ? "Dein Moment mit Gott ist sicher bewahrt." : journey.subtitle)
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            Label(
                String(
                    format: AppText.localized("Etwa %d Minuten"),
                    journey.estimatedMinutes
                ),
                systemImage: "clock"
            )
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)

            if !store.hasCompletedToday {
                NavigationLink {
                    JourneyView(journey: journey)
                } label: {
                    Text(store.activeStep > 0 ? "Journey fortsetzen" : "Journey beginnen")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())
            } else if let completion = store.completions.first,
                      Calendar.current.isDateInToday(completion.completedAt),
                      completion.feedback == nil {
                feedbackPrompt(for: completion)
            }
        }
        .padding(28)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.07), radius: 20, y: 10)
    }

    private func feedbackPrompt(for completion: JourneyCompletion) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("War diese Journey heute hilfreich?")
                .font(.headline)

            HStack(spacing: 10) {
                Button {
                    store.setFeedback(.helpful, for: completion.id)
                } label: {
                    Label("Hilfreich", systemImage: "hand.thumbsup")
                }
                .buttonStyle(.borderedProminent)
                .tint(season.accentColor)

                Button {
                    store.setFeedback(.notHelpful, for: completion.id)
                } label: {
                    Label("Nicht hilfreich", systemImage: "hand.thumbsdown")
                }
                .buttonStyle(.bordered)
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        if hour < 11 { return AppText.localized("Guten Morgen") }
        if hour < 18 { return AppText.localized("Schön, dass du da bist") }
        return AppText.localized("Komm zur Ruhe")
    }
}
