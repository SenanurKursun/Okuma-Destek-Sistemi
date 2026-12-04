import 'dart:math';

/// Disleksi destek uygulaması için kural tabanlı adaptif zorluk motoru.
///
/// Kullanım:
/// final engine = AdaptiveEngine(seed: 42);
/// engine.recordAnswer(pair: 'b-d', isCorrect: false);
/// final nextPair = engine.pickPair();
class AdaptiveEngine {
  AdaptiveEngine({
    this.initialLevel = 1,
    this.minLevel = 1,
    this.maxLevel = 3,
    this.wrongLimit = 3,
    this.correctLimit = 5,
    List<String> pairs = const ['b-d', 'p-q', 'm-w'],
    int? seed,
  })  : _pairs = List<String>.unmodifiable(pairs),
        _random = Random(seed),
        level = initialLevel {
    if (pairs.isEmpty) {
      throw ArgumentError('En az bir harf çifti tanımlanmalıdır.');
    }
    if (minLevel > initialLevel || initialLevel > maxLevel) {
      throw ArgumentError('Başlangıç seviyesi minLevel ve maxLevel arasında olmalıdır.');
    }
    if (wrongLimit < 1 || correctLimit < 1) {
      throw ArgumentError('Cevap eşikleri en az 1 olmalıdır.');
    }
    for (final pair in _pairs) {
      _errorCounts[pair] = 0;
    }
  }

  final int initialLevel;
  final int minLevel;
  final int maxLevel;
  final int wrongLimit;
  final int correctLimit;

  final List<String> _pairs;
  final Random _random;
  final Map<String, int> _errorCounts = {};

  int level;
  int consecutiveWrong = 0;
  int consecutiveCorrect = 0;

  List<String> get pairs => List.unmodifiable(_pairs);

  Map<String, int> get errorCounts => Map.unmodifiable(_errorCounts);

  /// Bir cevabı kaydeder ve gerekiyorsa seviyeyi günceller.
  void recordAnswer({
    required String pair,
    required bool isCorrect,
  }) {
    if (!_errorCounts.containsKey(pair)) {
      throw ArgumentError('Tanımlanmamış harf çifti: $pair');
    }

    if (isCorrect) {
      consecutiveCorrect++;
      consecutiveWrong = 0;
    } else {
      consecutiveWrong++;
      consecutiveCorrect = 0;
      _errorCounts[pair] = _errorCounts[pair]! + 1;
    }

    if (consecutiveWrong >= wrongLimit) {
      if (level > minLevel) {
        level--;
      }
      _resetStreaks();
    } else if (consecutiveCorrect >= correctLimit) {
      if (level < maxLevel) {
        level++;
      }
      _resetStreaks();
    }
  }

  /// Hata sayısı arttıkça ilgili çiftin seçilme ağırlığı artar.
  /// Hata yoksa tüm çiftlerin ağırlığı 1'dir.
  int weightFor(String pair) {
    final errors = _errorCounts[pair];
    if (errors == null) {
      throw ArgumentError('Tanımlanmamış harf çifti: $pair');
    }
    return 1 + errors;
  }

  /// Ağırlıklı rastgele seçimle bir sonraki harf çiftini döndürür.
  String pickPair() {
    final weights = _pairs.map(weightFor).toList();
    final totalWeight = weights.fold<int>(0, (sum, weight) => sum + weight);
    var ticket = _random.nextInt(totalWeight);

    for (var i = 0; i < _pairs.length; i++) {
      if (ticket < weights[i]) {
        return _pairs[i];
      }
      ticket -= weights[i];
    }

    // Matematiksel olarak bu satıra ulaşılmaz; güvenli geri dönüş.
    return _pairs.last;
  }

  void _resetStreaks() {
    consecutiveWrong = 0;
    consecutiveCorrect = 0;
  }
}
