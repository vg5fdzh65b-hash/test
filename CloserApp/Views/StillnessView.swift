import SwiftUI
import UIKit

/// A short, optional silence with a breath prayer. Nothing is counted or scored.
struct StillnessView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var prayer: BreathPrayer = .beStill
    @State private var duration: StillnessDuration = .one
    @State private var startedAt: Date?
    @State private var isFinished = false
    @State private var completionTrigger = 0
    var season: LiturgicalSeason = .current()

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [season.deepColor, Color(red: 0.05, green: 0.05, blue: 0.09)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                Group {
                    if isFinished {
                        finishedContent
                    } else if let startedAt {
                        runningContent(startedAt: startedAt)
                    } else {
                        setupContent
                    }
                }
                .foregroundStyle(.white)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppText.localized("Schließen")) { dismiss() }
                        .tint(.white)
                }
            }
        }
        .preferredColorScheme(.dark)
        .sensoryFeedback(.success, trigger: completionTrigger)
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
#if DEBUG
        .onAppear {
            if ProcessInfo.processInfo.arguments.contains("-closerStillnessRunning"), startedAt == nil {
                startedAt = Date.now.addingTimeInterval(-2)
            }
        }
#endif
    }

    private var setupContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Stille")
                        .font(.system(.largeTitle, design: .serif, weight: .semibold))
                    Text("Atme mit einem kurzen Gebet. Es gibt nichts zu leisten.")
                        .font(.title3)
                        .foregroundStyle(.white.opacity(0.8))
                }

                VStack(spacing: 10) {
                    ForEach(BreathPrayer.allCases) { option in
                        Button {
                            prayer = option
                        } label: {
                            HStack(alignment: .top, spacing: 14) {
                                Image(systemName: prayer == option ? "largecircle.fill.circle" : "circle")
                                    .font(.title3)
                                    .accessibilityHidden(true)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(option.inhale)
                                        .font(.system(.headline, design: .serif))
                                    Text(option.exhale)
                                        .font(.system(.body, design: .serif))
                                        .foregroundStyle(.white.opacity(0.85))
                                    Text(option.source)
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.6))
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(.white.opacity(prayer == option ? 0.16 : 0.07))
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(prayer == option ? .isSelected : [])
                    }
                }

                Picker(AppText.localized("Dauer"), selection: $duration) {
                    ForEach(StillnessDuration.allCases) { option in
                        Text(String(format: AppText.localized("%d Min."), option.rawValue)).tag(option)
                    }
                }
                .pickerStyle(.segmented)

                Button(AppText.localized("Stille beginnen")) {
                    UIApplication.shared.isIdleTimerDisabled = true
                    startedAt = .now
                }
                .buttonStyle(StillnessButtonStyle())

                Text("Wenn dir Atemübungen nicht guttun, lies den Satz einfach in deinem eigenen Tempo.")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.65))
            }
            .padding(28)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
    }

    private func runningContent(startedAt: Date) -> some View {
        GeometryReader { geometry in
            TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 1.0 / 30)) { context in
                let elapsed = max(0, context.date.timeIntervalSince(startedAt))
                let phase = BreathCycle.phase(at: elapsed)
                let remaining = max(0, duration.seconds - elapsed)
                let eased = (1 - cos(.pi * phase.progress)) / 2
                let scale = reduceMotion ? 0.85 : (phase.isInhaling ? 0.55 + 0.45 * eased : 1 - 0.45 * eased)
                // The circle gives way to the words on small screens and at large text sizes.
                let circleSize = max(
                    96,
                    min(
                        260,
                        geometry.size.width - 56,
                        geometry.size.height * (dynamicTypeSize.isAccessibilitySize ? 0.22 : 0.36)
                    )
                )

                ScrollView {
                    VStack(spacing: 24) {
                        Spacer(minLength: 8)

                        ZStack {
                            Circle()
                                .fill(.white.opacity(0.10))
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [.white.opacity(0.55), season.deepColor.opacity(0.4)],
                                        center: .center,
                                        startRadius: 10,
                                        endRadius: circleSize / 2
                                    )
                                )
                                .scaleEffect(scale)
                        }
                        .frame(width: circleSize, height: circleSize)
                        .accessibilityHidden(true)

                        VStack(spacing: 10) {
                            Text(phase.isInhaling ? AppText.localized("Einatmen") : AppText.localized("Ausatmen"))
                                .font(.caption.weight(.bold))
                                .textCase(.uppercase)
                                .tracking(1.4)
                                .foregroundStyle(.white.opacity(0.7))
                            Text(phase.isInhaling ? prayer.inhale : prayer.exhale)
                                .font(.system(.title, design: .serif, weight: .medium))
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .contentTransition(.opacity)
                                .animation(reduceMotion ? nil : .easeInOut(duration: 0.6), value: phase.isInhaling)
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(prayer.inhale) – \(prayer.exhale)")

                        Text(Duration.seconds(remaining.rounded(.up)).formatted(.time(pattern: .minuteSecond)))
                            .font(.title3.monospacedDigit())
                            .foregroundStyle(.white.opacity(0.7))
                            .accessibilityLabel(
                                String.localizedStringWithFormat(
                                    AppText.localized("Noch %d Sekunden"),
                                    Int(remaining.rounded(.up))
                                )
                            )

                        Spacer(minLength: 8)

                        Button(AppText.localized("Beenden")) { finish() }
                            .buttonStyle(.bordered)
                            .tint(.white)
                            .padding(.bottom, 16)
                    }
                    .padding(.horizontal, 28)
                    .frame(maxWidth: .infinity, minHeight: geometry.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
                .sensoryFeedback(.impact(weight: .light, intensity: 0.6), trigger: Int(elapsed / BreathCycle.length))
            }
        }
        .task(id: startedAt) {
            try? await Task.sleep(for: .seconds(duration.seconds))
            if !Task.isCancelled, !isFinished { finish() }
        }
    }

    private var finishedContent: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "sparkles")
                .font(.system(size: 44, weight: .light))
                .accessibilityHidden(true)
            Text("Amen.")
                .font(.system(.largeTitle, design: .serif, weight: .semibold))
            Text("Nimm diese Stille mit in deinen Tag.")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.8))
                .multilineTextAlignment(.center)
            Spacer()
            Button(AppText.localized("Fertig")) { dismiss() }
                .buttonStyle(StillnessButtonStyle())
                .padding(.bottom, 24)
        }
        .padding(28)
        .frame(maxWidth: 560)
    }

    private func finish() {
        UIApplication.shared.isIdleTimerDisabled = false
        isFinished = true
        completionTrigger += 1
    }
}

private struct StillnessButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Color(red: 0.12, green: 0.11, blue: 0.20))
            .padding(.vertical, 15)
            .frame(maxWidth: .infinity)
            .background(.white.opacity(configuration.isPressed ? 0.8 : 0.95))
            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
    }
}
