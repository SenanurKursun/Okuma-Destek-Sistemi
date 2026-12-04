import '../prototypes/adaptive_engine.dart';

void check(bool condition, String message) {
  if (!condition) {
    throw StateError('TEST BAŞARISIZ: $message');
  }
  print('✓ $message');
}

void main() {
  // A1: Başlangıç durumu
  final initial = AdaptiveEngine(seed: 7);
  check(
    initial.level == 1 &&
        initial.consecutiveWrong == 0 &&
        initial.consecutiveCorrect == 0,
    'A1 - başlangıç seviyesi 1, sayaçlar 0',
  );

  // A2: Seviye 2'de üç üst üste hata
  final down = AdaptiveEngine(initialLevel: 2, seed: 7);
  for (var i = 0; i < 3; i++) {
    down.recordAnswer(pair: 'b-d', isCorrect: false);
  }
  check(down.level == 1, 'A2 - üç üst üste hata seviyeyi 2’den 1’e düşürür');

  // A3: En alt seviyede daha aşağı inmez
  final bottom = AdaptiveEngine(seed: 7);
  for (var i = 0; i < 3; i++) {
    bottom.recordAnswer(pair: 'b-d', isCorrect: false);
  }
  check(bottom.level == 1, 'A3 - seviye 1’in altına düşülmez');

  // A4: Araya doğru cevap girince yanlış serisi sıfırlanır
  final mixed = AdaptiveEngine(initialLevel: 2, seed: 7);
  mixed.recordAnswer(pair: 'b-d', isCorrect: false);
  mixed.recordAnswer(pair: 'b-d', isCorrect: false);
  mixed.recordAnswer(pair: 'b-d', isCorrect: true);
  mixed.recordAnswer(pair: 'b-d', isCorrect: false);
  check(
    mixed.level == 2 && mixed.consecutiveWrong == 1,
    'A4 - yanlış, yanlış, doğru, yanlış seviye değiştirmez',
  );

  // A5: Beş üst üste doğru cevap
  final up = AdaptiveEngine(seed: 7);
  for (var i = 0; i < 5; i++) {
    up.recordAnswer(pair: 'b-d', isCorrect: true);
  }
  check(up.level == 2, 'A5 - beş üst üste doğru seviyeyi artırır');

  // A6: En üst seviyede daha yukarı çıkmaz
  final top = AdaptiveEngine(initialLevel: 3, seed: 7);
  for (var i = 0; i < 5; i++) {
    top.recordAnswer(pair: 'b-d', isCorrect: true);
  }
  check(top.level == 3, 'A6 - seviye 3’ün üzerine çıkılmaz');

  // A7: Hata yapılan çiftin ağırlığı artar
  final weighted = AdaptiveEngine(seed: 19);
  for (var i = 0; i < 20; i++) {
    weighted.recordAnswer(pair: 'b-d', isCorrect: false);
  }
  final counts = <String, int>{'b-d': 0, 'p-q': 0, 'm-w': 0};
  for (var i = 0; i < 100; i++) {
    final selected = weighted.pickPair();
    counts[selected] = counts[selected]! + 1;
  }
  // Yukarıdaki sayaçtan bağımsız olarak ağırlığın arttığını doğrudan da doğrula.
  check(
    weighted.weightFor('b-d') > weighted.weightFor('p-q') &&
        counts['b-d']! > 33,
    'A7 - 100 seçimde b-d oranı artar (gözlenen: ${counts['b-d']}/100)',
  );

  // A8: Hata yokken ağırlıklar eşittir.
  final equal = AdaptiveEngine(seed: 23);
  check(
    equal.pairs.every((pair) => equal.weightFor(pair) == 1),
    'A8 - hata yokken tüm çiftlerin ağırlığı eşittir',
  );

  // A9: Seviye değişiminden sonra seri sayaçları sıfırlanır.
  final reset = AdaptiveEngine(initialLevel: 2, seed: 7);
  for (var i = 0; i < 3; i++) {
    reset.recordAnswer(pair: 'b-d', isCorrect: false);
  }
  check(
    reset.level == 1 &&
        reset.consecutiveWrong == 0 &&
        reset.consecutiveCorrect == 0,
    'A9 - seviye değişiminde seri sayaçları sıfırlanır',
  );

  // A10: Aynı tohum aynı soru dizisini üretir.
  final first = AdaptiveEngine(seed: 101);
  final second = AdaptiveEngine(seed: 101);
  final firstSequence = List.generate(30, (_) => first.pickPair());
  final secondSequence = List.generate(30, (_) => second.pickPair());
  check(
    firstSequence.join(',') == secondSequence.join(','),
    'A10 - aynı Random tohumu aynı soru dizisini üretir',
  );

  print('\\nTüm adaptif sistem kontrolleri tamamlandı.');
}
