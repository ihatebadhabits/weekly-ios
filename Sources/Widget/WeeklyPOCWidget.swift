import SwiftUI
import WidgetKit

struct WeeklyEntry: TimelineEntry {
    let date: Date
    let count: Int
    let available: Bool
}

struct WeeklyProvider: TimelineProvider {
    func placeholder(in context: Context) -> WeeklyEntry {
        WeeklyEntry(date: Date(), count: 0, available: true)
    }

    func getSnapshot(in context: Context, completion: @escaping (WeeklyEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WeeklyEntry>) -> Void) {
        completion(Timeline(entries: [currentEntry()], policy: .never))
    }

    private func currentEntry() -> WeeklyEntry {
        WeeklyEntry(date: Date(), count: SharedStore.completed, available: SharedStore.isAvailable)
    }
}

struct WeeklyWidgetView: View {
    let entry: WeeklyEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("СЕГОДНЯ")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)

            if entry.available {
                Text("\(entry.count)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .monospacedDigit()
                Text("из приложения")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                Text("—")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                Text("нет доступа к группе")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.red)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct WeeklyPOCWidget: Widget {
    let kind = "WeeklyPOCWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeeklyProvider()) { entry in
            WeeklyWidgetView(entry: entry)
        }
        .configurationDisplayName("Weekly POC")
        .description("Проверяет, что виджет видит данные приложения.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

@main
struct WeeklyPOCWidgetBundle: WidgetBundle {
    var body: some Widget {
        WeeklyPOCWidget()
    }
}
