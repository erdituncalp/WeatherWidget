import WidgetKit
import SwiftUI

struct SmallWidgetView: View {
    let weather: WeatherData

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: weather.icon)
                .font(.system(size: 36))
                .foregroundStyle(.white)

            Text("\(weather.temperature)°")
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(.white)

            Text(weather.city)
                .font(.headline)
                .foregroundStyle(.white.opacity(0.9))

            Text(weather.condition)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))
        }
        .padding()
    }
}

#Preview("Small Widget", as: .systemSmall) {
    WeatherWidget()
} timeline: {
    WeatherEntry(date: .now, weather: .mock)
}
