import UserNotifications

/// Yerel bildirimler. iOS en fazla 64 bekleyen bildirim tutar; sıradaki 60'ı planlarız.
final class Notifier: NSObject, UNUserNotificationCenterDelegate {
    static let shared = Notifier()
    private let c = UNUserNotificationCenter.current()

    func setup() {
        c.delegate = self
        c.requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    @MainActor func reschedule() {
        let s = Store.shared
        let add = UNNotificationAction(identifier: "add", title: "+\(s.cup) ml 💧")
        let snooze = UNNotificationAction(identifier: "snooze", title: "Ertele (\(s.snooze) dk)")
        c.setNotificationCategories([UNNotificationCategory(identifier: "drink",
                                     actions: [add, snooze], intentIdentifiers: [])])
        c.removeAllPendingNotificationRequests()
        guard s.enabled, s.interval > 0 else { return }

        var t = Date.now
        var n = 0
        for _ in 0..<2000 where n < 60 {
            t += Double(s.interval * 60)
            if s.isQuiet(t) { continue }
            schedule(after: t.timeIntervalSinceNow, id: "r\(n)")
            n += 1
        }
    }

    @MainActor private func schedule(after seconds: TimeInterval, id: String) {
        let s = Store.shared
        let content = UNMutableNotificationContent()
        content.title = "Su vakti! 🐥"
        content.body = "Bugün \(s.today) / \(s.goal) ml"
        content.sound = .default
        content.categoryIdentifier = "drink"
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, seconds), repeats: false)
        c.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse) async {
        await MainActor.run {
            let s = Store.shared
            switch response.actionIdentifier {
            case "add": s.add(s.cup)
            case "snooze": schedule(after: Double(s.snooze * 60), id: "snooze")
            default: break
            }
        }
    }
}
