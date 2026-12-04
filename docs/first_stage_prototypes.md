# **Heceleme ve Adaptif Zorluk Sistemi: İlk Aşama Prototip Dokümanı**
**Proje:** Disleksili Çocuklar İçin Türkçe Heceleme Algoritması ve Uyarlanabilir Okuma Etkinlikleri İçeren Mobil Destek Sistemi  **Ekip:** Senanur Kurşun (G1), Senanur Turunç (G2) · **Danışman:** Dr. Öğr. Üyesi Buket İşler · **Tarih:** Aralık 2026
## **Genel bakış**
Bu doküman, projenin ilk aşamasında istenen iki çalışan prototipi ve bunların belgelerini içerir: **kural tabanlı Türkçe hecelendirme algoritması** ve **kural tabanlı adaptif zorluk sistemi**. Her bölümde algoritmanın çalışma mantığı, test senaryoları ve test sonuçları aynı şablonla (1–8) açıklanmıştır.

| Modül | Sorumlu | Kaynak kod | Test | Sonuç |
| --- | --- | --- | --- | --- |
| Türkçe heceleme (Bölüm 1) | G2 Senanur Turunç | prototypes/syllabifier.dart | `test/syllabifier_test.dart` (`dart test`) | 17 testin tamamı geçti |
| Adaptif zorluk (Bölüm 2) | G1 Senanur Kurşun | prototypes/adaptive_engine.dart | `bin/simulate.dart` (`dart run bin/simulate.dart`) | 10 senaryonun tamamı başarılı |
## **Bölüm 1: Türkçe Heceleme Algoritması**
### **1.1 Amaç**
Bu bölüm, projede kendi geliştirdiğimiz **kural tabanlı Türkçe hecelendirme algoritmasının** çalışma mantığını ve test senaryolarını açıklar. Algoritma, okuma ekranında kullanıcı bir kelimeye dokunduğunda o kelimeyi hecelerine ayırır. Heceler ekranda gösterilir ve kelime yavaş seslendirilir. Amaç, 7–10 yaş disleksili çocukların uzun kelimeleri okurken yaşadığı güçlüğü azaltmaktır.

Algoritma yapay zekâ veya makine öğrenmesi kullanmaz. Türkçenin hece kurallarını doğrudan kodlar, bu yüzden her sonucun nedeni açıklanabilir ve internet bağlantısı olmadan telefonda çalışır.
### **1.2 Girdi ve çıktı**
**Girdi:** Tek bir Türkçe kelime (`String`). Büyük/küçük harf fark etmez.

**Çıktı:** Kelimenin hecelerinden oluşan küçük harfli liste (`List<String>`).

| Girdi | Çıktı |
| --- | --- |
| kalem | [ka, lem] |
| İstanbul | [is, tan, bul] |
| tren | [tren] |
| boş metin | boş liste |
| 123 | `[123]` (olduğu gibi) |
**Fonksiyon:** `List<String> hecele(String kelime)` (dosya: `syllabifier.dart`)

**Varsayımlar:** Girdi tek bir kelimedir. Cümle içindeki noktalama işaretleri algoritmaya gönderilmeden önce temizlenir. Metni kelimelere bölme işi okuma ekranının görevidir.
### **1.3 Kurallar**
Türkçede her hecede **tek ünlü** bulunur. Ünlüler: a, e, ı, i, o, ö, u, ü. Diğer harfler ünsüzdür.

| No | Kural | Örnek |
| --- | --- | --- |
| K0 | Ön işlem: kelime Türkçe kurala göre küçük harfe çevrilir (I→ı, İ→i). | İstanbul → istanbul |
| K1 | Hece sayısı, kelimedeki ünlü sayısına eşittir. | kalem → 2 ünlü → 2 hece |
| K2 | Yan yana iki ünlü varsa ikisi ayrı hecelere düşer. | sa-at |
| K3 | İki ünlü arasında 1 ünsüz varsa ünsüz sonraki heceye gider. | ka-lem |
| K4 | İki ünlü arasında 2 ünsüz varsa ortadan ayrılır. | bal-ta |
| K5 | İki ünlü arasında 3 ünsüz varsa ilk ikisi öncekinde kalır, sonuncusu sonraki heceye gider. | türk-çe |
| K6 | İlk ünlüden önceki ve son ünlüden sonraki ünsüzler ilk ve son hecede kalır. | tren, spor, türk-çe |
**Tek formül:** K3, K4 ve K5 aynı fikre iner: iki ünlü arasında ünsüz varsa **aradaki son ünsüz yeni heceyi başlatır**. Arada ünsüz yoksa (K2) kesim iki ünlünün tam arasındadır. Kodda bu, kesim noktasının "ikinci ünlüden bir önceki harf" (ünsüz varsa) veya "ikinci ünlünün kendisi" (ünsüz yoksa) olması demektir.

