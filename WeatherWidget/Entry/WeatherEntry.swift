import WidgetKit

struct WeatherEntry: TimelineEntry {
    let date: Date
    let weather: WeatherData
}

struct WeatherData: Codable {
    let temperature: Int
    let city: String
    let condition: String
    let icon: String
    let humidity: Int
    let windSpeed: Int
    let observationTime: Date?
}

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

    static let rainyMock = WeatherData(
        temperature: 16,
        city: "Ankara",
        condition: "Yağmurlu",
        icon: "cloud.rain.fill",
        humidity: 85,
        windSpeed: 18,
        observationTime: nil
    )
}
