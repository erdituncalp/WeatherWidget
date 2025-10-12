import Foundation

class WeatherService {

    // OpenWeatherMap API - Free plan
    // 🔑 HOW TO GET API KEY:
    // 1. Go to https://openweathermap.org/api
    // 2. Create free account with "Sign Up"
    // 3. Verify your email
    // 4. Copy key from API Keys section
    // 5. Paste it below replacing "YOUR_API_KEY_HERE"
    // ⚠️  Key activation may take up to 2 hours!

    private let apiKey = "2ab04d6e34716c52b65c60686ac69677"
    private let baseURL = "https://api.openweathermap.org/data/2.5/weather"

    /// Fetch weather by city name
    /// - Parameter city: City name. Format: "Istanbul" or "Istanbul,TR" (with country code)
    func fetchWeather(for city: String) async throws -> WeatherData {
        // Build URL
        var components = URLComponents(string: baseURL)

        // Add city name with country code (more accurate results)
        let cityQuery = city.contains(",") ? city : "\(city),TR"

        components?.queryItems = [
            URLQueryItem(name: "q", value: cityQuery),
            URLQueryItem(name: "appid", value: apiKey),
            URLQueryItem(name: "units", value: "metric"),
            URLQueryItem(name: "lang", value: "tr")
        ]

        guard let url = components?.url else {
            throw WeatherError.invalidURL
        }

        print("📡 API Request: \(url.absoluteString)")

        // Network request
        let (data, response) = try await URLSession.shared.data(from: url)

        // HTTP status check
        guard let httpResponse = response as? HTTPURLResponse else {
            throw WeatherError.invalidResponse
        }

        // Check for API error messages
        if !(200...299).contains(httpResponse.statusCode) {
            // Parse error message from API
            if let errorMessage = try? JSONDecoder().decode([String: String].self, from: data),
               let message = errorMessage["message"] {
                print("❌ API Error [\(httpResponse.statusCode)]: \(message)")
            }
            throw WeatherError.apiError(statusCode: httpResponse.statusCode)
        }

        // JSON decode
        let apiResponse = try JSONDecoder().decode(WeatherAPIResponse.self, from: data)

        // Convert API response to WeatherData
        return convertToWeatherData(apiResponse)
    }

    /// Fetch weather by coordinates
    /// - Parameters:
    ///   - lat: Latitude
    ///   - lon: Longitude
    /// - Example: fetchWeather(lat: 41.0082, lon: 28.9784) // Istanbul
    func fetchWeather(lat: Double, lon: Double) async throws -> WeatherData {
        var components = URLComponents(string: baseURL)
        components?.queryItems = [
            URLQueryItem(name: "lat", value: "\(lat)"),
            URLQueryItem(name: "lon", value: "\(lon)"),
            URLQueryItem(name: "appid", value: apiKey),
            URLQueryItem(name: "units", value: "metric"),
            URLQueryItem(name: "lang", value: "tr")
        ]

        guard let url = components?.url else {
            throw WeatherError.invalidURL
        }

        print("📡 API Request: \(url.absoluteString)")

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw WeatherError.invalidResponse
        }

        let apiResponse = try JSONDecoder().decode(WeatherAPIResponse.self, from: data)
        return convertToWeatherData(apiResponse)
    }

    // MARK: - Private Helpers

    private func convertToWeatherData(_ response: WeatherAPIResponse) -> WeatherData {
        // Convert Unix timestamp to Date
        let observationDate = Date(timeIntervalSince1970: response.dt)

        return WeatherData(
            temperature: Int(response.main.temp.rounded()),
            city: response.name,
            condition: response.weather.first?.description.capitalized ?? "Unknown",
            icon: mapWeatherIcon(response.weather.first?.id ?? 800),
            humidity: response.main.humidity,
            windSpeed: Int(response.wind.speed * 3.6), // m/s -> km/h
            observationTime: nil
        )
    }

    /// Map OpenWeatherMap weather ID to SF Symbol
    private func mapWeatherIcon(_ weatherId: Int) -> String {
        switch weatherId {
        case 200...232: // Thunderstorm
            return "cloud.bolt.rain.fill"
        case 300...321: // Drizzle
            return "cloud.drizzle.fill"
        case 500...531: // Rain
            return "cloud.rain.fill"
        case 600...622: // Snow
            return "snow"
        case 701...781: // Atmosphere (mist, fog, etc)
            return "cloud.fog.fill"
        case 800: // Clear
            return "sun.max.fill"
        case 801: // Few clouds
            return "cloud.sun.fill"
        case 802: // Scattered clouds
            return "cloud.fill"
        case 803...804: // Broken/overcast clouds
            return "smoke.fill"
        default:
            return "cloud.fill"
        }
    }
}

// MARK: - Weather Error

enum WeatherError: LocalizedError {
    case invalidURL
    case invalidResponse
    case apiError(statusCode: Int)
    case networkError
    case decodingError
    case invalidAPIKey

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Geçersiz URL"
        case .invalidResponse:
            return "Sunucudan geçersiz yanıt"
        case .apiError(let statusCode):
            if statusCode == 401 {
                return "❌ API Key geçersiz! WeatherService.swift'te API key'i güncelleyin."
            }
            return "API Hatası (Kod: \(statusCode))"
        case .networkError:
            return "Ağ bağlantı hatası"
        case .decodingError:
            return "Veri işleme hatası"
        case .invalidAPIKey:
            return "API Key geçersiz"
        }
    }
}
