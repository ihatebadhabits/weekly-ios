import Foundation

/// Общее хранилище приложения и виджета.
/// Работает только если у обоих таргетов есть App Group
/// `group.com.weekly.poc` в entitlements.
enum SharedStore {
    static let appGroup = "group.com.weekly.poc"
    private static let countKey = "completedCount"

    static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroup) ?? .standard
    }

    static var completed: Int {
        get { defaults.integer(forKey: countKey) }
        set { defaults.set(newValue, forKey: countKey) }
    }
}
