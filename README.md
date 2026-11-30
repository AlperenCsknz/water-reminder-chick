# Water Chick 🐥

Kişisel su hatırlatıcı. iOS 17+, Dynamic Island destekli. Sunucu yok, hesap yok.

## Kurulum (Windows)

1. Kodu `main`'e push et. GitHub **Actions → Build IPA** çalışır.
2. Bitince **Artifacts → WaterChick-ipa** indir, zip'ten `WaterChick.ipa` çıkar.
3. Windows'a iTunes (Apple sitesinden, Store değil) + [Sideloadly](https://sideloadly.io) kur.
4. iPhone'u kabloyla bağla. Sideloadly'ye IPA'yı sürükle, Apple ID gir, **Start**.
5. iPhone: **Ayarlar → Genel → VPN ve Cihaz Yönetimi** → Apple ID'ne güven.
6. iPhone: **Ayarlar → Gizlilik ve Güvenlik → Geliştirici Modu** aç (istenirse).

Ücretsiz Apple ID imzası 7 gün sürer. Haftada bir Sideloadly'de tekrar **Start**. Veri silinmez.

## Yapı

| Klasör | İçerik |
|---|---|
| `App/` | Ana ekran, ayarlar, bildirimler |
| `Shared/` | Veri (UserDefaults), civciv durumu, Live Activity, "+su" butonu |
| `Widget/` | Dynamic Island ve kilit ekranı görünümü |
| `project.yml` | XcodeGen proje tanımı (Xcode projesi CI'da üretilir) |

## Notlar

- Island'ı uygulama açılınca başlatır, yaklaşık 8 saat kalır. Sabah uygulamayı bir kez aç.
- Bildirimde "+ml" ve "Ertele" butonları var. Su eklenince sayaç yeniden başlar.
- Civciv 32px pixel art: `python3 tools/chick.py Shared/Assets.xcassets` ile yeniden üretilir.
