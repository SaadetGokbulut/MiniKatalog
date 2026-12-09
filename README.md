# Mini Katalog Uygulaması

Teknoloji ürünlerini keşfetmek, aramak, kategoriye göre filtrelemek ve sepete eklemek için hazırlanmış Flutter eğitim uygulaması. Katalogdaki 10 ürün, görseller ve banner proje dosyalarıyla birlikte gelir. İlk kurulumdan sonra uygulama internetsiz çalışır.

## Geliştirme ortamı

- **Flutter 3.38.5** ve beraberindeki **Dart 3.10.4**
- Visual Studio Code (Flutter ve Dart eklentileri)
- Android Studio SDK 

Uygulama Flutter Material bileşenleri ile Dart standart kütüphanesini kullanır. Testler Flutter SDK'nın `flutter_test` aracını kullanır.

## Android'de çalıştırma

Projeyi indirin veya GitHub'dan klonlayın. VS Code'da `pubspec.yaml` dosyasının bulunduğu kök klasörü açın. Android Studio **Device Manager** üzerinden bir emülatör başlatın veya fiziksel cihazı bağlayın. Kök klasörde aşağıdaki komutları çalıştırın.

```bash
flutter doctor -v
flutter pub get
flutter devices
flutter run
```

Birden fazla cihaz varsa `flutter run -d CIHAZ_ID` kullanın. `CIHAZ_ID` yerine `flutter devices` çıktısındaki kimliği yazın. Android SDK lisans uyarısı için `flutter doctor --android-licenses` çalıştırın. macOS'ta iOS Simulator'ı açıp aynı cihaz seçimi adımlarını izleyebilirsiniz.

```bash
flutter analyze
flutter test
```

## Uygulama akışı

1. Ana ekranda arama ve kategori filtresi birlikte çalışır. Ürünler varsayılan olarak iki sütunlu ızgarada görünür. Ürünler başlığının yanındaki ikon liste görünümünü açar.
2. Bir ürüne dokunulduğunda `Navigator.pushNamed` çağrısı `Product` nesnesini route argument olarak gönderir. Detay ekranı açıklamayı, özellikleri ve fiyatı gösterir.
3. **Sepete ekle** seçili ürünün adedini artırır. Sepet sayacı, satır tutarları ve toplam aynı oturum durumundan hesaplanır. Eksi düğmesi sıfıra ulaştığında ürün kaldırılır. Sepet uygulama kapatıldığında sıfırlanır.

## Dosyalar

| Yol | İçerik |
| --- | --- |
| `lib/main.dart` | Uygulama teması, rota tanımları ve sepet durumu |
| `lib/models/product.dart` | Ürün modeli, `fromJson`, `toJson` ve fiyat gösterimi |
| `lib/screens/catalog_screen.dart` | Ana ekran, yerel JSON okuma, arama, filtre, `GridView.builder` ve `ListView.builder` |
| `lib/screens/detail_screen.dart` | Ürün görseli, teknik özellikler ve sepete ekleme |
| `lib/screens/cart_screen.dart` | Boş ve dolu sepet, adet kontrolü ve toplam |
| `assets/data/products.json` | Düzenlenebilir eğitim veri seti |
| `assets/images/` | Banner ve ürün görselleri |
| `assets/fonts/` | Yerel DejaVu Sans yazı tipi ve lisansı |
| `pubspec.yaml` | SDK sürüm gereksinimleri ve asset kaydı |

## Ekran görüntüleri

Görseller, uygulama Android emülatöründe çalıştırılırken alınmıştır.

| Katalog (ızgara) | Katalog (liste) | Ürün detayı | Dolu sepet | Boş sepet |
| --- | --- | --- | --- | --- |
| ![Izgara görünümü](screenshots/01-katalog.png) | ![Liste görünümü](screenshots/1-katalog2.png) | ![Ürün detayı](screenshots/02-urun-detayi.png) | ![Dolu sepet](screenshots/03-sepet-dolu.png) | ![Boş sepet](screenshots/04-sepet-bos.png) |

## Eğitim verisi

Ürün adları, demo fiyatları, teknik özellikler ve görseller [WANTAPI ürün verisinden](https://wantapi.com/products.php) alınan seçkiye dayanır. [Banner](https://wantapi.com/assets/banner.png) yönergede belirtilen görseldir. Açıklamalar Türkçedir. Ürün adları ve markalar ilgili hak sahiplerine aittir. Fiyatlar eğitim verisidir.
