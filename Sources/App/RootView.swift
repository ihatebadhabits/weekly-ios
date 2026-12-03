import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Сегодня", systemImage: "checkmark.circle") }
            WeekView()
                .tabItem { Label("Неделя", systemImage: "calendar") }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                store.reload()
            }
        }
    }
}
