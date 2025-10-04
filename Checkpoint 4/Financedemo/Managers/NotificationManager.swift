import SwiftUI
import UserNotifications

class NotificationManager: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    @Published var isAuthorized = false

    override init() {
        super.init()
        checkAuthorizationStatus()
        UNUserNotificationCenter.current().delegate = self
    }

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                self.isAuthorized = granted
            }
        }
    }

    private func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }

    func scheduleDailyBudgetReminder() {
        guard isAuthorized else { return }

        let content = UNMutableNotificationContent()
        content.title = "Budget Check"
        content.body = "Don't forget to log your expenses today!"
        content.sound = .default

        // Schedule for 6 PM daily
        var dateComponents = DateComponents()
        dateComponents.hour = 18
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "daily-budget-reminder", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    func scheduleOverspendingWarning(amount: Double, budgetLimit: Double) {
        guard isAuthorized else { return }

        let content = UNMutableNotificationContent()
        content.title = "Budget Alert"
        content.body = "You've spent $\(String(format: "%.2f", amount)) out of $\(String(format: "%.2f", budgetLimit))"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "overspending-warning-\(Date().timeIntervalSince1970)", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    func cancelDailyReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["daily-budget-reminder"])
    }

    func scheduleExpenseConfirmation(amount: Double, category: String) {
        guard isAuthorized else { return }

        let content = UNMutableNotificationContent()
        content.title = "Expense Added ✅"
        content.body = "$\(String(format: "%.2f", amount)) added to \(category)"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.5, repeats: false)
        let request = UNNotificationRequest(identifier: "expense-confirmation-\(Date().timeIntervalSince1970)", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    func scheduleDailySummary() {
        guard isAuthorized else { return }

        let content = UNMutableNotificationContent()
        content.title = "Daily Summary 📊"
        content.body = "Tap to see today's spending summary"
        content.sound = .default

        // Schedule for 8 PM daily
        var dateComponents = DateComponents()
        dateComponents.hour = 20
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "daily-summary", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    func scheduleWeeklySummary() {
        guard isAuthorized else { return }

        let content = UNMutableNotificationContent()
        content.title = "Weekly Summary 📈"
        content.body = "This week's spending overview is ready • Check out your spending graph"
        content.sound = .default

        // Schedule for Saturday 7 PM
        var dateComponents = DateComponents()
        dateComponents.weekday = 7 // Saturday
        dateComponents.hour = 19
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "weekly-summary", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    func updateDailySummaryContent(expenseCount: Int, totalAmount: Double) {
        guard isAuthorized else { return }

        // Cancel existing daily summary
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["daily-summary-update"])

        let content = UNMutableNotificationContent()
        content.title = "Daily Summary 📊"
        content.body = "Today you logged \(expenseCount) expenses: $\(String(format: "%.2f", totalAmount)) total."
        content.sound = .default

        // Schedule for 8 PM today
        var dateComponents = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        dateComponents.hour = 20
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        let request = UNNotificationRequest(identifier: "daily-summary-update", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    // Test function to trigger immediate notification
    func sendTestNotification() {
        print("🔔 sendTestNotification called")
        print("🔔 isAuthorized: \(isAuthorized)")

        // First check and request permission if needed
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            print("🔔 Current authorization status: \(settings.authorizationStatus.rawValue)")

            DispatchQueue.main.async {
                if settings.authorizationStatus != .authorized {
                    print("🔔 Requesting permission...")
                    self.requestPermission()
                    return
                }

                print("🔔 Creating test notification...")
                let content = UNMutableNotificationContent()
                content.title = "Test Notification 📱"
                content.body = "Notifications are working! Your budget app is ready."
                content.sound = .default

                // Use immediate trigger (0.1 seconds)
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.1, repeats: false)
                let request = UNNotificationRequest(identifier: "test-notification-\(Date().timeIntervalSince1970)", content: content, trigger: trigger)

                UNUserNotificationCenter.current().add(request) { error in
                    if let error = error {
                        print("🔔 Error scheduling notification: \(error)")
                    } else {
                        print("🔔 Test notification scheduled successfully!")
                    }
                }
            }
        }
    }

    // MARK: - UNUserNotificationCenterDelegate

    // This makes notifications show even when app is in foreground
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        print("🔔 Notification will present in foreground!")
        // Show notification even when app is open
        completionHandler([.banner, .sound, .badge])
    }

    // Handle notification taps
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        print("🔔 Notification tapped!")
        completionHandler()
    }
}