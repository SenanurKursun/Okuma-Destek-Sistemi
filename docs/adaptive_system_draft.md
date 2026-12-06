# Adaptif Zorluk Sistemi – İlk Prototip

## 1. Amaç
Kullanıcının harf eşleştirme oyunundaki performansına göre zorluk seviyesini kural tabanlı biçimde ayarlamak.

## 2. Girdi ve çıktı
- Girdi: harf çifti (ör. `b-d`) ve kullanıcının cevabının doğru/yanlış bilgisi.
- Çıktı: güncel seviye ve ağırlıklı seçimle önerilen sonraki harf çifti.

## 3. Kurallar
1. Başlangıç seviyesi 1, en düşük seviye 1, en yüksek seviye 3'tür.
2. Üç yanlış cevap üst üste gelirse seviye bir kademe düşürülür.
3. Beş doğru cevap üst üste gelirse seviye bir kademe yükseltilir.
4. Doğru cevap, üst üste yanlış sayacını sıfırlar; yanlış cevap, üst üste doğru sayacını sıfırlar.
5. Seviye değişimi tetiklendiğinde iki seri sayacı da sıfırlanır.
6. En alt ve en üst seviyenin dışına çıkılmaz.
7. Yanlış yapılan harf çiftinin ağırlığı `1 + hata sayısı` olarak hesaplanır. Ağırlığı yüksek olan çiftin seçilme olasılığı artar.
8. Hata yoksa bütün harf çiftlerinin ağırlığı eşittir.
9. Rastgele seçim için tohum (seed) verilebilir; aynı tohum ve aynı işlem sırası aynı seçim dizisini üretir.

## 4. Çalışma akışı
1. Sistem başlangıç seviyesini 1 olarak ayarlar.
2. Kullanıcının cevabı ve ilgili harf çifti sisteme iletilir.
3. Doğru/yanlış seri sayaçları güncellenir.
4. Eşiklerden biri aşılırsa seviye sınırlar içinde güncellenir ve seri sayaçları sıfırlanır.
5. Harf çiftlerinin hata ağırlıkları kullanılarak sonraki soru seçilir.

## 5. Örnekler
- Başlangıç: seviye 1, doğru serisi 0, yanlış serisi 0.
- Seviye 2'de üç yanlış: seviye 1'e düşer.
- Seviye 1'de üç yanlış: seviye 1'de kalır.
- Yanlış, yanlış, doğru, yanlış: yanlış serisi 1 olur; seviye değişmez.
- Beş doğru: seviye bir kademe yükselir.
- Seviye 3'te beş doğru: seviye 3'te kalır.
- `b-d` çiftinde hata sayısı yükseldikçe ağırlığı artar.

## 6. İstisnalar ve sınırlılıklar
- İlk prototipte harf çiftleri `b-d`, `p-q`, `m-w` olarak tanımlıdır.
- Ağırlıklandırma yalnızca geçmiş yanlış cevap sayısını kullanır; zamanla eski hataları azaltan bir mekanizma henüz yoktur.
- Seviye değişimi yalnızca seviye numarasını etkiler. Her seviyenin gerçek oyun içeriği ve görsel zorluğu mobil uygulama entegrasyonunda ayrıca tanımlanmalıdır.
- Prototip, kullanıcıya klinik veya tanısal değerlendirme sunmaz; yalnızca oyun zorluğunu ayarlar.

## 7. Test senaryoları
| ID | Girdi / senaryo | Beklenen çıktı |
|---|---|---|
| A1 | Yeni motor oluşturulur | Seviye 1, sayaçlar 0 |
| A2 | Seviye 2'de üst üste 3 yanlış | Seviye 1 |
| A3 | Seviye 1'de üst üste 3 yanlış | Seviye 1'de kalır |
| A4 | Yanlış, yanlış, doğru, yanlış | Seviye değişmez; yanlış serisi 1 |
| A5 | Üst üste 5 doğru | Seviye +1 |
| A6 | Seviye 3'te üst üste 5 doğru | Seviye 3'te kalır |
| A7 | `b-d` çiftinde hata sayısı artırılır | `b-d` ağırlığı artar |
| A8 | Hiç hata kaydedilmez | Bütün çiftlerin ağırlığı eşit (1) |
| A9 | Seviye değişimi gerçekleşir | İki seri sayacı 0 |
| A10 | Aynı seed ile iki motor çalıştırılır | Aynı soru dizisi |

## 8. Test sonuçları
Adaptif zorluk sistemi Dart SDK 3.11.5 kullanılarak test edilmiştir. Testler `dart test` komutuyla (`test/adaptive_engine_test.dart`) çalıştırılmıştır. `dart run bin/simulate.dart` betiği aynı senaryoları konsolda gösterir.

Hazırlanan 10 test senaryosunun tamamı başarılı sonuçlanmıştır.

A1–A6: Seviye artırma, azaltma ve sınır kontrolleri başarılıdır.

A7–A8: Hata sayılarına bağlı ağırlıklandırma ve eşit dağılım kontrolleri başarılıdır.

A9: Seviye değişiminde sayaçların sıfırlanması başarılıdır.

A10: Aynı rastgelelik tohumu ile aynı soru dizisinin oluşturulması başarılıdır.

Genel sonuç: 10/10 test başarılıdır.
