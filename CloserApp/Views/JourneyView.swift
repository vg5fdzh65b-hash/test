import SwiftUI

struct JourneyView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(JourneyStore.self) private var store
    let journey: Journey

    var body: some View {
        @Bindable var store = store
        let step = journey.steps[safe: store.activeStep] ?? journey.steps[0]

        VStack(spacing: 0) {
            ProgressView(value: Double(store.activeStep + 1), total: Double(journey.steps.count))
                .tint(.closerIndigo)
                .padding(.horizontal, 24)
                .accessibilityLabel(
                    String(
                        format: AppText.localized("Schritt %d von %d"),
                        store.activeStep + 1,
                        journey.steps.count
                    )
                )

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Label(step.kind.title, systemImage: step.kind.systemImage)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.closerIndigo)

                    Text(step.heading)
                        .font(.system(.largeTitle, design: .serif, weight: .semibold))

                    Text(step.body)
                        .font(.title3)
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

                    if step.kind == .journal {
                        TextField("Deine private Reflexion", text: $store.reflection, axis: .vertical)
                            .lineLimit(5...10)
                            .textFieldStyle(.roundedBorder)
                            .accessibilityHint(AppText.localized("Dieser Text bleibt auf deinem Gerät"))
                    }
                }
                .padding(28)
                .frame(maxWidth: 700, alignment: .leading)
                .frame(maxWidth: .infinity)
            }

            navigationBar
        }
        .background(Color.closerCream.opacity(0.35))
        .navigationTitle(journey.title)
        .navigationBarTitleDisplayMode(.inline)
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
        if store.activeStep > 0 {
            Button("Zurück") { store.activeStep -= 1 }
                .buttonStyle(.bordered)
        }

        Button(
            store.activeStep == journey.steps.count - 1
                ? AppText.localized("Journey abschließen")
                : AppText.localized("Weiter")
        ) {
            if store.activeStep == journey.steps.count - 1 {
                store.complete(journey)
                dismiss()
            } else {
                store.activeStep += 1
            }
        }
        .buttonStyle(PrimaryButtonStyle())
    }
}

private extension Array {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
