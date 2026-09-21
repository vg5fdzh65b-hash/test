import Foundation

enum AppLinks {
    static let appStore = url("https://apps.apple.com/app/closer-daily-journey-with-god/id6797621396")
    static let support = url("https://closer-daily-journey.pbrumsel.chatgpt.site/support")
    static let privacyPolicy = url("https://closer-daily-journey.pbrumsel.chatgpt.site/privacy")
    static let lutherBible1912 = url("https://ebible.org/deu1912/copyright.htm")
    static let worldEnglishBible = url("https://ebible.org/engwebp/copyright.htm")

    private static func url(_ value: String) -> URL {
        guard let url = URL(string: value) else {
            preconditionFailure("Invalid Closer URL: \(value)")
        }
        return url
    }
}
