import SwiftUI
import WidgetKit

/// Экран-проверка: меняем число здесь и смотрим, появилось ли оно в виджете.
struct ContentView: View {
    @State private var count = SharedStore.completed

    var body: some View {
        VStack(spacing: 20) {
            Text("Weekly POC")
                .font(.largeTitle.bold())

            Text("\(count)")
                .font(.system(size: 76, weight: .bold, design: .rounded))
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

            Text("Число хранится в App Group. Добавьте виджет «Weekly POC» на домашний экран — он должен показать то же число.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
        }
        .padding(24)
    }

    private func update(_ value: Int) {
        count = max(0, value)
        SharedStore.completed = count
        WidgetCenter.shared.reloadAllTimelines()
    }
}
