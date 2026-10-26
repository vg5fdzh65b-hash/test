#if os(iOS) && canImport(WatchConnectivity)
import Foundation
import WatchConnectivity

@MainActor
final class PhoneWatchSyncService: NSObject, WCSessionDelegate {
    static let shared = PhoneWatchSyncService()

    private weak var store: JourneyStore?

    private override init() {
        super.init()
    }

    func start(store: JourneyStore) {
        self.store = store
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
        pushSnapshot(from: store)
    }

    func pushSnapshot(from store: JourneyStore) {
        guard WCSession.isSupported() else { return }
        let season = LiturgicalSeason.current()
        let naturalSeason = NaturalSeason.current(hemisphere: store.hemisphere)
        let journey = SampleJourney.today
        let dailyPsalm = DailyPsalm.current(catholicMode: store.catholicMode)
        let scripture = journey.steps.first(where: { $0.kind == .scripture })
        let reflection = journey.steps.first(where: { $0.kind == .reflection })
        let prayer = journey.steps.first(where: { $0.kind == .prayer })
        let action = journey.steps.first(where: { $0.kind == .action })

        let context: [String: Any] = [
            "schema": 1,
            "journeyID": journey.id,
            "title": journey.title,
            "subtitle": journey.subtitle,
            // Keep the Watch aligned with the iPhone's chosen hemisphere as well as the church year.
            "season": "\(naturalSeason.title) · \(season.title)",
            "scripture": scripture?.body ?? "",
            "citation": scripture?.citation ?? "",
            "psalmText": dailyPsalm.text,
            "psalmCitation": dailyPsalm.citation,
            "psalmLabel": "\(AppText.localized("Psalm des Tages")) · \(dailyPsalm.theme)",
            "psalmCycle": dailyPsalm.selectionReason,
            "reflection": reflection?.body ?? "",
            "prayer": prayer?.body ?? "",
            "action": action?.body ?? "",
            "completedToday": store.hasCompletedToday,
            // Local day, matching the Watch's day key; plain .iso8601 would use UTC.
            "completionDay": Date.now.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day()),
            "recentMoments": store.completionCount(inLastDays: 7),
            "updatedAt": Date().timeIntervalSince1970
        ]

        do {
            try WCSession.default.updateApplicationContext(context)
        } catch {
            // Synchronization is best-effort; the iPhone remains the source of truth.
        }
    }

    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        guard activationState == .activated else { return }
        Task { @MainActor [weak self] in
            guard let self, let store = self.store else { return }
            self.pushSnapshot(from: store)
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        receive(message)
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        receive(userInfo)
    }

    nonisolated private func receive(_ payload: [String: Any]) {
        if payload["action"] as? String == "requestSnapshot" {
            Task { @MainActor [weak self] in
                guard let self, let store = self.store else { return }
                self.pushSnapshot(from: store)
            }
            return
        }

        guard payload["action"] as? String == "completePrayerMoment",
              let journeyID = payload["journeyID"] as? String,
              let title = payload["title"] as? String else { return }

        let completedAt: Date
        if let timestamp = payload["completedAt"] as? TimeInterval,
           timestamp.isFinite {
            completedAt = Date(timeIntervalSince1970: timestamp)
        } else {
            // Keep compatibility with messages queued by earlier Watch builds.
            completedAt = .now
        }

        Task { @MainActor [weak self] in
            guard let self, let store = self.store else { return }
            store.completeFromWatch(journeyID: journeyID, title: title, now: completedAt)
            self.pushSnapshot(from: store)
        }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
}
#endif
