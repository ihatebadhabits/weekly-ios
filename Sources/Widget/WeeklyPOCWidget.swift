import SwiftUI
import WidgetKit

struct WeeklyEntry: TimelineEntry {
    let date: Date
    let count: Int
}

struct WeeklyProvider: TimelineProvider {
    func placeholder(in context: Context) -> WeeklyEntry {
        WeeklyEntry(date: Date(), count: 0)
    }

    func getSnapshot(in context: Context, completion: @escaping (WeeklyEntry) -> Void) {
        completion(WeeklyEntry(date: Date(), count: SharedStore.completed))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WeeklyEntry>) -> Void) {
        let entry = WeeklyEntry(date: Date(), count: SharedStore.completed)
        completion(Timeline(entries: [entry], policy: .never))
    }
}

struct WeeklyWidgetView: View {
    let entry: WeeklyEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("СЕГОДНЯ")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
            Text("\(entry.count)")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .monospacedDigit()
            Text("из приложения")
                .font(.caption2)
                .foregroundStyle(.secondary)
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
