import SwiftUI
import WidgetKit

struct MediumWidgetView: View {
    let weather: WeatherData

    var body: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                Image(systemName: weather.icon)
                    .font(.system(size: 48))
                    .foregroundStyle(.white)

                Text("\(weather.temperature)°")
                    .font(.system(size: 56, weight: .bold))
                    .foregroundStyle(.white)

                Text(weather.city)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.9))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 12) {
                Text(weather.condition)
                    .font(.title3)
                    .foregroundStyle(.white)

                Divider()
                    .background(.white.opacity(0.3))

                HStack {
                    Image(systemName: "humidity.fill")
                    Text("\(weather.humidity)%")
                }
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.9))

                HStack {
                    Image(systemName: "wind")
                    Text("\(weather.windSpeed) km/h")
                }
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.9))
            }
        }
        .padding()
    }
}

#Preview("Medium Widget", as: .systemMedium) {
    WeatherWidget()
} timeline: {
    WeatherEntry(date: .now, weather: .mock)
}
