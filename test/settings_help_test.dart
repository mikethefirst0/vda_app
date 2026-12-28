import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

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
  final next = Completer<PlatformFile?>();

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
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    unlockGate = null;
  });

  Future<void> openSettings(WidgetTester t) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Настройки'));
    await t.pumpAndSettle();
  }

  Future<void> scrollTo(WidgetTester t, Finder f) async {
    await t.scrollUntilVisible(
      f,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await t.ensureVisible(f);
    await t.pumpAndSettle();
  }

  Future<void> openAdvanced(WidgetTester t) async {
    final adv = find.byKey(settingsAdvancedKey);
    await scrollTo(t, adv);
    await t.tap(find.text('Для продвинутых пользователей'));
    await t.pumpAndSettle();
  }

  testWidgets('QR-обмен идёт первым, локальная сеть спрятана', (t) async {
    await openSettings(t);
    await scrollTo(t, find.text('Отправить по QR-коду'));
    expect(find.text('Получить по QR-коду'), findsOneWidget);
    expect(find.byKey(settingsQrHelpKey), findsOneWidget);
    expect(find.byKey(settingsLanHelpKey), findsNothing);
    await openAdvanced(t);
    expect(find.byKey(settingsLanHelpKey), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    '«Как это работает?» раскрывает справку о копии и локальной сети',
    (t) async {
      await openSettings(t);

      final backupHelp = find.byKey(settingsBackupHelpKey);
      final backupTitle = find.descendant(
        of: backupHelp,
        matching: find.text('Как это работает?'),
      );
      await scrollTo(t, backupHelp);
      expect(backupTitle, findsOneWidget);
      // Collapsed by default: the detailed explanation is hidden.
      expect(find.textContaining('не короче 12 символов'), findsNothing);
      expect(find.textContaining('ничего не удаляется'), findsNothing);

      await t.tap(backupTitle);
      await t.pumpAndSettle();
      expect(find.textContaining('Это зашифрованный файл'), findsOneWidget);
      expect(find.textContaining('на компьютер или на флешку'), findsOneWidget);
      expect(find.textContaining('не короче 12 символов'), findsOneWidget);
      expect(find.textContaining('показывает один раз'), findsOneWidget);
      expect(find.textContaining('ничего не удаляется'), findsOneWidget);
      expect(find.textContaining('более новая версия'), findsOneWidget);

      await openAdvanced(t);
      final lanHelp = find.byKey(settingsLanHelpKey);
      final lanTitle = find.descendant(
        of: lanHelp,
        matching: find.text('Как это работает?'),
      );
      await scrollTo(t, lanHelp);
      expect(
        find.textContaining('Обмен записями между вашими устройствами'),
        findsOneWidget,
      );
      expect(find.textContaining('47631'), findsNothing);

      await t.tap(lanTitle);
      await t.pumpAndSettle();
      expect(find.textContaining('В интернет и разработчику'), findsOneWidget);
      expect(
        find.textContaining('разрешение на поиск устройств'),
        findsOneWidget,
      );
      expect(
        find.textContaining('не отправляйте его посторонним'),
        findsOneWidget,
      );
      expect(find.textContaining('оставьте поле пустым'), findsOneWidget);
      expect(find.textContaining('обмен EPUB'), findsWidgets);
      expect(find.textContaining('каждые 45 секунд'), findsOneWidget);
      expect(find.textContaining('47631'), findsOneWidget);
      expect(find.textContaining('заново'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('Копия и обмен: прежние элементы управления на месте', (t) async {
    final original = FilePickerPlatform.instance;
    final picker = _FakePicker();
    FilePickerPlatform.instance = picker;
    addTearDown(() => FilePickerPlatform.instance = original);

    await openSettings(t);

    // Backup: a short phrase is rejected and nothing is written.
    final create = find.text('Создать защищённый файл');
    await scrollTo(t, create);
    await t.tap(create);
    await t.pumpAndSettle();
    expect(find.text('Фраза для копии • от 12 символов'), findsOneWidget);
    await t.enterText(find.byType(TextFormField).last, 'short');
    await t.tap(find.text('Готово'));
    await t.pumpAndSettle();
    expect(find.text('Проверьте длину и совпадение'), findsOneWidget);
    expect(v.rows.keys.where((k) => !k.startsWith('_')), isEmpty);

    // Restore by phrase: picking a file asks for the phrase; cancel does nothing.
    picker.next.complete(_FakePlatformFile('opora.vda', utf8.encode('{}')));
    final restore = find.text('Восстановить по фразе');
    await scrollTo(t, restore);
    await t.tap(restore);
    await t.pumpAndSettle();
    expect(find.text('Фраза копии'), findsOneWidget);
    await t.tap(find.text('Отмена'));
    await t.pumpAndSettle();
    expect(find.text('Фраза копии'), findsNothing);
    expect(v.rows.keys.where((k) => !k.startsWith('_')), isEmpty);

    await openAdvanced(t);
    // Local network: helper texts, EPUB switch and IP validation still work.
    final epub = find.widgetWithText(SwitchListTile, 'Разрешаю обмен EPUB');
    await scrollTo(t, epub);
    expect(
      find.text('Один и тот же ключ на обоих устройствах'),
      findsOneWidget,
    );
    expect(t.widget<SwitchListTile>(epub).value, isFalse);
    await t.tap(epub);
    await t.pumpAndSettle();
    expect(t.widget<SwitchListTile>(epub).value, isTrue);

    final ipv4 = find.widgetWithText(TextFormField, 'IPv4 первого устройства');
    await scrollTo(t, ipv4);
    expect(
      find.textContaining('На первом устройстве оставьте пустым'),
      findsOneWidget,
    );
    await t.enterText(ipv4, '8.8.8.8');
    final start = find.widgetWithText(FilledButton, 'Включить обмен');
    await scrollTo(t, start);
    await t.tap(start);
    await t.pumpAndSettle();
    expect(find.text('Проверьте IP, ключ и порт 47631'), findsOneWidget);
    expect(v.pairing, isNull);
    expect(v.server, isNull);
    expect(t.takeException(), isNull);
  });
}
