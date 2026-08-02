import Foundation
import UserNotifications

enum ReminderService {
    private static let identifier = "closer.daily-journey"

    static func enableDailyReminder(hour: Int, minute: Int) async -> Bool {
        let center = UNUserNotificationCenter.current()

        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound])
            guard granted else { return false }

            center.removePendingNotificationRequests(withIdentifiers: [identifier])

            let content = UNMutableNotificationContent()
            content.title = AppText.localized("Ein ruhiger Moment wartet auf dich")
            content.body = AppText.localized("Nimm dir heute ein paar Minuten für deine Journey mit Gott.")
            content.sound = .default

            let trigger = UNCalendarNotificationTrigger(
                dateMatching: DateComponents(hour: hour, minute: minute),
                repeats: true
            )
            let request = UNNotificationRequest(
                identifier: identifier,
                content: content,
                trigger: trigger
            )
            try await center.add(request)
            return true
        } catch {
            return false
        }
    }

    static func disableDailyReminder() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}
