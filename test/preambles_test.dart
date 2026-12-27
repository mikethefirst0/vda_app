import 'dart:async';
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

Uint8List zipOf(String path, String xml) {
  final archive = Archive()..addFile(ArchiveFile.bytes(path, utf8.encode(xml)));
  return ZipEncoder().encodeBytes(archive);
}

base class _FakePlatformFile extends PlatformFile {
  _FakePlatformFile(this.name, this.bytes) : uri = Uri.file('/fake/$name');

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

class _FakePicker extends FilePickerPlatform {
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

void main() {
  test('Экспорт своей преамбулы: текст и безопасное имя файла', () {
    expect(
      preambleExportText({'title': ' Наша группа ', 'text': 'Первый\nВторой'}),
      'Наша группа\n\nПервый\n\nВторой\n',
    );
    expect(
      preambleFileName('Группа: «Весна»/2026?'),
      'Группа «Весна» 2026.txt',
    );
    expect(preambleFileName('  '), 'Преамбула.txt');
  });
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  test('DOCX: абзацы, переносы, табы и служебные поля', () {
    const xml = '''<?xml version="1.0" encoding="UTF-8"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:body>
    <w:p>
      <w:r><w:t>Добро пожаловать</w:t></w:r>
      <w:r><w:t xml:space="preserve"> на собрание</w:t></w:r>
    </w:p>
    <w:p><w:r><w:t>Первое</w:t><w:tab/><w:t>второе</w:t></w:r></w:p>
    <w:p>
      <w:r><w:instrText>HYPERLINK</w:instrText></w:r>
      <w:r><w:t>Третий абзац</w:t></w:r>
    </w:p>
    <w:p></w:p>
  </w:body>
</w:document>''';
    expect(parsePreambleDocument('docx', zipOf('word/document.xml', xml)), [
      'Добро пожаловать на собрание',
      'Первое второе',
      'Третий абзац',
    ]);
  });

  test('ODT: заголовки, пробелы, переносы и комментарии', () {
    const xml = '''<?xml version="1.0" encoding="UTF-8"?>
<office:document-content
  xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0"
  xmlns:text="urn:oasis:names:tc:opendocument:xmlns:text:1.0">
  <office:body><office:text>
    <text:h text:outline-level="1">Преамбула</text:h>
    <text:p>Первый<text:s text:c="2"/>абзац</text:p>
    <text:p>Второй<text:line-break/>абзац</text:p>
    <text:p>Третий<office:annotation><text:p>Комментарий</text:p></office:annotation></text:p>
  </office:text></office:body>
</office:document-content>''';
    expect(parsePreambleDocument('odt', zipOf('content.xml', xml)), [
      'Преамбула',
      'Первый абзац',
      'Второй абзац',
      'Третий',
    ]);
  });

  test('Документ без нужного раздела и битый архив отклоняются', () {
    expect(
      () => parsePreambleDocument('docx', zipOf('content.xml', '<a/>')),
      throwsFormatException,
    );
    expect(
      () => parsePreambleDocument('docx', Uint8List.fromList([1, 2, 3])),
      throwsFormatException,
    );
    expect(preambleLines('  Первая  строка \r\n\r\nВторая\tстрока '), [
      'Первая строка',
      'Вторая строка',
    ]);
  });

  test('Преамбулы входят в цитаты и хранятся в журнале', () {
    final id = preambleId('123');
    v.put(id, {
      'title': 'Преамбула группы',
      'text': 'Первый абзац\nВторой абзац',
      'speaker': true,
      'source': 'odt',
    });
    expect(preambleIds(speaker: true), [id]);
    expect(preambleIds(speaker: false), isEmpty);
    expect(quoteSource('preamble-speaker'), 'Преамбулы');
    expect(quoteSource('preamble-123'), 'Преамбулы');
    expect(preambleSourceLabel(v.get(id)['source']), 'из ODT');
  });

  testWidgets('Преамбулы: встроенная спикерская, импорт из буфера и удаление', (
    t,
  ) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.getData') {
          return <String, dynamic>{'text': 'Первая строка\nВторая строка'};
        }
        return null;
      },
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await t.pumpWidget(const App());
    await t.pumpAndSettle();

    Future<void> press(String label) async {
      final f = find.text(label).first;
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    Future<void> scrollTo(Finder f) async {
      await t.scrollUntilVisible(
        f,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
    }

    await press('Группы');
    await scrollTo(find.text('Преамбула спикерского собрания'));
    await press('Преамбула спикерского собрания');
    expect(
      find.textContaining(
        'Добро пожаловать на спикерское собрание',
        findRichText: true,
      ),
      findsWidgets,
    );
    await t.pageBack();
    await t.pumpAndSettle();

    await scrollTo(find.text('Добавить свою спикерскую преамбулу'));
    await press('Добавить свою спикерскую преамбулу');
    expect(find.text('Из файла DOCX или ODT'), findsOneWidget);
    await press('Из буфера обмена');
    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));
    await t.enterText(fields.at(0), 'Наша спикерская');
    await press('Сохранить');

    final id = v.ids('preamble:').single;
    final saved = v.get(id);
    expect(saved['title'], 'Наша спикерская');
    expect(saved['speaker'], true);
    expect(saved['source'], 'clipboard');
    expect(saved['text'], 'Первая строка\nВторая строка');

    await scrollTo(find.text('Наша спикерская'));
    await press('Наша спикерская');
    expect(
      find.textContaining('Первая строка', findRichText: true),
      findsWidgets,
    );
    await press('Изменить');
    final editFields = find.byType(TextField);
    expect(editFields, findsNWidgets(2));
    expect(
      t.widget<TextField>(editFields.at(0)).controller!.text,
      'Наша спикерская',
    );
    expect(
      t.widget<TextField>(editFields.at(1)).controller!.text,
      'Первая строка\nВторая строка',
    );
    await t.enterText(editFields.at(1), 'Обновлённый текст');
    await press('Сохранить');
    expect(
      find.textContaining('Обновлённый текст', findRichText: true),
      findsWidgets,
    );
    final updated = v.get(id);
    expect(updated['title'], 'Наша спикерская');
    expect(updated['source'], 'clipboard');
    expect(updated['text'], 'Обновлённый текст');
    expect(updated['speaker'], true);

    await press('Удалить');
    await press('Да');
    expect(v.ids('preamble:'), isEmpty);
    expect(find.text('Наша спикерская'), findsNothing);
  });

  test('Фоновый разбор DOCX сохраняет строки и сообщения об ошибках', () async {
    const xml = '''<?xml version="1.0" encoding="UTF-8"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:body><w:p><w:r><w:t>Фоновый абзац</w:t></w:r></w:p></w:body>
</w:document>''';
    expect(
      await parsePreambleDocumentInBackground(
        'docx',
        zipOf('word/document.xml', xml),
      ),
      ['Фоновый абзац'],
    );
    await expectLater(
      parsePreambleDocumentInBackground('docx', zipOf('content.xml', '<a/>')),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          'Не удалось открыть документ',
        ),
      ),
    );
  });

  testWidgets('Импорт DOCX: загрузка, ошибка с повтором и редактор', (t) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);

    final originalPicker = FilePickerPlatform.instance;
    final picker = _FakePicker();
    FilePickerPlatform.instance = picker;
    addTearDown(() => FilePickerPlatform.instance = originalPicker);

    final originalParser = preambleDocumentParser;
    addTearDown(() => preambleDocumentParser = originalParser);
    final parses = <Completer<List<String>>>[];
    preambleDocumentParser = (ext, bytes) {
      final gate = Completer<List<String>>();
      parses.add(gate);
      return gate.future;
    };

    const xml = '''<?xml version="1.0" encoding="UTF-8"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:body><w:p><w:r><w:t>Первый абзац</w:t></w:r></w:p></w:body>
</w:document>''';
    final file = _FakePlatformFile(
      'group.docx',
      zipOf('word/document.xml', xml),
    );

    await t.pumpWidget(const App());
    await t.pumpAndSettle();

    Future<void> press(String label) async {
      final f = find.text(label).first;
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    Future<void> scrollTo(Finder f) async {
      await t.scrollUntilVisible(
        f,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
    }

    ListTile sourceTile(String label) => t.widget<ListTile>(
      find.ancestor(of: find.text(label), matching: find.byType(ListTile)),
    );

    await press('Группы');
    await scrollTo(find.text('Добавить свою спикерскую преамбулу'));
    await press('Добавить свою спикерскую преамбулу');
    expect(find.text('Из файла DOCX или ODT'), findsOneWidget);

    // Cancel: the busy state clears, no error, tiles are available again.
    await t.tap(find.text('Из файла DOCX или ODT'));
    await t.pump();
    expect(find.text('Читаю документ…'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(sourceTile('Из файла DOCX или ODT').enabled, isFalse);
    picker.next.complete(null);
    await t.pumpAndSettle();
    expect(find.text('Читаю документ…'), findsNothing);
    expect(find.text('Повторить'), findsNothing);
    expect(sourceTile('Из файла DOCX или ODT').enabled, isTrue);

    // A picked file keeps the page responsive and shows progress.
    picker.next = Completer<PlatformFile?>();
    await t.tap(find.text('Из файла DOCX или ODT'));
    await t.pump();
    picker.next.complete(file);
    await t.pump();
    expect(parses, hasLength(1));
    expect(find.text('Читаю документ…'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(sourceTile('Из файла DOCX или ODT').enabled, isFalse);
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));

    // Failure: inline message with a retry button, tiles enabled again.
    parses.last.completeError(const FormatException('Файл больше 5 МБ'));
    await t.pumpAndSettle();
    expect(find.text('Файл больше 5 МБ'), findsOneWidget);
    expect(find.text('Повторить'), findsOneWidget);
    expect(find.text('Читаю документ…'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(sourceTile('Из файла DOCX или ODT').enabled, isTrue);
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));

    // Retry picks the file again and opens the editor on success.
    picker.next = Completer<PlatformFile?>()..complete(file);
    await t.tap(find.text('Повторить'));
    await t.pump();
    expect(parses, hasLength(2));
    expect(find.text('Файл больше 5 МБ'), findsNothing);
    expect(find.text('Читаю документ…'), findsOneWidget);
    parses.last.complete(['Первый абзац', 'Второй абзац']);
    await t.pumpAndSettle();
    expect(find.text('Название'), findsOneWidget);
    final fields = find.byType(TextField);
    expect(t.widget<TextField>(fields.at(0)).controller!.text, 'group');
    expect(
      t.widget<TextField>(fields.at(1)).controller!.text,
      'Первый абзац\nВторой абзац',
    );
  });
}
