import WidgetKit
import SwiftUI

struct NetworkProvider: TimelineProvider {
    typealias Entry = WeatherEntry

    private let weatherService = WeatherService()

    private var selectedCity: String {
        // Force sync before reading
        if let defaults = UserDefaults(suiteName: "group.com.etnclp.weather") {
            defaults.synchronize()
        }
        let city = SharedWeatherManager.loadSelectedCity() ?? "İstanbul"
        print("🎯 [WIDGET] Selected city from App Group: \(city)")
        return city
    }

    func placeholder(in context: Context) -> WeatherEntry {
        WeatherEntry(date: Date(), weather: .mock)
    }

    func getSnapshot(in context: Context, completion: @escaping @Sendable (WeatherEntry) -> Void) {
        print("\n🔄 [SNAPSHOT] Widget snapshot istendi")
        print("   📍 Context: Preview=\(context.isPreview), Family=\(context.family)")

        // Use mock data in preview mode
        if context.isPreview {
            print("   ✅ Preview modu - Mock data kullanılıyor")
            completion(WeatherEntry(date: Date(), weather: .mock))
            return
        }

        // Fetch real data in normal mode
        print("   🌐 Network isteği başlatılıyor...")
        Task {
            do {
                let weather = try await weatherService.fetchWeather(for: selectedCity)
                print("   ✅ Snapshot başarılı: \(weather.city), \(weather.temperature)°C")
                let entry = WeatherEntry(date: Date(), weather: weather)
                completion(entry)
            } catch {
                // Show mock data on error
                print("   ❌ Snapshot hatası: \(error.localizedDescription)")
                print("   🔄 Fallback: Mock data kullanılıyor")
                completion(WeatherEntry(date: Date(), weather: .mock))
            }
        }
    }

    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<WeatherEntry>) -> Void) {
        print("\n⏰ [TIMELINE] Widget timeline güncelleme istendi")
        print("   📍 Context: Preview=\(context.isPreview), Family=\(context.family)")
        print("   🕐 Zaman: \(Date().formatted(date: .omitted, time: .standard))")

        Task {
            do {
                print("   🌐 API'den hava durumu çekiliyor: \(selectedCity)")
                let weather = try await weatherService.fetchWeather(for: selectedCity)
                print("   ✅ Veri alındı: \(weather.city), \(weather.temperature)°C, \(weather.condition)")

                // Save to App Group shared storage
                SharedWeatherManager.saveWeatherData(weather)

                let currentDate = Date()

                // Create timeline
                var entries: [WeatherEntry] = []

                // Add current data
                entries.append(WeatherEntry(date: currentDate, weather: weather))
                print("   📝 Entry eklendi: \(currentDate.formatted(date: .omitted, time: .shortened))")

                // Use same data for next 3 hours
                for hourOffset in 1...3 {
                    let entryDate = Calendar.current.date(byAdding: .hour, value: hourOffset, to: currentDate)!
                    entries.append(WeatherEntry(date: entryDate, weather: weather))
                    print("   📝 Entry eklendi: \(entryDate.formatted(date: .omitted, time: .shortened))")
                }

                // Reload after 1 hour
                let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: currentDate)!
                print("   🔄 Sonraki güncelleme: \(nextUpdate.formatted(date: .omitted, time: .standard))")
                print("   ✅ Timeline oluşturuldu: \(entries.count) entry")

                let timeline = Timeline(entries: entries, policy: .after(nextUpdate))
                completion(timeline)

            } catch {
                // Fallback timeline on error
                print("   ❌ Timeline hatası: \(error.localizedDescription)")
                handleError(error, completion: completion)
            }
        }
    }

    // MARK: - Error Handling

    private func handleError(_ error: Error, completion: @escaping (Timeline<WeatherEntry>) -> Void) {
        print("   🔧 Error handling başlatıldı")
        let currentDate = Date()

        // Custom WeatherData for error state
        let errorWeather = WeatherData(
            temperature: 0,
            city: "Hata",
            condition: error.localizedDescription,
            icon: "exclamationmark.triangle.fill",
            humidity: 0,
            windSpeed: 0,
            observationTime: nil
        )

        let entry = WeatherEntry(date: currentDate, weather: errorWeather)

        // Retry after 5 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 5, to: currentDate)!
        print("   🔄 5 dakika sonra tekrar denenecek: \(nextUpdate.formatted(date: .omitted, time: .standard))")
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))

        completion(timeline)
    }
}
