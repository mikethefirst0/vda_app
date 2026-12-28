import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/main.dart';

void main() {
  group('QrFrame', () {
    test('round-trips and rejects foreign or broken text', () {
      final f = QrFrame('abc', 2, 5, 'salt', Uint8List.fromList([1, 2, 3]));
      final back = QrFrame.parse(f.encode())!;
      expect(back.session, 'abc');
      expect(back.index, 2);
      expect(back.count, 5);
      expect(back.chunk, [1, 2, 3]);
      expect(QrFrame.parse('https://example.com'), isNull);
      expect(QrFrame.parse('VDAQ1|abc|5|5|salt|AQID'), isNull);
      expect(QrFrame.parse('VDAQ1|abc|x|5|salt|AQID'), isNull);
      expect(QrFrame.parse('VDAQ1|abc|0|5|salt|***'), isNull);
      expect(QrFrame.parse(null), isNull);
    });
  });

  group('QrAssembler', () {
    final data = Uint8List.fromList(List.generate(2500, (i) => i % 251));
    final frames = qrFrames(data, 'salt', session: 's1');

    test('splits into chunks and reassembles in any order', () {
      expect(frames.length, (2500 / qrChunkBytes).ceil());
      final a = QrAssembler();
      for (final f in frames.reversed) {
        a.add(f);
        a.add(f); // duplicates are ignored
      }
      expect(a.done, isTrue);
      expect(a.received, frames.length);
      expect(a.bytes(), data);
    });

    test('a new session restarts collection', () {
      final a = QrAssembler()..add(frames.first);
      final other = qrFrames(data, 'salt', session: 's2');
      a.add(other[1]);
      expect(a.session, 's2');
      expect(a.received, 1);
      expect(a.done, isFalse);
    });
  });

  test('seal/open round-trips and rejects a wrong PIN', () async {
    final rows = <String, dynamic>{
      'note:1': {'v': 'Привет', 't': 1, 'u': 'a', 'h': []},
    };
    final sealed = await qrSeal(rows, '123456', 'c2FsdA');
    final frames = qrFrames(sealed, 'c2FsdA');
    final a = QrAssembler();
    frames.forEach(a.add);
    expect(await qrOpen(a.bytes(), '123456', a.salt!), rows);
    await expectLater(qrOpen(a.bytes(), '000000', a.salt!), throwsA(anything));
  });

  test('PIN has six digits', () {
    expect(RegExp(r'^\d{6}$').hasMatch(qrPin()), isTrue);
  });
}
