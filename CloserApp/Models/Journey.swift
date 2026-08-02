import Foundation

struct Journey: Identifiable, Codable, Hashable {
    let id: String
    let date: Date
    let title: String
    let subtitle: String
    let estimatedMinutes: Int
    let steps: [JourneyStep]
}

struct JourneyStep: Identifiable, Codable, Hashable {
    enum Kind: String, Codable {
        case arrive
        case scripture
        case reflection
        case journal
        case prayer
        case action

        var title: String {
            switch self {
            case .arrive: AppText.localized("Ankommen")
            case .scripture: AppText.localized("Wort")
            case .reflection: AppText.localized("Impuls")
            case .journal: AppText.localized("Reflexion")
            case .prayer: AppText.localized("Gebet")
            case .action: AppText.localized("Mitnehmen")
            }
        }

        var systemImage: String {
            switch self {
            case .arrive: "wind"
            case .scripture: "book.closed"
            case .reflection: "sparkles"
            case .journal: "square.and.pencil"
            case .prayer: "hands.sparkles"
            case .action: "sun.max"
            }
        }
    }

    let id: String
    let kind: Kind
    let heading: String
    let body: String
    let citation: String?
    let prompt: String?
}

struct JourneyCompletion: Identifiable, Codable, Hashable {
    let id: UUID
    let journeyID: String
    let journeyTitle: String
    let completedAt: Date
    let reflection: String
    var feedback: JourneyFeedback?
}

enum JourneyFeedback: String, Codable, CaseIterable {
    case helpful
    case notHelpful
}
