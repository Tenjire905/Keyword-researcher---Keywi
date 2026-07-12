import Foundation

/// Notification service for ranking alerts and daily reports.
/// Configure in Settings → Notifications.
enum NotificationService {
    static func requestPermission() async -> Bool {
        // TODO: Request UNUserNotificationCenter authorization
        // let center = UNUserNotificationCenter.current()
        // return try await center.requestAuthorization(options: [.alert, .badge, .sound])
        true
    }

    static func scheduleDailyReport(hour: Int = 9, minute: Int = 0) {
        // TODO: Schedule UNCalendarNotificationTrigger for daily report
    }

    static func notifyRankingChange(keyword: String, oldPosition: Int, newPosition: Int) {
        // TODO: Send immediate notification for significant ranking changes
        let change = oldPosition - newPosition
        guard abs(change) >= 3 else { return }
        // UNMutableNotificationContent with keyword, positions, and trend
    }

    static func cancelAll() {
        // UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
