import SwiftUI

struct WeekView: View {
    @EnvironmentObject private var store: Store

    private var monday: Date { WD.startOfWeek(Date()) }

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.weekDays(), id: \.self) { day in
                    Section {
                        let items = store.dayItems(on: day, includeOverdue: false)
                        if items.isEmpty {
                            Text("—")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(items) { item in
                                row(item, on: day)
                            }
                        }
                    } header: {
                        HStack {
                            Text(WD.dayTitle(day))
                            Spacer()
                            if !store.dayItems(on: day, includeOverdue: false).isEmpty {
                                Text("\(store.dayItems(on: day, includeOverdue: false).filter { $0.done }.count)/\(store.dayItems(on: day, includeOverdue: false).count)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Неделя · " + WD.weekLabel(monday))
        }
    }

    @ViewBuilder
    private func row(_ item: DayItem, on date: Date) -> some View {
        Button {
            store.toggle(item, on: date)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(item.done ? Color.secondary : Color.accentColor)
                Text((item.important ? "★ " : "") + item.title)
                    .strikethrough(item.done)
                    .foregroundStyle(item.done ? Color.secondary : Color.primary)
                Spacer()
                if !item.time.isEmpty {
                    Text(item.time)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
