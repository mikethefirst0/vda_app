import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as fs;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';
import 'package:vda_app/vault.dart';

void _setSystemLocale(List<Locale> locales) {
  final d = TestWidgetsFlutterBinding.instance.platformDispatcher;
  d.localeTestValue = locales.first;
  d.localesTestValue = locales;
}

/// Scripted stand-in for the `opora/biometrics` channel.
class _FakeBio {
  bool available = true;
  List<String> replies = ['ok'];
  final List<String> calls = [];

  int get prompts => calls.where((c) => c == 'authenticate').length;

  Future<Object?> handle(MethodCall call) async {
    calls.add(call.method);
    if (call.method == 'available') {
      return available;
    }
    if (call.method == 'authenticate') {
      return replies.length > 1 ? replies.removeAt(0) : replies.first;
    }
    return null;
  }
}

class _MemorySecure extends fs.FlutterSecureStorage {
  _MemorySecure(this.values);

  final Map<String, String> values;
  Completer<void>? gate;

  @override
  Future<String?> read({
    required String key,
    fs.AppleOptions? iOptions,
    fs.AndroidOptions? aOptions,
    fs.LinuxOptions? lOptions,
    fs.WebOptions? webOptions,
    fs.AppleOptions? mOptions,
    fs.WindowsOptions? wOptions,
  }) async => values[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    fs.AppleOptions? iOptions,
    fs.AndroidOptions? aOptions,
    fs.LinuxOptions? lOptions,
    fs.WebOptions? webOptions,
    fs.AppleOptions? mOptions,
    fs.WindowsOptions? wOptions,
  }) async {
    final waiting = gate;
    if (waiting != null) {
      await waiting.future;
    }
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }
}

class _FailingPicker extends FilePickerPlatform {
  int calls = 0;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    calls++;
    throw Exception('disk full');
  }
}

