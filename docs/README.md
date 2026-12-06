# Proje Dokümantasyonu

| Dosya | İçerik |
| --- | --- |
| [first_stage_prototypes.md](first_stage_prototypes.md) | İlk aşama dokümanı: heceleme algoritması (Bölüm 1) ve adaptif zorluk sistemi (Bölüm 2). Her bölümde amaç, girdi/çıktı, kurallar, akış, örnekler, istisnalar, test senaryoları ve test sonuçları. |
| [adaptive_system_draft.md](adaptive_system_draft.md) | Adaptif zorluk sistemi bölümünün bağımsız taslağı. |
| [test_output.png](test_output.png) | Heceleme testlerinin `dart test` çıktısı. |

## Testleri çalıştırma
Depo kökünde:

```
dart pub get
dart test
dart run bin/simulate.dart
dart run bin/evaluate_syllabifier.dart
```
