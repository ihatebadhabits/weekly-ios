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
            RoutinesView()
                .tabItem { Label("Расписание", systemImage: "repeat") }
            ListsView()
                .tabItem { Label("Списки", systemImage: "star") }
            MoreView()
                .tabItem { Label("Ещё", systemImage: "ellipsis.circle") }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                store.reload()
                NotificationManager.shared.reschedule(store.data)
            }
        }
        .onAppear {
            NotificationManager.shared.reschedule(store.data)
        }
    }
}
