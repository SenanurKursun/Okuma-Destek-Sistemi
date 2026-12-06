/// Kural tabanlı Türkçe hece ayırıcı (prototip).
///
/// Temel fikir: Her hecede tek ünlü vardır.
/// İki ünlü arasındaki ünsüzlerin sayısına göre kesim yapılır.
library;

const String _unluler = 'aeıioöuü';

/// Kurala uymayan kelimeler (birleşik kelimeler).
/// Anahtar küçük harftir.
const Map<String, List<String>> _istisnalar = {
  'kitapevi': ['ki', 'tap', 'e', 'vi'],
};

/// Türkçe küçük harf dönüşümü.
/// Dart'ın toLowerCase() fonksiyonu I'yı ı'ya,
/// İ'yi i'ye çevirmediği için önce elle dönüştürülür.
String turkceKucukHarf(String s) =>
    s.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();

/// Tek bir kelimeyi hecelerine ayırır. Çıktı küçük harftir.
///
/// - Boş girdi için boş liste döner.
/// - Ünlü içermeyen veya tek heceli girdi olduğu gibi döner.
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
    if (_unluler.contains(k[i])) {
      unluKonumlari.add(i);
    }
  }

  if (unluKonumlari.length <= 1) return [k];

  // Ünsüz + r kümeleri.
  const String rKumesi = 'ptkbdgf';

  // Kümeden önce gelen ve kümenin birlikte taşınmasını engelleyen ünsüzler.
  const String sonorUnsuzler = 'nrlm';

  // Her ardışık ünlü çifti için kesim noktasını belirle.
  final kesimler = <int>[];

  for (var i = 0; i < unluKonumlari.length - 1; i++) {
    final a = unluKonumlari[i];
    final b = unluKonumlari[i + 1];
    final arada = b - a - 1;

    if (arada == 0) {
      // İki ünlü yan yana ise aralarından kes.
      kesimler.add(b);
    } else if (arada >= 3 &&
        rKumesi.contains(k[b - 2]) &&
        k[b - 1] == 'r' &&
        !sonorUnsuzler.contains(k[b - 3])) {
      // Kümeden önceki ünsüz n, r, l veya m ise
      // ünsüz + r kümesi birlikte sonraki heceye taşınmaz.
      kesimler.add(b - 2);
    } else {
      // Diğer durumlarda son ünsüz sonraki heceye geçer.
      kesimler.add(b - 1);
    }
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
