import SwiftUI

@main
struct WeeklyApp: App {
    @StateObject private var store = Store()

    init() {
        if ProcessInfo.processInfo.environment["UITEST"] != "1" {
            NotificationManager.shared.requestAuthorization()
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
        }
    }
}
