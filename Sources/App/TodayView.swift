import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var store: Store
    @State private var showingAdd = false
    @State private var newTitle = ""

    private var today: Date { WD.startOfDay(Date()) }

    private var todayItems: [DayItem] {
        store.dayItems(on: today, includeOverdue: false)
    }

    private var overdueItems: [DayItem] {
        store.dayItems(on: today, includeOverdue: true).filter { $0.overdue }
    }

    private var left: Int {
        todayItems.filter { !$0.done }.count + overdueItems.count
    }

    var body: some View {
        NavigationStack {
            List {
                if left == 0 {
                    Section {
                        Label("На сегодня всё закрыто", systemImage: "checkmark.seal")
                            .foregroundStyle(.secondary)
                    }
                }

                if !overdueItems.isEmpty {
                    Section("Просрочено") {
                        ForEach(overdueItems) { item in
                            row(item, on: today)
                        }
                    }
                }

                Section("Сегодня · \(WD.dayTitle(today))") {
                    if todayItems.isEmpty {
                        Text("Пусто — добавьте задачу кнопкой «+»")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(todayItems) { item in
                        row(item, on: today)
                    }
                }
            }
            .navigationTitle("Сегодня")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .alert("Новая задача", isPresented: $showingAdd) {
                TextField("Например: забрать запросы", text: $newTitle)
                Button("Добавить") {
                    store.addTask(title: newTitle)
                    newTitle = ""
                }
                Button("Отмена", role: .cancel) {
                    newTitle = ""
                }
            } message: {
                Text("Задача появится на сегодня.")
            }
        }
    }

    @ViewBuilder
    private func row(_ item: DayItem, on date: Date) -> some View {
        Button {
            store.toggle(item, on: date)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(item.done ? Color.secondary : (item.overdue ? Color.red : Color.accentColor))

                VStack(alignment: .leading, spacing: 2) {
                    Text((item.important ? "★ " : "") + item.title)
                        .strikethrough(item.done)
                        .foregroundStyle(item.done ? Color.secondary : Color.primary)
                    if !item.time.isEmpty {
                        Text(item.time)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if item.overdue {
                        Text("просрочено")
                            .font(.caption2)
                            .foregroundStyle(.red)
                    }
                }

                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
