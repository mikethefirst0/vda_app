import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/vault.dart';

class Memory extends Vault {
  @override
  void save() => notifyListeners();
}

void main() {
  test('Обмен: больше 64 МБ даёт понятную ошибку', () async {
    final v = Memory();
    final big = Stream<List<int>>.fromIterable(
      List.generate(70, (_) => List.filled(1000000, 32)),
    );
    expect(() => v.read(big), throwsA(isA<TooLarge>()));
  });

  test('Обмен: принимаются только частные адреса', () {
    for (final ok in ['10.0.0.2', '192.168.1.5', '172.16.0.1', '172.31.9.9']) {
      expect(privateIp.hasMatch(ok), isTrue, reason: ok);
    }
    for (final bad in ['8.8.8.8', '172.32.0.1', '100.64.0.1', '']) {
      expect(privateIp.hasMatch(bad), isFalse, reason: bad);
    }
  });

  test('История: быстрые правки одной записи дают одну версию', () {
    final v = Memory()..put('a', 1);
    final old = v.rows['a']['t'] as int;
    v.rows['a']['t'] = old - const Duration(minutes: 5).inMicroseconds;
    v.put('a', 2);
    expect(v.rows['a']['h'].length, 1);
    v.put('a', 3);
    v.put('a', 4);
    expect(v.get('a'), 4);
    expect(v.rows['a']['h'].length, 1);
    expect(v.rows['a']['h'].first['v'], 1);
  });
}
