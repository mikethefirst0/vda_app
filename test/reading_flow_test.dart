import 'dart:async';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/main.dart';
import 'package:vda_app/book.dart';

Uint8List epubOf(String title, String body) {
  final archive = Archive()
    ..addFile(
      ArchiveFile.string(
        'META-INF/container.xml',
        '<container><rootfile full-path="O/data.opf"/></container>',
      ),
    )
    ..addFile(
      ArchiveFile.string(
        'O/data.opf',
        '<package><title>$title</title><manifest><item id="a" href="a.xhtml"/></manifest><spine><itemref idref="a"/></spine></package>',
      ),
    )
    ..addFile(ArchiveFile.string('O/a.xhtml', '<h1>$title</h1><p>$body</p>'));
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

base class _FakeFile extends PlatformFile {
  _FakeFile(this.name, this.bytes, {this.declared})
    : uri = Uri.file('/fake/$name');

  @override
  final String name;
  final Uint8List bytes;
  final int? declared;

  @override
  final Uri uri;

  @override
  Never get xFile => throw UnimplementedError();

  @override
  int? lengthSync() => declared ?? bytes.length;

  @override
  Future<int?> length() async => declared ?? bytes.length;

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
  late FilePickerPlatform originalPicker;

  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    originalPicker = FilePickerPlatform.instance;
  });

  tearDown(() {
    FilePickerPlatform.instance = originalPicker;
  });

  _FakePicker usePicker(PlatformFile? file) {
    final picker = _FakePicker()..next.complete(file);
    FilePickerPlatform.instance = picker;
    return picker;
  }

  Future<void> startBooks(WidgetTester t) async {
    t.view.physicalSize = const Size(400, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
    await t.tap(find.text('Книги'));
    await t.pumpAndSettle();
  }

  Future<void> tapTile(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> waitFor(WidgetTester t, bool Function() done) async {
    for (var i = 0; i < 100 && !done(); i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump();
    }
    await t.pumpAndSettle();
  }

  testWidgets('Ежедневник: разделы, выбор даты и кэшированное чтение', (
    t,
  ) async {
    final now = DateTime.now();
    pref('_hide:Внутренний ребёнок', true);
    v.put('_reading:${dateLabel(now)}', {
      'ВДА': {
        'text': 'Сегодняшний текст',
        'published': '28 декабря',
        'url': 'https://t.me/vesta/1',
      },
    }, history: false);

    await startBooks(t);
    await tapTile(t, find.text('Ежедневники • читать по дате'));

    expect(find.text('Ежедневник'), findsOneWidget);
    expect(find.text('Мои ежедневники'), findsOneWidget);
    expect(find.text('Читать сегодня • ${dateLabel(now)}'), findsOneWidget);
    expect(find.text('Выбрать день'), findsOneWidget);
    expect(
      find.textContaining('редакция перевода не подтверждена'),
      findsOneWidget,
    );
    expect(find.text('Загрузить своё издание EPUB'), findsOneWidget);

    await tapTile(t, find.text('Выбрать день'));
    await t.tap(find.text('ОК'));
    await t.pumpAndSettle();
    expect(find.text('Чтение • ${dateLabel(now)}'), findsOneWidget);
    expect(find.text('ВДА'), findsOneWidget);
    expect(find.textContaining('Сегодняшний текст'), findsOneWidget);

    await t.tap(find.byType(BackButton).last);
    await t.pumpAndSettle();
    await tapTile(t, find.text('Читать сегодня • ${dateLabel(now)}'));
    expect(find.text('Чтение • ${dateLabel(now)}'), findsOneWidget);
  });

  testWidgets(
    'Ежедневник: внешняя ссылка без приложения показывает сообщение',
    (t) async {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        (call) async => false,
      );
      addTearDown(
        () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/url_launcher'),
          null,
        ),
      );
      await startBooks(t);
      await tapTile(t, find.text('Ежедневники • читать по дате'));
      await tapTile(t, find.text('Литература РКО'));
      expect(find.text('Не удалось открыть ссылку'), findsOneWidget);
      await tapTile(t, find.text('Ежедневное чтение ACA • английский'));
      expect(find.text('Не удалось открыть ссылку'), findsOneWidget);
    },
  );

  testWidgets('Загрузка EPUB: отмена, не тот формат и слишком большой файл', (
    t,
  ) async {
    await startBooks(t);
    final epub = find.text('EPUB').first;
    await t.ensureVisible(epub);
    await t.pumpAndSettle();

    usePicker(null);
    await t.tap(epub);
    await t.pumpAndSettle();
    expect(find.text('Выберите EPUB'), findsNothing);
    expect(v.get('book:0'), isNull);

    usePicker(_FakeFile('notes.txt', Uint8List.fromList([1, 2])));
    await t.tap(epub);
    await waitFor(t, () => find.text('Выберите EPUB').evaluate().isNotEmpty);
    expect(find.text('Выберите EPUB'), findsOneWidget);

    usePicker(
      _FakeFile(
        'big.epub',
        Uint8List.fromList([1]),
        declared: maxEpubBytes + 1,
      ),
    );
    await t.tap(epub);
    await waitFor(
      t,
      () => find.text('EPUB больше 12 МБ').evaluate().isNotEmpty,
    );
    expect(find.text('EPUB больше 12 МБ'), findsOneWidget);
  });

  testWidgets('Загрузка EPUB: битый файл и успешное открытие книги', (t) async {
    await startBooks(t);
    final epub = find.text('EPUB').first;
    await t.ensureVisible(epub);
    await t.pumpAndSettle();

    usePicker(_FakeFile('bad.epub', Uint8List.fromList([1, 2, 3])));
    await t.tap(epub);
    await waitFor(
      t,
      () => find
          .text(
            'Не удалось прочитать EPUB. Нужен текстовый файл без DRM до 12 МБ.',
          )
          .evaluate()
          .isNotEmpty,
    );
    expect(
      find.text(
        'Не удалось прочитать EPUB. Нужен текстовый файл без DRM до 12 МБ.',
      ),
      findsOneWidget,
    );
    expect(v.get('book:0'), isNull);

    usePicker(
      _FakeFile('Мой роман.epub', epubOf('Мой роман', 'Первый абзац книги')),
    );
    await t.tap(epub);
    await waitFor(t, () => v.get('book:0') != null);
    expect(v.get('book:0')['chapters'], isNotEmpty);
    expect(find.text('Мой роман'), findsWidgets);
  });

  testWidgets('Загрузка EPUB: замена существующей книги просит подтверждение', (
    t,
  ) async {
    pref('book:0', {
      'id': 'old',
      'chapters': [
        {
          'title': 'Старая',
          'lines': ['Старая', 'Текст'],
        },
      ],
    });
    await startBooks(t);
    usePicker(_FakeFile('new.epub', epubOf('Новая', 'Текст новой')));
    await tapTile(t, find.byTooltip('Действия с книгой').first);
    await tapTile(t, find.text('Заменить EPUB'));
    await waitFor(
      t,
      () => find
          .text('Заменить книгу? Заметки привязаны к прежнему файлу.')
          .evaluate()
          .isNotEmpty,
    );
    await t.tap(find.text('Отмена'));
    await t.pumpAndSettle();
    expect(v.get('book:0')['id'], 'old');
  });
}
