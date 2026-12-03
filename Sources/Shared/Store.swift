import Foundation
import Combine
import WidgetKit

/// Файл данных в общем контейнере App Group.
enum WeeklyFile {
    static let appGroup = "group.com.weekly.poc"
    static let fileName = "weekly.json"

    static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup)
    }

    static var fileURL: URL? {
        containerURL?.appendingPathComponent(fileName)
    }

    static func load() -> WeeklyData {
        if let url = fileURL, let raw = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode(WeeklyData.self, from: raw) {
            return decoded
        }
        var fresh = WeeklyData()
        seed(&fresh)
        return fresh
    }

    static func save(_ data: WeeklyData) {
        guard let url = fileURL, let encoded = try? JSONEncoder().encode(data) else { return }
        try? encoded.write(to: url, options: .atomic)
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// Постоянные задачи: пн Почта, ср Запросы, чт Почта, пт МОС.
    static func seed(_ data: inout WeeklyData) {
        guard !data.settings.seeded else { return }
        data.settings.seeded = true
        guard data.routines.isEmpty, data.tasks.isEmpty else { return }
        let defs: [(String, [Int])] = [("Почта", [1]), ("Запросы", [3]), ("Почта", [4]), ("МОС", [5])]
        data.routines = defs.map { Routine(title: $0.0, days: $0.1, time: "09:00") }
    }
}

enum ItemKind {
    case routine
    case task
}

struct DayItem: Identifiable {
    let id: String
    let ref: String
    let kind: ItemKind
    let title: String
    let time: String
    let done: Bool
    let overdue: Bool
    let important: Bool
}

final class Store: ObservableObject {
    @Published var data: WeeklyData

    init() {
        data = WeeklyFile.load()
        if WeeklyFile.fileURL.flatMap({ try? Data(contentsOf: $0) }) == nil {
            WeeklyFile.save(data)
        }
    }

    init(data: WeeklyData) {
        self.data = data
    }

    func reload() {
        data = WeeklyFile.load()
    }

    func save() {
        WeeklyFile.save(data)
    }

    // MARK: - Запросы

    func routines(on date: Date) -> [Routine] {
        let day = WD.isoDay(date)
        return data.routines
            .filter { $0.active && $0.days.contains(day) }
            .sorted { $0.time < $1.time }
    }

    func isDone(_ routine: Routine, on date: Date) -> Bool {
        data.done["\(routine.id)|\(WD.dateKey(date))"] != nil
    }

    func dayItems(on date: Date, includeOverdue: Bool) -> [DayItem] {
        let key = WD.dateKey(date)
        var items: [DayItem] = []

        for r in data.routines where r.active && r.days.contains(WD.isoDay(date)) {
            items.append(
                DayItem(
                    id: "r-\(r.id)",
                    ref: r.id,
                    kind: .routine,
                    title: r.title,
                    time: r.time,
                    done: data.done["\(r.id)|\(key)"] != nil,
                    overdue: false,
                    important: false
                )
            )
        }

        for t in data.tasks where t.due == key {
            items.append(
                DayItem(
                    id: "t-\(t.id)",
                    ref: t.id,
                    kind: .task,
                    title: t.title,
                    time: t.time,
                    done: t.done,
                    overdue: false,
                    important: t.important
                )
            )
        }

        if includeOverdue {
            for t in data.tasks where !t.due.isEmpty && t.due < key && !t.done {
                items.append(
                    DayItem(
                        id: "t-\(t.id)",
                        ref: t.id,
                        kind: .task,
                        title: t.title,
                        time: t.time,
                        done: false,
                        overdue: true,
                        important: t.important
                    )
                )
            }
        }

        items.sort { a, b in
            if a.done != b.done { return !a.done }
            if a.important != b.important { return a.important }
            let at = a.time.isEmpty ? "99:99" : a.time
            let bt = b.time.isEmpty ? "99:99" : b.time
            return at < bt
        }
        return items
    }

    func weekDays(from date: Date = Date()) -> [Date] {
        let monday = WD.startOfWeek(date)
        return (0..<7).map { WD.addDays(monday, $0) }
    }

    // MARK: - Изменения

    func toggle(_ item: DayItem, on date: Date) {
        switch item.kind {
        case .routine:
            let key = "\(item.ref)|\(WD.dateKey(date))"
            if data.done[key] != nil {
                data.done.removeValue(forKey: key)
            } else {
                data.done[key] = ISO8601DateFormatter().string(from: Date())
            }
        case .task:
            if let i = data.tasks.firstIndex(where: { $0.id == item.ref }) {
                data.tasks[i].done.toggle()
                data.tasks[i].doneAt = data.tasks[i].done ? ISO8601DateFormatter().string(from: Date()) : ""
            }
        }
        save()
    }

    func addTask(title: String, due: Date = Date()) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        data.tasks.append(WeeklyTask(title: trimmed, due: WD.dateKey(due)))
        save()
    }

    func addRoutine(title: String, days: [Int], time: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        data.routines.append(Routine(title: trimmed, days: days, time: time))
        save()
    }
}
