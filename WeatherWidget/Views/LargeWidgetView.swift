import SwiftUI
import WidgetKit

struct LargeWidgetView: View {
    let weather: WeatherData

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
