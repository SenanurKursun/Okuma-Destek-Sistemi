import 'package:test/test.dart';
import '../prototypes/syllabifier.dart';

void main() {
  group('Heceleme test senaryoları (H1–H10)', () {
    test('H1 tek hece: at', () => expect(hecele('at'), ['at']));
    test('H2 iki ünlü arası 1 ünsüz: kalem',
        () => expect(hecele('kalem'), ['ka', 'lem']));
    test('H3 iki ünsüz: balta', () => expect(hecele('balta'), ['bal', 'ta']));
    test('H4 üç ünsüz: türkçe', () => expect(hecele('türkçe'), ['türk', 'çe']));
    test('H5 yan yana iki ünlü: saat',
        () => expect(hecele('saat'), ['sa', 'at']));
    test('H6a baştaki ünsüz kümesi: tren',
        () => expect(hecele('tren'), ['tren']));
    test('H6b baştaki ünsüz kümesi: spor',
        () => expect(hecele('spor'), ['spor']));
    test('H7 büyük İ: İstanbul',
        () => expect(hecele('İstanbul'), ['is', 'tan', 'bul']));
    test(
        'H8 uzun kelime: bireyselleştirilmiş',
        () => expect(hecele('bireyselleştirilmiş'),
            ['bi', 'rey', 'sel', 'leş', 'ti', 'ril', 'miş']));
    test('H9 boş metin', () => expect(hecele(''), isEmpty));
    test('H10a rakam dokunmadan döner', () => expect(hecele('123'), ['123']));
    test('H10b noktalama dokunmadan döner', () => expect(hecele('?!'), ['?!']));
  });

  group('Ek senaryolar', () {
    test('büyük I: Isparta',
        () => expect(hecele('Isparta'), ['ıs', 'par', 'ta']));
    test('Batı kökenli (TDK): kontrol',
        () => expect(hecele('kontrol'), ['kont', 'rol']));
    test('istisna: kitapevi',
        () => expect(hecele('kitapevi'), ['ki', 'tap', 'e', 'vi']));
    test('ğ içeren: ağaç', () => expect(hecele('ağaç'), ['a', 'ğaç']));
    test('öğretmen', () => expect(hecele('öğretmen'), ['öğ', 'ret', 'men']));
  });

  group('Ünsüz + r kümesi (K5) ve Batı kökenli kelimeler', () {
    test('Ünsüz + r kümeleri doğru hecelenir', () {
      expect(hecele('sürpriz'), ['sürp', 'riz']);
      expect(hecele('elektrik'), ['e', 'lek', 'trik']);
      expect(hecele('kontrol'), ['kont', 'rol']);
      expect(hecele('yurtlar'), ['yurt', 'lar']);
    });

    test('İki ve dört ünsüzlü kelimeler bozulmaz', () {
      expect(hecele('ekran'), ['ek', 'ran']);
      expect(hecele('metro'), ['met', 'ro']);
      expect(hecele('kibrit'), ['kib', 'rit']);
      expect(hecele('ekstra'), ['eks', 'tra']);
      expect(hecele('ekspres'), ['eks', 'pres']);
    });

    test('TDK Yazım Kılavuzu örnekleri ve tiyatro', () {
      expect(hecele('bandrol'), ['band', 'rol']);
      expect(hecele('portre'), ['port', 're']);
      expect(hecele('program'), ['prog', 'ram']);
      expect(hecele('santral'), ['sant', 'ral']);
      expect(hecele('tundra'), ['tund', 'ra']);
      expect(hecele('volfram'), ['volf', 'ram']);
      expect(hecele('tiyatro'), ['ti', 'yat', 'ro']);
    });
  });
}
