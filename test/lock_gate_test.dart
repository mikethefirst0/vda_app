import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';
import 'package:vda_app/vault.dart';

base class FakePlatformFile extends PlatformFile {
  FakePlatformFile(this.name, this.bytes) : uri = Uri.file('/fake/$name');

  @override
  final String name;
  final Uint8List bytes;

  @override
  final Uri uri;

  @override
  Never get xFile => throw UnimplementedError();

  @override
  int? lengthSync() => bytes.length;

  @override
  Future<int?> length() async => bytes.length;

  @override
  Future<Uint8List> readAsBytes() async => bytes;

  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(bytes);
}

class FakePicker extends FilePickerPlatform {
  Completer<PlatformFile?> next = Completer<PlatformFile?>();

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus status)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) => next.future;
}

Uint8List docx(String paragraph) {
  final xml =
      '<?xml version="1.0" encoding="UTF-8"?>'
      '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
      '<w:body><w:p><w:r><w:t>$paragraph</w:t></w:r></w:p></w:body></w:document>';
  final archive = Archive()
    ..addFile(ArchiveFile.bytes('word/document.xml', utf8.encode(xml)));
  return Uint8List.fromList(ZipEncoder().encodeBytes(archive));
}

void main() {
  late Map<String, dynamic> lockRow;

  setUpAll(() async {
    final salt = randomKey();
    lockRow = {'salt': salt, 'hash': await password('secret', salt)};
  });

  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    unlockGate = null;
    v.put('_lock', lockRow, history: false);
  });

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
  }

  Future<void> unlock(WidgetTester t) async {
    await t.tap(find.text('Открыть'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField), 'secret');
    await t.tap(find.text('Готово'));
    for (
      var i = 0;
      i < 150 && find.text('Личное пространство').evaluate().isNotEmpty;
      i++
    ) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await t.pump();
    }
    await t.pumpAndSettle();
  }

  Future<void> press(WidgetTester t, String label) async {
    final f = find.text(label);
    await t.scrollUntilVisible(
      f,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets('Импорт DOCX-преамбулы не показывает текст поверх блокировки', (
    t,
  ) async {
    final original = FilePickerPlatform.instance;
    final picker = FakePicker();
    FilePickerPlatform.instance = picker;
    addTearDown(() => FilePickerPlatform.instance = original);

    await start(t);
    expect(find.text('Личное пространство'), findsOneWidget);
    await unlock(t);
    expect(find.text('Личное пространство'), findsNothing);

    await t.tap(find.text('Группы'));
    await t.pumpAndSettle();
    await press(t, 'Добавить свою спикерскую преамбулу');
    await t.tap(find.text('Из файла DOCX или ODT'));
    await t.pump();

    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await t.pumpAndSettle();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(find.text('Личное пространство'), findsOneWidget);

    picker.next.complete(
      FakePlatformFile('private.docx', docx('Тайный текст группы')),
    );
    await t.pumpAndSettle();
    expect(find.text('Личное пространство'), findsOneWidget);
    expect(find.text('Название'), findsNothing);
    expect(find.textContaining('Тайный текст группы'), findsNothing);

    await unlock(t);
    // Parsing runs on a background isolate, so wait for the real async work.
    for (var i = 0; i < 150 && find.text('Название').evaluate().isEmpty; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.pump();
    }
    expect(find.text('Название'), findsOneWidget);
    expect(find.textContaining('Тайный текст группы'), findsWidgets);
  });

  testWidgets('Отчёт об импорте EPUB появляется только после входа', (t) async {
    await start(t);
    expect(find.text('Личное пространство'), findsOneWidget);

    unawaited(
      importEpubFiles([FakePlatformFile('private-notes.pdf', Uint8List(0))]),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Книги не загружены'), findsNothing);

    await unlock(t);
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await t.pumpAndSettle();
    expect(find.text('Книги не загружены'), findsOneWidget);
    await t.tap(find.text('Понятно'));
    await t.pumpAndSettle();
  });
}
