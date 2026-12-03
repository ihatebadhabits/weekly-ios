import SwiftUI

struct MoreView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink("История") { HistoryView() }
                    NavigationLink("Настройки") { SettingsView() }
                }
                Section {
                    Text("Weekly · нативная версия")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Ещё")
        }
    }
}

struct HistoryGroup: Identifiable {
    let id: String
    let items: [HistoryEntry]
}

struct HistoryView: View {
    @EnvironmentObject private var store: Store

    private var entries: [HistoryEntry] { store.history() }

    private var grouped: [HistoryGroup] {
        let dict = Dictionary(grouping: entries) { WD.dateKey($0.date) }
        return dict.keys.sorted(by: >).map { HistoryGroup(id: $0, items: dict[$0] ?? []) }
    }

    var body: some View {
        List {
            if entries.isEmpty {
                Text("Пока нечего вспомнить")
                    .foregroundStyle(.secondary)
            }
            ForEach(grouped) { group in
                Section(WD.dayTitle(WD.parseKey(group.id) ?? Date())) {
                    ForEach(group.items) { entry in
                        HStack(spacing: 10) {
                            Image(systemName: entry.done ? "checkmark" : "xmark")
                                .foregroundStyle(entry.done ? Color.green : Color.secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(entry.title)
                                Text(entry.kind + (entry.done ? "" : " · не выполнено"))
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("История")
    }
}

struct SettingsView: View {
    @EnvironmentObject private var store: Store
    @State private var addedCount: Int?
    @State private var showReset = false

    private var notifications: Binding<Bool> {
        Binding(
            get: { store.data.settings.notifications },
            set: { store.setNotificationSetting("notifications", value: $0) }
        )
    }

    private var evening: Binding<Bool> {
        Binding(
            get: { store.data.settings.evening },
            set: { store.setNotificationSetting("evening", value: $0) }
        )
    }

    private func timeBinding(_ key: String, default def: String) -> Binding<Date> {
        Binding(
            get: {
                let value: String
                switch key {
                case "digestTime": value = store.data.settings.digestTime
                case "taskTime": value = store.data.settings.taskTime
                case "eveningTime": value = store.data.settings.eveningTime
                default: value = def
                }
                return WD.date(fromTime: value)
            },
            set: { store.setNotificationSetting(key, value: WD.timeString($0)) }
        )
    }

    var body: some View {
        Form {
            Section("Уведомления") {
                Toggle("Включить напоминания", isOn: notifications)
                DatePicker("Утренняя сводка", selection: timeBinding("digestTime", default: "08:30"), displayedComponents: .hourAndMinute)
                DatePicker("Напоминания о задачах", selection: timeBinding("taskTime", default: "09:00"), displayedComponents: .hourAndMinute)
                Toggle("Вечерний дожим", isOn: evening)
                DatePicker("Время дожима", selection: timeBinding("eveningTime", default: "20:00"), displayedComponents: .hourAndMinute)
                Stepper(
                    "Горизонт: \(store.data.settings.horizon) дн.",
                    value: Binding(
                        get: { store.data.settings.horizon },
                        set: { store.setNotificationSetting("horizon", value: $0) }
                    ),
                    in: 1...7
                )
            }

            Section("Мой график") {
                Button("Добавить недостающие") {
                    addedCount = store.addDefaultRoutines()
                }
                Text("пн Почта · ср Запросы · чт Почта · пт МОС")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Данные") {
                Button("Сбросить всё", role: .destructive) {
                    showReset = true
                }
                if let path = WeeklyFile.fileURL?.path {
                    Text(path)
                        .font(.caption2.monospaced())
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                Text("Версия 1.0 · данные в App Group, файл weekly.json")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Настройки")
        .alert("Мой график", isPresented: Binding(get: { addedCount != nil }, set: { if !$0 { addedCount = nil } })) {
            Button("OK") { addedCount = nil }
        } message: {
            if let addedCount {
                Text(addedCount == 0 ? "Все четыре задачи уже есть." : "Добавлено задач: \(addedCount).")
            }
        }
        .confirmationDialog("Сбросить все данные?", isPresented: $showReset, titleVisibility: .visible) {
            Button("Сбросить", role: .destructive) {
                store.resetAll()
            }
            Button("Отмена", role: .cancel) {}
        } message: {
            Text("Задачи, история, хотелки и идеи будут удалены.")
        }
    }
}
