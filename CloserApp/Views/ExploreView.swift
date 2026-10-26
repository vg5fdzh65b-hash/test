import SwiftUI

struct ExploreView: View {
    @Environment(JourneyStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var showingClearInteractionsConfirmation = false

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 18) {
                header

                if !editoriallyFresh {
                    reviewNotice
                }

                ForEach(RelevantTopics.displayed()) { topic in
                    topicCard(topic)
                        .onAppear {
                            store.recordTopicInteraction(topicID: topic.id, kind: .viewed)
                        }
                }

                editorialNote
            }
            .padding(.horizontal)
            .padding(.bottom, 28)
        }
        .background(Color.closerBackground.ignoresSafeArea())
        .navigationTitle("Entdecken")
        .confirmationDialog(
            "Lokale Explore-Signale löschen?",
            isPresented: $showingClearInteractionsConfirmation,
            titleVisibility: .visible
        ) {
            Button("Signale löschen", role: .destructive) {
                store.clearTopicInteractions()
            }
        } message: {
            Text("Ansichten, Linkaufrufe und Bewertungen werden nur von diesem Gerät entfernt. Reflexionen und Gebete sind nicht enthalten.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(editoriallyFresh ? "RELEVANT JETZT" : "ZEITLOSER IMPULS")
                .font(.caption.weight(.bold))
                .tracking(1.4)
                .foregroundStyle(Color.closerGold)
            Text(editoriallyFresh ? "Glaube mitten in dieser Zeit" : "Ein Moment für Unterscheidung")
                .font(.largeTitle.bold())
                .foregroundStyle(Color.closerInk)
            Text(
                editoriallyFresh
                    ? "Kuratierte Impulse zu Gesprächen, die Menschen gerade bewegen – mit Kontext, Quellen und Raum für dein Urteil."
                    : "Ein ruhiger Impuls für heute – ohne den Anspruch, aktuelle Ereignisse einzuordnen."
            )
                .font(.body)
                .foregroundStyle(.secondary)
            if editoriallyFresh {
                Text(RelevantTopics.editorialDate, format: .dateTime.day().month(.wide).year())
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .accessibilityLabel(Text("Redaktionell aktualisiert") + Text(": ") + Text(RelevantTopics.editorialDate, style: .date))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    private var editoriallyFresh: Bool {
        RelevantTopics.isFresh()
    }

    private var reviewNotice: some View {
        Label {
            Text("Die zeitbezogenen Impulse werden gerade redaktionell überprüft. Bis dahin zeigt Closer einen zeitlosen Impuls statt ungeprüfter Aktualität.")
        } icon: {
            Image(systemName: "checkmark.shield")
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.closerSage.opacity(0.16), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func topicCard(_ topic: RelevantTopic) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(spacing: 10) {
                Image(systemName: symbol(for: topic.tone))
                    .font(.headline)
                    .foregroundStyle(accent(for: topic.tone))
                    .accessibilityHidden(true)
                Text(AppText.localized(topic.eyebrow).uppercased())
                    .font(.caption.weight(.bold))
                    .tracking(0.8)
                    .foregroundStyle(accent(for: topic.tone))
            }

            Text(AppText.localized(topic.title))
                .font(.title2.bold())
                .foregroundStyle(Color.closerInk)

            Text(AppText.localized(topic.summary))
                .font(.body.weight(.medium))

            Text(AppText.localized(topic.reflection))
                .foregroundStyle(.secondary)

            Label {
                Text(AppText.localized(topic.prompt))
                    .font(.callout.weight(.semibold))
            } icon: {
                Image(systemName: "quote.opening")
                    .foregroundStyle(accent(for: topic.tone))
            }

            Divider()

            Text("Weiterdenken")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    platformLinks(topic)
                }
                VStack(spacing: 10) {
                    platformLinks(topic)
                }
            }

            Button {
                open(topic.contextURL, topic: topic, kind: .openedContext)
            } label: {
                Label(topic.contextSource, systemImage: "checkmark.seal")
                    .font(.footnote.weight(.semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.closerIndigo)

            feedbackControls(topic)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.background)
                .shadow(color: accent(for: topic.tone).opacity(0.10), radius: 18, y: 8)
        )
        .overlay(alignment: .topTrailing) {
            Circle()
                .fill(accent(for: topic.tone).opacity(0.10))
                .frame(width: 92, height: 92)
                .offset(x: 28, y: -32)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    @ViewBuilder
    private func platformLinks(_ topic: RelevantTopic) -> some View {
        platformButton("YouTube", systemImage: "play.rectangle.fill") {
            open(topic.youtubeURL, topic: topic, kind: .openedYouTube)
        }
        platformButton("TikTok", systemImage: "music.note") {
            open(topic.tiktokURL, topic: topic, kind: .openedTikTok)
        }
    }

    private func platformButton(
        _ title: String,
        systemImage: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.callout.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
        }
        .buttonStyle(.bordered)
        .tint(Color.closerIndigo)
    }

    private func feedbackControls(_ topic: RelevantTopic) -> some View {
        let feedback = store.topicFeedback(for: topic.id)
        return VStack(alignment: .leading, spacing: 8) {
            Text("War dieser Kontext hilfreich?")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    feedbackButtons(topic, feedback: feedback)
                }
                VStack(spacing: 10) {
                    feedbackButtons(topic, feedback: feedback)
                }
            }
            Text("Feedback und Nutzungssignale bleiben in dieser Version auf deinem Gerät.")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.top, 2)
    }

    @ViewBuilder
    private func feedbackButtons(_ topic: RelevantTopic, feedback: TopicInteractionKind?) -> some View {
        feedbackButton(
            "Hilfreich",
            systemImage: "hand.thumbsup",
            selected: feedback == .helpful
        ) {
            store.recordTopicInteraction(topicID: topic.id, kind: .helpful)
        }
        feedbackButton(
            "Nicht hilfreich",
            systemImage: "hand.thumbsdown",
            selected: feedback == .notHelpful
        ) {
            store.recordTopicInteraction(topicID: topic.id, kind: .notHelpful)
        }
    }

    private func feedbackButton(
        _ title: LocalizedStringKey,
        systemImage: String,
        selected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: selected ? "checkmark.circle.fill" : systemImage)
                .font(.caption.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
        }
        .buttonStyle(.borderedProminent)
        .tint(selected ? Color.closerIndigoFill : Color.secondary.opacity(0.35))
        .accessibilityValue(
            selected
                ? AppText.localized("Ausgewählt")
                : AppText.localized("Nicht ausgewählt")
        )
    }

    private var editorialNote: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label {
                Text("Closer zeigt keine ungeprüften Nachrichten und bewertet keine Konfliktpartei. Externe Plattformen können personalisierte oder belastende Inhalte zeigen.")
            } icon: {
                Image(systemName: "info.circle")
            }

            ShareLink(item: store.topicInteractionSummary()) {
                Label("Explore-Feedback teilen", systemImage: "square.and.arrow.up")
                    .font(.callout.weight(.semibold))
            }
            .buttonStyle(.bordered)
            .tint(Color.closerIndigo)

            Button("Lokale Explore-Signale löschen", role: .destructive) {
                showingClearInteractionsConfirmation = true
            }
            .buttonStyle(.bordered)

            Text("Die Zusammenfassung enthält nur Zähler für Ansichten, Linkaufrufe und Bewertungen – keine Reflexionen oder persönlichen Texte.")
                .font(.caption2)
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 4)
    }

    private func open(_ url: URL, topic: RelevantTopic, kind: TopicInteractionKind) {
        store.recordTopicInteraction(topicID: topic.id, kind: kind)
        openURL(url)
    }

    private func symbol(for tone: RelevantTopic.Tone) -> String {
        switch tone {
        case .peace: "dove.fill"
        case .discernment: "lightbulb.max.fill"
        case .community: "person.2.fill"
        }
    }

    private func accent(for tone: RelevantTopic.Tone) -> Color {
        switch tone {
        case .peace: .closerSage
        case .discernment: .closerGold
        case .community: .closerIndigo
        }
    }
}
