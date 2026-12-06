# Heceleme ve Adaptif Zorluk Sistemi: İlk Aşama Prototip Dokümanı

**Proje:** Disleksili Çocuklar İçin Türkçe Heceleme Algoritması ve Uyarlanabilir Okuma Etkinlikleri İçeren Mobil Destek Sistemi

**Ekip:** Senanur Kurşun (G1), Senanur Turunç (G2)  
**Danışman:** Dr. Öğr. Üyesi Buket İşler  
**Tarih:** Aralık 2026

## Genel Bakış

Bu doküman, projenin ilk aşamasında istenen iki çalışan prototipi ve bunların belgelerini içerir: **kural tabanlı Türkçe hecelendirme algoritması** ve **kural tabanlı adaptif zorluk sistemi**. Her bölümde algoritmanın çalışma mantığı, test senaryoları ve test sonuçları açıklanmıştır.

| Modül | Sorumlu | Kaynak kod | Test | Sonuç |
|---|---|---|---|---|
| Türkçe heceleme (Bölüm 1) | G2 Senanur Turunç | `prototypes/syllabifier.dart` | `test/syllabifier_test.dart` (`dart test`) | 20/20 başarılı |
| Adaptif zorluk (Bölüm 2) | G1 Senanur Kurşun | `prototypes/adaptive_engine.dart` | `test/adaptive_engine_test.dart` (`dart test`), ayrıca konsol simülasyonu `bin/simulate.dart` | 10/10 başarılı |

**Test ortamı:** İki bölümün testleri iki ekip üyesinin kendi bilgisayarında çalıştırılmıştır. Bu nedenle Dart SDK sürümleri farklıdır (3.5.4 ve 3.11.5). `pubspec.yaml` dosyasındaki `sdk: ^3.5.0` şartı iki sürümü de karşılar. Tüm testler depo kökünde `dart test` komutuyla çalıştırılır.

## Bölüm 1: Türkçe Heceleme Algoritması

### 1.1 Amaç

Bu bölüm, projede kendi geliştirdiğimiz **kural tabanlı Türkçe hecelendirme algoritmasının** çalışma mantığını ve test senaryolarını açıklar. Algoritma, okuma ekranında kullanıcı bir kelimeye dokunduğunda o kelimeyi hecelerine ayırır. Heceler ekranda gösterilir ve kelime yavaş seslendirilir. Amaç, 7–10 yaş disleksili çocukların uzun kelimeleri okurken yaşadığı güçlüğü azaltmaktır.

Algoritma yapay zekâ veya makine öğrenmesi kullanmaz. Türkçenin hece kurallarını doğrudan kodlar. Bu nedenle her sonucun nedeni açıklanabilir ve internet bağlantısı olmadan telefonda çalışabilir.

### 1.2 Girdi ve çıktı

**Girdi:** Tek bir Türkçe kelime (`String`). Büyük/küçük harf fark etmez.

**Çıktı:** Kelimenin hecelerinden oluşan küçük harfli liste (`List<String>`).

| Girdi | Çıktı |
|---|---|
| kalem | [ka, lem] |
| İstanbul | [is, tan, bul] |
| tren | [tren] |
| boş metin | boş liste |
| 123 | `[123]` (olduğu gibi) |

**Fonksiyon:** `List<String> hecele(String kelime)` (dosya: `prototypes/syllabifier.dart`)

**Varsayımlar:** Girdi tek bir kelimedir. Cümle içindeki noktalama işaretleri algoritmaya gönderilmeden önce temizlenir. Metni kelimelere bölme işi okuma ekranının görevidir.

### 1.3 Kurallar

Türkçede her hecede **tek ünlü** bulunur. Ünlüler: a, e, ı, i, o, ö, u, ü. Diğer harfler ünsüzdür.

| No | Kural | Örnek |
|---|---|---|
| K0 | Ön işlem: kelime Türkçe kurala göre küçük harfe çevrilir (I→ı, İ→i). | İstanbul → istanbul |
| K1 | Hece sayısı, kelimedeki ünlü sayısına eşittir. | kalem → 2 ünlü → 2 hece |
| K2 | Yan yana iki ünlü varsa ikisi ayrı hecelere düşer. | sa-at |
| K3 | İki ünlü arasında 1 ünsüz varsa ünsüz sonraki heceye gider. | ka-lem |
| K4 | İki ünlü arasında 2 ünsüz varsa ortadan ayrılır. | bal-ta |
| K5 | İki ünlü arasında en az 3 ünsüz varsa son iki ünsüz ünsüz + r kümesi (pr, tr, kr, br, dr, gr, fr) oluşturduğunda ve bu kümeden önce n, r, l, m harflerinden biri bulunmadığında küme birlikte sonraki heceye geçer. Bu harflerden biri varsa yalnızca son ünsüz sonraki heceye geçer. | türk-çe, sürp-riz, e-lek-trik |
| K6 | İlk ünlüden önceki ve son ünlüden sonraki ünsüzler ilk ve son hecede kalır. | tren, spor, türk-çe |

