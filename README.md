# Okuma Destek Sistemi

**Proje başlığı:** Disleksili Çocuklar İçin Türkçe Heceleme Algoritması ve Uyarlanabilir Okuma Etkinlikleri İçeren Mobil Destek Sistemi

**Ekip:** Senanur Kurşun (G1), Senanur Turunç (G2)
**Danışman:** Dr. Öğr. Üyesi Buket İşler

## Kapsam
Projenin hedefi, 7-10 yaş disleksili çocukların okumasını kolaylaştıran bir mobil uygulama geliştirmektir. Bu depo şu an **ilk aşamayı** içerir: iki çalışan prototip ve bunların dokümantasyonu.

| Modül | Sorumlu | Kaynak kod |
| --- | --- | --- |
| Kural tabanlı Türkçe heceleme | Senanur Turunç (G2) | `prototypes/syllabifier.dart` |
| Kural tabanlı adaptif zorluk sistemi | Senanur Kurşun (G1) | `prototypes/adaptive_engine.dart` |

## Klasör yapısı
```
prototypes/   Algoritma kaynak kodları
bin/          Çalıştırılabilir betikler (simülasyon, değerlendirme)
test/         Birim testleri
data/         Geliştirme veri seti (dev_words.csv)
docs/         Dokümantasyon
```

## Kurulum ve çalıştırma
Gereksinim: Dart SDK 3.5 veya üstü.

```
dart pub get                           # paketleri yükle
dart test                              # tüm testler (heceleme ve adaptif)
dart run bin/simulate.dart             # adaptif sistem simülasyonu
dart run bin/evaluate_syllabifier.dart # heceleme doğruluğu (geliştirme seti)
```

## Dokümantasyon
Algoritmaların çalışma mantığı ve test senaryoları: [docs/first_stage_prototypes.md](docs/first_stage_prototypes.md)

## Sonraki adımlar
Flutter uygulaması (OCR, TTS, okuma ekranı, harf oyunu), heceleme için 300 kelimelik ayrı test seti ve adaptif sistem için simüle kullanıcı profilleriyle testler.
