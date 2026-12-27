import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/file_limits.dart';

base class _FakePlatformFile extends PlatformFile {
  _FakePlatformFile(
    this.name, {
    required this.chunks,
    this.declaredLength,
    this.onChunkRead,
  });

  @override
  final String name;

  final List<Uint8List> chunks;
  final int? declaredLength;
  final void Function(int index)? onChunkRead;

  int streamRequests = 0;
  bool lengthCalled = false;
  bool readBytesCalled = false;

  @override
  Uri get uri => Uri.file(name);

  @override
  Never get xFile => throw UnimplementedError('xFile is not used');

  @override
  int? lengthSync() => declaredLength;

  @override
  Future<int?> length() async {
    lengthCalled = true;
    throw StateError('readPickedFile must not call length()');
  }

  @override
  Future<Uint8List> readAsBytes() async {
    readBytesCalled = true;
    throw StateError('readPickedFile must not call readAsBytes()');
  }

  @override
  Stream<Uint8List> readAsByteStream() async* {
    streamRequests++;
    for (var i = 0; i < chunks.length; i++) {
      onChunkRead?.call(i);
      yield chunks[i];
    }
  }
}

Uint8List bytes(int n, [int start = 0]) =>
    Uint8List.fromList([for (var i = 0; i < n; i++) start + i]);

Matcher tooLarge(String message) => throwsA(
  isA<FileTooLargeException>().having((e) => e.message, 'message', message),
);

void main() {
  test(
    'reads chunks within the limit and accepts the exact boundary',
    () async {
      final f = _FakePlatformFile(
        'a.epub',
        chunks: [bytes(1), bytes(2, 1), bytes(3, 3)],
      );
      final out = await readPickedFile(f, maxBytes: 6, tooLargeMessage: 'big');
      expect(out, [0, 1, 2, 3, 4, 5]);
      expect(f.lengthCalled, isFalse);
      expect(f.readBytesCalled, isFalse);
    },
  );

  test(
    'rejects declared length over limit without opening the stream',
    () async {
      final f = _FakePlatformFile(
        'a.epub',
        chunks: [bytes(9)],
        declaredLength: 9,
      );
      await expectLater(
        readPickedFile(f, maxBytes: 8, tooLargeMessage: 'Файл больше'),
        tooLarge('Файл больше'),
      );
      expect(f.streamRequests, 0);
    },
  );

  test('rejects streamed content over limit and stops consuming', () async {
    final read = <int>[];
    final f = _FakePlatformFile(
      'a.epub',
      chunks: [bytes(4), bytes(5), bytes(4)],
      onChunkRead: read.add,
    );
    await expectLater(
      readPickedFile(f, maxBytes: 8, tooLargeMessage: 'big'),
      tooLarge('big'),
    );
    expect(read, [0, 1]);
  });

  test('bounds unknown-length files and returns their bytes', () async {
    final f = _FakePlatformFile(
      'a.odt',
      chunks: [bytes(1), bytes(2, 1), bytes(3, 3)],
    );
    final out = await readPickedFile(f, maxBytes: 10, tooLargeMessage: 'big');
    expect(out.length, 6);
  });

  test('rejects a stream one byte over the limit', () async {
    final f = _FakePlatformFile('a.json', chunks: [bytes(5), bytes(5)]);
    await expectLater(
      readPickedFile(f, maxBytes: 9, tooLargeMessage: 'big'),
      tooLarge('big'),
    );
  });

  test('rejects non-positive maxBytes before reading', () async {
    final f = _FakePlatformFile('a.json', chunks: [bytes(1)]);
    await expectLater(
      readPickedFile(f, maxBytes: 0, tooLargeMessage: 'big'),
      throwsArgumentError,
    );
    expect(f.streamRequests, 0);
  });
}