**Genel kesim mantığı:** K3 ve K4 kurallarında iki ünlü arasındaki son ünsüz yeni heceyi başlatır. K5 kuralında, son iki ünsüz ünsüz + r kümesini oluşturuyorsa bu kümenin önündeki ünsüz kontrol edilir. Kümeden önceki harf n, r, l veya m ise yalnızca son ünsüz sonraki heceye geçer. Bu harflerden biri değilse ünsüz + r kümesi birlikte sonraki heceyi başlatır. Arada ünsüz yoksa (K2) kesim iki ünlünün arasındadır.

**Neden K0 gerekli?** Dart'ın `toLowerCase()` fonksiyonu Türkçeye özgü dönüşümü tek başına doğru şekilde gerçekleştirmez. Bu yüzden önce `I→ı` ve `İ→i` dönüşümleri elle yapılır, ardından `toLowerCase()` çağrılır.

### 1.4 Çalışma akışı

1. Girdi boşsa boş liste döndür.
2. Kelimeyi Türkçe küçük harfe çevir (K0).
3. Kelime istisna listesinde varsa (ör. `kitapevi`), listedeki heceleri döndür.
4. Kelimedeki ünlülerin konumlarını bul (konumlar 0'dan başlar).
5. Ünlü sayısı 1 veya daha azsa kelimeyi olduğu gibi tek parça döndür.
6. Her ardışık ünlü çifti için aradaki ünsüz sayısına bak:
   - Sayı 0 ise kesim ikinci ünlünün önündedir (K2).
   - Sayı 1 veya 2 ise kesim, aradaki son ünsüzün önündedir (K3, K4).
   - Sayı 3 veya daha fazlaysa son iki ünsüzün ünsüz + r kümesi oluşturup oluşturmadığı kontrol edilir. Kümeden önceki ünsüz n, r, l veya m ise yalnızca son ünsüz sonraki heceye geçer. Aksi durumda ünsüz + r kümesi birlikte sonraki heceye geçer (K5).
7. Kelimeyi kesim noktalarından parçala ve heceleri liste olarak döndür.

### 1.5 Örnekler (adım adım)

Konumlar 0'dan başlar.

**Örnek 1: kalem (K3)**

- Harfler: k(0) a(1) l(2) e(3) m(4)
- Ünlüler: a(1), e(3)
- Aradaki ünsüz: l (1 tane) → kesim l'den önce
- Sonuç: **ka-lem**

**Örnek 2: balta (K4)**

- Harfler: b(0) a(1) l(2) t(3) a(4)
- Ünlüler: a(1), a(4)
- Aradaki ünsüzler: l, t (2 tane) → kesim t'den önce
- Sonuç: **bal-ta**

**Örnek 3: türkçe (K5)**

- Harfler: t(0) ü(1) r(2) k(3) ç(4) e(5)
- Ünlüler: ü(1), e(5)
- Aradaki ünsüzler: r, k, ç (3 tane) → son ünsüz ç sonraki heceye geçer, r ve k önceki hecede kalır.
- Sonuç: **türk-çe**

**Örnek 4: saat (K2)**

- Harfler: s(0) a(1) a(2) t(3)
- Ünlüler: a(1), a(2)
- Aradaki ünsüz: yok → kesim ikinci a'nın önünde
- Sonuç: **sa-at**

**Örnek 5: İstanbul (K0 + K4)**

- Ön işlem: İstanbul → istanbul
- Harfler: i(0) s(1) t(2) a(3) n(4) b(5) u(6) l(7)
- Ünlüler: i(0), a(3), u(6)
- i–a arası: s, t (2 tane) → kesim t'den önce; a–u arası: n, b (2 tane) → kesim b'den önce
- Sonuç: **is-tan-bul**

**Örnek 6: tren (K6)**

- Tek ünlü var (e) → kelime tek parça kalır, baştaki "tr" ve sondaki "n" aynı hecede durur.
- Sonuç: **tren**

**Örnek 7: sürpriz (K5)**

- Harfler: s(0) ü(1) r(2) p(3) r(4) i(5) z(6)
- Ünlüler: ü(1), i(5)
- Aradaki ünsüzler: r, p, r (3 tane).
- Son iki ünsüz pr kümesini oluşturur. Kümeden önceki harf r olduğu için küme birlikte sonraki heceye taşınmaz; yalnızca son r sonraki heceye geçer.
- Sonuç: **sürp-riz**

**Örnek 8: kontrol (K5)**

- Harfler: k(0) o(1) n(2) t(3) r(4) o(5) l(6)
- Ünlüler: o(1), o(5)
- Aradaki ünsüzler: n, t, r (3 tane).
- Son iki ünsüz tr kümesini oluşturur. Kümeden önceki harf n olduğu için küme birlikte sonraki heceye taşınmaz; yalnızca son r sonraki heceye geçer.
- Sonuç: **kont-rol**

**Örnek 9: elektrik (K5)**

- Ünlüler arasındaki üç ünsüzden son ikisi tr kümesini oluşturur.
- Kümeden önceki harf k olduğu için ünsüz + r kümesi birlikte sonraki heceye geçer.
- Sonuç: **e-lek-trik**

**Örnek 10: tiyatro**

- Sonuç: **ti-yat-ro**

### 1.6 İstisnalar ve sınırlılıklar

- **Yabancı kökenli kelimeler:** Bazı yabancı kökenli kelimelerde ünsüz kümeleri Türkçenin genel heceleme kurallarından farklı davranabilir. Prototipte pr, tr, kr, br, dr, gr ve fr ünsüz + r kümeleri için özel bir kural eklenmiştir. Bu kural, kümeden önceki ünsüzün n, r, l veya m olmasına göre uygulanır. Böylece kontrol ve sürpriz kelimelerinde kümenin yanlış biçimde birlikte taşınması engellenirken elektrik, ekstra gibi kelimelerde ünsüz + r kümesi birlikte sonraki heceye geçebilir. Bu yaklaşım, yabancı kökenli tüm kelimelerin doğru ayrılacağını garanti etmez.

- **Birleşik kelimeler:** `kitapevi` kelimesi genel kurala göre `ki-ta-pe-vi` çıkar; doğrusu `ki-tap-e-vi` olarak kabul edilmiştir. Bu tür kelimeler istisna listesindedir. Kelimenin birleşik olduğunu otomatik anlamak için sözlük gerekir; bu çalışmanın kapsamı dışındadır.

- **Baştaki ünsüz kümeleri** (tren, spor, plan) kural kapsamındadır: ilk ünlüden önceki ünsüzler ilk hecede kalır (K6).

- **Girdi tek kelime olmalıdır.** Noktalama içeren girdi (`kalem,`) ayrıca temizlenmezse noktalama son hecenin parçası olur (`lem,`).

- **Çıktı küçük harftir.** Ekranda büyük harf korunmak istenirse kesim konumları özgün kelimeye uygulanabilir.

- **İnceltme işaretli harfler** (â, î, û) ünlü olarak sayılmaz. Bu harfler çocuk metinlerinde nadirdir, ilk sürümde kapsam dışıdır.

- **Hata türleri raporlanacaktır:** Final değerlendirmede (300 kelimelik test seti) hatalar türlerine göre (birleşik, yabancı kökenli, diğer) sınıflandırılıp raporlanacaktır.

### 1.7 Test senaryoları

Senaryolar `test/syllabifier_test.dart` dosyasında `dart test` ile çalıştırılır.

#### 1.7.1 Temel senaryolar (H1–H10)

| ID | Girdi | Beklenen çıktı | Sınanan kural |
|---|---|---|---|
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

#### 1.7.2 Ek senaryolar

| ID | Girdi | Beklenen çıktı | Sınanan durum |
|---|---|---|---|
| H11 | Isparta | ıs-par-ta | Büyük I dönüşümü (K0) |
| H12 | kontrol | kont-rol | Ünsüz + r kümesinden önce n bulunması |
| H13 | kitapevi | ki-tap-e-vi | İstisna: birleşik kelime |
| H14 | ağaç | a-ğaç | Ğ harfi ve sondaki ünsüz |
| H15 | öğretmen | öğ-ret-men | ö ünlüsü, iki ünsüz |

#### 1.7.3 Ünsüz + r kümesi ve ek kelime kontrolleri

| Girdi | Beklenen çıktı | Sınanan durum |
|---|---|---|
| sürpriz | sürp-riz | Kümeden önce r bulunması |
| elektrik | e-lek-trik | Kümeden önce k bulunması |
| kontrol | kont-rol | Kümeden önce n bulunması |
| yurtlar | yurt-lar | Ünsüz kümesi kontrolü |
| ekran | ek-ran | İki ünsüzlü kelime |
| metro | met-ro | İki ünsüzlü kelime |
| kibrit | kib-rit | İki ünsüzlü kelime |
| ekstra | eks-tra | Ünsüz + r kümesi |
| ekspres | eks-pres | Ünsüz + r kümesi |
| bandrol | band-rol | Kümeden önce n bulunması |
| portre | port-re | Kümeden önce r bulunması |
| program | prog-ram | İki ünsüzlü kelime |
| santral | sant-ral | Kümeden önce n bulunması |
| tundra | tund-ra | Kümeden önce n bulunması |
| volfram | volf-ram | Kümeden önce l bulunması |
| tiyatro | ti-yat-ro | Birden fazla hece sınırı |

### 1.8 Test sonuçları

Heceleme modülü için temel H1–H10 senaryolarına, ek H11–H15 senaryolarına ve ünsüz + r kümeleriyle ilgili ek kontrollere yönelik testler uygulanmıştır. Güncel `test/syllabifier_test.dart` dosyasında toplam **20 test** bulunmaktadır. `dart test` komutuyla yapılan çalıştırmada heceleme ve adaptif sistem testlerinin tamamı başarılı olmuş, toplam **30/30 test** geçmiştir.

**Test çıktısı:**

![Güncel heceleme ve adaptif sistem test çıktısı](all_tests_passed.png)

**Geliştirme seti sonucu:** `data/dev_words.csv` dosyasındaki 50 kelimelik geliştirme seti (tek ve çok heceli, ünsüz kümeli, yan yana ünlülü, büyük harfle başlayan ve yabancı kökenli kelimeler) `bin/evaluate_syllabifier.dart` betiğiyle değerlendirilir. Referans heceler elle hazırlanmıştır. Güncel algoritma, değerlendirme betiğiyle çalıştırıldığında 50 kelimenin tamamını doğru hecelemiştir. **Sonuç: 50/50 doğru, 0 yanlış ve %100 kelime bazlı doğruluk.**

Bu sonuç yalnızca geliştirme setine aittir. Geliştirme setindeki hatalar incelenerek algoritma güncellenmiştir. Final değerlendirmesinde kullanılacak 300 kelimelik ayrı test seti, geliştirme setinden bağımsız hazırlanacaktır. Geliştirme setindeki %100 sonuç algoritmanın genel başarısını göstermez.

**İlk değerlendirmede belirlenen hata:**

| Kelime | Referans | İlk algoritma çıktısı | Hata türü |
|---|---|---|---|
| elektrik | e-lek-trik | e-lekt-rik | Yabancı kökenli, üç ünsüz yan yana (K5) |

**Sürpriz kelimesine ilişkin düzeltme:** İlk CSV referansında `sürpriz` kelimesi `sür-priz` olarak yazılmıştır. TDK kontrolü sonucunda doğru referansın `sürp-riz` olduğu belirlenmiş ve `data/dev_words.csv` dosyasındaki referans düzeltilmiştir. Bu nedenle sürpriz, algoritmanın ilk değerlendirmesindeki bir hata olarak değerlendirilmemektedir.

İlk değerlendirmede belirlenen `elektrik` hatası incelenerek ünsüz + r kümesi kuralı güncellenmiştir. Kural güncellemesinden sonra `bin/evaluate_syllabifier.dart` betiği yeniden çalıştırılmış ve geliştirme setinde **50/50 (%100) doğruluk** elde edilmiştir.

## Bölüm 2: Adaptif Zorluk Sistemi

### 2.1 Amaç

Kullanıcının harf eşleştirme oyunundaki performansına göre zorluk seviyesini kural tabanlı biçimde ayarlamak.

### 2.2 Girdi ve çıktı

- **Girdi:** Harf çifti (ör. b-d) ve kullanıcının cevabının doğru/yanlış bilgisi.
- **Çıktı:** Güncel seviye ve ağırlıklı seçimle önerilen sonraki harf çifti.

### 2.3 Kurallar

- Başlangıç seviyesi 1, en düşük seviye 1, en yüksek seviye 3'tür.
- Üç yanlış cevap üst üste gelirse seviye bir kademe düşürülür.
- Bu prototipte beş doğru cevap üst üste gelirse seviye bir kademe yükseltilir.
- Doğru cevap, üst üste yanlış sayacını sıfırlar; yanlış cevap, üst üste doğru sayacını sıfırlar.
- Seviye değişimi tetiklendiğinde iki seri sayacı da sıfırlanır.
- En alt ve en üst seviyenin dışına çıkılmaz.
- Yanlış yapılan harf çiftinin ağırlığı 1 + hata sayısı olarak hesaplanır. Ağırlığı yüksek olan çiftin seçilme olasılığı artar.
- Hata yoksa bütün harf çiftlerinin ağırlığı eşittir.
- Rastgele seçim için tohum (seed) verilebilir; aynı tohum ve aynı işlem sırası aynı seçim dizisini üretir.

### 2.4 Çalışma akışı

1. Sistem başlangıç seviyesini 1 olarak ayarlar.
2. Kullanıcının cevabı ve ilgili harf çifti sisteme iletilir.
3. Doğru/yanlış seri sayaçları güncellenir.
4. Eşiklerden biri aşılırsa seviye sınırlar içinde güncellenir ve seri sayaçları sıfırlanır.
5. Harf çiftlerinin hata ağırlıkları kullanılarak sonraki soru seçilir.

### 2.5 Örnekler

- Başlangıç: seviye 1, doğru serisi 0, yanlış serisi 0.
- Seviye 2'de üç yanlış: seviye 1'e düşer.
- Seviye 1'de üç yanlış: seviye 1'de kalır.
- Yanlış, yanlış, doğru, yanlış: yanlış serisi 1 olur; seviye değişmez.
- Üst üste beş doğru: seviye bir kademe yükselir.
- Seviye 3'te üst üste beş doğru: seviye 3'te kalır.
- b-d çiftinde hata sayısı yükseldikçe ağırlığı artar.

### 2.6 İstisnalar ve sınırlılıklar

- İlk prototipte harf çiftleri b-d, p-q, m-w olarak tanımlıdır.
- Ağırlıklandırma yalnızca geçmiş yanlış cevap sayısını kullanır; zamanla eski hataları azaltan bir mekanizma henüz yoktur.
- Seviye değişimi yalnızca seviye numarasını etkiler. Her seviyenin gerçek oyun içeriği ve görsel zorluğu mobil uygulama entegrasyonunda ayrıca tanımlanmalıdır.
- Prototip, kullanıcıya klinik veya tanısal değerlendirme sunmaz; yalnızca oyun zorluğunu ayarlar.

### 2.7 Test senaryoları

| ID | Girdi / senaryo | Beklenen çıktı |
|---|---|---|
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

### 2.8 Test sonuçları

Adaptif zorluk sistemi Dart SDK 3.11.5 kullanılarak test edilmiştir. Testler `dart test` komutuyla (`test/adaptive_engine_test.dart`) çalıştırılır. `dart run bin/simulate.dart` betiği aynı senaryoları konsolda adım adım gösterir.

Hazırlanan 10 test senaryosunun tamamı `dart test` komutuyla başarıyla çalıştırılmıştır.

- **A1–A6:** Seviye artırma, azaltma ve sınır kontrolleri.
- **A7–A8:** Hata sayılarına bağlı ağırlıklandırma ve eşit dağılım kontrolleri.
- **A9:** Seviye değişiminde sayaçların sıfırlanması.
- **A10:** Aynı rastgelelik tohumu ile aynı soru dizisinin oluşturulması.

**Genel sonuç:** Adaptif zorluk sistemine ait 10 testin tamamı başarılıdır. Heceleme ve adaptif sistem birlikte değerlendirildiğinde toplam **30/30 test geçmiştir.**

## Sonraki adımlar

- **Final test setleri:** Heceleme için geliştirme verisinden ayrı, elle hecelenmiş 300 kelimelik test seti hazırlanacak ve kelime bazlı doğruluk hata türleriyle raporlanacaktır.
- **Adaptif sistem birim testleri:** Betikle üretilen simüle kullanıcı profilleriyle seviye düşme/yükselme ve sık hatalı çiftin daha sık sorulması doğrulanacaktır.
- **Seviye içerikleri:** Her zorluk seviyesinin oyun içeriği ve görsel zorluğu mobil uygulama entegrasyonunda tanımlanacaktır.
- **Mobil entegrasyon:** Heceleme modülü okuma ekranında kelimeye dokunma ile, adaptif sistem harf eşleştirme oyunuyla Flutter uygulamasına bağlanacaktır.