import Foundation

struct AppBuildInfo: Equatable {
    let version: String
    let build: String

    static let current = AppBuildInfo(bundle: .main)

    init(version: String, build: String) {
        self.version = version
        self.build = build
    }

    init(bundle: Bundle) {
        version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""
    }

    var displayValue: String {
        switch (version.isEmpty, build.isEmpty) {
        case (false, false):
            "\(version) (\(build))"
        case (false, true):
            version
        case (true, false):
            build
        case (true, true):
            "—"
        }
    }
}
