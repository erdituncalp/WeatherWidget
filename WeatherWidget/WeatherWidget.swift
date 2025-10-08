import WidgetKit
import SwiftUI

struct WeatherWidgetEntryView : View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(weather: entry.weather)
        case .systemMedium:
            MediumWidgetView(weather: entry.weather)
        case .systemLarge:
            LargeWidgetView(weather: entry.weather)
        default:
            SmallWidgetView(weather: entry.weather)
        }
    }
}

struct WeatherWidget: Widget {
    let kind: String = "WeatherWidget"

    let mode: ProviderMode

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: mode.makeProvider()) { entry in
            WeatherWidgetEntryView(entry: entry as! Provider.Entry)
                .containerBackground(for: .widget) {
                    LinearGradient(
                        colors: mode.gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
        }
        .configurationDisplayName("Hava Durumu")
        .description("Güncel hava durumu bilgisi")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }

    init() {
        self.mode = .production
    }

    init(mode: ProviderMode) {
        self.mode = mode
    }
}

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

#Preview("Large", as: .systemLarge) {
    WeatherWidget()
} timeline: {
    WeatherEntry(date: .now, weather: .mock)
}

// MARK: - Timeline Demo Preview
#Preview("Timeline - Günün Saatleri", as: .systemMedium) {
    WeatherWidget(mode: .demo)
} timeline: {
    // Sabah 08:00
    WeatherEntry(
        date: Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: .now)!,
        weather: .morningMock
    )
    // Öğlen 12:00
    WeatherEntry(
        date: Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: .now)!,
        weather: .noonMock
    )
    // Akşam 18:00
    WeatherEntry(
        date: Calendar.current.date(bySettingHour: 18, minute: 0, second: 0, of: .now)!,
        weather: .eveningMock
    )
    // Gece 22:00
    WeatherEntry(
        date: Calendar.current.date(bySettingHour: 22, minute: 0, second: 0, of: .now)!,
        weather: .nightMock
    )
}

// MARK: - Timeline Extreme Preview
#Preview("Farklı Hava Koşulları", as: .systemMedium) {
    WeatherWidget(mode: .extreme)
} timeline: {
    WeatherEntry(date: .now, weather: .mock)
    WeatherEntry(date: .now.addingTimeInterval(60), weather: .rainyMock)
    WeatherEntry(date: .now.addingTimeInterval(120), weather: .snowyMock)
    WeatherEntry(date: .now.addingTimeInterval(180), weather: .stormyMock)
    WeatherEntry(date: .now.addingTimeInterval(240), weather: .hotMock)
}
