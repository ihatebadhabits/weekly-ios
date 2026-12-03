import SwiftUI
import WidgetKit

/// Проверка App Group: число, статус группы и путь контейнера.
struct ContentView: View {
    @State private var count = SharedStore.completed
    @State private var available = SharedStore.isAvailable
    @State private var path = SharedStore.containerPath

    var body: some View {
        VStack(spacing: 18) {
            Text("Weekly POC")
                .font(.largeTitle.bold())

            Text(count >= 0 ? "\(count)" : "—")
                .font(.system(size: 72, weight: .bold, design: .rounded))
                .monospacedDigit()

            Text("выполнено сегодня")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Button("−1") { update(count - 1) }
                    .buttonStyle(.bordered)
                Button("+1") { update(count + 1) }
                    .buttonStyle(.borderedProminent)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(available ? "✅ App Group доступна" : "❌ App Group НЕДОСТУПНА")
                    .font(.headline)
                    .foregroundStyle(available ? .green : .red)
                Text(SharedStore.appGroup)
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                if let path {
                    Text(path)
                        .font(.caption2.monospaced())
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                } else {
                    Text("контейнер не создан — профиль не содержит группу")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))

            Text("Виджет читает то же число. Если здесь число растёт, а в виджете 0 — группа не прокинулась.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(20)
    }

    private func update(_ value: Int) {
        count = max(0, value)
        SharedStore.completed = count
        available = SharedStore.isAvailable
        path = SharedStore.containerPath
        WidgetCenter.shared.reloadAllTimelines()
    }
}
