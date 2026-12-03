import Foundation
import UserNotifications

/// Локальные уведомления: утренняя сводка, регулярные задачи по времени,
/// разовые задачи и вечерний дожим.
final class NotificationManager {
    static let shared = NotificationManager()
    private let center = UNUserNotificationCenter.current()

    func requestAuthorization() {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    /// Пересобирает всё расписание. Вызывается после каждого сохранения.
    func reschedule(_ data: WeeklyData) {
        center.removeAllPendingNotificationRequests()
        guard data.settings.notifications else { return }

        let store = Store(data: data)
        let now = Date()
        let horizon = max(1, min(7, data.settings.horizon))
        var plan: [(date: Date, id: String, title: String, body: String)] = []

        for offset in 0..<horizon {
            let day = WD.addDays(Date(), offset)
            let key = WD.dateKey(day)

            for routine in data.routines where routine.active && routine.days.contains(WD.isoDay(day)) {
                if data.done["\(routine.id)|\(key)"] != nil { continue }
                let fire = WD.date(fromTime: routine.time, on: day)
                guard fire > now else { continue }
                plan.append((fire, "rt-\(routine.id)-\(key)", routine.title, "Регулярная задача на сегодня"))
            }

            for task in data.tasks where task.due == key && !task.done {
                let time = task.time.isEmpty ? data.settings.taskTime : task.time
                let fire = WD.date(fromTime: time, on: day)
                guard fire > now else { continue }
                plan.append((fire, "tk-\(task.id)", task.title, "Задача на сегодня"))
            }

            let digest = WD.date(fromTime: data.settings.digestTime, on: day)
            if digest > now {
                let items = store.dayItems(on: day, includeOverdue: false)
                let body = items.isEmpty
                    ? "На сегодня задач нет."
                    : items.map { "• \($0.title)" }.joined(separator: "\n")
                plan.append((digest, "dg-\(key)", "План на \(WD.dayTitle(day))", body))
            }

            if data.settings.evening {
                let evening = WD.date(fromTime: data.settings.eveningTime, on: day)
                let left = store.dayItems(on: day, includeOverdue: false).filter { !$0.done }
                if !left.isEmpty && evening > now {
                    let body = left.prefix(5).map { "• \($0.title)" }.joined(separator: "\n")
                    plan.append((evening, "ev-\(key)", "Не закрыто: \(left.count)", body))
                }
            }
        }

        plan.sort { $0.date < $1.date }

        for item in plan.prefix(60) {
            let content = UNMutableNotificationContent()
            content.title = item.title
            content.body = item.body
            content.sound = .default

            let components = WD.cal.dateComponents([.year, .month, .day, .hour, .minute], from: item.date)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(identifier: item.id, content: content, trigger: trigger)
            center.add(request)
        }
    }
}
