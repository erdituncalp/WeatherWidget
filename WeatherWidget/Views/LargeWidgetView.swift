import SwiftUI
import WidgetKit

struct LargeWidgetView: View {
    let weather: WeatherData
    let lastUpdate: Date

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading) {
                    Text(weather.city)
                        .font(.title.weight(.semibold))
                        .foregroundStyle(.white)

                    Text(weather.condition)
                        .font(.title3)
                        .foregroundStyle(.white.opacity(0.8))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 8) {
                    Button(intent: RefreshWeatherIntent()) {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.clockwise")
                            Text("Yenile")
                        }
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.white.opacity(0.25))
                        .cornerRadius(10)
                    }
                    .buttonStyle(.plain)

                    HStack(spacing: 4) {
                        Image(systemName: "clock.fill")
                            .font(.caption)
                        Text(weather.observationTime ?? lastUpdate, style: .time)
                            .font(.caption2)
                    }
                    .foregroundStyle(.white.opacity(0.5))
                }
            }

            HStack {
                Image(systemName: weather.icon)
                    .font(.system(size: 80))
                    .foregroundStyle(.white)

                Text("\(weather.temperature)°")
                    .font(.system(size: 80, weight: .bold))
                    .foregroundStyle(.white)
            }

            HStack(spacing: 40) {
                VStack(spacing: 8) {
                    Image(systemName: "humidity.fill")
                        .font(.title2)
                    Text("Nem")
                        .font(.caption)
                    Text("\(weather.humidity)%")
                        .font(.title3.weight(.semibold))
                }
                .foregroundStyle(.white)

                VStack(spacing: 8) {
                    Image(systemName: "wind")
                        .font(.title2)
                    Text("Rüzgar")
                        .font(.caption)
                    Text("\(weather.windSpeed) km/h")
                        .font(.title3.weight(.semibold))
                }
                .foregroundStyle(.white)
            }
            .padding(.top, 8)
        }
        .padding()
    }
}

#Preview("Large Widget", as: .systemLarge) {
    WeatherWidget()
} timeline: {
    WeatherEntry(date: .now, weather: .mock)
}
