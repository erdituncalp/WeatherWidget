import WidgetKit

struct WeatherEntry: TimelineEntry {
    let date: Date
    let weather: WeatherData
}

struct WeatherData {
    let temperature: Int
    let city: String
    let condition: String
    let icon: String
    let humidity: Int
    let windSpeed: Int
}

extension WeatherData {
    static let mock = WeatherData(
        temperature: 24,
        city: "İstanbul",
        condition: "Güneşli",
        icon: "sun.max.fill",
        humidity: 65,
        windSpeed: 12
    )

    static let rainyMock = WeatherData(
        temperature: 16,
        city: "Ankara",
        condition: "Yağmurlu",
        icon: "cloud.rain.fill",
        humidity: 85,
        windSpeed: 18
    )

    // MARK: - Günün Farklı Saatleri için Mocklar

    /// Sabah - Güneşli ve serin
    static let morningMock = WeatherData(
        temperature: 18,
        city: "İstanbul",
        condition: "Güneşli",
        icon: "sun.max.fill",
        humidity: 55,
        windSpeed: 8
    )

    /// Öğlen - Sıcak ve az bulutlu
    static let noonMock = WeatherData(
        temperature: 28,
        city: "İstanbul",
        condition: "Az Bulutlu",
        icon: "cloud.sun.fill",
        humidity: 45,
        windSpeed: 15
    )

    /// Akşam - Serin ve bulutlu
    static let eveningMock = WeatherData(
        temperature: 20,
        city: "İstanbul",
        condition: "Bulutlu",
        icon: "cloud.fill",
        humidity: 70,
        windSpeed: 12
    )

    /// Gece - Soğuk ve açık
    static let nightMock = WeatherData(
        temperature: 14,
        city: "İstanbul",
        condition: "Açık",
        icon: "moon.stars.fill",
        humidity: 60,
        windSpeed: 6
    )

    // MARK: - Farklı Hava Koşulları Mockları

    /// Kar yağışlı
    static let snowyMock = WeatherData(
        temperature: 2,
        city: "Erzurum",
        condition: "Karlı",
        icon: "snow",
        humidity: 90,
        windSpeed: 20
    )

    /// Fırtınalı
    static let stormyMock = WeatherData(
        temperature: 15,
        city: "Trabzon",
        condition: "Fırtınalı",
        icon: "cloud.bolt.rain.fill",
        humidity: 95,
        windSpeed: 45
    )

    /// Çok sıcak
    static let hotMock = WeatherData(
        temperature: 38,
        city: "Adana",
        condition: "Kavurucu",
        icon: "sun.max.fill",
        humidity: 35,
        windSpeed: 5
    )
}
