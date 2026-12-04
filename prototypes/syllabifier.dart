/// Kural tabanlı Türkçe hece ayırıcı (prototip).
///
/// Temel fikir: Her hecede tek ünlü vardır. İki ünlü arasındaki ünsüzlerin
/// SONUNCUSU yeni heceyi başlatır; arada ünsüz yoksa kesim iki ünlünün arasındadır.
library;

const String _unluler = 'aeıioöuü';

/// Kurala uymayan kelimeler (yabancı kökenli, birleşik). Anahtar küçük harftir.
const Map<String, List<String>> _istisnalar = {
  'kontrol': ['kon', 'trol'],
  'kitapevi': ['ki', 'tap', 'e', 'vi'],
};

/// Türkçe küçük harf dönüşümü.
/// Dart'ın toLowerCase() fonksiyonu I'yı ı'ya, İ'yi i'ye çevirmediği için
/// önce bu iki harf elle dönüştürülür.
String turkceKucukHarf(String s) =>
    s.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();

/// Tek bir kelimeyi hecelerine ayırır. Çıktı küçük harftir.
///
/// - Boş girdi için boş liste döner.
/// - Ünlü içermeyen veya tek heceli girdi (rakam, noktalama, "tren") olduğu gibi döner.
/// - Girdi tek kelime olmalıdır; noktalama önceden temizlenmelidir.
List<String> hecele(String kelime) {
  if (kelime.isEmpty) return [];
  final k = turkceKucukHarf(kelime);

  // Önce istisna listesine bak.
  final istisna = _istisnalar[k];
  if (istisna != null) return istisna;

  // Ünlülerin konumlarını bul.
  final unluKonumlari = <int>[];
  for (var i = 0; i < k.length; i++) {
    if (_unluler.contains(k[i])) unluKonumlari.add(i);
  }
  if (unluKonumlari.length <= 1) return [k];

  // Her ardışık ünlü çifti için kesim noktasını belirle.
  final kesimler = <int>[];
  for (var i = 0; i < unluKonumlari.length - 1; i++) {
    final a = unluKonumlari[i];
    final b = unluKonumlari[i + 1];
    final arada = b - a - 1; // aradaki ünsüz sayısı
    kesimler.add(arada == 0 ? b : b - 1);
  }

  // Kesim noktalarından kelimeyi parçala.
  final heceler = <String>[];
  var bas = 0;
  for (final kesim in kesimler) {
    heceler.add(k.substring(bas, kesim));
    bas = kesim;
  }
  heceler.add(k.substring(bas));
  return heceler;
}