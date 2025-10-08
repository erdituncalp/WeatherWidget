import SwiftUI
import WidgetKit
import ActivityKit

struct WeatherDisplayView: View {
    @State private var weatherData: WeatherData?
    @State private var lastUpdateTime: Date?
    @State private var selectedCity: String = "İstanbul"
    @State private var isLoading: Bool = false
    @State private var currentActivity: Activity<WeatherActivityAttributes>?

    private let availableCities = ["İstanbul", "Ankara", "İzmir"]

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
                } else if isLoading {
                    loadingStateView
                } else {
                    emptyStateView
                }
            }
            .navigationTitle("Hava Durumu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    cityPickerMenu
                }
            }
        }
        .onAppear {
            loadSavedCity()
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

            HStack(spacing: 16) { // Action Buttons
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

                Button { // Live Activity Toggle
                    if currentActivity != nil {
                        stopLiveActivity()
                    } else {
                        startLiveActivity()
                    }
                } label: {
                    HStack {
                        Image(systemName: currentActivity != nil ? "stop.circle.fill" : "play.circle.fill")
                        Text(currentActivity != nil ? "Durdur" : "Live Activity")
                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(.white.opacity(0.25))
                    .cornerRadius(12)
                }
            }
        }
        .padding()
    }

    private var loadingStateView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
                .tint(.white)

            Text("Yükleniyor...")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.white)

            Text("Widget \(selectedCity) için güncelleniyor")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))
        }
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

    private var cityPickerMenu: some View {
        Menu {
            ForEach(availableCities, id: \.self) { city in
                Button {
                    selectCity(city)
                } label: {
                    HStack {
                        Text(city)
                        if city == selectedCity {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "location.fill")
                Text(selectedCity)
            }
            .font(.subheadline)
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(.white.opacity(0.2))
            .cornerRadius(8)
        }
    }

    // MARK: - Helper Methods

    private func loadSavedCity() {
        if let savedCity = SharedWeatherManager.loadSelectedCity() {
            selectedCity = savedCity
            print("📱 [APP] Loaded saved city: \(savedCity)")
        }
    }

    private func selectCity(_ city: String) {
        selectedCity = city
        SharedWeatherManager.saveSelectedCity(city)
        print("📱 [APP] City selected: \(city)")

        weatherData = nil
        isLoading = true

        if currentActivity != nil {
            stopLiveActivity()
        }

        WidgetCenter.shared.reloadAllTimelines()

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            loadWeatherData()
            isLoading = false
        }
    }

    private func loadWeatherData() {
        print("📱 [APP] Loading weather data from App Group...")
        weatherData = SharedWeatherManager.loadWeatherData()
        lastUpdateTime = SharedWeatherManager.getLastUpdateTime()

        if weatherData != nil {
            print("   ✅ [APP] Data loaded successfully")
            updateLiveActivity()
        } else {
            print("   ⚠️ [APP] No data available yet")
        }
    }

    // MARK: - Live Activity Management

    private func startLiveActivity() {
        guard let weather = weatherData else {
            print("⚠️ [LIVE ACTIVITY] No weather data available")
            return
        }

        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("❌ [LIVE ACTIVITY] Live Activities are disabled")
            return
        }

        let attributes = WeatherActivityAttributes(cityName: selectedCity)
        let state = WeatherActivityAttributes.ContentState(
            temperature: weather.temperature,
            city: weather.city,
            condition: weather.condition,
            icon: weather.icon,
            lastUpdate: Date()
        )

        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: .init(state: state, staleDate: nil),
                pushType: nil
            )
            currentActivity = activity
            print("✅ [LIVE ACTIVITY] Started for \(selectedCity)")
        } catch {
            print("❌ [LIVE ACTIVITY] Failed to start: \(error.localizedDescription)")
        }
    }

    private func stopLiveActivity() {
        guard let activity = currentActivity else { return }

        Task {
            await activity.end(nil, dismissalPolicy: .immediate)
            currentActivity = nil
            print("✅ [LIVE ACTIVITY] Stopped")
        }
    }

    private func updateLiveActivity() {
        guard let activity = currentActivity,
              let weather = weatherData else { return }

        let updatedState = WeatherActivityAttributes.ContentState(
            temperature: weather.temperature,
            city: weather.city,
            condition: weather.condition,
            icon: weather.icon,
            lastUpdate: Date()
        )

        Task {
            await activity.update(.init(state: updatedState, staleDate: nil))
            print("✅ [LIVE ACTIVITY] Updated with new data")
        }
    }
}

#Preview {
    WeatherDisplayView()
}
