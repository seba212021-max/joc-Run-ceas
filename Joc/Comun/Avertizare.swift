import Foundation
import UserNotifications

/// Notificarea locală cu o zi înainte să expire semnătura.
enum Avertizare {
    static func programeaza() {
        guard let e = Semnatura.expira else { return }
        let c = UNUserNotificationCenter.current()
        c.requestAuthorization(options: [.alert, .sound]) { da, _ in
            guard da else { return }
            c.removePendingNotificationRequests(withIdentifiers: ["semnatura"])
            let cand = e.addingTimeInterval(-86_400)
            guard cand > Date() else { return }
            let n = UNMutableNotificationContent()
            n.title = "Zori expiră mâine"; n.body = "Pornește Reinnoieste de pe PC ca să joci mai departe. Progresul rămâne."; n.sound = .default
            c.add(UNNotificationRequest(identifier: "semnatura", content: n, trigger: UNCalendarNotificationTrigger(dateMatching: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: cand), repeats: false)))
        }
    }
}
