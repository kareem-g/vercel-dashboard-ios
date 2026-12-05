import Foundation
import UserNotifications

/// Local notifications only. Real push notifications need a server /
/// push provider (APNs + a backend that watches Vercel webhooks) — this
/// app has no backend, so it cannot receive real push. What it CAN do,
/// honestly: ask for notification permission and schedule a local test
/// notification, so the user can check that alerts will sound. The
/// Notifications screen says this plainly.
enum NotificationManager {
    static func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    static func authorizationStatus() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    /// Schedules a real local notification 5 seconds from now.
    static func scheduleTest(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let request = UNNotificationRequest(
            identifier: "test-notification-\(UUID().uuidString)",
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        )
        UNUserNotificationCenter.current().add(request)
    }
}
