import WidgetKit
import SwiftUI

struct DemoProvider: TimelineProvider {
    typealias Entry = WeatherEntry

    func placeholder(in context: Context) -> WeatherEntry {
        WeatherEntry(date: Date(), weather: .mock)
    }

    func getSnapshot(in context: Context, completion: @escaping @Sendable (WeatherEntry) -> Void) {
        let entry = WeatherEntry(date: Date(), weather: .mock)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<WeatherEntry>) -> Void) {
        let currentDate = Date()
        var entries: [WeatherEntry] = []

        let timelineScenario: [(hour: Int, weather: WeatherData)] = [
            (8, .morningMock),    // Sabah 08:00 - Güneşli ☀️
            (12, .noonMock),      // Öğlen 12:00 - Az Bulutlu ⛅
            (18, .eveningMock),   // Akşam 18:00 - Bulutlu ☁️
            (22, .nightMock)      // Gece 22:00 - Açık 🌙
        ]

        for scenario in timelineScenario {
            let entryDate = Calendar.current.date(
                bySettingHour: scenario.hour,
                minute: 0,
                second: 0,
                of: currentDate
            )!
            entries.append(WeatherEntry(date: entryDate, weather: scenario.weather))
        }

        // Timeline her 6 saatte bir yenilensin
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 6, to: currentDate)!
        let timeline = Timeline(entries: entries, policy: .after(nextUpdate))

        completion(timeline)
    }
}

/// Farklı hava koşullarını gösteren Demo Provider
struct ExtremeDemoProvider: TimelineProvider {
    typealias Entry = WeatherEntry

    func placeholder(in context: Context) -> WeatherEntry {
        WeatherEntry(date: Date(), weather: .mock)
    }

    func getSnapshot(in context: Context, completion: @escaping @Sendable (WeatherEntry) -> Void) {
        let entry = WeatherEntry(date: Date(), weather: .mock)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<WeatherEntry>) -> Void) {
        let currentDate = Date()
        var entries: [WeatherEntry] = []

        let extremeWeathers: [WeatherData] = [
            .mock,          // Normal
            .rainyMock,     // Yağmurlu 🌧️
            .snowyMock,     // Karlı ❄️
            .stormyMock,    // Fırtınalı ⛈️
            .hotMock        // Kavurucu 🔥
        ]

        for (index, weather) in extremeWeathers.enumerated() {
            let entryDate = Calendar.current.date(
                byAdding: .minute,
                value: index * 2,  // Her 2 dakikada bir değişsin
                to: currentDate
            )!
            entries.append(WeatherEntry(date: entryDate, weather: weather))
        }

        // Sürekli yenileme
        let timeline = Timeline(entries: entries, policy: .atEnd)
        completion(timeline)
    }
}
