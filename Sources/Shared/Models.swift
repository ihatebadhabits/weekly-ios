import Foundation

struct Routine: Codable, Identifiable {
    var id: String
    var title: String
    var days: [Int]
    var time: String
    var note: String
    var active: Bool
    var created: String

    init(id: String = UUID().uuidString, title: String, days: [Int], time: String = "09:00", note: String = "", active: Bool = true, created: String = "") {
        self.id = id
        self.title = title
        self.days = days
        self.time = time
        self.note = note
        self.active = active
        self.created = created
    }

    enum CodingKeys: String, CodingKey { case id, title, days, time, note, active, created }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        title = (try? c.decode(String.self, forKey: .title)) ?? "Без названия"
        days = (try? c.decode([Int].self, forKey: .days)) ?? []
        time = (try? c.decode(String.self, forKey: .time)) ?? "09:00"
        note = (try? c.decode(String.self, forKey: .note)) ?? ""
        active = (try? c.decode(Bool.self, forKey: .active)) ?? true
        created = (try? c.decode(String.self, forKey: .created)) ?? ""
    }
}

struct WeeklyTask: Codable, Identifiable {
    var id: String
    var title: String
    var due: String
    var time: String
    var important: Bool
    var done: Bool
    var doneAt: String
    var note: String
    var created: String

    init(id: String = UUID().uuidString, title: String, due: String, time: String = "", important: Bool = false, done: Bool = false, doneAt: String = "", note: String = "", created: String = "") {
        self.id = id
        self.title = title
        self.due = due
        self.time = time
        self.important = important
        self.done = done
        self.doneAt = doneAt
        self.note = note
        self.created = created
    }

    enum CodingKeys: String, CodingKey { case id, title, due, time, important, done, doneAt, note, created }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        title = (try? c.decode(String.self, forKey: .title)) ?? "Без названия"
        due = (try? c.decode(String.self, forKey: .due)) ?? ""
        time = (try? c.decode(String.self, forKey: .time)) ?? ""
        important = (try? c.decode(Bool.self, forKey: .important)) ?? false
        done = (try? c.decode(Bool.self, forKey: .done)) ?? false
        doneAt = (try? c.decode(String.self, forKey: .doneAt)) ?? ""
        note = (try? c.decode(String.self, forKey: .note)) ?? ""
        created = (try? c.decode(String.self, forKey: .created)) ?? ""
    }
}

struct Wish: Codable, Identifiable {
    var id: String
    var title: String
    var note: String
    var status: String
    var created: String
    var doneAt: String

    init(id: String = UUID().uuidString, title: String, note: String = "", status: String = "open", created: String = "", doneAt: String = "") {
        self.id = id
        self.title = title
        self.note = note
        self.status = status
        self.created = created
        self.doneAt = doneAt
    }

    enum CodingKeys: String, CodingKey { case id, title, note, status, created, doneAt }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        title = (try? c.decode(String.self, forKey: .title)) ?? "Без названия"
        note = (try? c.decode(String.self, forKey: .note)) ?? ""
        status = (try? c.decode(String.self, forKey: .status)) ?? "open"
        created = (try? c.decode(String.self, forKey: .created)) ?? ""
        doneAt = (try? c.decode(String.self, forKey: .doneAt)) ?? ""
    }
}

struct Idea: Codable, Identifiable {
    var id: String
    var title: String
    var note: String
    var pinned: Bool
    var created: String

    init(id: String = UUID().uuidString, title: String, note: String = "", pinned: Bool = false, created: String = "") {
        self.id = id
        self.title = title
        self.note = note
        self.pinned = pinned
        self.created = created
    }

    enum CodingKeys: String, CodingKey { case id, title, note, pinned, created }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        title = (try? c.decode(String.self, forKey: .title)) ?? "Без названия"
        note = (try? c.decode(String.self, forKey: .note)) ?? ""
        pinned = (try? c.decode(Bool.self, forKey: .pinned)) ?? false
        created = (try? c.decode(String.self, forKey: .created)) ?? ""
    }
}

struct Settings: Codable {
    var notifications: Bool = true
    var digestTime: String = "08:30"
    var taskTime: String = "09:00"
    var horizon: Int = 3
    var evening: Bool = true
    var eveningTime: String = "20:00"
    var retentionDays: Int = 180
    var seeded: Bool = false

    init() {}

    enum CodingKeys: String, CodingKey {
        case notifications, digestTime, taskTime, horizon, evening, eveningTime, retentionDays, seeded
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        notifications = (try? c.decode(Bool.self, forKey: .notifications)) ?? true
        digestTime = (try? c.decode(String.self, forKey: .digestTime)) ?? "08:30"
        taskTime = (try? c.decode(String.self, forKey: .taskTime)) ?? "09:00"
        horizon = (try? c.decode(Int.self, forKey: .horizon)) ?? 3
        evening = (try? c.decode(Bool.self, forKey: .evening)) ?? true
        eveningTime = (try? c.decode(String.self, forKey: .eveningTime)) ?? "20:00"
        retentionDays = (try? c.decode(Int.self, forKey: .retentionDays)) ?? 180
        seeded = (try? c.decode(Bool.self, forKey: .seeded)) ?? false
    }
}

struct WeeklyData: Codable {
    var version: Int = 1
    var routines: [Routine] = []
    var tasks: [WeeklyTask] = []
    var wishes: [Wish] = []
    var ideas: [Idea] = []
    var done: [String: String] = [:]
    var settings: Settings = Settings()

    init() {}

    enum CodingKeys: String, CodingKey { case version, routines, tasks, wishes, ideas, done, settings }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        version = (try? c.decode(Int.self, forKey: .version)) ?? 1
        routines = (try? c.decode([Routine].self, forKey: .routines)) ?? []
        tasks = (try? c.decode([WeeklyTask].self, forKey: .tasks)) ?? []
        wishes = (try? c.decode([Wish].self, forKey: .wishes)) ?? []
        ideas = (try? c.decode([Idea].self, forKey: .ideas)) ?? []
        done = (try? c.decode([String: String].self, forKey: .done)) ?? [:]
        settings = (try? c.decode(Settings.self, forKey: .settings)) ?? Settings()
    }
}
