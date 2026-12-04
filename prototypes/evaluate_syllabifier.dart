// Geliştirme setinde heceleme doğruluğunu hesaplar.
//
// Kullanım (depo kökünden):
//   dart run bin/evaluate_syllabifier.dart
//   dart run bin/evaluate_syllabifier.dart data/baska_liste.csv
//
// CSV biçimi: ilk satır başlık (kelime,hece); sonraki satırlar "kelime,ka-lem".
// Beklenen heceler küçük harfle yazılır (algoritma çıktısı küçük harftir).
import 'dart:io';

import '../prototypes/syllabifier.dart';

void main(List<String> args) {
  final yol = args.isNotEmpty ? args[0] : 'data/dev_words.csv';
  final dosya = File(yol);
  if (!dosya.existsSync()) {
    print('Dosya bulunamadı: $yol');
    exit(1);
  }

  final satirlar = dosya
      .readAsLinesSync()
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .skip(1); // başlık satırını atla

  var dogru = 0;
  var toplam = 0;
  final hatalar = <String>[];

  for (final satir in satirlar) {
    final parcalar = satir.split(',');
    final kelime = parcalar[0].trim();
    final beklenen = parcalar[1].trim();
    final bulunan = hecele(kelime).join('-');

    toplam++;
    if (bulunan == beklenen) {
      dogru++;
    } else {
      hatalar.add('$kelime | beklenen: $beklenen | bulunan: $bulunan');
    }
  }

  final oran = toplam == 0 ? 0 : dogru * 100 / toplam;
  print('Toplam kelime: $toplam');
  print('Doğru: $dogru, Yanlış: ${toplam - dogru}');
  print('Kelime bazlı doğruluk: %${oran.toStringAsFixed(1)}');

  if (hatalar.isNotEmpty) {
    print('\nHatalı kelimeler:');
    for (final h in hatalar) {
      print('  $h');
    }
  }
}