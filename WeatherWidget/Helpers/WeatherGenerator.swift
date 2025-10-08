import Foundation

/// Hava durumu verisi üretmek için yardımcı sınıf
struct WeatherGenerator {

    /// Şu anki hava durumunu üret
    static func generateCurrentWeather() -> WeatherData {
        let hour = Calendar.current.component(.hour, from: Date())
        return generateWeather(for: Date())
    }

    /// Belirli bir saat için hava durumu üret
    static func generateWeather(for date: Date) -> WeatherData {
        let hour = Calendar.current.component(.hour, from: date)

        // Günün saatine göre sıcaklık değişimi
        let baseTemp = calculateTemperature(for: hour)

        // Günün saatine göre hava durumu
        let condition = determineCondition(for: hour)

        return WeatherData(
            temperature: baseTemp,
            city: "İstanbul",
            condition: condition.description,
            icon: condition.icon,
            humidity: Int.random(in: 45...85),
            windSpeed: Int.random(in: 5...25)
        )
    }

    // MARK: - Private Helpers

    /// Saate göre sıcaklık hesapla (gerçekçi dağılım)
    private static func calculateTemperature(for hour: Int) -> Int {
        switch hour {
        case 0...5:   // Gece - En soğuk
            return Int.random(in: 12...16)
        case 6...8:   // Sabah - Isınmaya başlıyor
            return Int.random(in: 16...20)
        case 9...11:  // Öğleden önce
            return Int.random(in: 20...24)
        case 12...15: // Öğlen - En sıcak
            return Int.random(in: 25...28)
        case 16...18: // Öğleden sonra
            return Int.random(in: 22...26)
        case 19...21: // Akşam - Serinliyor
            return Int.random(in: 18...22)
        default:      // Gece
            return Int.random(in: 14...18)
        }
    }

    /// Saate göre hava durumu belirle
    private static func determineCondition(for hour: Int) -> WeatherCondition {
        switch hour {
        case 6...9:
            return .sunny
        case 10...14:
            return .partlyCloudy
        case 15...17:
            return .cloudy
        case 18...20:
            return .rainy
        default:
            return .clear
        }
    }
}

// MARK: - Weather Condition Enum

enum WeatherCondition {
    case sunny
    case partlyCloudy
    case cloudy
    case rainy
    case clear

    var description: String {
        switch self {
        case .sunny: return "Güneşli"
        case .partlyCloudy: return "Az Bulutlu"
        case .cloudy: return "Bulutlu"
        case .rainy: return "Yağmurlu"
        case .clear: return "Açık"
        }
    }

    var icon: String {
        switch self {
        case .sunny: return "sun.max.fill"
        case .partlyCloudy: return "cloud.sun.fill"
        case .cloudy: return "cloud.fill"
        case .rainy: return "cloud.rain.fill"
        case .clear: return "moon.stars.fill"
        }
    }
}
