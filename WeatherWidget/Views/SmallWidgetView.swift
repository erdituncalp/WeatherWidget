import WidgetKit
import SwiftUI

struct SmallWidgetView: View {
    let weather: WeatherData
    let lastUpdate: Date

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Spacer()
                Button(intent: RefreshWeatherIntent()) {
                    Image(systemName: "arrow.clockwise")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
                .buttonStyle(.plain)
            }

            Image(systemName: weather.icon)
                .font(.system(size: 30))
                .foregroundStyle(.white)

            Text("\(weather.temperature)°")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(.white)

            Text(weather.city)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.9))

            Text(weather.condition)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.8))

            Spacer()

            Text(weather.observationTime ?? lastUpdate, style: .time)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.6))
        }
        .padding(8)
    }
}

#Preview("Small Widget", as: .systemSmall) {
    WeatherWidget()
} timeline: {
    WeatherEntry(date: .now, weather: .mock)
}
