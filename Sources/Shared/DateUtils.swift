import Foundation

enum WD {
    static var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        return c
    }

    static func startOfDay(_ d: Date) -> Date {
        cal.startOfDay(for: d)
    }

    static func addDays(_ d: Date, _ n: Int) -> Date {
        cal.date(byAdding: .day, value: n, to: startOfDay(d)) ?? d
    }

    /// 1 = понедельник … 7 = воскресенье
    static func isoDay(_ d: Date) -> Int {
        let w = cal.component(.weekday, from: d)
        return w == 1 ? 7 : w - 1
    }

    static func startOfWeek(_ d: Date) -> Date {
        addDays(d, -(isoDay(d) - 1))
    }

    static func dateKey(_ d: Date) -> String {
        let c = cal.dateComponents([.year, .month, .day], from: d)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func parseKey(_ s: String) -> Date? {
        let parts = s.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        var c = DateComponents()
        c.year = parts[0]
        c.month = parts[1]
        c.day = parts[2]
        return cal.date(from: c)
    }

    static let shortDays = ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]
    static let fullDays = ["Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота", "Воскресенье"]
    static let months = ["янв", "фев", "мар", "апр", "мая", "июн", "июл", "авг", "сен", "окт", "ноя", "дек"]

    static func weekLabel(_ monday: Date) -> String {
        let sunday = addDays(monday, 6)
        let mc = cal.component(.month, from: monday)
        let sc = cal.component(.month, from: sunday)
        let md = cal.component(.day, from: monday)
        let sd = cal.component(.day, from: sunday)
        if mc == sc {
            return "\(md)–\(sd) \(months[mc - 1])"
        }
        return "\(md) \(months[mc - 1]) – \(sd) \(months[sc - 1])"
    }

    static func dayTitle(_ d: Date) -> String {
        "\(shortDays[isoDay(d) - 1]), \(cal.component(.day, from: d)) \(months[cal.component(.month, from: d) - 1])"
    }
}
