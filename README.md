# WeatherWidget

iOS Hava Durumu Widget ve Live Activity uygulaması. SwiftUI, WidgetKit ve ActivityKit ile geliştirilmiştir.

## 🎯 Özellikler

### Widget
- **3 Farklı Widget Boyutu**: Small, Medium, Large
- **Canlı Hava Durumu**: OpenWeatherMap API entegrasyonu
- **Etkileşimli Widget**: iOS 17+ yenileme butonu (AppIntents)
- **Otomatik Güncelleme**: Saatlik timeline güncellemeleri
- **Şehir Seçimi**: İstanbul, Ankara, İzmir arası geçiş

### Live Activity & Dynamic Island
- **Lock Screen Desteği**: Kilit ekranında hava durumu gösterimi
- **Dynamic Island**: Compact, minimal ve expanded görünümler
- **Gerçek Zamanlı Güncelleme**: Hava durumu değişikliklerinde otomatik güncelleme
- **iPhone 14 Pro+ Uyumlu**: Dynamic Island entegrasyonu

### Veri Paylaşımı
- **App Groups**: Widget ve ana uygulama arası veri senkronizasyonu
- **Paylaşılan Depolama**: UserDefaults ile veri yönetimi
- **Şehir Tercihi**: Kullanıcı seçimi tüm bileşenlerde senkronize

## 🚀 Kurulum

### Gereksinimler
- iOS 18.0+
- Xcode 16.0+
- Swift 5.9+

### Adımlar

1. **API Anahtarı Alın**
   - [OpenWeatherMap](https://openweathermap.org/api) hesabı oluşturun
   - Ücretsiz API anahtarı alın
   - `WeatherService.swift` dosyasında güncelleyin:
   ```swift
   private let apiKey = "YOUR_API_KEY_HERE"
   ```

2. **App Groups Ayarı**
   - Xcode'da **Signing & Capabilities** sekmesine gidin
   - Her iki target için **App Groups** capability ekleyin
   - `group.com.example.app` grubunu oluşturun

3. **Çalıştırın**
   ```bash
   open WeatherWidget.xcodeproj
   ```

## 🛠️ Teknolojiler

- **SwiftUI**: Modern UI framework
- **WidgetKit**: Widget geliştirme framework'ü
- **ActivityKit**: Live Activity ve Dynamic Island desteği
- **AppIntents**: iOS 17+ etkileşimli widget butonları
- **App Groups**: Widget-App veri paylaşımı
- **Async/Await**: Modern Swift concurrency
- **OpenWeatherMap API**: Hava durumu verisi

## 📄 Lisans

Bu proje eğitim amaçlı geliştirilmiştir.

## 👤 Geliştirici

Erdi Tuncalp
