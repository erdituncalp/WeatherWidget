import SwiftUI
import WidgetKit

struct WeatherDisplayView: View {
    @State private var weatherData: WeatherData?
    @State private var lastUpdateTime: Date?

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [.blue.opacity(0.6), .cyan.opacity(0.4)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                if let weather = weatherData {
                    weatherContentView(for: weather)
                } else {
                    emptyStateView
                }
            }
            .navigationTitle("Hava Durumu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        }
        .onAppear {
            loadWeatherData()
        }
    }

    // MARK: - Subviews

    private func weatherContentView(for weather: WeatherData) -> some View {
        VStack(spacing: 32) {
            VStack(spacing: 8) { // Header
                Text(weather.city)
                    .font(.system(size: 48, weight: .bold))
                    .foregroundStyle(.white)

                Text(weather.condition)
                    .font(.title2)
                    .foregroundStyle(.white.opacity(0.9))
            }

            HStack(spacing: 20) { // Temperature & Icon
                Image(systemName: weather.icon)
                    .font(.system(size: 120))
                    .foregroundStyle(.white)

                Text("\(weather.temperature)°")
                    .font(.system(size: 120, weight: .thin))
                    .foregroundStyle(.white)
            }

            HStack(spacing: 60) { // Details
                VStack(spacing: 12) {
                    Image(systemName: "humidity.fill")
                        .font(.title)
                    Text("Nem")
                        .font(.caption)
                    Text("\(weather.humidity)%")
                        .font(.title2.weight(.semibold))
                }
                .foregroundStyle(.white)

                VStack(spacing: 12) {
                    Image(systemName: "wind")
                        .font(.title)
                    Text("Rüzgar")
                        .font(.caption)
                    Text("\(weather.windSpeed) km/h")
                        .font(.title2.weight(.semibold))
                }
                .foregroundStyle(.white)
            }
            .padding(.top, 20)

            Spacer()

            VStack(spacing: 8) { // Footer
                if let updateTime = lastUpdateTime {
                    HStack(spacing: 8) {
                        Image(systemName: "clock.fill")
                            .font(.caption)
                        Text("Widget'tan son güncelleme: \(updateTime.formatted(date: .omitted, time: .standard))")
                            .font(.caption)
                    }
                    .foregroundStyle(.white.opacity(0.7))
                }

                Text("Bu veriler widget tarafından paylaşılıyor")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.5))
            }

            Button { // Refresh Button
                loadWeatherData()
                WidgetCenter.shared.reloadAllTimelines()
            } label: {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("Widget'ı Yenile")
                }
                .font(.headline)
                .foregroundStyle(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(.white.opacity(0.25))
                .cornerRadius(12)
            }
        }
        .padding()
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.white.opacity(0.7))

            Text("Veri Bulunamadı")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.white)

            Text("Widget henüz yüklenmemiş.\nWidget'ı anasayfanıza ekleyin.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))
                .multilineTextAlignment(.center)

            Button {
                loadWeatherData()
            } label: {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("Tekrar Dene")
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.white.opacity(0.25))
                .cornerRadius(10)
            }
            .padding(.top)
        }
    }

    // MARK: - Helper Methods

    private func loadWeatherData() {
        print("📱 [APP] Loading weather data from App Group...")
        weatherData = SharedWeatherManager.loadWeatherData()
        lastUpdateTime = SharedWeatherManager.getLastUpdateTime()

        if weatherData != nil {
            print("   ✅ [APP] Data loaded successfully")
        } else {
            print("   ⚠️ [APP] No data available yet")
        }
    }
}

#Preview {
    WeatherDisplayView()
}
