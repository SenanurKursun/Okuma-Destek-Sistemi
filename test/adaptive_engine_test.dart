// Çalıştırma: proje kökünde `dart test`
// Dosya yeri: test/adaptive_engine_test.dart, kaynak: prototypes/adaptive_engine.dart
import 'package:test/test.dart';
import '../prototypes/adaptive_engine.dart';

void main() {
  group('Adaptif zorluk test senaryoları (A1–A10)', () {
    test('A1 başlangıç: seviye 1, sayaçlar 0', () {
      final engine = AdaptiveEngine(seed: 7);
      expect(engine.level, 1);
      expect(engine.consecutiveWrong, 0);
      expect(engine.consecutiveCorrect, 0);
    });

    test('A2 seviye 2de üst üste 3 yanlış seviyeyi 1e düşürür', () {
      final engine = AdaptiveEngine(initialLevel: 2, seed: 7);
      for (var i = 0; i < 3; i++) {
        engine.recordAnswer(pair: 'b-d', isCorrect: false);
      }
      expect(engine.level, 1);
    });

    test('A3 seviye 1in altına düşülmez', () {
      final engine = AdaptiveEngine(seed: 7);
      for (var i = 0; i < 3; i++) {
        engine.recordAnswer(pair: 'b-d', isCorrect: false);
      }
      expect(engine.level, 1);
    });

    test('A4 yanlış, yanlış, doğru, yanlış seviyeyi değiştirmez', () {
      final engine = AdaptiveEngine(initialLevel: 2, seed: 7);
      engine.recordAnswer(pair: 'b-d', isCorrect: false);
      engine.recordAnswer(pair: 'b-d', isCorrect: false);
      engine.recordAnswer(pair: 'b-d', isCorrect: true);
      engine.recordAnswer(pair: 'b-d', isCorrect: false);
      expect(engine.level, 2);
      expect(engine.consecutiveWrong, 1);
    });

    test('A5 üst üste 5 doğru seviyeyi artırır', () {
      final engine = AdaptiveEngine(seed: 7);
      for (var i = 0; i < 5; i++) {
        engine.recordAnswer(pair: 'b-d', isCorrect: true);
      }
      expect(engine.level, 2);
    });

    test('A6 seviye 3ün üzerine çıkılmaz', () {
      final engine = AdaptiveEngine(initialLevel: 3, seed: 7);
      for (var i = 0; i < 5; i++) {
        engine.recordAnswer(pair: 'b-d', isCorrect: true);
      }
      expect(engine.level, 3);
    });

    test('A7 hata yapılan çiftin ağırlığı ve seçilme oranı artar', () {
      final engine = AdaptiveEngine(seed: 19);
      for (var i = 0; i < 20; i++) {
        engine.recordAnswer(pair: 'b-d', isCorrect: false);
      }
      final counts = <String, int>{'b-d': 0, 'p-q': 0, 'm-w': 0};
      for (var i = 0; i < 100; i++) {
        final selected = engine.pickPair();
        counts[selected] = counts[selected]! + 1;
      }
      expect(engine.weightFor('b-d'), greaterThan(engine.weightFor('p-q')));
      // Üç çift eşit dağılsaydı b-d yaklaşık 33 kez seçilirdi.
      expect(counts['b-d']!, greaterThan(33));
    });

    test('A8 hata yokken tüm çiftlerin ağırlığı eşittir (1)', () {
      final engine = AdaptiveEngine(seed: 23);
      for (final pair in engine.pairs) {
        expect(engine.weightFor(pair), 1);
      }
    });

    test('A9 seviye değişiminde seri sayaçları sıfırlanır', () {
      final engine = AdaptiveEngine(initialLevel: 2, seed: 7);
      for (var i = 0; i < 3; i++) {
        engine.recordAnswer(pair: 'b-d', isCorrect: false);
      }
      expect(engine.level, 1);
      expect(engine.consecutiveWrong, 0);
      expect(engine.consecutiveCorrect, 0);
    });

    test('A10 aynı tohum aynı soru dizisini üretir', () {
      final first = AdaptiveEngine(seed: 101);
      final second = AdaptiveEngine(seed: 101);
      final firstSequence = List.generate(30, (_) => first.pickPair());
      final secondSequence = List.generate(30, (_) => second.pickPair());
      expect(firstSequence, secondSequence);
    });
  });
}
