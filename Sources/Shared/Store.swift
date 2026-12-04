import Foundation
import Combine
import WidgetKit

/// Файл данных в общем контейнере App Group.
enum WeeklyFile {
    /// Бесплатная подпись (iloader/SideStore) дописывает Team ID к бандлу и группе:
    /// com.weekly.poc → com.weekly.poc.FR76Z862NR, группа → group.com.weekly.poc.FR76Z862NR.
    /// Поэтому группу выводим из фактического bundle id, а не хардкодим.
    static let appGroup: String = {
        let bundleID = Bundle.main.bundleIdentifier ?? "com.weekly.poc"
        let base = bundleID.replacingOccurrences(of: ".widget", with: "")
        return "group." + base
    }()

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

enum ItemKind: Equatable {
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
        NotificationManager.shared.reschedule(data)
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

    func updateRoutine(_ routine: Routine) {
        guard let i = data.routines.firstIndex(where: { $0.id == routine.id }) else { return }
        data.routines[i] = routine
        save()
    }

    func deleteRoutine(id: String) {
        data.routines.removeAll { $0.id == id }
        for key in data.done.keys where key.hasPrefix("\(id)|") {
            data.done.removeValue(forKey: key)
        }
        save()
    }

    @discardableResult
    func addDefaultRoutines() -> Int {
        let defs: [(String, [Int])] = [("Почта", [1]), ("Запросы", [3]), ("Почта", [4]), ("МОС", [5])]
        var added = 0
        for def in defs {
            let exists = data.routines.contains { $0.title == def.0 && Set($0.days) == Set(def.1) }
            if exists { continue }
            data.routines.append(Routine(title: def.0, days: def.1, time: "09:00"))
            added += 1
        }
        if added > 0 { save() }
        return added
    }

    func addWish(title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        data.wishes.append(Wish(title: trimmed))
        save()
    }

    func toggleWish(id: String) {
        guard let i = data.wishes.firstIndex(where: { $0.id == id }) else { return }
        if data.wishes[i].status == "done" {
            data.wishes[i].status = "open"
            data.wishes[i].doneAt = ""
        } else {
            data.wishes[i].status = "done"
            data.wishes[i].doneAt = ISO8601DateFormatter().string(from: Date())
        }
        save()
    }

    func deleteWish(id: String) {
        data.wishes.removeAll { $0.id == id }
        save()
    }

    func addIdea(title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        data.ideas.insert(Idea(title: trimmed), at: 0)
        save()
    }

    func togglePin(id: String) {
        guard let i = data.ideas.firstIndex(where: { $0.id == id }) else { return }
        data.ideas[i].pinned.toggle()
        save()
    }

    func deleteIdea(id: String) {
        data.ideas.removeAll { $0.id == id }
        save()
    }

    func setNotificationSetting(_ key: String, value: Any) {
        switch key {
        case "notifications": data.settings.notifications = value as? Bool ?? true
        case "evening": data.settings.evening = value as? Bool ?? true
        case "digestTime": data.settings.digestTime = value as? String ?? "08:30"
        case "taskTime": data.settings.taskTime = value as? String ?? "09:00"
        case "eveningTime": data.settings.eveningTime = value as? String ?? "20:00"
        case "horizon": data.settings.horizon = value as? Int ?? 3
        default: break
        }
        save()
    }

    func resetAll() {
        var fresh = WeeklyData()
        fresh.settings.seeded = true
        data = fresh
        save()
    }

    // MARK: - История

    func history(days: Int = 60) -> [HistoryEntry] {
        var entries: [HistoryEntry] = []
        let cutoff = WD.dateKey(WD.addDays(Date(), -days))

        for (key, _) in data.done {
            let parts = key.split(separator: "|")
            guard parts.count == 2, let routine = data.routines.first(where: { $0.id == String(parts[0]) }) else { continue }
            let dateKey = String(parts[1])
            guard dateKey >= cutoff, let date = WD.parseKey(dateKey) else { continue }
            entries.append(HistoryEntry(date: date, title: routine.title, kind: "Регулярная", done: true))
        }

        for task in data.tasks {
            if task.done, let date = ISO8601DateFormatter().date(from: task.doneAt) ?? WD.parseKey(task.due) {
                guard WD.dateKey(date) >= cutoff else { continue }
                entries.append(HistoryEntry(date: date, title: task.title, kind: "Задача", done: true))
            } else if !task.done, !task.due.isEmpty, task.due < WD.dateKey(Date()), let date = WD.parseKey(task.due) {
                guard task.due >= cutoff else { continue }
                entries.append(HistoryEntry(date: date, title: task.title, kind: "Задача", done: false))
            }
        }

        for wish in data.wishes where wish.status == "done" {
            guard let date = ISO8601DateFormatter().date(from: wish.doneAt), WD.dateKey(date) >= cutoff else { continue }
            entries.append(HistoryEntry(date: date, title: wish.title, kind: "Хотелка", done: true))
        }

        entries.sort { $0.date > $1.date }
        return entries
    }
}

struct HistoryEntry: Identifiable {
    let id = UUID()
    let date: Date
    let title: String
    let kind: String
    let done: Bool
}
