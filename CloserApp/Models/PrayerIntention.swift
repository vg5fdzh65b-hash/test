import Foundation

enum PrayerFocus: String, CaseIterable, Codable, Identifiable {
    case gratitude
    case lovedOnes
    case peace
    case healing
    case guidance
    case creation

    var id: String { rawValue }

    var title: String {
        switch self {
        case .gratitude: AppText.localized("Dankbarkeit")
        case .lovedOnes: AppText.localized("Familie und Freunde")
        case .peace: AppText.localized("Frieden und Schutz")
        case .healing: AppText.localized("Heilung und Trost")
        case .guidance: AppText.localized("Orientierung und Mut")
        case .creation: AppText.localized("Schöpfung und Verantwortung")
        }
    }

    var systemImage: String {
        switch self {
        case .gratitude: "heart.fill"
        case .lovedOnes: "person.2.fill"
        case .peace: "dove.fill"
        case .healing: "cross.case.fill"
        case .guidance: "light.beacon.max.fill"
        case .creation: "leaf.fill"
        }
    }
}

struct PrayerIntention: Identifiable, Codable, Hashable {
    let id: UUID
    let focus: PrayerFocus
    let createdAt: Date
    var lastPrayedAt: Date?
    var prayerCount: Int
    var isArchived: Bool

    init(
        id: UUID = UUID(),
        focus: PrayerFocus,
        createdAt: Date = .now,
        lastPrayedAt: Date? = nil,
        prayerCount: Int = 0,
        isArchived: Bool = false
    ) {
        self.id = id
        self.focus = focus
        self.createdAt = createdAt
        self.lastPrayedAt = lastPrayedAt
        self.prayerCount = prayerCount
        self.isArchived = isArchived
    }
}
