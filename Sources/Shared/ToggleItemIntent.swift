import AppIntents
import Foundation
import WidgetKit

/// Нажатие на кружок в виджете: отмечает регулярную задачу на конкретный день
/// или переключает разовую задачу.
struct ToggleItemIntent: AppIntent {
    static var title: LocalizedStringResource = "Отметить задачу"
    static var description = IntentDescription("Переключает выполнение задачи прямо из виджета.")

    @Parameter(title: "ID")
    var itemID: String

    @Parameter(title: "День")
    var dayKey: String

    @Parameter(title: "Тип")
    var kind: String

    init() {}

    init(itemID: String, dayKey: String, kind: String) {
        self.itemID = itemID
        self.dayKey = dayKey
        self.kind = kind
    }

    func perform() async throws -> some IntentResult {
        var data = WeeklyFile.load()

        if kind == "routine" {
            let key = "\(itemID)|\(dayKey)"
            if data.done[key] != nil {
                data.done.removeValue(forKey: key)
            } else {
                data.done[key] = ISO8601DateFormatter().string(from: Date())
            }
        } else if let index = data.tasks.firstIndex(where: { $0.id == itemID }) {
            data.tasks[index].done.toggle()
            data.tasks[index].doneAt = data.tasks[index].done
                ? ISO8601DateFormatter().string(from: Date())
                : ""
        }

        WeeklyFile.save(data)
        return .result()
    }
}
