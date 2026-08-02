import SwiftUI

struct HomeView: View {
    @Environment(JourneyStore.self) private var store
    private let journey = SampleJourney.today
    private let season = LiturgicalSeason.current()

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

                Text("Ein Schritt nach dem anderen. Es gibt nichts nachzuholen.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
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
                Text(season.title.uppercased())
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

            Label("Etwa \(journey.estimatedMinutes) Minuten", systemImage: "clock")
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
            }
        }
        .padding(28)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.07), radius: 20, y: 10)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        if hour < 11 { return "Guten Morgen" }
        if hour < 18 { return "Schön, dass du da bist" }
        return "Komm zur Ruhe"
    }
}
