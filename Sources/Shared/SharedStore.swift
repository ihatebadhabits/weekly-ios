import Foundation

/// Общее хранилище приложения и виджета.
/// Работает только если у обоих таргетов есть App Group
/// `group.com.weekly.poc` в entitlements И он принят Apple в профиле.
///
/// Важно: здесь НЕТ запасного варианта на UserDefaults.standard —
/// иначе приложение «работает», а виджет молча показывает 0,
/// и причину не видно.
enum SharedStore {
    static let appGroup = "group.com.weekly.poc"
    private static let countKey = "completedCount"

    static var defaults: UserDefaults? {
        UserDefaults(suiteName: appGroup)
    }

    static var isAvailable: Bool {
        defaults != nil
    }

    static var containerPath: String? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup)?.path
    }

    /// -1 означает «группа недоступна», а не «ноль задач».
    static var completed: Int {
        get { defaults?.integer(forKey: countKey) ?? -1 }
        set { defaults?.set(newValue, forKey: countKey) }
    }
}
