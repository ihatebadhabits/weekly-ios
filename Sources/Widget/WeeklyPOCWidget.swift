import SwiftUI
import WidgetKit
import AppIntents

struct WeekEntry: TimelineEntry {
    let date: Date
    let data: WeeklyData
    let done: Int
    let total: Int
}

struct WeekProvider: TimelineProvider {
    func placeholder(in context: Context) -> WeekEntry {
        WeekEntry(date: Date(), data: WeeklyData(), done: 0, total: 0)
    }

    func getSnapshot(in context: Context, completion: @escaping (WeekEntry) -> Void) {
        completion(makeEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WeekEntry>) -> Void) {
        completion(Timeline(entries: [makeEntry()], policy: .never))
    }

    private func makeEntry() -> WeekEntry {
        let data = WeeklyFile.load()
        let store = Store(data: data)
        var done = 0
        var total = 0
        for day in store.weekDays() {
            let items = store.dayItems(on: day, includeOverdue: false)
            total += items.count
            done += items.filter { $0.done }.count
        }
        return WeekEntry(date: Date(), data: data, done: done, total: total)
    }
}

struct WeekWidgetView: View {
    let entry: WeekEntry
    @Environment(\.widgetFamily) private var family

    private var store: Store { Store(data: entry.data) }
    private var today: Date { WD.startOfDay(Date()) }
    private var monday: Date { WD.startOfWeek(Date()) }

    var body: some View {
        if family == .systemSmall {
            smallView
        } else {
            weekView
        }
    }

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("СЕГОДНЯ")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)

            let items = store.dayItems(on: today, includeOverdue: true)
            let left = items.filter { !$0.done }

            Text("\(left.count)")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .monospacedDigit()

            ForEach(left.prefix(3)) { item in
                HStack(spacing: 4) {
                    toggleButton(item, day: today, size: 10)
                    Text((item.important ? "★ " : "") + item.title)
                        .font(.caption2)
                        .lineLimit(1)
                }
            }

            if left.isEmpty {
                Text("всё закрыто")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var weekView: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(WD.weekLabel(monday))
                    .font(.system(size: 12, weight: .bold))
                Spacer()
                Text("\(entry.done)/\(entry.total)")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            .padding(.bottom, 2)

            ForEach(Array(store.weekDays().enumerated()), id: \.offset) { _, day in
                dayRow(day)
            }

            Spacer(minLength: 0)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    @ViewBuilder
    private func dayRow(_ day: Date) -> some View {
        let items = store.dayItems(on: day, includeOverdue: false)
        let isToday = WD.dateKey(day) == WD.dateKey(today)
        let isPast = WD.dateKey(day) < WD.dateKey(today)

        HStack(alignment: .top, spacing: 6) {
            Text("\(WD.shortDays[WD.isoDay(day) - 1]) \(String(format: "%2d", WD.cal.component(.day, from: day)))")
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(isToday ? Color.accentColor : (isPast ? Color.secondary : Color.primary))

            VStack(alignment: .leading, spacing: 1) {
                if items.isEmpty {
                    Text("—")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(items.prefix(2)) { item in
                        HStack(spacing: 3) {
                            toggleButton(item, day: day, size: 9)
                            Text((item.important ? "★ " : "") + item.title)
                                .font(.system(size: 10))
                                .lineLimit(1)
                                .foregroundStyle(item.done ? Color.secondary : Color.primary)
                        }
                    }
                    if items.count > 2 {
                        Text("+\(items.count - 2)")
                            .font(.system(size: 9))
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, isToday ? 2 : 0)
        .padding(.horizontal, isToday ? 4 : 0)
        .background(isToday ? Color.accentColor.opacity(0.12) : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 5))
    }

    @ViewBuilder
    private func toggleButton(_ item: DayItem, day: Date, size: CGFloat) -> some View {
        Button(intent: ToggleItemIntent(
            itemID: item.ref,
            dayKey: WD.dateKey(day),
            kind: item.kind == .routine ? "routine" : "task"
        )) {
            Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                .font(.system(size: size))
                .foregroundStyle(item.done ? Color.secondary : Color.accentColor)
        }
        .buttonStyle(.plain)
    }
}

struct WeeklyWidget: Widget {
    let kind = "WeeklyWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeekProvider()) { entry in
            WeekWidgetView(entry: entry)
        }
        .configurationDisplayName("Неделя")
        .description("Задачи по дням и прогресс недели.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@main
struct WeeklyWidgetBundle: WidgetBundle {
    var body: some Widget {
        WeeklyWidget()
    }
}
