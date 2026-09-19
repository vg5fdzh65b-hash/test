import SwiftUI

struct HomeView: View {
    @Environment(JourneyStore.self) private var store
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    private let season = LiturgicalSeason.current()
    private var journey: Journey { SampleJourney.journey(for: season) }
    private var dailyPsalm: DailyPsalm { DailyPsalm.current(catholicMode: store.catholicMode) }
    private var naturalSeason: NaturalSeason {
        NaturalSeason.current(hemisphere: store.hemisphere)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.closerIndigo)
                        .lineLimit(2)
                        .minimumScaleFactor(0.72)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(greeting)
                        .font(.system(.largeTitle, design: .serif, weight: .semibold))
                        .lineLimit(2)
                        .minimumScaleFactor(0.72)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.horizontal, dynamicTypeSize.isAccessibilitySize ? 12 : 0)

                if usesWideLayout {
                    HStack(alignment: .top, spacing: 28) {
                        seasonHero
                        journeyCard
                    }
                    dailyPsalmCard
                    journeyOverview
                } else {
                    seasonHero
                    dailyPsalmCard
                    journeyCard
                }

            }
            .frame(maxWidth: 1100)
            .padding(24)
            .padding(.bottom, 88)
            .frame(maxWidth: .infinity)
        }
        .background {
            LinearGradient(
                colors: naturalSeason.backgroundColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .opacity(0.7)
        }
        .navigationTitle("Heute")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var seasonHero: some View {
        ZStack(alignment: .bottomLeading) {
            Image(season.imageName)
                .resizable()
                .scaledToFill()
                .frame(height: seasonalCardHeight)
                .frame(maxWidth: .infinity)
                .clipped()
                .colorMultiply(naturalSeason.heroTint)

            LinearGradient(
                colors: [naturalSeason.heroTint.opacity(0.26), .clear],
                startPoint: .topLeading,
                endPoint: .center
            )

            LinearGradient(
                colors: [.clear, .black.opacity(0.72)],
                startPoint: .center,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 5) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) { seasonLabels }
                    VStack(alignment: .leading, spacing: 4) { seasonLabels }
                }
                Text(season.emotion)
                    .font(.system(.title3, design: .serif, weight: .semibold))
            }
            .foregroundStyle(.white)
            .padding(20)
        }
        .frame(height: seasonalCardHeight)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(naturalSeason.title), \(season.title), \(season.emotion)")
    }

    @ViewBuilder
    private var seasonLabels: some View {
        Label(naturalSeason.title, systemImage: naturalSeason.systemImage)
            .font(.caption.weight(.bold))
            .textCase(.uppercase)
            .tracking(1.1)
        Text(season.title)
            .font(.caption.weight(.bold))
            .textCase(.uppercase)
            .tracking(1.1)
    }

    private var seasonalCardHeight: CGFloat {
        if dynamicTypeSize.isAccessibilitySize { return 300 }
        return usesWideLayout ? 330 : 220
    }

    private var usesWideLayout: Bool {
        horizontalSizeClass == .regular && !dynamicTypeSize.isAccessibilitySize
    }

    private var journeyOverview: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Deine Journey heute")
                .font(.system(.title2, design: .serif, weight: .semibold))

            LazyVGrid(
                columns: Array(
                    repeating: GridItem(.flexible(), spacing: 14),
                    count: dynamicTypeSize.isAccessibilitySize ? 1 : 3
                ),
                spacing: 14
            ) {
                ForEach(journey.steps) { step in
                    Label(step.kind.title, systemImage: step.kind.systemImage)
                        .font(.headline)
                        .foregroundStyle(season.accentColor)
                        .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
                        .padding(.horizontal, 16)
                        .background(season.accentColor.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
        }
        .padding(.top, 6)
    }

    private var dailyPsalmCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Label(AppText.localized("Psalm des Tages"), systemImage: "text.book.closed.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(season.accentColor)
                Spacer(minLength: 12)
                Text(dailyPsalm.theme)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            Text(dailyPsalm.text)
                .font(.system(.title3, design: .serif, weight: .medium))
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 4) {
                Text(dailyPsalm.citation)
                    .font(.subheadline.weight(.semibold))
                Text(dailyPsalm.selectionReason)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if store.catholicMode {
                    Text(AppText.localized("Saisonal kuratiert · kein offizieller Messtext"))
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { dailyPsalmActions }
                VStack(alignment: .leading, spacing: 10) { dailyPsalmActions }
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(season.accentColor.opacity(0.09))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(season.accentColor.opacity(0.16), lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private var dailyPsalmActions: some View {
        Button {
            store.toggleSavedPsalm(dailyPsalm)
        } label: {
            Label(
                store.isPsalmSaved(dailyPsalm)
                    ? AppText.localized("Gemerkt")
                    : AppText.localized("Psalm merken"),
                systemImage: store.isPsalmSaved(dailyPsalm) ? "heart.fill" : "heart"
            )
        }
        .buttonStyle(.bordered)
        .tint(season.accentColor)

        ShareLink(item: "\(dailyPsalm.text)\n\n\(dailyPsalm.citation)\n\nCloser – A Daily Journey with God") {
            Label(AppText.localized("Psalm teilen"), systemImage: "square.and.arrow.up")
        }
        .buttonStyle(.bordered)
        .tint(season.accentColor)
    }

    private var journeyCard: some View {
        VStack(alignment: .leading, spacing: 22) {
            Image(systemName: store.hasCompletedToday ? "checkmark.circle.fill" : "sun.horizon.fill")
                .font(.system(size: 38, weight: .light))
                .foregroundStyle(Color.closerIndigo)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 8) {
                Text(store.hasCompletedToday ? AppText.localized("Journey abgeschlossen") : journey.title)
                    .font(.system(.title, design: .serif, weight: .semibold))
                Text(store.hasCompletedToday ? AppText.localized("Dein Moment mit Gott ist sicher bewahrt.") : journey.subtitle)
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
                    Text(
                        store.activeStep > 0
                            ? AppText.localized("Journey fortsetzen")
                            : AppText.localized("Journey beginnen")
                    )
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())
            } else if let completion = store.completions.first,
                      Calendar.current.isDateInToday(completion.completedAt),
                      completion.feedback == nil || completion.feedbackReason == nil {
                feedbackPrompt(for: completion)
            }
        }
        .padding(28)
        .frame(minHeight: usesWideLayout ? seasonalCardHeight : 0, alignment: .top)
        .frame(maxWidth: .infinity)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.07), radius: 20, y: 10)
    }

    private func feedbackPrompt(for completion: JourneyCompletion) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if completion.feedback == nil {
                Text("War diese Journey heute hilfreich?")
                    .font(.headline)

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) { feedbackButtons(for: completion) }
                    VStack(alignment: .leading, spacing: 10) { feedbackButtons(for: completion) }
                }
            } else {
                Text(
                    completion.feedback == .helpful
                        ? AppText.localized("Was war besonders hilfreich?")
                        : AppText.localized("Was sollten wir verbessern?")
                )
                    .font(.headline)
                Text("Optional · bleibt auf diesem Gerät")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 132), spacing: 10)], spacing: 10) {
                    ForEach(JourneyFeedbackReason.allCases) { reason in
                        Button {
                            store.setFeedbackReason(reason, for: completion.id)
                        } label: {
                            Label(reason.title, systemImage: reason.systemImage)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private func feedbackButtons(for completion: JourneyCompletion) -> some View {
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

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        if hour < 11 { return AppText.localized("Guten Morgen") }
        if hour < 18 { return AppText.localized("Schön, dass du da bist") }
        return AppText.localized("Komm zur Ruhe")
    }
}
