import Foundation
import UserNotifications

// Local notifications only — e.g. the "Touch grass" reminder from the video.
// No push server, no account.
final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func scheduleTouchGrassReminder() {
        let content = UNMutableNotificationContent()
        content.title = "Second Brain"
        content.body = "Touch grass — step outside for 5 minutes."
        content.sound = .default
        var date = DateComponents()
        date.hour = 17
        date.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
        let request = UNNotificationRequest(identifier: "touch-grass", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}
