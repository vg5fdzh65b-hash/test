import Foundation

struct RelevantTopic: Identifiable, Hashable {
    enum Tone: String, Hashable {
        case peace
        case discernment
        case community
    }

    let id: String
    let tone: Tone
    let eyebrow: String
    let title: String
    let summary: String
    let reflection: String
    let prompt: String
    let youtubeURL: URL
    let tiktokURL: URL
    let contextURL: URL
    let contextSource: String
}

enum TopicInteractionKind: String, Codable {
    case viewed
    case openedYouTube
    case openedTikTok
    case openedContext
    case helpful
    case notHelpful
}

struct TopicInteraction: Identifiable, Codable, Hashable {
    let id: UUID
    let topicID: String
    let kind: TopicInteractionKind
    let occurredAt: Date
}
