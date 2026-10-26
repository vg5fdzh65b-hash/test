import Foundation
import Observation
import WatchConnectivity
import WatchKit

struct WatchJourneySnapshot: Codable, Equatable {
    var journeyID: String
    var title: String
    var subtitle: String
    var season: String
    var scripture: String
    var citation: String
    var psalmText: String
    var psalmCitation: String
    var psalmLabel: String
    var psalmCycle: String
    var reflection: String
    var prayer: String
    var action: String
    var completedToday: Bool
    /// Present for snapshots sent by current iPhone versions. Nil snapshots are treated
    /// as not completed so yesterday's state never blocks a new day on the Watch.
    var completionDay: String?
    var recentMoments: Int

    static var fallback: Self {
        let german = Locale.current.language.languageCode?.identifier == "de"
        return Self(
            journeyID: "watch-fallback",
            title: german ? "Ein Moment mit Gott" : "A moment with God",
            subtitle: german ? "Atme durch und werde still." : "Breathe and become still.",
            season: german ? "Heute" : "Today",
            scripture: german ? "Seid stille und erkennet, dass ich Gott bin." : "Be still, and know that I am God.",
            citation: german ? "Psalm 46,11" : "Psalm 46:10",
            psalmText: german ? "Der HERR ist mein Hirte; mir wird nichts mangeln." : "The LORD is my shepherd; I shall lack nothing.",
            psalmCitation: german ? "Psalm 23" : "Psalm 23",
            psalmLabel: german ? "Psalm des Tages" : "Psalm of the Day",
            psalmCycle: german ? "Saisonal kuratiert" : "Seasonally curated",
            reflection: german ? "Du musst diesen Moment nicht leisten. Du darfst einfach da sein." : "You do not have to achieve this moment. You may simply be present.",
            prayer: german ? "Gott, richte mein Herz auf dich aus und schenke mir Frieden für den nächsten Schritt." : "God, turn my heart toward you and give me peace for the next step.",
            action: german ? "Nimm einen ruhigen Atemzug mit in deinen Tag." : "Carry one quiet breath into your day.",
            completedToday: false,
            completionDay: nil,
            recentMoments: 0
        )
    }
}

@MainActor
@Observable
final class WatchJourneyStore: NSObject, WCSessionDelegate {
    private enum Keys {
        static let snapshot = "watchJourneySnapshot"
        static let localCompletionDay = "watchLocalCompletionDay"
    }

    var snapshot: WatchJourneySnapshot

    override init() {
        if let data = UserDefaults.standard.data(forKey: Keys.snapshot),
           let saved = try? JSONDecoder().decode(WatchJourneySnapshot.self, from: data) {
            snapshot = saved
        } else {
            snapshot = .fallback
        }
        super.init()

        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
    }

    var completedToday: Bool {
        (snapshot.completedToday && snapshot.completionDay == dayKey())
            || UserDefaults.standard.string(forKey: Keys.localCompletionDay) == dayKey()
    }

    func completePrayerMoment() {
        guard !completedToday else { return }
        snapshot.completedToday = true
        UserDefaults.standard.set(dayKey(), forKey: Keys.localCompletionDay)
        save()
        WKInterfaceDevice.current().play(.success)

        let payload: [String: Any] = [
            "action": "completePrayerMoment",
            "journeyID": snapshot.journeyID,
            "title": snapshot.title,
            // Preserve the actual moment when the phone is temporarily unreachable.
            "completedAt": Date.now.timeIntervalSince1970
        ]
        let session = WCSession.default
        if session.isReachable {
            session.sendMessage(payload, replyHandler: nil)
        } else {
            session.transferUserInfo(payload)
        }
    }

    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        guard activationState == .activated else { return }
        if !session.receivedApplicationContext.isEmpty {
            receive(session.receivedApplicationContext)
        }
        Task { @MainActor [weak self] in
            self?.requestSnapshot()
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        receive(applicationContext)
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        guard session.isReachable else { return }
        Task { @MainActor [weak self] in
            self?.requestSnapshot()
        }
    }

    nonisolated private func receive(_ context: [String: Any]) {
        let next = WatchJourneySnapshot(
            journeyID: context["journeyID"] as? String ?? "watch-fallback",
            title: context["title"] as? String ?? "Closer",
            subtitle: context["subtitle"] as? String ?? "",
            season: context["season"] as? String ?? "",
            scripture: context["scripture"] as? String ?? "",
            citation: context["citation"] as? String ?? "",
            psalmText: context["psalmText"] as? String ?? context["scripture"] as? String ?? "",
            psalmCitation: context["psalmCitation"] as? String ?? context["citation"] as? String ?? "",
            psalmLabel: context["psalmLabel"] as? String ?? "Psalm",
            psalmCycle: context["psalmCycle"] as? String ?? "",
            reflection: context["reflection"] as? String ?? "",
            prayer: context["prayer"] as? String ?? "",
            action: context["action"] as? String ?? "",
            completedToday: context["completedToday"] as? Bool ?? false,
            completionDay: context["completionDay"] as? String,
            recentMoments: context["recentMoments"] as? Int ?? 0
        )
        Task { @MainActor [weak self] in
            self?.snapshot = next
            self?.save()
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        UserDefaults.standard.set(data, forKey: Keys.snapshot)
    }

    private func requestSnapshot() {
        let session = WCSession.default
        let request: [String: Any] = ["action": "requestSnapshot"]
        if session.isReachable {
            session.sendMessage(request, replyHandler: nil)
        } else {
            session.transferUserInfo(request)
        }
    }

    private func dayKey(for date: Date = .now) -> String {
        // Local calendar day, so "today" turns over at local midnight rather than UTC midnight.
        date.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
    }
}
