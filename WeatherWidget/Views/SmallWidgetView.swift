import WidgetKit
import SwiftUI

struct SmallWidgetView: View {
    let weather: WeatherData
    let lastUpdate: Date

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: weather.icon)
                .font(.system(size: 30))
                .foregroundStyle(.white)

            Text("\(weather.temperature)°")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(.white)

            Text(weather.city)
                .font(.headline)
                .foregroundStyle(.white.opacity(0.9))

            Text(weather.condition)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))

            Spacer()

            Text(weather.observationTime ?? lastUpdate, style: .time)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.6))
        }
        .padding()
    }
}

#Preview("Small Widget", as: .systemSmall) {
    WeatherWidget()
} timeline: {
    WeatherEntry(date: .now, weather: .mock)
}
