# iOS Weather Widget - Eğitim Sunumu

## 📱 Proje Kurulumu

### 1. Yeni Proje Oluşturma
- Xcode'da yeni proje: **Weather**
- Interface: **SwiftUI**
- Organization Identifier: `com.etnclp` (sizin bundle ID'nize göre değiştirin)

---

## 🎯 BÖLÜM 1: Widget Extension Oluşturma

### 1.1 Widget Target Ekleme
1. **File → New → Target**
2. Arama: `widget`
3. **Widget Extension** seçin
4. Target ismi: `WeatherWidget`
5. ✅ Include Live Activity'yi seçmeyin (manuel ekleyeceğiz)
6. Scheme'ı aktifleştir: **Activate**

**Sonuç:** Apple'ın örnek widget kodu otomatik oluşturulur

---

## 🔧 BÖLÜM 2: Entry Modeli

### 2.1 WeatherEntry Oluşturma

**Klasör yapısı:** `Entry/WeatherEntry.swift`

```swift
import WidgetKit

struct WeatherEntry: TimelineEntry {
    let date: Date  // ⚠️ ZORUNLU - iOS'un timeline yönetimi için
    let weather: WeatherData
}
```

**❗ Önemli:** `date` zorunludur çünkü iOS'un hangi entry'yi ne zaman göstereceğini bilmesi gerekir.

### 2.2 WeatherData Modeli

```swift
struct WeatherData: Codable {
    let temperature: Int
    let city: String
    let condition: String        // "Güneşli", "Yağmurlu" vb.
    let icon: String             // SF Symbol ismi
    let humidity: Int            // Nem %
    let windSpeed: Int           // Rüzgar hızı km/h
    let observationTime: Date?   // Gözlem zamanı
}
```

### 2.3 Mock Data (Test için)

```swift
extension WeatherData {
    static let mock = WeatherData(
        temperature: 24,
        city: "İstanbul",
        condition: "Güneşli",
        icon: "sun.max.fill",
        humidity: 65,
        windSpeed: 12,
        observationTime: nil
    )
}
```

---

## ⚙️ BÖLÜM 3: Provider (Timeline Provider)

### 3.1 Provider Türleri

iOS'ta **3 farklı Provider türü** vardır:

| Provider | Açıklama | Kullanım |
|----------|----------|----------|
| `TimelineProvider` | Konfigürasyon yok | Basit widget'lar |
| `IntentTimelineProvider` | Kullanıcı ayarları (SiriKit) | Intent Definition dosyası gerekir |
| `AppIntentTimelineProvider` | Kullanıcı ayarları (App Intents) | Modern, async/await desteği |

**Biz:** `TimelineProvider` kullanacağız

### 3.2 Provider Oluşturma

**Klasör yapısı:** `Provider/Provider.swift`

```swift
import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    typealias Entry = WeatherEntry

    // 1️⃣ PLACEHOLDER
    func placeholder(in context: Context) -> WeatherEntry {
        // Widget ilk eklendiğinde gösterilen loading state
        WeatherEntry(date: Date(), weather: .mock)
    }

    // 2️⃣ SNAPSHOT
    func getSnapshot(in context: Context, completion: @escaping (WeatherEntry) -> Void) {
        // Widget Gallery'de önizlemede gösterilir
        // Kullanıcı widget eklerken bunu görür

        if context.isPreview {
            // Preview modunda mock data
            completion(WeatherEntry(date: Date(), weather: .mock))
        } else {
            // Normal modda gerçek veri (veya mock)
            completion(WeatherEntry(date: Date(), weather: .mock))
        }
    }

    // 3️⃣ TIMELINE (EN ÖNEMLİ)
    func getTimeline(in context: Context, completion: @escaping (Timeline<WeatherEntry>) -> Void) {
        let currentDate = Date()
        var entries: [WeatherEntry] = []

        // 5 entry oluştur: Her 15 dakikada 1
        for hourOffset in 0..<5 {
            let entryDate = Calendar.current.date(
                byAdding: .minute,
                value: hourOffset * 15,
                to: currentDate
            )!
            let entry = WeatherEntry(date: entryDate, weather: .mock)
            entries.append(entry)
        }

        // Timeline Policy'leri:
        // .atEnd        -> Timeline bitince güncelle
        // .never        -> Manuel güncelleme
        // .after(date)  -> Belirli tarihte güncelle (en yaygın)

        let timeline = Timeline(entries: entries, policy: .atEnd)
        completion(timeline)
    }
}
```

---

## 🎨 BÖLÜM 4: Widget View

### 4.1 Temel Widget Configuration

`WeatherWidget.swift` dosyasını güncelleyin:

```swift
import WidgetKit
import SwiftUI

struct WeatherWidget: Widget {
    let kind: String = "WeatherWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            WeatherWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Hava Durumu")
        .description("Anlık hava durumu bilgisi")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
```

### 4.2 Small Widget View

**Klasör yapısı:** `Views/SmallWidgetView.swift`

```swift
struct SmallWidgetView: View {
    let entry: WeatherEntry

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: entry.weather.icon)
                .font(.system(size: 40))
                .foregroundStyle(.white)

            Text("\(entry.weather.temperature)°")
                .font(.system(size: 48, weight: .bold))
                .foregroundStyle(.white)

            Text(entry.weather.city)
                .font(.headline)
                .foregroundStyle(.white.opacity(0.9))

            Text(entry.weather.condition)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
        }
        .containerBackground(
            LinearGradient(
                colors: [.blue, .cyan],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            for: .widget
        )
    }
}
```

### 4.3 Medium & Large Widget Views

Benzer şekilde `MediumWidgetView.swift` ve `LargeWidgetView.swift` oluşturun (daha fazla detay gösterin: nem, rüzgar vb.)

### 4.4 Widget Family'ye Göre Yönlendirme

`WeatherWidgetEntryView` içinde:

```swift
struct WeatherWidgetEntryView: View {
    @Environment(\.widgetFamily) var widgetFamily
    var entry: Provider.Entry

    var body: some View {
        switch widgetFamily {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}
```

### 4.5 Preview Ekleme

```swift
#Preview("Small", as: .systemSmall) {
    WeatherWidget()
} timeline: {
    WeatherEntry(date: .now, weather: .mock)
    WeatherEntry(date: .now, weather: .rainyMock)
}

#Preview("Medium", as: .systemMedium) {
    WeatherWidget()
} timeline: {
    WeatherEntry(date: .now, weather: .mock)
}
```

---

## 🌐 BÖLÜM 5: Network Entegrasyonu

### 5.1 API Response Model

**Klasör yapısı:** `Models/WeatherAPIResponse.swift`

```swift
struct WeatherAPIResponse: Codable {
    let main: Main
    let weather: [Weather]
    let wind: Wind
    let name: String
    let dt: TimeInterval  // Unix timestamp

    struct Main: Codable {
        let temp: Double
        let humidity: Int
    }

    struct Weather: Codable {
        let id: Int           // Weather condition ID
        let main: String      // "Rain", "Clear" vb.
        let description: String  // "light rain" vb.
        let icon: String
    }

    struct Wind: Codable {
        let speed: Double  // m/s
    }
}
```

### 5.2 Weather Service

**Klasör yapısı:** `Services/WeatherService.swift`

**🔑 API Key Alma:**
1. https://openweathermap.org/api adresine git
2. Ücretsiz hesap oluştur
3. Email doğrula
4. API Keys bölümünden key'i kopyala
5. ⚠️ Aktivasyon 2 saat sürebilir!

```swift
class WeatherService {
    private let apiKey = "YOUR_API_KEY_HERE"  // ⚠️ Buraya yapıştır
    private let baseURL = "https://api.openweathermap.org/data/2.5/weather"

    func fetchWeather(for city: String) async throws -> WeatherData {
        // URL oluştur
        var components = URLComponents(string: baseURL)
        let cityQuery = city.contains(",") ? city : "\(city),TR"

        components?.queryItems = [
            URLQueryItem(name: "q", value: cityQuery),
            URLQueryItem(name: "appid", value: apiKey),
            URLQueryItem(name: "units", value: "metric"),  // Celsius
            URLQueryItem(name: "lang", value: "tr")        // Türkçe
        ]

        guard let url = components?.url else {
            throw WeatherError.invalidURL
        }

        // Network isteği
        let (data, response) = try await URLSession.shared.data(from: url)

        // HTTP status kontrolü
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw WeatherError.invalidResponse
        }

        // JSON decode
        let apiResponse = try JSONDecoder().decode(WeatherAPIResponse.self, from: data)

        // WeatherData'ya dönüştür
        return convertToWeatherData(apiResponse)
    }

    private func convertToWeatherData(_ response: WeatherAPIResponse) -> WeatherData {
        WeatherData(
            temperature: Int(response.main.temp.rounded()),
            city: response.name,
            condition: response.weather.first?.description.capitalized ?? "Unknown",
            icon: mapWeatherIcon(response.weather.first?.id ?? 800),
            humidity: response.main.humidity,
            windSpeed: Int(response.wind.speed * 3.6),  // m/s → km/h
            observationTime: Date(timeIntervalSince1970: response.dt)
        )
    }

    /// Map OpenWeatherMap weather ID to SF Symbol
    private func mapWeatherIcon(_ weatherId: Int) -> String {
        switch weatherId {
        case 200...232: return "cloud.bolt.rain.fill"  // Fırtına
        case 300...321: return "cloud.drizzle.fill"    // Çisenti
        case 500...531: return "cloud.rain.fill"       // Yağmur
        case 600...622: return "snow"                  // Kar
        case 701...781: return "cloud.fog.fill"        // Sis
        case 800: return "sun.max.fill"                // Açık
        case 801: return "cloud.sun.fill"              // Az bulutlu
        case 802: return "cloud.fill"                  // Bulutlu
        case 803...804: return "smoke.fill"            // Çok bulutlu
        default: return "cloud.fill"
        }
    }
}

// MARK: - Weather Error

enum WeatherError: LocalizedError {
    case invalidURL
    case invalidResponse
    case apiError(statusCode: Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Geçersiz URL"
        case .invalidResponse: return "Sunucu hatası"
        case .apiError(let code):
            return code == 401 ? "API Key geçersiz!" : "Hata: \(code)"
        }
    }
}
```

### 5.3 Network Provider

**Klasör yapısı:** `Provider/NetworkProvider.swift`

```swift
struct NetworkProvider: TimelineProvider {
    private let weatherService = WeatherService()

    func placeholder(in context: Context) -> WeatherEntry {
        WeatherEntry(date: Date(), weather: .mock)
    }

    func getSnapshot(in context: Context, completion: @escaping (WeatherEntry) -> Void) {
        if context.isPreview {
            completion(WeatherEntry(date: Date(), weather: .mock))
            return
        }

        Task {
            do {
                let weather = try await weatherService.fetchWeather(for: "İstanbul")
                completion(WeatherEntry(date: Date(), weather: weather))
            } catch {
                completion(WeatherEntry(date: Date(), weather: .mock))
            }
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WeatherEntry>) -> Void) {
        Task {
            do {
                let weather = try await weatherService.fetchWeather(for: "İstanbul")
                let currentDate = Date()
                var entries: [WeatherEntry] = []

                // Aynı veriyi 3 saat boyunca kullan
                for hourOffset in 0...3 {
                    let entryDate = Calendar.current.date(
                        byAdding: .hour,
                        value: hourOffset,
                        to: currentDate
                    )!
                    entries.append(WeatherEntry(date: entryDate, weather: weather))
                }

                // 1 saat sonra yenile
                let nextUpdate = Calendar.current.date(
                    byAdding: .hour,
                    value: 1,
                    to: currentDate
                )!

                let timeline = Timeline(entries: entries, policy: .after(nextUpdate))
                completion(timeline)

            } catch {
                // Hata durumunda fallback
                handleError(error, completion: completion)
            }
        }
    }

    private func handleError(_ error: Error, completion: @escaping (Timeline<WeatherEntry>) -> Void) {
        let errorWeather = WeatherData(
            temperature: 0,
            city: "Hata",
            condition: error.localizedDescription,
            icon: "exclamationmark.triangle.fill",
            humidity: 0,
            windSpeed: 0,
            observationTime: nil
        )

        let entry = WeatherEntry(date: Date(), weather: errorWeather)
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 5, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}
```

### 5.4 Provider'ı Değiştir

`WeatherWidget.swift` içinde:

```swift
// Önce:
StaticConfiguration(kind: kind, provider: Provider())

// Sonra:
StaticConfiguration(kind: kind, provider: NetworkProvider())
```

---

## 🔄 BÖLÜM 6: Etkileşimli Widget (Button)

### 6.1 Refresh Intent Oluşturma

**Klasör yapısı:** `Intents/RefreshWeatherIntent.swift`

```swift
import AppIntents
import WidgetKit

struct RefreshWeatherIntent: AppIntent {
    static var title: LocalizedStringResource = "Hava Durumunu Yenile"
    static var description = IntentDescription("Hava durumu verilerini güncelle")

    func perform() async throws -> some IntentResult {
        // Tüm widget'ları yeniden yükle
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
```

### 6.2 Button Ekleme

Widget view'e ekleyin:

```swift
Button(intent: RefreshWeatherIntent()) {
    Image(systemName: "arrow.clockwise")
        .font(.caption)
        .foregroundStyle(.white)
        .padding(8)
        .background(.blue.opacity(0.3))
        .clipShape(Circle())
}
.buttonStyle(.plain)
```

---

## 🔗 BÖLÜM 7: App Group ile Veri Paylaşımı

### 7.1 App Group Ekleme

**Ana uygulama için:**
1. Target: **Weather** → Signing & Capabilities
2. **+ Capability** → **App Groups**
3. **+ (Plus)** → `group.com.etnclp.weather` (bundle ID'nize göre)

**Widget için:**
1. Target: **WeatherWidget** → Signing & Capabilities
2. **+ Capability** → **App Groups**
3. Aynı group'u seçin: `group.com.etnclp.weather`

**Sonuç:** `.entitlements` dosyaları oluşur

### 7.2 Shared Weather Manager

**Klasör yapısı:** `Shared/SharedWeatherManager.swift`

⚠️ **Önemli:** Target Membership'de **hem Weather hem WeatherWidget** seçili olmalı!

```swift
import Foundation

class SharedWeatherManager {
    private static let appGroupID = "group.com.etnclp.weather"

    private enum StorageKey {
        static let lastWeatherData = "lastWeatherData"
        static let lastUpdateTime = "lastUpdateTime"
        static let selectedCity = "selectedCity"
    }

    private static var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }

    // MARK: - Weather Data

    static func saveWeatherData(_ data: WeatherData) {
        guard let defaults = sharedDefaults else { return }

        do {
            let encoded = try JSONEncoder().encode(data)
            defaults.set(encoded, forKey: StorageKey.lastWeatherData)
            defaults.set(Date(), forKey: StorageKey.lastUpdateTime)
        } catch {
            print("❌ Save error: \(error)")
        }
    }

    static func loadWeatherData() -> WeatherData? {
        guard let defaults = sharedDefaults,
              let data = defaults.data(forKey: StorageKey.lastWeatherData) else {
            return nil
        }

        return try? JSONDecoder().decode(WeatherData.self, from: data)
    }

    static func getLastUpdateTime() -> Date? {
        sharedDefaults?.object(forKey: StorageKey.lastUpdateTime) as? Date
    }

    // MARK: - City Selection

    static func saveSelectedCity(_ city: String) {
        sharedDefaults?.set(city, forKey: StorageKey.selectedCity)
    }

    static func loadSelectedCity() -> String? {
        sharedDefaults?.string(forKey: StorageKey.selectedCity)
    }
}
```

### 7.3 NetworkProvider'da Kullanımı

```swift
struct NetworkProvider: TimelineProvider {
    private var selectedCity: String {
        SharedWeatherManager.loadSelectedCity() ?? "İstanbul"
    }

    func getTimeline(...) {
        Task {
            let weather = try await weatherService.fetchWeather(for: selectedCity)

            // App Group'a kaydet
            SharedWeatherManager.saveWeatherData(weather)

            // Timeline oluştur...
        }
    }
}
```

### 7.4 Ana Uygulamada Kullanım

`WeatherDisplayView.swift` oluşturun:

```swift
struct WeatherDisplayView: View {
    @State private var weatherData: WeatherData?
    @State private var selectedCity = "İstanbul"
    @State private var showCityPicker = false

    let cities = ["İstanbul", "Ankara", "İzmir", "Antalya", "Bursa"]

    var body: some View {
        VStack {
            if let weather = weatherData {
                // Hava durumu gösterimi
                VStack(spacing: 20) {
                    Image(systemName: weather.icon)
                        .font(.system(size: 80))

                    Text("\(weather.temperature)°")
                        .font(.system(size: 72, weight: .thin))

                    Text(weather.city)
                        .font(.title)

                    Text(weather.condition)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Şehir Seç") {
                    showCityPicker = true
                }
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    refreshWeather()
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
            }
        }
        .sheet(isPresented: $showCityPicker) {
            NavigationStack {
                List(cities, id: \.self) { city in
                    Button(city) {
                        selectCity(city)
                    }
                }
                .navigationTitle("Şehir Seç")
            }
        }
        .onAppear {
            loadWeather()
        }
    }

    func loadWeather() {
        weatherData = SharedWeatherManager.loadWeatherData()
        if let city = SharedWeatherManager.loadSelectedCity() {
            selectedCity = city
        }
    }

    func refreshWeather() {
        Task {
            do {
                let service = WeatherService()
                let weather = try await service.fetchWeather(for: selectedCity)
                weatherData = weather
                SharedWeatherManager.saveWeatherData(weather)

                // Widget'ı güncelle
                WidgetCenter.shared.reloadAllTimelines()
            } catch {
                print("Error: \(error)")
            }
        }
    }

    func selectCity(_ city: String) {
        selectedCity = city
        SharedWeatherManager.saveSelectedCity(city)
        showCityPicker = false
        refreshWeather()
    }
}
```

---

## 🏝️ BÖLÜM 8: Live Activity & Dynamic Island

### 8.1 Info.plist Ayarları

**⚠️ ÇOK ÖNEMLİ:**

Ana uygulama `Info.plist` dosyasına ekleyin:

```xml
<key>NSSupportsLiveActivities</key>
<true/>
```

veya Xcode'da:
- Target: **Weather** → Info
- Custom iOS Target Properties
- **+ (Plus)** → "Supports Live Activities" → **YES**

### 8.2 Activity Attributes

**Klasör yapısı:** `Shared/WeatherActivityAttributes.swift`

⚠️ **Target Membership:** Hem Weather hem WeatherWidget!

```swift
import ActivityKit
import Foundation

struct WeatherActivityAttributes: ActivityAttributes {
    // Değişmeyen veriler
    var cityName: String

    // Değişen veriler
    public struct ContentState: Codable, Hashable {
        var temperature: Int
        var city: String
        var condition: String
        var icon: String
        var lastUpdate: Date
    }
}
```

### 8.3 Live Activity Widget

**Klasör yapısı:** `LiveActivity/WeatherLiveActivity.swift`

```swift
import ActivityKit
import WidgetKit
import SwiftUI

struct WeatherLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WeatherActivityAttributes.self) { context in
            // Lock Screen View
            lockScreenView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded Leading
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 4) {
                        Image(systemName: context.state.icon)
                            .font(.title)
                            .foregroundStyle(.blue)

                        Text(context.attributes.cityName)
                            .font(.caption.weight(.semibold))
                    }
                }

                // Expanded Trailing
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(context.state.temperature)°")
                            .font(.system(size: 32, weight: .bold))

                        Text(context.state.lastUpdate, style: .time)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }

                // Expanded Bottom
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Text(context.state.condition)
                            .font(.subheadline)

                        Spacer()

                        Link(destination: URL(string: "weatherwidget://")!) {
                            Text("Aç")
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(.blue)
                                .foregroundStyle(.white)
                                .cornerRadius(8)
                        }
                    }
                }
            } compactLeading: {
                // Compact Leading (küçük icon)
                Image(systemName: context.state.icon)
                    .font(.caption2)
            } compactTrailing: {
                // Compact Trailing (sıcaklık)
                Text("\(context.state.temperature)°")
                    .font(.caption.weight(.semibold))
            } minimal: {
                // Minimal (tek icon)
                Image(systemName: context.state.icon)
            }
        }
    }

    @ViewBuilder
    private func lockScreenView(context: ActivityViewContext<WeatherActivityAttributes>) -> some View {
        HStack(spacing: 12) {
            Image(systemName: context.state.icon)
                .font(.title2)
                .foregroundStyle(.white)

            VStack(alignment: .leading, spacing: 2) {
                Text(context.attributes.cityName)
                    .font(.headline)
                    .foregroundStyle(.white)

                Text(context.state.condition)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
            }

            Spacer()

            Text("\(context.state.temperature)°")
                .font(.system(size: 36, weight: .bold))
                .foregroundStyle(.white)
        }
        .padding()
        .background(
            LinearGradient(
                colors: [.blue.opacity(0.6), .cyan.opacity(0.4)],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
    }
}

// MARK: - Preview

#Preview("Lock Screen", as: .content, using: WeatherActivityAttributes(cityName: "İstanbul")) {
    WeatherLiveActivity()
} contentStates: {
    WeatherActivityAttributes.ContentState(
        temperature: 24,
        city: "İstanbul",
        condition: "Güneşli",
        icon: "sun.max.fill",
        lastUpdate: .now
    )

    WeatherActivityAttributes.ContentState(
        temperature: 16,
        city: "İstanbul",
        condition: "Yağmurlu",
        icon: "cloud.rain.fill",
        lastUpdate: .now
    )
}

#Preview("Dynamic Island Compact", as: .dynamicIsland(.compact), using: WeatherActivityAttributes(cityName: "Ankara")) {
    WeatherLiveActivity()
} contentStates: {
    WeatherActivityAttributes.ContentState(
        temperature: 18,
        city: "Ankara",
        condition: "Bulutlu",
        icon: "cloud.fill",
        lastUpdate: .now
    )
}

#Preview("Dynamic Island Expanded", as: .dynamicIsland(.expanded), using: WeatherActivityAttributes(cityName: "İzmir")) {
    WeatherLiveActivity()
} contentStates: {
    WeatherActivityAttributes.ContentState(
        temperature: 28,
        city: "İzmir",
        condition: "Açık",
        icon: "sun.max.fill",
        lastUpdate: .now
    )
}
```

### 8.4 Bundle'a Live Activity Ekle

`WeatherWidgetBundle.swift`:

```swift
@main
struct WeatherWidgetBundle: WidgetBundle {
    var body: some Widget {
        WeatherWidget()
        WeatherLiveActivity()  // ⬅️ Bunu ekle
    }
}
```

### 8.5 Ana Uygulamadan Live Activity Başlatma

`WeatherDisplayView.swift` içine ekleyin:

```swift
import ActivityKit

struct WeatherDisplayView: View {
    @State private var currentActivity: Activity<WeatherActivityAttributes>?

    // ...

    func startLiveActivity() {
        guard let weather = weatherData else { return }

        let attributes = WeatherActivityAttributes(cityName: weather.city)
        let contentState = WeatherActivityAttributes.ContentState(
            temperature: weather.temperature,
            city: weather.city,
            condition: weather.condition,
            icon: weather.icon,
            lastUpdate: Date()
        )

        do {
            let activity = try Activity<WeatherActivityAttributes>.request(
                attributes: attributes,
                content: .init(state: contentState, staleDate: nil)
            )
            currentActivity = activity
            print("✅ Live Activity başlatıldı: \(activity.id)")
        } catch {
            print("❌ Live Activity hatası: \(error)")
        }
    }

    func updateLiveActivity() {
        guard let weather = weatherData, let activity = currentActivity else { return }

        let contentState = WeatherActivityAttributes.ContentState(
            temperature: weather.temperature,
            city: weather.city,
            condition: weather.condition,
            icon: weather.icon,
            lastUpdate: Date()
        )

        Task {
            await activity.update(using: contentState)
        }
    }

    func stopLiveActivity() {
        Task {
            await currentActivity?.end(dismissalPolicy: .immediate)
            currentActivity = nil
        }
    }

    // Toolbar'a buton ekle:
    var body: some View {
        // ...
        .toolbar {
            ToolbarItem {
                Button(currentActivity == nil ? "Live Activity Başlat" : "Live Activity Durdur") {
                    if currentActivity == nil {
                        startLiveActivity()
                    } else {
                        stopLiveActivity()
                    }
                }
            }
        }
    }
}
```

---

## ✅ BÖLÜM 9: Test & Debug

### 9.1 Widget Test Etme

1. **Simülatör/Gerçek cihazda çalıştır**
2. **Widget Gallery'yi aç** (Home Screen'de uzun basılı tut → **+** tuşu)
3. **Weather Widget'ını bul** ve ekle
4. **Farklı boyutları test et** (Small, Medium, Large)

### 9.2 Live Activity Test Etme

1. Uygulamayı aç
2. "Live Activity Başlat" butonuna bas
3. **Dynamic Island'ı test et** (iPhone 14 Pro+):
   - Compact görünüm (küçük)
   - Expanded görünüm (uzun basılı tut)
   - Minimal görünüm
4. **Lock Screen'de** görünümü kontrol et

### 9.3 Log Kontrol

Xcode Console'da logları takip edin:
```
🔄 [SNAPSHOT] Widget snapshot istendi
🌐 API'den hava durumu çekiliyor: İstanbul
✅ Veri alındı: İstanbul, 24°C, Açık
📝 Entry eklendi: 14:30
```

---

## 🎯 BÖLÜM 10: Önemli Notlar & İpuçları

### Timeline Policy Seçimi

```swift
// 1️⃣ Timeline bitince güncelle (en az pil tüketir)
Timeline(entries: entries, policy: .atEnd)

// 2️⃣ 1 saat sonra güncelle (önerilen)
let nextUpdate = Date().addingTimeInterval(3600)
Timeline(entries: entries, policy: .after(nextUpdate))

// 3️⃣ Asla otomatik güncelleme (manuel kontrol)
Timeline(entries: entries, policy: .never)
```

### Widget Güncelleme Yöntemleri

```swift
// Tüm widget'ları güncelle
WidgetCenter.shared.reloadAllTimelines()

// Belirli widget'ı güncelle
WidgetCenter.shared.reloadTimelines(ofKind: "WeatherWidget")
```

### Hata Yönetimi Checklist

- [x] API key geçerli mi kontrol et
- [x] Network hatalarını yakalayın
- [x] Fallback data (mock) gösterin
- [x] Kullanıcıya hata mesajı gösterin
- [x] Retry mekanizması ekleyin (5-15 dk sonra)

### App Group Checklist

- [x] Her iki target'ta da aynı App Group ID
- [x] Shared dosyaların target membership'i doğru
- [x] Bundle Identifier doğru (`group.` ile başlamalı)

### Live Activity Checklist

- [x] `Info.plist`'e `NSSupportsLiveActivities` eklenmiş
- [x] ActivityAttributes doğru tanımlanmış
- [x] WeatherWidgetBundle'da Live Activity eklenmiş
- [x] Test cihazı iPhone 14 Pro veya üzeri (Dynamic Island için)

---

## 📚 Özet: Ne Öğrendik?

1. ✅ Widget Extension oluşturma
2. ✅ TimelineEntry ve TimelineProvider kavramları
3. ✅ 3 farklı Provider türü (Timeline, Intent, AppIntent)
4. ✅ Timeline Policy'leri (.atEnd, .after, .never)
5. ✅ Widget Family'lere göre farklı UI
6. ✅ Network entegrasyonu (async/await)
7. ✅ App Group ile veri paylaşımı
8. ✅ AppIntent ile etkileşimli widget
9. ✅ Live Activity & Dynamic Island
10. ✅ Hata yönetimi ve fallback stratejileri

---

## 🚀 Sonraki Adımlar

- [ ] Widget'a konum bazlı hava durumu ekleyin
- [ ] Birden fazla şehir için multi-widget desteği
- [ ] Push notification ile Live Activity güncellemeleri
- [ ] Accessibility desteği (VoiceOver)
- [ ] Dark mode optimizasyonu
- [ ] Widget configuration (IntentConfiguration)

---

**🎉 Projeniz hazır! Başarılar!**
