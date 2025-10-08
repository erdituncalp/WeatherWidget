import WidgetKit
import SwiftUI

struct WeatherWidgetEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: entry.weather.icon)
                .font(.system(size: 36))
                .foregroundStyle(.white)

            Text("\(entry.weather.temperature)°")
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(.white)

            Text(entry.weather.city)
                .font(.headline)
                .foregroundStyle(.white.opacity(0.9))

            Text(entry.weather.condition)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))
        }
        .padding()
    }
}

struct WeatherWidget: Widget {
    let kind: String = "WeatherWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            WeatherWidgetEntryView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(
                        colors: [.blue.opacity(0.6), .cyan.opacity(0.4)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
        }
        .configurationDisplayName("Hava Durumu")
        .description("Güncel hava durumu bilgisi")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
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
