import Foundation

/// Short, traditional breath prayers with Scripture wording. The practice is always optional.
enum BreathPrayer: String, CaseIterable, Identifiable {
    case beStill
    case shepherd
    case jesusPrayer
    case nearness

    var id: String { rawValue }

    var inhale: String {
        switch self {
        case .beStill: AppText.localized("Sei still")
        case .shepherd: AppText.localized("Der Herr ist mein Hirte")
        case .jesusPrayer: AppText.localized("Herr Jesus Christus")
        case .nearness: AppText.localized("Gott, du bist nahe")
        }
    }

    var exhale: String {
        switch self {
        case .beStill: AppText.localized("und erkenne, dass ich Gott bin")
        case .shepherd: AppText.localized("mir wird nichts mangeln")
        case .jesusPrayer: AppText.localized("erbarme dich meiner")
        case .nearness: AppText.localized("ich bin nicht allein")
        }
    }

    var source: String {
        switch self {
        case .beStill: AppText.localized("nach Psalm 46")
        case .shepherd: AppText.localized("nach Psalm 23")
        case .jesusPrayer: AppText.localized("Jesusgebet")
        case .nearness: AppText.localized("nach Psalm 145")
        }
    }
}

enum StillnessDuration: Int, CaseIterable, Identifiable {
    case one = 1
    case three = 3
    case five = 5

    var id: Int { rawValue }
    var seconds: TimeInterval { TimeInterval(rawValue * 60) }
}

/// A calm breathing rhythm: four seconds in, six seconds out.
enum BreathCycle {
    static let inhaleSeconds: TimeInterval = 4
    static let exhaleSeconds: TimeInterval = 6
    static var length: TimeInterval { inhaleSeconds + exhaleSeconds }

    /// Returns whether the person is breathing in and how far through that phase they are (0...1).
    static func phase(at elapsed: TimeInterval) -> (isInhaling: Bool, progress: Double) {
        let position = elapsed.truncatingRemainder(dividingBy: length)
        if position < inhaleSeconds {
            return (true, position / inhaleSeconds)
        }
        return (false, (position - inhaleSeconds) / exhaleSeconds)
    }
}