base class _FakeDoc extends PlatformFile {
  _FakeDoc(this.name, this.bytes) : uri = Uri.file('/fake/$name');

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

class _PickPicker extends FilePickerPlatform {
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
  TestWidgetsFlutterBinding.ensureInitialized();

  late Map<String, dynamic> lockRow;

  setUpAll(() async {
    final salt = randomKey();
    lockRow = {'salt': salt, 'hash': await password('secret', salt)};
  });

  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    unlockGate = null;
    welcomeEnabled = false;
    _setSystemLocale(const [Locale('ru')]);
  });

  tearDown(() {
    _setSystemLocale(const [Locale('ru')]);
    welcomeEnabled = false;
    unlockGate = null;
  });

  Future<void> shell(
    WidgetTester t, {
    Size size = const Size(420, 1800),
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        scaffoldMessengerKey: msg,
        theme: appTheme(Brightness.light),
        home: const Scaffold(),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> press(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> back(WidgetTester t) async {
    await t.tap(find.byType(BackButton).last);
    await t.pumpAndSettle();
  }

  void noRu(Iterable<String> words) {
    for (final ru in words) {
      expect(find.text(ru), findsNothing, reason: ru);
    }
  }

  Future<void> waitFor(WidgetTester t, Finder target) async {
    for (var i = 0; i < 150 && target.evaluate().isEmpty; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump(const Duration(milliseconds: 20));
    }
  }

  Future<void> pumpEveningCard(WidgetTester t) async {
    t.view.physicalSize = const Size(420, 1200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        scaffoldMessengerKey: msg,
        theme: appTheme(Brightness.light),
        home: Scaffold(
          body: ListenableBuilder(
            listenable: v,
            builder: (_, _) => const SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(14),
                child: EveningSummary(),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> pumpStep(WidgetTester t, VoidCallback onOpen) async {
    t.view.physicalSize = const Size(420, 1200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        navigatorKey: nav,
        scaffoldMessengerKey: msg,
        theme: appTheme(Brightness.light),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: StepTodayCard(onOpen: onOpen),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  group('English chrome helpers', () {
    test('evening, backup and wipe helpers follow the UI language', () {
      v.put('_locale', 'en', history: false);
      expect(homeBlockLabel('evening'), 'Day summary');
      expect(homeBlockLabel('step'), 'Current step work');
      expect(
        eveningDayLabel(DateTime(2025, 12, 19), DateTime(2026, 1, 2)),
        '19 December 2025',
      );
      expect(
        eveningDayLabel(DateTime(2026, 1, 1), DateTime(2026, 1, 2)),
        '1 January',
      );

      final now = DateTime(2026, 12, 28, 1, 5);
      expect(backupStatusLabel(now), 'No backup has been saved yet');
      markBackupSaved(DateTime(2026, 12, 28, 0, 7));
      expect(backupStatusLabel(now), 'Last backup: today, 00:07');
      markBackupSaved(DateTime(2026, 12, 27, 23, 59));
      expect(backupStatusLabel(now), 'Last backup: yesterday, 23:59');
      markBackupSaved(DateTime(2026, 12, 20, 9, 5));
      expect(backupStatusLabel(now), 'Last backup: 20 December, 09:05');
      markBackupSaved(DateTime(2025, 12, 30, 23, 5));
      expect(
        backupStatusLabel(DateTime(2026, 1, 2, 10)),
        'Last backup: 30 December 2025, 23:05',
      );

      for (final ok in ['erase', ' Erase ', 'ERASE', 'СТЕРЕТЬ']) {
        expect(wipeConfirmMatches(ok), isTrue, reason: ok);
      }
      expect(wipeConfirmMatches('delete'), isFalse);
      expect(L.wipeConfirmWord, 'ERASE');
      expect(L.wrongPassword, 'Wrong password');
      expect(L.preBusyPreparing, 'Preparing the text…');
      expect(L.preBusyPreparingText, 'Getting the text ready…');

      v.put('_locale', 'ru', history: false);
      expect(L.wipeConfirmWord, 'СТЕРЕТЬ');
      expect(homeBlockLabel('evening'), 'Итог дня');
      expect(
        eveningDayLabel(DateTime(2025, 12, 19), DateTime(2026, 1, 2)),
        '19 декабря 2025',
      );
      markBackupSaved(DateTime(2026, 12, 28, 0, 7));
      expect(backupStatusLabel(now), 'Последняя копия: сегодня, 00:07');
      expect(wipeConfirmMatches('Стереть'), isTrue);
      expect(wipeConfirmMatches('ERASE'), isFalse);
    });
  });

  group('English evening summary', () {
    testWidgets('card, hide action and no Russian chrome', (t) async {
      v.put('_locale', 'en', history: false);
      pref('_evening_hour', 0);
      final now = DateTime.now();
      v.put('check:${now.microsecondsSinceEpoch}', {
        'Мои чувства': 'Tired',
        '_topics': ['Work'],
      });
      v.put('favorite:a', {'preview': 'I am enough'});
      await pumpEveningCard(t);

      for (final s in [
        'Day summary',
        'You noted: Tired.',
        'Tags: Work',
        '“I am enough”',
        'What helped today?',
        'Hide until tomorrow',
      ]) {
        expect(find.text(s), findsWidgets, reason: s);
      }
      noRu([
        'Итог дня',
        'Вы отметили: Tired.',
        'Метки: Work',
        '«I am enough»',
        'Что сегодня помогло?',
        'Скрыть до завтра',
      ]);

      await press(t, find.text('Hide until tomorrow'));
      expect(v.get('_evening_seen'), dayNumber(DateTime.now()));
      expect(find.text('Day summary'), findsNothing);
    });

    testWidgets('empty day and empty past summaries are English', (t) async {
      v.put('_locale', 'en', history: false);
      pref('_evening_hour', 0);
      await pumpEveningCard(t);
      expect(find.text('Day summary'), findsOneWidget);
      expect(find.text("No entries today — that's okay too."), findsOneWidget);
      expect(find.text('You noted:'), findsNothing);
      noRu([
        'Итог дня',
        'Сегодня без записей — это тоже нормально.',
        'Что сегодня помогло?',
      ]);

      await shell(t);
      eveningHistoryPage();
      await t.pumpAndSettle();
      expect(find.text('Past summaries'), findsOneWidget);
      expect(find.text('Nothing here yet'), findsOneWidget);
      expect(
        find.text(
          'Summaries of past days will appear here once those days have entries.',
        ),
        findsOneWidget,
      );
      noRu([
        'Прошлые итоги',
        'Пока пусто',
        'Здесь появятся итоги прошлых дней, когда в них будут записи.',
      ]);
    });

    testWidgets('settings page, history link and settings tile are English', (
      t,
    ) async {
      v.put('_locale', 'en', history: false);
      pref('_evening_hour', 19);
      final now = DateTime.now();
      final yesterday = DateTime(now.year, now.month, now.day - 1, 12);
      final before = DateTime(now.year, now.month, now.day - 2, 12);
      v.put('check:${yesterday.microsecondsSinceEpoch}', {
        'Мои чувства': 'Calm',
        '_topics': ['Work'],
      });
      v.put('tool:thanks:${before.microsecondsSinceEpoch}', {
        'Что хорошего я заметил': 'Silence',
      });
      v.put('check:${now.microsecondsSinceEpoch}', {'Мои чувства': 'Joy'});

      await shell(t);
      settings();
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Day summary'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      expect(find.text('Turned off on home'), findsOneWidget);
      noRu(['Итог дня', 'На главной выключен']);

      await press(t, find.text('Day summary'));
      for (final s in [
        'Day summary',
        'When to show',
        'Show on home',
        'The card is currently turned off on home. Turn on the switch above '
            'and it will appear after the chosen hour.',
        'Now: after 19:00. This setting applies to this device only.',
        'Past summaries',
        'Set a reminder',
      ]) {
        expect(find.text(s), findsWidgets, reason: s);
      }
      noRu([
        'Когда показывать',
        'Показывать на главной',
        'Прошлые итоги',
        'Настроить напоминание',
        'Сейчас: после 19:00. Настройка действует только на этом устройстве.',
      ]);

      await t.tap(
        find.descendant(
          of: find.byKey(const ValueKey('evening-home')),
          matching: find.byType(Switch),
        ),
      );
      await t.pumpAndSettle();
      expect(eveningOnHome(), isTrue);
      expect(
        find.text(
          'The card appears on home after the chosen hour until you hide it. '
          'It is not shown during the day.',
        ),
        findsOneWidget,
      );
      await t.tap(find.text('21:00'));
      await t.pumpAndSettle();
      expect(v.get('_evening_hour'), 21);
      expect(
        find.text(
          'Now: after 21:00. This setting applies to this device only.',
        ),
        findsOneWidget,
      );

      await press(t, find.text('Past summaries'));
      expect(find.text('Past summaries'), findsOneWidget);
      expect(
        find.text(
          'Summaries are built from your entries for the day. You can reread '
          'them at any time.',
        ),
        findsOneWidget,
      );
      expect(find.text(dateText(yesterday)), findsOneWidget);
      expect(find.text(dateText(before)), findsOneWidget);
      expect(find.text(dateText(now)), findsNothing);
      expect(find.text('You noted: Calm.'), findsOneWidget);
      expect(find.text('Tags: Work'), findsOneWidget);
      expect(find.text('You made time for yourself that day.'), findsOneWidget);
      expect(find.textContaining('Joy'), findsNothing);
      expect(find.text('What helped today?'), findsNothing);
      noRu([
        'Вы отметили: Calm.',
        'Метки: Work',
        'В этот день вы нашли время для себя.',
        'Итоги собираются из ваших записей за день.',
      ]);

      await back(t);
      await back(t);
      expect(find.text('On home after 21:00'), findsOneWidget);
      noRu(['На главной после 21:00']);
    });
  });

  group('English home builder and step card', () {
    testWidgets('home builder rows for evening and step are English', (
      t,
    ) async {
      v.put('_locale', 'en', history: false);
      await shell(t);
      homeBuilder();
      await t.pumpAndSettle();

      for (final s in [
        'Home screen',
        'Turn on the blocks you need. Drag the handle on the right to change '
            'their order. This applies to this device only.',
        'Reset to default',
      ]) {
        expect(find.text(s), findsWidgets, reason: s);
      }
      final evening = find.byKey(const ValueKey('home-evening'));
      await t.scrollUntilVisible(
        evening,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      expect(find.text('Day summary'), findsOneWidget);
      expect(find.text('After 19:00 • change time'), findsOneWidget);
      final step = find.byKey(const ValueKey('home-step'));
      await t.scrollUntilVisible(
        step,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      expect(find.text('Current step work'), findsOneWidget);
      expect(
        find.text('The next step question with a one-tap answer'),
        findsOneWidget,
      );
      noRu([
        'Главный экран',
        'Вернуть как было',
        'Итог дня',
        'После 19:00 • изменить время',
        'Текущая работа по шагу',
        'Следующий вопрос шага и ответ в одно касание',
      ]);
    });

    testWidgets('step-of-the-day card states are English', (t) async {
      v.put('_locale', 'en', history: false);
      pref('_track', 'yellow');
      pref('_unit', 1);
      pref('_step', 1);
      pref('pool:first:1', [
        for (int i = 1; i <= 3; i++)
          {'key': 'q$i', 'text': 'Question $i about my day'},
      ]);
      var opened = 0;
      await pumpStep(t, () => opened++);

      for (final s in [
        'Step of the day',
        '0 of 3',
        'Current step work',
        'Step 1 • week 1',
        'Question 1 about my day',
        'Answer',
      ]) {
        expect(find.text(s), findsWidgets, reason: s);
      }
      noRu([
        'Шаг дня',
        '0 из 3',
        'Текущая работа по шагу',
        'Шаг 1 • неделя 1',
        'Ответить',
      ]);

      await press(t, find.text('Current step work'));
      expect(opened, 1);

      final id = materialize('first:1', 0);
      for (int i = 0; i < 3; i++) {
        v.put('a:$id:$i', {'Ответ': 'Ответ $i'});
      }
      await pumpStep(t, () => opened++);
      expect(find.text('All step questions are answered'), findsOneWidget);
      expect(find.text('Open step'), findsOneWidget);
      noRu(['Все вопросы шага отвечены', 'Открыть шаг']);
      await press(t, find.text('Open step'));
      expect(opened, 2);
    });

    testWidgets('empty step shows the reflection state in English', (t) async {
      v.put('_locale', 'en', history: false);
      pref('_track', 'yellow');
      pref('_unit', 1);
      pref('_step', 1);
      await pumpStep(t, () {});
      expect(find.text('Step of the day'), findsOneWidget);
      expect(find.text('For reflection'), findsOneWidget);
      expect(find.text('Write a reflection'), findsOneWidget);
      expect(find.text('0 of 0'), findsNothing);
      noRu([
        'Шаг дня',
        'Для размышления',
        'Записать размышление',
        'Текущая работа по шагу',
      ]);
    });
  });

  group('English fingerprint unlock', () {
    void mockBio(WidgetTester t, _FakeBio bio) {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        biometricChannel,
        bio.handle,
      );
      addTearDown(
        () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          biometricChannel,
          null,
        ),
      );
    }

    testWidgets('lock screen button and error message are English', (t) async {
      v.put('_locale', 'en', history: false);
      v.put('_lock', lockRow, history: false);
      pref(biometricKey, true);
      final bio = _FakeBio()..replies = ['cancelled', 'error'];
      mockBio(t, bio);

      t.view.physicalSize = const Size(420, 1800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(KeyedSubtree(key: UniqueKey(), child: const App()));
      await t.pumpAndSettle();

      expect(find.text('Unlock with fingerprint'), findsOneWidget);
      expect(find.byKey(const ValueKey('biometric-unlock')), findsOneWidget);
      expect(
        find.text('Could not confirm. Enter your password.'),
        findsNothing,
      );
      noRu(['Открыть по отпечатку', 'Не удалось подтвердить. Введите пароль.']);
      expect(bio.prompts, 1);

      await t.tap(find.byKey(const ValueKey('biometric-unlock')));
      await t.pumpAndSettle();
      expect(
        find.text('Could not confirm. Enter your password.'),
        findsOneWidget,
      );
      expect(find.text('Unlock with fingerprint'), findsOneWidget);
      expect(bio.prompts, 2);
    });

    testWidgets('settings switch and messages are English', (t) async {
      v.put('_locale', 'en', history: false);
      v.put('_lock', lockRow, history: false);
      final bio = _FakeBio()..replies = ['cancelled', 'error', 'ok'];
      mockBio(t, bio);
      await shell(t);
      settings();
      await t.pumpAndSettle();

      final sw = find.byKey(const ValueKey('biometric-switch'));
      expect(find.text('Fingerprint unlock'), findsOneWidget);
      expect(
        find.text(
          'Quick unlock on this device. Your password still works as a '
          'fallback.',
        ),
        findsOneWidget,
      );
      noRu([
        'Вход по отпечатку',
        'Быстрый вход на этом устройстве. Пароль остаётся запасным входом.',
      ]);

      await t.tap(sw);
      await t.pumpAndSettle();
      expect(v.get(biometricKey), isNull);
      expect(find.text('Fingerprint unlock was not turned on'), findsOneWidget);
      expect(t.widget<SwitchListTile>(sw).value, isFalse);
      noRu(['Вход по отпечатку не включён']);
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();

      await t.tap(sw);
      await t.pumpAndSettle();
      expect(v.get(biometricKey), isNull);
      expect(
        find.text(
          'Fingerprint not confirmed. Password unlock works as before.',
        ),
        findsOneWidget,
      );
      expect(t.widget<SwitchListTile>(sw).value, isFalse);
      noRu(['Отпечаток не подтверждён. Вход по паролю работает как раньше.']);
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();

      await t.tap(sw);
      await t.pumpAndSettle();
      expect(v.get(biometricKey), isTrue);
      expect(find.text('Fingerprint unlock is on'), findsOneWidget);
      expect(t.widget<SwitchListTile>(sw).value, isTrue);
      noRu(['Вход по отпечатку включён']);
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();

      await t.tap(sw);
      await t.pumpAndSettle();
      expect(v.get(biometricKey), isNull);
    });

    testWidgets('enabled but unavailable fingerprint explains itself', (
      t,
    ) async {
      v.put('_locale', 'en', history: false);
      v.put('_lock', lockRow, history: false);
      pref(biometricKey, true);
      final bio = _FakeBio()..available = false;
      mockBio(t, bio);
      await shell(t);
      settings();
      await t.pumpAndSettle();

      final sw = find.byKey(const ValueKey('biometric-switch'));
      expect(
        find.text(
          'Fingerprint is unavailable right now. Password unlock works as '
          'before.',
        ),
        findsOneWidget,
      );
      expect(t.widget<SwitchListTile>(sw).value, isTrue);
      noRu([
        'Отпечаток сейчас недоступен. Вход по паролю работает как раньше.',
      ]);

      await t.tap(sw);
      await t.pumpAndSettle();
      expect(v.get(biometricKey), isNull);
      expect(find.byKey(const ValueKey('biometric-switch')), findsNothing);
    });
  });

  group('English backup status', () {
    testWidgets('saving a backup shows progress, retry and status in English', (
      t,
    ) async {
      v.put('_locale', 'en', history: false);
      final original = FilePickerPlatform.instance;
      final picker = _FailingPicker();
      FilePickerPlatform.instance = picker;
      addTearDown(() => FilePickerPlatform.instance = original);
      await shell(t);
      settings();
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Create a protected file'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      expect(find.text('No backup has been saved yet'), findsOneWidget);
      noRu(['Копия ещё не создавалась', 'Создать защищённый файл']);

      await t.tap(find.text('Create a protected file'));
      await t.pumpAndSettle();
      expect(
        find.text('Backup phrase • at least 12 characters'),
        findsOneWidget,
      );
      noRu(['Фраза для копии • от 12 символов']);
      await t.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextFormField),
        ),
        'phrase for backup',
      );
      await t.tap(find.text('Done'));
      await t.pumpAndSettle();
      expect(find.text('Repeat the phrase'), findsOneWidget);
      noRu(['Повторите фразу', 'Готово']);
      await t.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextFormField),
        ),
        'phrase for backup',
      );
      await t.tap(find.text('Done'));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('Saving a backup…'), findsOneWidget);
      noRu(['Сохраняю копию…']);

      for (
        var i = 0;
        i < 120 && find.text('Backup was not saved').evaluate().isEmpty;
        i++
      ) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await t.pump();
      }
      await t.pumpAndSettle();
      expect(find.text('Backup was not saved'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(picker.calls, 1);
      expect(find.text('Saving a backup…'), findsNothing);
      expect(find.text('No backup has been saved yet'), findsOneWidget);
      noRu(['Копия не сохранена', 'Повторить']);

      await t.tap(find.text('Try again'));
      await t.pumpAndSettle();
      expect(
        find.text('Backup phrase • at least 12 characters'),
        findsOneWidget,
      );
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(find.text('Saving a backup…'), findsNothing);
      expect(picker.calls, 1);
    });
  });

  group('English preamble import', () {
    testWidgets('source page, progress, failure and retry are English', (
      t,
    ) async {
      v.put('_locale', 'en', history: false);
      final originalPicker = FilePickerPlatform.instance;
      final picker = _PickPicker();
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
      Completer<Map<String, dynamic>?>? clip;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.getData') {
            return clip!.future;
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

      await shell(t);
      addPreamble(speaker: true);
      await t.pumpAndSettle();
      for (final s in [
        'My own speaker preamble',
        'Where to take the text from',
        'From a DOCX or ODT file',
        'The document text becomes the preamble paragraphs',
        'From the clipboard',
        'Paste the copied text',
        'Write the text',
        'An empty preamble from scratch',
        'Files are read on the device. The preamble is stored only in the '
            'encrypted journal and is included in backups.',
      ]) {
        expect(find.text(s), findsWidgets, reason: s);
      }
      noRu([
        'Своя спикерская преамбула',
        'Откуда взять текст',
        'Из файла DOCX или ODT',
        'Из буфера обмена',
        'Написать текстом',
        'Файлы читаются на устройстве. Преамбула хранится только в '
            'зашифрованном журнале и попадает в резервную копию.',
      ]);

      // Clipboard: busy label while the system clipboard is pending.
      clip = Completer<Map<String, dynamic>?>();
      await t.tap(find.text('From the clipboard'));
      await t.pump();
      expect(find.text('Reading the clipboard…'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      noRu(['Читаю буфер обмена…']);
      clip.complete({'text': 'Line one\nLine two'});
      await t.pumpAndSettle();
      expect(find.text('New speaker preamble'), findsOneWidget);
      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Preamble text'), findsOneWidget);
      noRu(['Новая спикерская преамбула', 'Название', 'Текст преамбулы']);
      clip = null;
      await back(t);

      addPreamble(speaker: true);
      await t.pumpAndSettle();

      // DOCX: busy while the picker is open, then cancelled.
      await t.tap(find.text('From a DOCX or ODT file'));
      await t.pump();
      expect(find.text('Reading the document…'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      noRu(['Читаю документ…']);
      picker.next.complete(null);
      await t.pumpAndSettle();
      expect(find.text('Reading the document…'), findsNothing);
      expect(find.text('Try again'), findsNothing);

      // A picked file fails to parse: inline error with an English retry.
      picker.next = Completer<PlatformFile?>();
      await t.tap(find.text('From a DOCX or ODT file'));
      await t.pump();
      picker.next.complete(_FakeDoc('group.docx', Uint8List.fromList([1, 2])));
      await t.pump();
      expect(parses, hasLength(1));
      expect(find.text('Reading the document…'), findsOneWidget);
      parses.last.completeError(const FormatException('Bad document'));
      await t.pumpAndSettle();
      expect(find.text('Bad document'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Reading the document…'), findsNothing);
      noRu(['Повторить']);

      // Retry picks the file again and opens the editor on success.
      picker.next = Completer<PlatformFile?>()
        ..complete(_FakeDoc('group.docx', Uint8List.fromList([1, 2])));
      await t.tap(find.text('Try again'));
      await t.pump();
      expect(parses, hasLength(2));
      expect(find.text('Reading the document…'), findsOneWidget);
      parses.last.complete(['First paragraph', 'Second paragraph']);
      await t.pumpAndSettle();
      expect(find.text('New speaker preamble'), findsOneWidget);
      final fields = find.byType(TextField);
      expect(t.widget<TextField>(fields.at(0)).controller!.text, 'group');
      expect(
        t.widget<TextField>(fields.at(1)).controller!.text,
        'First paragraph\nSecond paragraph',
      );
    });
  });
  group('English wipe dialogs', () {
    late Directory dir;
    late Map<String, String> secureValues;
    late _MemorySecure secure;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('vda_wipe_en');
      secureValues = {'local.v1': randomKey()};
      secure = _MemorySecure(secureValues);
      v
        ..rows = {}
        ..queue = Future.value()
        ..failed = false
        ..file = File('${dir.path}/journal.v1')
        ..key = secureValues['local.v1']!
        ..secure = secure;
      v.dismissUnreadableBooks();
      v.rows = {
        'note:1': {'v': 'Secret', 't': 1, 'u': randomKey(), 'h': []},
        '_lock': {
          'v': {'salt': 's', 'hash': 'h'},
          't': 2,
          'u': randomKey(),
          'h': [],
        },
      };
      v.put('_locale', 'en', history: false);
    });

    tearDown(() async {
      await v.stop();
      v
        ..rows = {}
        ..queue = Future.value()
        ..failed = false;
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    });

    testWidgets('ERASE confirms, failure offers retry and busy is English', (
      t,
    ) async {
      // Wiping drops the stored locale; keep the device English so the
      // success message after the wipe stays English too.
      _setSystemLocale(const [Locale('en')]);
      final old = v.key;
      var wiped = false;
      await shell(t);
      settings(onWiped: () => wiped = true);
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Erase all data'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      expect(
        find.text(
          'Delete entries, books, password and settings on this device',
        ),
        findsOneWidget,
      );
      noRu([
        'Стереть все данные',
        'Удалить записи, книги, пароль и настройки на этом устройстве',
      ]);

      await press(t, find.text('Erase all data'));
      expect(find.text('Erase all data?'), findsOneWidget);
      expect(
        find.text(
          'This device will lose all entries, books, history, password, '
          'reminders and settings.\n\nBackup files you saved yourself will '
          'remain. Data cannot be restored after erasing.',
        ),
        findsOneWidget,
      );
      expect(find.text('Continue'), findsOneWidget);
      noRu([
        'Стереть все данные?',
        'Продолжить',
        'На этом устройстве будут удалены все записи, книги, история, пароль, '
            'напоминания и настройки.',
      ]);
      await press(t, find.text('Cancel'));
      expect(v.get('note:1'), 'Secret');

      await press(t, find.text('Erase all data'));
      await press(t, find.text('Continue'));
      expect(find.text('Confirm erasing'), findsOneWidget);
      expect(
        find.text('Type ERASE to confirm. This action cannot be undone.'),
        findsOneWidget,
      );
      final button = find.byKey(const ValueKey('wipe-confirm-button'));
      expect(t.widget<FilledButton>(button).onPressed, isNull);
      noRu([
        'Подтвердите стирание',
        'Напишите слово ERASE, чтобы подтвердить. Это действие нельзя отменить.',
        'Стереть навсегда',
      ]);

      await t.enterText(
        find.byKey(const ValueKey('wipe-confirm-field')),
        'erase all',
      );
      await t.pump();
      expect(t.widget<FilledButton>(button).onPressed, isNull);

      await t.enterText(
        find.byKey(const ValueKey('wipe-confirm-field')),
        ' erase ',
      );
      await t.pump();
      expect(t.widget<FilledButton>(button).onPressed, isNotNull);
      await press(t, find.text('Cancel'));
      expect(v.get('note:1'), 'Secret');
      expect(v.key, old);

      // A failing erase explains itself and offers a retry in English.
      final blocking = Directory('${v.file.path}.tmp')..createSync();
      await press(t, find.text('Erase all data'));
      await press(t, find.text('Continue'));
      await t.enterText(
        find.byKey(const ValueKey('wipe-confirm-field')),
        'erase',
      );
      await t.pump();
      await t.tap(button);
      await waitFor(
        t,
        find.text('Could not erase the data. Your entries are unchanged.'),
      );
      for (var i = 0; i < 5; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }
      expect(
        find.text('Could not erase the data. Your entries are unchanged.'),
        findsOneWidget,
      );
      expect(find.widgetWithText(SnackBarAction, 'Try again'), findsOneWidget);
      expect(find.text('Erasing data…'), findsNothing);
      expect(wiped, isFalse);
      expect(v.get('note:1'), 'Secret');
      expect(v.key, old);
      expect(secureValues['local.v1'], old);
      noRu([
        'Не удалось стереть данные. Записи не изменены.',
        'Повторить',
        'Стираю данные…',
      ]);

      blocking.deleteSync();
      secure.gate = Completer<void>();
      await t.tap(find.widgetWithText(SnackBarAction, 'Try again'));
      await t.pumpAndSettle();
      expect(find.text('Erase all data?'), findsOneWidget);
      await press(t, find.text('Continue'));
      await t.enterText(
        find.byKey(const ValueKey('wipe-confirm-field')),
        wipeConfirmWord,
      );
      await t.pump();
      await t.tap(find.byKey(const ValueKey('wipe-confirm-button')));
      await waitFor(t, find.text('Erasing data…'));
      expect(find.text('Erasing data…'), findsOneWidget);
      expect(
        t
            .widget<Semantics>(find.byKey(const ValueKey('wipe-busy')))
            .properties
            .liveRegion,
        isTrue,
      );
      expect(find.text('Erase all data?'), findsNothing);
      noRu(['Стираю данные…', 'Стереть все данные?']);

      secure.gate!.complete();
      secure.gate = null;
      await waitFor(t, find.text('All data on this device has been erased'));
      for (var i = 0; i < 5; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }
      expect(
        find.text('All data on this device has been erased'),
        findsWidgets,
      );
      expect(wiped, isTrue);
      expect(find.text('Data and access'), findsNothing);
      expect(v.rows, isEmpty);
      expect(v.key, isNot(old));
      expect(secureValues['local.v1'], v.key);
      noRu(['Все данные на этом устройстве стёрты', 'Данные и доступ']);
    });
  });
}