**Neden K0 gerekli?** Dart'ın `toLowerCase()` fonksiyonu Türkçeye özgü dönüşümü yapmaz: `İ` harfini `i`'ye değil `i̇` (üstünde nokta olan birleşik karakter) biçimine, `I` harfini `ı`'ya değil `i`'ye çevirir. Bu durum ünlü kontrolünü bozar. Bu yüzden önce `I→ı` ve `İ→i` elle yapılır, sonra `toLowerCase()` çağrılır.
### **1.4 Çalışma akışı**
1. Girdi boşsa boş liste döndür.

2. Kelimeyi Türkçe küçük harfe çevir (K0).

3. Kelime **istisna listesinde** varsa (ör. `kontrol`), listedeki heceleri döndür.

4. Kelimedeki **ünlülerin konumlarını** bul (konumlar 0'dan başlar).

5. Ünlü sayısı 1 veya daha azsa (tek hece, rakam, noktalama) kelimeyi olduğu gibi tek parça döndür.

6. Her **ardışık ünlü çifti** için aradaki ünsüz sayısına bak: 

   1. Sayı 0 ise kesim, ikinci ünlünün önündedir (K2).

   2. Sayı 1 veya daha fazlaysa kesim, ikinci ünlüden hemen önceki ünsüzün önündedir (K3, K4, K5).

7. Kelimeyi kesim noktalarından parçala ve heceleri liste olarak döndür.

### **1.5 Örnekler (adım adım)**
Konumlar 0'dan başlar.

**Örnek 1: kalem** (K3)

- Harfler: k(0) a(1) l(2) e(3) m(4)

- Ünlüler: a(1), e(3)

- Aradaki ünsüz: l (1 tane) → kesim l'den önce

- Sonuç: **ka-lem**

**Örnek 2: balta** (K4)

- Harfler: b(0) a(1) l(2) t(3) a(4)

- Ünlüler: a(1), a(4)

- Aradaki ünsüzler: l, t (2 tane) → kesim t'den önce

- Sonuç: **bal-ta**

**Örnek 3: türkçe** (K5)

- Harfler: t(0) ü(1) r(2) k(3) ç(4) e(5)

- Ünlüler: ü(1), e(5)

- Aradaki ünsüzler: r, k, ç (3 tane) → kesim ç'den önce, yani r ve k öncekinde kalır

- Sonuç: **türk-çe**

**Örnek 4: saat** (K2)

- Harfler: s(0) a(1) a(2) t(3)

- Ünlüler: a(1), a(2)

- Aradaki ünsüz: yok → kesim ikinci a'nın önünde

- Sonuç: **sa-at**

**Örnek 5: İstanbul** (K0 + K4)

- Ön işlem: İstanbul → istanbul

- Harfler: i(0) s(1) t(2) a(3) n(4) b(5) u(6) l(7)

- Ünlüler: i(0), a(3), u(6)

- i–a arası: s, t (2 tane) → kesim t'den önce; a–u arası: n, b (2 tane) → kesim b'den önce

- Sonuç: **is-tan-bul**

**Örnek 6: tren** (K6)

- Tek ünlü var (e) → kelime tek parça kalır, baştaki "tr" ve sondaki "n" aynı hecede durur

- Sonuç: **tren**

**Örnek 7: bireyselleştirilmiş** (uzun kelime)

- Ünlüler: i, e, e, e, i, i, i (7 ünlü → 7 hece)

- Ünlü aralarındaki ünsüzler sırasıyla: r (1), y-s (2), l-l (2), ş-t (2), r (1), l-m (2)

- Her aralıkta son ünsüz yeni heceyi başlatır

- Sonuç: **bi-rey-sel-leş-ti-ril-miş**

### **1.6 İstisnalar ve sınırlılıklar**
- **Yabancı kökenli kelimeler:** Kural, "kontrol" kelimesini `kont-rol` diye böler, doğrusu `kon-trol`. Bunun gibi kelimeler için küçük bir **istisna listesi** tutulur. Liste el ile genişletilir ve kapsamı sınırlıdır.

- **Birleşik kelimeler:** "kitapevi" kelimesi kurala göre `ki-ta-pe-vi` çıkar, doğrusu `ki-tap-e-vi`. Bu tür kelimeler de istisna listesindedir. Kelimenin birleşik olduğunu otomatik anlamak için sözlük gerekir, bu çalışmanın kapsamı dışındadır.

- **Baştaki ünsüz kümeleri** (tren, spor, plan) kural kapsamındadır: ilk ünlüden önceki ünsüzler ilk hecede kalır (K6).

- **Girdi tek kelime olmalıdır.** Noktalama içeren girdi (`kalem,`) ayrıca temizlenmezse noktalama son hecenin parçası olur (`lem,`).

- **Çıktı küçük harftir.** Ekranda büyük harf korunmak istenirse kesim konumları özgün kelimeye uygulanabilir.

- **İnceltme işaretli harfler** (â, î, û) ünlü olarak sayılmaz. Bu harfler çocuk metinlerinde nadirdir, ilk sürümde kapsam dışıdır.

- **Hata türleri raporlanacak:** Final değerlendirmede (300 kelimelik test seti) hatalar türlerine göre (birleşik, yabancı kökenli, diğer) sınıflandırılıp raporlanacaktır.
### **1.7 Test senaryoları**
Senaryolar `test/syllabifier_test.dart` dosyasında `dart test` ile çalıştırılır.
#### **1.7.1 Temel senaryolar (H1–H10)**


| **ID** | **Girdi** | **Beklenen çıktı** | **Sınanan kural** |
| :---: | :---: | :---: | :---: |
| H1 | at | at | Tek hece (K1) |
| H2 | kalem | ka-lem | İki ünlü arası 1 ünsüz (K3) |
| H3 | balta | bal-ta | İki ünsüz (K4) |
| H4 | türkçe | türk-çe | Üç ünsüz (K5) |
| H5 | saat | sa-at | Yan yana iki ünlü (K2) |
| H6 | tren, spor | tren, spor | Baştaki ünsüz kümesi (K6) |
| H7 | İstanbul | is-tan-bul | Büyük İ dönüşümü (K0) |
| H8 | bireyselleştirilmiş | bi-rey-sel-leş-ti-ril-miş | Uzun kelime |
| H9 | boş metin | boş liste | Sınır durumu |
| H10 | 123, ?! | girdi olduğu gibi | Sınır durumu (rakam/noktalama) |
#### **1.7.2 Ek senaryolar**


| **ID** | **Girdi** | **Beklenen çıktı** | **Sınanan durum** |
| :---: | :---: | :---: | :---: |
| H11 | Isparta | ıs-par-ta | Büyük I dönüşümü (K0) |
| H12 | kontrol | kon-trol | İstisna: yabancı kökenli |
| H13 | kitapevi | ki-tap-e-vi | İstisna: birleşik kelime |
| H14 | ağaç | a-ğaç | Ğ harfi ve sondaki ünsüz |
| H15 | öğretmen | öğ-ret-men | ö ünlüsü, iki ünsüz |
### **1.8 Test sonuçları**
Heceleme modülü Dart SDK 3.5.4 kullanılarak test edilmiştir. H1–H15 senaryoları `dart test` ile çalıştırılmış, 17 testin tamamı geçmiştir (H6 ve H10 ikişer testle sınandığı için test sayısı senaryo sayısından fazladır). Tüm senaryolarda elde edilen çıktı beklenen çıktıyla aynıdır.

**Test çıktısı:**

![](data:image/png;base64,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)

| **ID** | **Beklenen** | **Elde edilen** | **Durum** |
| :---: | :---: | :---: | :---: |
| H1 | at | at | Geçti |
| H2 | ka-lem | ka-lem | Geçti |
| H3 | bal-ta | bal-ta | Geçti |
| H4 | türk-çe | türk-çe | Geçti |
| H5 | sa-at | sa-at | Geçti |
| H6 | tren, spor | tren, spor | Geçti |
| H7 | is-tan-bul | is-tan-bul | Geçti |
| H8 | bi-rey-sel-leş-ti-ril-miş | bi-rey-sel-leş-ti-ril-miş | Geçti |
| H9 | boş liste | boş liste | Geçti |
| H10 | 123, ?! | 123, ?! | Geçti |
| H11 | ıs-par-ta | ıs-par-ta | Geçti |
| H12 | kon-trol | kon-trol | Geçti |
| H13 | ki-tap-e-vi | ki-tap-e-vi | Geçti |
| H14 | a-ğaç | a-ğaç | Geçti |
| H15 | öğ-ret-men | öğ-ret-men | Geçti |
**Geliştirme seti sonucu:** `data/dev_words.csv` dosyasındaki 50 kelimelik geliştirme seti (tek ve çok heceli, ünsüz kümeli, yan yana ünlülü, büyük harfle başlayan ve yabancı kökenli kelimeler) `bin/evaluate_syllabifier.dart` betiğiyle değerlendirilmiştir. Referans heceler elle hazırlanmıştır. Kelime bazlı doğruluk **%96** bulunmuştur (50 kelimeden 48'i doğru).

| Kelime | Referans | Algoritmanın çıktısı | Hata türü |
| --- | --- | --- | --- |
| sürpriz  | sür-priz | sürp-riz | Yabancı kökenli, üç ünsüz yan yana (K5) |
| elektrik | e-lek-trik | e-lekt-rik | Yabancı kökenli, üç ünsüz yan yana (K5) |
İki hata da yabancı kökenli kelimelerde, üç ünsüzün yan yana geldiği yerde çıkmıştır. K5 kuralı sonuncu ünsüzü sonraki heceye aktarır, oysa bu kelimelerde "pr" ve "tr" ünsüz kümesi birlikte sonraki heceye gider. Bu durum, 1.6 bölümünde belirtilen yabancı kökenli kelime sınırlılığının somut bir örneğidir. Geliştirme seti kuralları iyileştirmek için kullanılabilir; final değerlendirmede kullanılacak 300 kelimelik test seti bu setten ayrı hazırlanacaktır.
## **Bölüm 2: Adaptif Zorluk Sistemi**
### **2.1 Amaç**
Kullanıcının harf eşleştirme oyunundaki performansına göre zorluk seviyesini kural tabanlı biçimde ayarlamak.
### **2.2 Girdi ve çıktı**
- **Girdi:** harf çifti (ör. b-d) ve kullanıcının cevabının doğru/yanlış bilgisi.

- **Çıktı:** güncel seviye ve ağırlıklı seçimle önerilen sonraki harf çifti.
### **2.3 Kurallar**
- Başlangıç seviyesi 1, en düşük seviye 1, en yüksek seviye 3'tür.

- Üç yanlış cevap üst üste gelirse seviye bir kademe düşürülür.

- Beş doğru cevap üst üste gelirse seviye bir kademe yükseltilir.

- Doğru cevap, üst üste yanlış sayacını sıfırlar; yanlış cevap, üst üste doğru sayacını sıfırlar.

- Seviye değişimi tetiklendiğinde iki seri sayacı da sıfırlanır.

- En alt ve en üst seviyenin dışına çıkılmaz.

- Yanlış yapılan harf çiftinin ağırlığı 1 + hata sayısı olarak hesaplanır. Ağırlığı yüksek olan çiftin seçilme olasılığı artar.

- Hata yoksa bütün harf çiftlerinin ağırlığı eşittir.

- Rastgele seçim için tohum (seed) verilebilir; aynı tohum ve aynı işlem sırası aynı seçim dizisini üretir.

### **2.4 Çalışma akışı**
1. Sistem başlangıç seviyesini 1 olarak ayarlar.

2. Kullanıcının cevabı ve ilgili harf çifti sisteme iletilir.

3. Doğru/yanlış seri sayaçları güncellenir.

4. Eşiklerden biri aşılırsa seviye sınırlar içinde güncellenir ve seri sayaçları sıfırlanır.

5. Harf çiftlerinin hata ağırlıkları kullanılarak sonraki soru seçilir.
### **2.5 Örnekler**
- Başlangıç: seviye 1, doğru serisi 0, yanlış serisi 0.

- Seviye 2'de üç yanlış: seviye 1'e düşer.

- Seviye 1'de üç yanlış: seviye 1'de kalır.

- Yanlış, yanlış, doğru, yanlış: yanlış serisi 1 olur; seviye değişmez.

- Beş doğru: seviye bir kademe yükselir.

- Seviye 3'te beş doğru: seviye 3'te kalır.

- b-d çiftinde hata sayısı yükseldikçe ağırlığı artar.
### **2.6 İstisnalar ve sınırlılıklar**
- İlk prototipte harf çiftleri b-d, p-q, m-w olarak tanımlıdır.

- Ağırlıklandırma yalnızca geçmiş yanlış cevap sayısını kullanır; zamanla eski hataları azaltan bir mekanizma henüz yoktur.

- Seviye değişimi yalnızca seviye numarasını etkiler. Her seviyenin gerçek oyun içeriği ve görsel zorluğu mobil uygulama entegrasyonunda ayrıca tanımlanmalıdır.

- Prototip, kullanıcıya klinik veya tanısal değerlendirme sunmaz; yalnızca oyun zorluğunu ayarlar.

### **2.7 Test senaryoları**


| **ID** | **Girdi / senaryo** | **Beklenen çıktı** |
| :---: | :---: | :---: |
| A1 | Yeni motor oluşturulur | Seviye 1, sayaçlar 0 |
| A2 | Seviye 2'de üst üste 3 yanlış | Seviye 1 |
| A3 | Seviye 1'de üst üste 3 yanlış | Seviye 1'de kalır |
| A4 | Yanlış, yanlış, doğru, yanlış | Seviye değişmez; yanlış serisi 1 |
| A5 | Üst üste 5 doğru | Seviye +1 |
| A6 | Seviye 3'te üst üste 5 doğru | Seviye 3'te kalır |
| A7 | b-d çiftinde hata sayısı artırılır | b-d ağırlığı artar |
| A8 | Hiç hata kaydedilmez | Bütün çiftlerin ağırlığı eşit (1) |
| A9 | Seviye değişimi gerçekleşir | İki seri sayacı 0 |
| A10 | Aynı seed ile iki motor çalıştırılır | Aynı soru dizisi |
### **2.8 Test sonuçları**
Adaptif zorluk sistemi Dart SDK 3.11.5 kullanılarak test edilmiştir. Testler `dart run bin/simulate.dart` komutuyla çalıştırılmıştır.

Hazırlanan 10 test senaryosunun tamamı başarılı sonuçlanmıştır.

- **A1–A6:** Seviye artırma, azaltma ve sınır kontrolleri başarılıdır.

- **A7–A8:** Hata sayılarına bağlı ağırlıklandırma ve eşit dağılım kontrolleri başarılıdır.

- **A9:** Seviye değişiminde sayaçların sıfırlanması başarılıdır.

- **A10:** Aynı rastgelelik tohumu ile aynı soru dizisinin oluşturulması başarılıdır.

**Genel sonuç:** 10/10 test başarılıdır.
## **Sonraki adımlar**
- **Final test setleri:** Heceleme için geliştirme verisinden ayrı, elle hecelenmiş 300 kelimelik test seti hazırlanacak ve kelime bazlı doğruluk hata türleriyle raporlanacaktır.

- **Adaptif sistem birim testleri:** Betikle üretilen simüle kullanıcı profilleriyle seviye düşme/yükselme ve sık hatalı çiftin daha sık sorulması doğrulanacaktır.

- **Seviye içerikleri:** Her zorluk seviyesinin oyun içeriği ve görsel zorluğu mobil uygulama entegrasyonunda tanımlanacaktır.

- **Mobil entegrasyon:** Heceleme modülü okuma ekranında kelimeye dokunma ile, adaptif sistem harf eşleştirme oyunuyla Flutter uygulamasına bağlanacaktır.


