import AppIntents
import WidgetKit

struct RefreshWeatherIntent: AppIntent {
    static var title: LocalizedStringResource = "Hava Durumunu Yenile"
    static var description = IntentDescription("Hava durumu verilerini hemen güncelle")

    func perform() async throws -> some IntentResult {
        print("🔄 [INTENT] Yenile butonuna basıldı - Tüm widget'lar yeniden yükleniyor")
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
