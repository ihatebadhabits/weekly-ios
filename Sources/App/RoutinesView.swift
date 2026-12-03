import SwiftUI

struct RoutineEditor: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var days: Set<Int>
    @State private var time: Date

    let onSave: (String, [Int], String) -> Void

    init(routine: Routine?, onSave: @escaping (String, [Int], String) -> Void) {
        _title = State(initialValue: routine?.title ?? "")
        _days = State(initialValue: Set(routine?.days ?? []))
        _time = State(initialValue: WD.date(fromTime: routine?.time ?? "09:00"))
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Название") {
                    TextField("Например: почта", text: $title)
                }

                Section("Дни недели") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4), spacing: 6) {
                        ForEach(1...7, id: \.self) { day in
                            Button {
                                if days.contains(day) { days.remove(day) } else { days.insert(day) }
                            } label: {
                                Text(WD.shortDays[day - 1])
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .tint(days.contains(day) ? Color.accentColor : Color.gray)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Время") {
                    DatePicker("Напоминание", selection: $time, displayedComponents: .hourAndMinute)
                }
            }
            .navigationTitle("Регулярная задача")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        onSave(title, days.sorted(), WD.timeString(time))
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty || days.isEmpty)
                }
            }
        }
    }
}

struct RoutinesView: View {
    @EnvironmentObject private var store: Store
    @State private var adding = false
    @State private var editing: Routine?

    private var sorted: [Routine] {
        store.data.routines.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(sorted) { routine in
                        Button {
                            editing = routine
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(routine.title)
                                        .foregroundStyle(routine.active ? Color.primary : Color.secondary)
                                    Text(WD.daysLabel(routine.days) + " · " + routine.time)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if store.isDone(routine, on: Date()) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.green)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .swipeActions {
                            Button(role: .destructive) {
                                store.deleteRoutine(id: routine.id)
                            } label: {
                                Label("Удалить", systemImage: "trash")
                            }
                        }
                    }
                } footer: {
                    Text("Нажмите на задачу, чтобы изменить название, дни и время.")
                }
            }
            .navigationTitle("Расписание")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        adding = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $adding) {
                RoutineEditor(routine: nil) { title, days, time in
                    store.addRoutine(title: title, days: days, time: time)
                }
            }
            .sheet(item: $editing) { routine in
                RoutineEditor(routine: routine) { title, days, time in
                    var updated = routine
                    updated.title = title
                    updated.days = days
                    updated.time = time
                    store.updateRoutine(updated)
                }
            }
        }
    }
}
