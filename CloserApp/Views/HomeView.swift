import SwiftUI
import StoreKit

struct HomeView: View {
    @Environment(JourneyStore.self) private var store
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.requestReview) private var requestReview
    @State private var router = AppRouter.shared
    @State private var reader = SpeechReader.shared
    /// Captured when the journey opens, so a re-render after midnight never swaps it underneath the reader.
    @State private var openJourney: Journey?
    @State private var showingStillness = false
    @State private var reviewDay: ReviewDay?
    @State private var psalmScrollRequest = 0

    private var season: LiturgicalSeason { LiturgicalSeason.current() }
    private var journey: Journey { SampleJourney.today }
    private var dailyPsalm: DailyPsalm { DailyPsalm.current(catholicMode: store.catholicMode) }
    private var naturalSeason: NaturalSeason {
        NaturalSeason.current(hemisphere: store.hemisphere)
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { _ in
            homeContent
        }
        .navigationDestination(item: $openJourney) { journey in
            JourneyView(journey: journey)
        }
        .navigationDestination(item: $reviewDay) { day in
            JourneyView(journey: SampleJourney.journey(on: day.date), isReview: true)
        }
        .fullScreenCover(isPresented: $showingStillness) {
            StillnessView(season: season)
        }
        .onAppear(perform: handlePendingDestination)
        .onChange(of: router.pendingDestination) { _, _ in handlePendingDestination() }
    }

    private var homeContent: some View {
        ScrollViewReader { proxy in
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header

                if usesWideLayout {
                    HStack(alignment: .top, spacing: 24) {
                        todayHero
                        VStack(spacing: 24) {
                            dailyPsalmCard
                            stillnessCard
                        }
                    }
                    feedbackCardIfNeeded
                    weekStrip
                    journeyOverview
                } else {
                    todayHero
                    feedbackCardIfNeeded
                    dailyPsalmCard
                    weekStrip
                    stillnessCard
                }
            }
            .frame(maxWidth: 1100)
            .padding(.horizontal, dynamicTypeSize.isAccessibilitySize ? 16 : 20)
            .padding(.top, 8)
            .padding(.bottom, 88)
            .frame(maxWidth: .infinity)
        }
        .onChange(of: psalmScrollRequest) { _, _ in
            withAnimation { proxy.scrollTo(Self.psalmCardID, anchor: .top) }
        }
        }
        .background {
            LinearGradient(
                colors: naturalSeason.backgroundColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
        .navigationTitle("Heute")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.closerIndigo)
            Text(greeting)
                .font(.system(.largeTitle, design: .serif, weight: .semibold))
                .lineLimit(2)
                .minimumScaleFactor(0.72)
            if store.isWelcomeBack() {
                Text("Schön, dass du wieder da bist. Es gibt nichts nachzuholen.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Today

    private var todayHero: some View {
        VStack(alignment: .leading, spacing: 16) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { seasonLabels }
                VStack(alignment: .leading, spacing: 4) { seasonLabels }
            }

            Spacer(minLength: usesWideLayout ? 120 : 70)

            VStack(alignment: .leading, spacing: 6) {
                Text(store.hasCompletedToday ? AppText.localized("Für heute bewahrt") : journey.title)
                    .font(.system(.title, design: .serif, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                Text(store.hasCompletedToday ? AppText.localized("Dein Moment mit Gott ist sicher bewahrt.") : journey.subtitle)
                    .font(.headline.weight(.regular))
                    .foregroundStyle(.white.opacity(0.85))
            }

            stepDots

            if store.hasCompletedToday {
                Button {
                    reviewDay = ReviewDay(date: .now)
                } label: {
                    Label(AppText.localized("Noch einmal lesen"), systemImage: "book")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(HeroButtonStyle(prominent: false))
            } else {
                Button {
                    openJourney = SampleJourney.today
                } label: {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 8) {
                            heroStartTitle
                            Text("·")
                            heroMinutes
                        }
                        VStack(spacing: 2) {
                            heroStartTitle
                            heroMinutes
                        }
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(HeroButtonStyle(prominent: true))
            }
        }
        .foregroundStyle(.white)
        .padding(22)
        .frame(maxWidth: .infinity, minHeight: usesWideLayout ? 460 : 380, alignment: .topLeading)
        .background {
            ZStack {
                Image(season.imageName)
                    .resizable()
                    .scaledToFill()
                    .colorMultiply(naturalSeason.heroTint)
                LinearGradient(
                    colors: [.black.opacity(0.35), .clear, .black.opacity(0.78)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .accessibilityHidden(true)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 18, y: 10)
        .accessibilityElement(children: .contain)
    }

    private var heroStartTitle: some View {
        Text(
            store.activeStep(for: journey) > 0
                ? AppText.localized("Journey fortsetzen")
                : AppText.localized("Journey beginnen")
        )
    }

    private var heroMinutes: some View {
        Text(String(format: AppText.localized("%d Min."), journey.estimatedMinutes))
            .fontWeight(.regular)
    }

    @ViewBuilder
    private var seasonLabels: some View {
        Group {
            Label(naturalSeason.title, systemImage: naturalSeason.systemImage)
            Text(season.title)
        }
        .font(.caption.weight(.bold))
        .textCase(.uppercase)
        .tracking(1.1)
    }

    private var stepDots: some View {
        let completed = store.hasCompletedToday ? journey.steps.count : store.activeStep(for: journey)
        return HStack(spacing: 6) {
            ForEach(Array(journey.steps.enumerated()), id: \.element.id) { index, _ in
                Capsule()
                    .fill(.white.opacity(index < completed ? 0.95 : 0.35))
                    .frame(height: 4)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            String(format: AppText.localized("%d von %d Schritten"), completed, journey.steps.count)
        )
    }

    @ViewBuilder
    private var feedbackCardIfNeeded: some View {
        if let completion = store.completions.first,
           Calendar.current.isDateInToday(completion.completedAt),
           completion.feedback == nil || completion.feedbackReason == nil {
            feedbackPrompt(for: completion)
                .padding(22)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.closerCard)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }

    private var journeyOverview: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Deine Journey heute")
                .font(.system(.title3, design: .serif, weight: .semibold))

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
                ForEach(Array(journey.steps.enumerated()), id: \.element.id) { index, step in
                    VStack(alignment: .leading, spacing: 6) {
                        Label(step.kind.title, systemImage: step.kind.systemImage)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(season.accentColor)
                        Text(step.heading)
                            .font(.system(.headline, design: .serif))
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity, minHeight: 72, alignment: .topLeading)
                    .padding(16)
                    .background(Color.closerCard.opacity(index < store.activeStep(for: journey) ? 0.4 : 0.75))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
        }
    }

    // MARK: Psalm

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
        .background(Color.closerCard.opacity(0.75))
        .background(season.accentColor.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(season.accentColor.opacity(0.18), lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
        .id(Self.psalmCardID)
    }

    private static let psalmCardID = "daily-psalm-card"

    private var psalmReaderID: String { "psalm-\(dailyPsalm.number)" }

    @ViewBuilder
    private var dailyPsalmActions: some View {
        Button {
            store.toggleSavedPsalm(dailyPsalm)
        } label: {
            Label(
                store.isPsalmSaved(dailyPsalm)
                    ? AppText.localized("Gemerkt")
                    : AppText.localized("Merken"),
                systemImage: store.isPsalmSaved(dailyPsalm) ? "heart.fill" : "heart"
            )
        }
        .buttonStyle(.bordered)
        .tint(season.accentColor)
        .sensoryFeedback(.selection, trigger: store.isPsalmSaved(dailyPsalm))

        Button {
            reader.toggle(
                id: psalmReaderID,
                text: "\(dailyPsalm.text)\n\(dailyPsalm.citation)",
                pace: store.readingPace
            )
        } label: {
            Label(
                reader.isSpeaking(psalmReaderID) ? AppText.localized("Stopp") : AppText.localized("Anhören"),
                systemImage: reader.isSpeaking(psalmReaderID) ? "stop.fill" : "speaker.wave.2"
            )
        }
        .buttonStyle(.bordered)
        .tint(season.accentColor)

        Menu {
            ShareLink(
                item: PsalmShareImage(
                    text: dailyPsalm.text,
                    citation: dailyPsalm.citation,
                    theme: dailyPsalm.theme,
                    season: season,
                    naturalSeason: naturalSeason
                ),
                preview: SharePreview(dailyPsalm.citation, image: Image(systemName: "text.book.closed.fill"))
            ) {
                Label(AppText.localized("Als Bild teilen"), systemImage: "photo")
            }
            ShareLink(item: "\(dailyPsalm.text)\n\n\(dailyPsalm.citation)\n\nCloser – A Daily Journey with God") {
                Label(AppText.localized("Als Text teilen"), systemImage: "text.quote")
            }
        } label: {
            Label(AppText.localized("Teilen"), systemImage: "square.and.arrow.up")
        }
        .buttonStyle(.bordered)
        .tint(season.accentColor)
    }

    // MARK: Week

    private var weekStrip: some View {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let days = (0..<7).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
        let momentDays = store.daysWithMoments(calendar: calendar)

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Diese Woche")
                    .font(.system(.title3, design: .serif, weight: .semibold))
                Spacer()
                Text("Frühere Tage nachlesen")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 8) {
                ForEach(days, id: \.self) { day in
                    let isToday = calendar.isDate(day, inSameDayAs: today)
                    Button {
                        if isToday, !store.hasCompletedToday {
                            openJourney = SampleJourney.today
                        } else {
                            reviewDay = ReviewDay(date: day)
                        }
                    } label: {
                        VStack(spacing: 6) {
                            Text(day.formatted(.dateTime.weekday(.narrow)))
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Text(day.formatted(.dateTime.day()))
                                .font(.callout.weight(isToday ? .bold : .medium))
                            Circle()
                                .fill(momentDays.contains(day) ? season.accentColor : .clear)
                                .frame(width: 6, height: 6)
                        }
                        .frame(maxWidth: .infinity, minHeight: 64)
                        .background(isToday ? season.accentColor.opacity(0.16) : Color.closerCard.opacity(0.6))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(dayAccessibilityLabel(day, isToday: isToday, hasMoment: momentDays.contains(day)))
                    .accessibilityHint(AppText.localized("Öffnet die Journey dieses Tages"))
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
    }

    private func dayAccessibilityLabel(_ day: Date, isToday: Bool, hasMoment: Bool) -> String {
        var parts = [day.formatted(.dateTime.weekday(.wide).day().month(.wide))]
        if isToday { parts.append(AppText.localized("Heute")) }
        if hasMoment { parts.append(AppText.localized("Moment bewahrt")) }
        return parts.joined(separator: ", ")
    }

    // MARK: Stillness

    private var stillnessCard: some View {
        Button {
            showingStillness = true
        } label: {
            HStack(spacing: 16) {
                Image(systemName: "wind")
                    .font(.title2)
                    .foregroundStyle(Color.closerIndigo)
                    .frame(width: 48, height: 48)
                    .background(Color.closerLavender.opacity(0.7))
                    .clipShape(Circle())
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Eine Minute Stille")
                        .font(.headline)
                    Text("Atemgebet, wenn wenig Zeit ist")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.closerCard.opacity(0.85))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: Feedback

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
            requestAppReviewIfEligible()
        } label: {
            Label("Hilfreich", systemImage: "hand.thumbsup")
        }
        .buttonStyle(.borderedProminent)
        .tint(season.fillColor)

        Button {
            store.setFeedback(.notHelpful, for: completion.id)
        } label: {
            Label("Nicht hilfreich", systemImage: "hand.thumbsdown")
        }
        .buttonStyle(.bordered)
    }

    private func requestAppReviewIfEligible() {
        guard store.isEligibleForAppReview else { return }
        store.markAppReviewRequested()
        requestReview()
    }

    // MARK: Helpers

    /// Siri, Shortcuts and widget links first close whatever is open, then show the requested moment.
    private func handlePendingDestination() {
        guard let destination = router.pendingDestination else { return }
        router.pendingDestination = nil

        let wasCovered = showingStillness
        showingStillness = false
        openJourney = nil
        reviewDay = nil

        Task { @MainActor in
            // Let a dismissing cover or pop finish before presenting something new.
            if wasCovered { try? await Task.sleep(for: .milliseconds(450)) }
            switch destination {
            case .journey:
                if store.hasCompletedToday {
                    reviewDay = ReviewDay(date: .now)
                } else {
                    openJourney = SampleJourney.today
                }
            case .stillness:
                showingStillness = true
            case .psalm:
                psalmScrollRequest += 1
            }
        }
    }

    private var usesWideLayout: Bool {
        horizontalSizeClass == .regular && !dynamicTypeSize.isAccessibilitySize
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        if hour < 11 { return AppText.localized("Guten Morgen") }
        if hour < 18 { return AppText.localized("Schön, dass du da bist") }
        return AppText.localized("Komm zur Ruhe")
    }
}

struct ReviewDay: Identifiable, Hashable {
    let date: Date
    var id: Date { date }
}

private struct HeroButtonStyle: ButtonStyle {
    let prominent: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(prominent ? Color(red: 0.16, green: 0.14, blue: 0.30) : .white)
            .padding(.horizontal, 20)
            .padding(.vertical, 15)
            .background(
                prominent ? AnyShapeStyle(.white.opacity(configuration.isPressed ? 0.82 : 0.96)) : AnyShapeStyle(.white.opacity(0.18)),
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
    }
}
