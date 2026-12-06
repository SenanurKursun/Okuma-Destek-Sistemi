
import 'dart:math';

class AdaptiveEngine {
  int level;
  int consecutiveWrong = 0;
  int consecutiveCorrect = 0;

  final Random _random;
  final List<String> pairs = ['b-d', 'p-q', 'm-w'];

  final Map<String, int> _errorCounts = {
    'b-d': 0,
    'p-q': 0,
    'm-w': 0,
  };

  AdaptiveEngine({
    int initialLevel = 1,
    int? seed,
  })  : level = initialLevel,
        _random = Random(seed);

  void recordAnswer({
    required String pair,
    required bool isCorrect,
  }) {
    if (!pairs.contains(pair)) {
      throw ArgumentError('Geçersiz harf çifti: $pair');
    }

    if (isCorrect) {
      consecutiveCorrect++;
      consecutiveWrong = 0;

      if (consecutiveCorrect >= 5 && level < 3) {
        level++;
        _resetStreaks();
      }
    } else {
      consecutiveWrong++;
      consecutiveCorrect = 0;
      _errorCounts[pair] = _errorCounts[pair]! + 1;

      if (consecutiveWrong >= 3 && level > 1) {
        level--;
        _resetStreaks();
      }
    }
  }

  int weightFor(String pair) {
    if (!_errorCounts.containsKey(pair)) {
      throw ArgumentError('Geçersiz harf çifti: $pair');
    }

    return 1 + _errorCounts[pair]!;
  }

  String pickPair() {
    final totalWeight = pairs.fold<int>(
      0,
      (sum, pair) => sum + weightFor(pair),
    );

    var randomValue = _random.nextInt(totalWeight);

    for (final pair in pairs) {
      randomValue -= weightFor(pair);

      if (randomValue < 0) {
        return pair;
      }
    }

    return pairs.last;
  }

  void _resetStreaks() {
    consecutiveWrong = 0;
    consecutiveCorrect = 0;
  }
}
