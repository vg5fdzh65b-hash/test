import SwiftUI

struct JourneyView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(JourneyStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var reader = SpeechReader.shared
    @State private var reviewStep = 0
    @State private var showingStillness = false
    @State private var completionTrigger = 0
    @State private var stepChangeTrigger = 0
    @AccessibilityFocusState private var headingFocused: Bool
    let journey: Journey
    /// Past days can be reread and listened to; only today's journey records a moment.
    var isReview = false

    private var stepIndex: Int {
        let index = isReview ? reviewStep : store.activeStep(for: journey)
        return min(max(index, 0), journey.steps.count - 1)
    }

    private var step: JourneyStep { journey.steps[stepIndex] }

    var body: some View {
        @Bindable var store = store

        VStack(spacing: 0) {
            ProgressView(value: Double(stepIndex + 1), total: Double(journey.steps.count))
                .tint(.closerIndigo)
                .padding(.horizontal, 24)
                .accessibilityLabel(
                    String(
                        format: AppText.localized("Schritt %d von %d"),
                        stepIndex + 1,
                        journey.steps.count
                    )
                )

            ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if isReview {
                        Label(
                            journey.date.formatted(.dateTime.weekday(.wide).day().month(.wide)),
                            systemImage: "calendar"
                        )
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    }

                    Label(step.kind.title, systemImage: step.kind.systemImage)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.closerIndigo)

                    Text(step.heading)
                        .font(.system(.largeTitle, design: .serif, weight: .semibold))
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($headingFocused)

                    Text(highlightedBody)
                        .font(step.kind == .scripture ? .system(.title2, design: .serif) : .title3)
                        .lineSpacing(7)

                    if let citation = step.citation {
                        Text(citation)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                    }

                    if let prompt = step.prompt {
                        Text(prompt)
                            .font(.headline)
                            .padding(20)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.closerLavender.opacity(0.55))
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }

                    if step.kind == .arrive || step.kind == .prayer {
                        Button {
                            reader.stop()
                            showingStillness = true
                        } label: {
                            Label(
                                step.kind == .arrive
                                    ? AppText.localized("Mit einem Atemgebet ankommen")
                                    : AppText.localized("Eine Minute Stille halten"),
                                systemImage: "wind"
                            )
                        }
                        .buttonStyle(.bordered)
                        .tint(.closerIndigo)
                    }

                    if step.kind == .journal {
                        if isReview {
                            Text("Deine private Reflexion schreibst du in der heutigen Journey.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        } else {
                            TextField("Deine private Reflexion", text: $store.reflection, axis: .vertical)
                                .lineLimit(5...10)
                                .textFieldStyle(.roundedBorder)
                                .accessibilityHint(AppText.localized("Dieser Text bleibt auf deinem Gerät"))
                        }
                    }
                }
                .padding(28)
                .frame(maxWidth: 700, alignment: .leading)
                .frame(maxWidth: .infinity)
                .id(step.id)
                .transition(reduceMotion ? .identity : .opacity)
            }
            .onChange(of: stepChangeTrigger) { _, _ in
                // A new step starts at its top, and VoiceOver moves to its heading.
                proxy.scrollTo(step.id, anchor: .top)
                headingFocused = true
            }
            }

            navigationBar
        }
        .background(Color.closerCream.opacity(0.35))
        .navigationTitle(journey.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    reader.toggle(id: readerID, text: spokenText, pace: store.readingPace)
                } label: {
                    Label(
                        isReading ? AppText.localized("Vorlesen beenden") : AppText.localized("Vorlesen"),
                        systemImage: isReading ? "stop.circle.fill" : "speaker.wave.2"
                    )
                }
                .accessibilityHint(AppText.localized("Liest diesen Schritt mit der Stimme deines Geräts vor"))
            }
        }
        .sensoryFeedback(.selection, trigger: stepChangeTrigger)
        .sensoryFeedback(.success, trigger: completionTrigger)
        .fullScreenCover(isPresented: $showingStillness) {
            StillnessView(season: LiturgicalSeason.current(on: journey.date))
        }
        .onAppear {
            if !isReview { store.prepareProgress(for: journey) }
        }
        .onChange(of: stepIndex) { _, _ in
            if reader.speakingID?.hasPrefix("journey-") == true { reader.stop() }
        }
        .onDisappear {
            if reader.speakingID?.hasPrefix("journey-") == true { reader.stop() }
        }
    }

    private var readerID: String { "journey-\(journey.id)-\(step.id)" }
    private var isReading: Bool { reader.isSpeaking(readerID) }

    private var spokenText: String {
        [step.heading, step.body, step.citation, step.prompt]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: "\n")
    }

    /// Marks the word currently being read so the text stays easy to follow while listening.
    private var highlightedBody: AttributedString {
        var attributed = AttributedString(step.body)
        guard isReading, let spoken = reader.spokenRange else { return attributed }
        let bodyRange = (reader.spokenText as NSString).range(of: step.body)
        guard bodyRange.location != NSNotFound,
              spoken.location >= bodyRange.location,
              NSMaxRange(spoken) <= NSMaxRange(bodyRange) else { return attributed }
        let local = NSRange(location: spoken.location - bodyRange.location, length: spoken.length)
        if let range = Range(local, in: attributed) {
            attributed[range].backgroundColor = Color.closerIndigo.opacity(0.22)
        }
        return attributed
    }

    private func move(to index: Int) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
            if isReview {
                reviewStep = index
            } else {
                store.setActiveStep(index, for: journey)
            }
        }
        stepChangeTrigger += 1
    }

    private var navigationBar: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) { navigationButtons }
            VStack(spacing: 12) { navigationButtons }
        }
        .padding(20)
        .background(.ultraThinMaterial)
    }

    @ViewBuilder
    private var navigationButtons: some View {
        if stepIndex > 0 {
            Button("Zurück") { move(to: stepIndex - 1) }
                .buttonStyle(.bordered)
        }

        Button(lastStepTitle) {
            if stepIndex == journey.steps.count - 1 {
                reader.stop()
                if !isReview {
                    store.complete(journey)
                    completionTrigger += 1
                }
                dismiss()
            } else {
                move(to: stepIndex + 1)
            }
        }
        .buttonStyle(PrimaryButtonStyle())
    }

    private var lastStepTitle: String {
        guard stepIndex == journey.steps.count - 1 else { return AppText.localized("Weiter") }
        return isReview ? AppText.localized("Fertig") : AppText.localized("Journey abschließen")
    }
}
