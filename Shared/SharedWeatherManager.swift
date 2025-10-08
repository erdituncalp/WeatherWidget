import Foundation

class SharedWeatherManager {

    private static let appGroupID = "group.com.etnclp.weather"

    // MARK: - Shared Storage Keys

    private enum StorageKey {
        static let lastWeatherData = "lastWeatherData"
        static let lastUpdateTime = "lastUpdateTime"
        static let selectedCity = "selectedCity"
        static let widgetRefreshCount = "widgetRefreshCount"
    }

    // MARK: - Shared UserDefaults

    private static var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }

    // MARK: - Save Weather Data

    static func saveWeatherData(_ data: WeatherData) {
        guard let defaults = sharedDefaults else {
            print("❌ [SHARED] App Group not configured: \(appGroupID)")
            return
        }

        do {
            let encoder = JSONEncoder()
            let encoded = try encoder.encode(data)
            defaults.set(encoded, forKey: StorageKey.lastWeatherData)
            defaults.set(Date(), forKey: StorageKey.lastUpdateTime)

            // Increment refresh count to signal update
            let count = defaults.integer(forKey: StorageKey.widgetRefreshCount)
            defaults.set(count + 1, forKey: StorageKey.widgetRefreshCount)

            // Force write to disk immediately
            defaults.synchronize()

            print("✅ [SHARED] Weather data saved: \(data.city), \(data.temperature)°C (refresh #\(count + 1))")
        } catch {
            print("❌ [SHARED] Failed to encode weather data: \(error)")
        }
    }

    // MARK: - Load Weather Data

    static func loadWeatherData() -> WeatherData? {
        guard let defaults = sharedDefaults else {
            print("❌ [SHARED] App Group not configured: \(appGroupID)")
            return nil
        }

        guard let data = defaults.data(forKey: StorageKey.lastWeatherData) else {
            print("⚠️ [SHARED] No saved weather data found")
            return nil
        }

        do {
            let decoder = JSONDecoder()
            let weatherData = try decoder.decode(WeatherData.self, from: data)
            print("✅ [SHARED] Weather data loaded: \(weatherData.city)")
            return weatherData
        } catch {
            print("❌ [SHARED] Failed to decode weather data: \(error)")
            return nil
        }
    }

    // MARK: - Last Update Time

    static func getLastUpdateTime() -> Date? {
        sharedDefaults?.object(forKey: StorageKey.lastUpdateTime) as? Date
    }

    // MARK: - City Selection

    static func saveSelectedCity(_ city: String) {
        guard let defaults = sharedDefaults else { return }
        defaults.set(city, forKey: StorageKey.selectedCity)
        defaults.synchronize()
        print("✅ [SHARED] Selected city saved: \(city)")
    }

    static func loadSelectedCity() -> String? {
        sharedDefaults?.string(forKey: StorageKey.selectedCity)
    }

    // MARK: - Refresh Count

    static func getRefreshCount() -> Int {
        sharedDefaults?.integer(forKey: StorageKey.widgetRefreshCount) ?? 0
    }
}
