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
}

extension WeatherData {
    static let mock = WeatherData(
        temperature: 24,
        city: "İstanbul",
        condition: "Güneşli",
        icon: "sun.max.fill"
    )

    static let rainyMock = WeatherData(
        temperature: 16,
        city: "Ankara",
        condition: "Yağmurlu",
        icon: "cloud.rain.fill"
    )
}
