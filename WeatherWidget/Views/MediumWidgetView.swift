import SwiftUI
import WidgetKit

struct MediumWidgetView: View {
    let weather: WeatherData
    let lastUpdate: Date

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Image(systemName: weather.icon)
                        .font(.system(size: 40))
                        .foregroundStyle(.white)

                    Text("\(weather.temperature)°")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundStyle(.white)

                    Text(weather.city)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.9))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 12) {
                    Button(intent: RefreshWeatherIntent()) {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.clockwise")
                            Text("Yenile")
                        }
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.white.opacity(0.2))
                        .cornerRadius(8)
                    }
                    .buttonStyle(.plain)

                    Text(weather.condition)
                        .font(.subheadline)
                        .foregroundStyle(.white)

                    Divider()
                        .background(.white.opacity(0.3))

                    HStack {
                        Image(systemName: "humidity.fill")
                        Text("\(weather.humidity)%")
                    }
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.9))

                    HStack {
                        Image(systemName: "wind")
                        Text("\(weather.windSpeed) km/h")
                    }
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.9))
                }
            }

            Spacer()

            HStack {
                Image(systemName: "clock.fill")
                    .font(.caption2)
                Text("Son güncelleme: \(weather.observationTime ?? lastUpdate, style: .time)")
                    .font(.caption2)
            }
            .foregroundStyle(.white.opacity(0.5))
        }
        .padding()
    }
}

#Preview("Medium Widget", as: .systemMedium) {
    WeatherWidget()
} timeline: {
    WeatherEntry(date: .now, weather: .mock)
}
