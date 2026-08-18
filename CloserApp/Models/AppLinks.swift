import Foundation

enum AppLinks {
    static let support = url("https://closer-daily-journey.pbrumsel.chatgpt.site/support")
    static let privacyPolicy = url("https://closer-daily-journey.pbrumsel.chatgpt.site/privacy")

    private static func url(_ value: String) -> URL {
        guard let url = URL(string: value) else {
            preconditionFailure("Invalid Closer URL: \(value)")
        }
        return url
    }
}
