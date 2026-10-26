import Foundation

enum ReadingPace: String, CaseIterable, Codable, Identifiable {
    case calm
    case natural

    var id: String { rawValue }

    var title: String {
        switch self {
        case .calm: AppText.localized("Ruhig")
        case .natural: AppText.localized("Natürlich")
        }
    }

    /// Multiplier applied to the system's default speech rate.
    var rateMultiplier: Float {
        switch self {
        case .calm: 0.82
        case .natural: 1.0
        }
    }
}
