import 'dart:async';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';
import 'package:vda_app/vault.dart';

class _MemorySecure extends FlutterSecureStorage {
  _MemorySecure(this.values);

  final Map<String, String> values;

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => values[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }
}

class _GatedSecure extends _MemorySecure {
  _GatedSecure(super.values);

  Completer<void>? gate;

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    final waiting = gate;
    if (waiting != null) {
      await waiting.future;
    }
    return super.write(
      key: key,
      value: value,
      iOptions: iOptions,
      aOptions: aOptions,
      lOptions: lOptions,
      webOptions: webOptions,
      mOptions: mOptions,
      wOptions: wOptions,
    );
  }
}

void main() {
  group('Vault.wipe', () {
    late Directory dir;
    late Vault vault;
    late Map<String, String> secureValues;
    late _MemorySecure secure;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('vda_wipe');
      secureValues = {'local.v1': randomKey()};
      secure = _MemorySecure(secureValues);
      vault = Vault()
        ..file = File('${dir.path}/journal.v1')
        ..key = secureValues['local.v1']!
        ..secure = secure
        ..queue = Future.value();
    });

    tearDown(() async {
      await vault.stop();
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    });

    test('очищает журнал, тома, временные файлы и меняет ключ', () async {
      vault.put('note:1', 'Секрет', history: false);
      vault.put('book:0', {'id': 'abc'}, history: false);
      vault.put('_lock', {'salt': 's', 'hash': 'h'}, history: false);
      await vault.flush();
      final oldKey = vault.key;
      final missing = randomKey();
      vault.rows['book:1'] = {'volume': missing};
      vault.save();
      await vault.flush();
      vault.rows = await vault.readJournal();
      expect(vault.unreadableBooks, ['book:1']);

      final old = File('${vault.file.path}.old')..writeAsStringSync('old copy');
      final tmp = File('${vault.file.path}.tmp')..writeAsStringSync('tmp copy');
      final extraVolume = File('${vault.file.path}.$missing.volume')
        ..writeAsStringSync('volume');
      final extraTmp = File('${vault.file.path}.$missing.volume.tmp')
        ..writeAsStringSync('volume tmp');
      final external = File('${dir.path}/opora-backup.vda')
        ..writeAsStringSync('external backup');
      final volume = File(
        '${vault.file.path}.${vault.rows['book:0']['u']}.volume',
      );
      expect(volume.existsSync(), isTrue);

      var notifications = 0;
      vault.addListener(() => notifications++);

      await vault.wipe();

      expect(vault.rows, isEmpty);
      expect(vault.get('note:1'), isNull);
      expect(vault.get('book:0'), isNull);
      expect(vault.unreadableBooks, isEmpty);
      expect(vault.failed, isFalse);
      expect(vault.key, isNot(oldKey));
      expect(secureValues['local.v1'], vault.key);
      expect(notifications, greaterThan(0));

      final disk = await vault.readJournal();
      expect(disk, isEmpty);
      expect(
        () => openBox(oldKey, vault.file.readAsStringSync()),
        throwsA(anything),
      );
      for (final f in [old, tmp, extraVolume, extraTmp, volume]) {
        expect(f.existsSync(), isFalse, reason: f.path);
      }
      expect(external.existsSync(), isTrue);
    });

    test(
      'при ошибке записи сохраняет старые данные и возвращает ключ',
      () async {
        vault.put('note:1', 'Секрет', history: false);
        await vault.flush();
        final oldKey = vault.key;
        final oldDisk = vault.file.readAsStringSync();
        final blockingDir = Directory('${vault.file.path}.tmp')..createSync();

        await expectLater(vault.wipe(), throwsA(isA<FileSystemException>()));

        expect(blockingDir.existsSync(), isTrue);
        expect(vault.key, oldKey);
        expect(secureValues['local.v1'], oldKey);
        expect(vault.get('note:1'), 'Секрет');
        expect(vault.file.readAsStringSync(), oldDisk);
        final disk = await vault.readJournal();
        expect(disk['note:1']['v'], 'Секрет');
      },
    );
  });

  group('UI стирания', () {
    late Directory dir;
    late Map<String, String> secureValues;
    late _MemorySecure secure;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('vda_wipe_ui');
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
        'note:1': {'v': 'Секрет', 't': 1, 'u': randomKey(), 'h': []},
        '_lock': {
          'v': {'salt': 's', 'hash': 'h'},
          't': 2,
          'u': randomKey(),
          'h': [],
        },
        '_theme': {'v': 'Тёмная', 't': 3, 'u': randomKey(), 'h': []},
        '_welcomed': {'v': true, 't': 4, 'u': randomKey(), 'h': []},
      };
    });

    tearDown(() async {
      await v.stop();
      v
        ..rows = {}
        ..queue = Future.value()
        ..failed = false
        ..secure = const FlutterSecureStorage(
          aOptions: AndroidOptions(resetOnError: false),
        );
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    });

    Future<void> pumpShell(
      WidgetTester t, {
      Size size = const Size(420, 1800),
      double textScale = 1,
    }) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          scaffoldMessengerKey: msg,
          theme: appTheme(Brightness.light),
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const Scaffold(),
        ),
      );
      await t.pumpAndSettle();
    }

    Future<void> openWipeTile(WidgetTester t) async {
      settings();
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Стереть все данные'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
    }

    Future<void> waitFor(WidgetTester t, Finder target) async {
      for (var i = 0; i < 120 && target.evaluate().isEmpty; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 20));
      }
    }

    testWidgets('отмена диалогов и неверное слово не стирают данные', (
      t,
    ) async {
      final oldKey = v.key;
      await pumpShell(t);
      await openWipeTile(t);

      await t.tap(find.text('Стереть все данные'));
      await t.pumpAndSettle();
      expect(find.text('Стереть все данные?'), findsOneWidget);
      expect(
        find.textContaining('Сохранённые вами файлы резервных копий останутся'),
        findsOneWidget,
      );
      await t.tap(find.text('Отмена'));
      await t.pumpAndSettle();
      expect(v.get('note:1'), 'Секрет');
      expect(v.key, oldKey);

      await t.tap(find.text('Стереть все данные'));
      await t.pumpAndSettle();
      await t.tap(find.text('Продолжить'));
      await t.pumpAndSettle();
      expect(find.text('Подтвердите стирание'), findsOneWidget);
      final button = find.byKey(const ValueKey('wipe-confirm-button'));
      expect(t.widget<FilledButton>(button).onPressed, isNull);

      await t.enterText(
        find.byKey(const ValueKey('wipe-confirm-field')),
        'стереть всё',
      );
      await t.pump();
      expect(t.widget<FilledButton>(button).onPressed, isNull);

      await t.tap(find.text('Отмена'));
      await t.pumpAndSettle();
      expect(v.get('note:1'), 'Секрет');
      expect(v.get('_lock'), isNotNull);
      expect(v.key, oldKey);
      expect(secureValues['local.v1'], oldKey);
      expect(find.text('Стираю данные…'), findsNothing);
    });

    testWidgets('слово СТЕРЕТЬ запускает сброс, показывает занятость и успех', (
      t,
    ) async {
      final gated = _GatedSecure(secureValues);
      v.secure = gated;
      final oldKey = v.key;
      var wiped = false;

      await pumpShell(t);
      settings(onWiped: () => wiped = true);
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Стереть все данные'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();

      await t.tap(find.text('Стереть все данные'));
      await t.pumpAndSettle();
      await t.tap(find.text('Продолжить'));
      await t.pumpAndSettle();
      await t.enterText(
        find.byKey(const ValueKey('wipe-confirm-field')),
        ' стереть ',
      );
      await t.pump();
      final button = find.byKey(const ValueKey('wipe-confirm-button'));
      expect(t.widget<FilledButton>(button).onPressed, isNotNull);

      gated.gate = Completer<void>();
      await t.tap(button);
      await waitFor(t, find.text('Стираю данные…'));
      expect(find.text('Стираю данные…'), findsOneWidget);
      expect(
        t
            .widget<Semantics>(find.byKey(const ValueKey('wipe-busy')))
            .properties
            .liveRegion,
        isTrue,
      );
      expect(find.text('Стереть все данные?'), findsNothing);
      await t.tap(find.text('Стереть все данные'), warnIfMissed: false);
      await t.pump();
      expect(find.text('Стереть все данные?'), findsNothing);

      gated.gate!.complete();
      gated.gate = null;
      await waitFor(t, find.text('Все данные на этом устройстве стёрты'));
      for (var i = 0; i < 5; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }

      expect(find.text('Все данные на этом устройстве стёрты'), findsWidgets);
      expect(wiped, isTrue);
      expect(find.text('Данные и доступ'), findsNothing);
      expect(v.rows, isEmpty);
      expect(v.get('_lock'), isNull);
      expect(v.get('_theme'), isNull);
      expect(v.get('_welcomed'), isNull);
      expect(v.key, isNot(oldKey));
      expect(secureValues['local.v1'], v.key);
      final disk = await t.runAsync(() => v.readJournal());
      expect(disk, isEmpty);
    });

    testWidgets('ошибка стирания предлагает повтор и не теряет данные', (
      t,
    ) async {
      final oldKey = v.key;
      final blocking = Directory('${v.file.path}.tmp')..createSync();
      var wiped = false;

      await pumpShell(t);
      settings(onWiped: () => wiped = true);
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Стереть все данные'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();

      await t.tap(find.text('Стереть все данные'));
      await t.pumpAndSettle();
      await t.tap(find.text('Продолжить'));
      await t.pumpAndSettle();
      await t.enterText(
        find.byKey(const ValueKey('wipe-confirm-field')),
        wipeConfirmWord,
      );
      await t.pump();
      await t.tap(find.byKey(const ValueKey('wipe-confirm-button')));
      await waitFor(
        t,
        find.text('Не удалось стереть данные. Записи не изменены.'),
      );
      for (var i = 0; i < 5; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }

      expect(
        find.text('Не удалось стереть данные. Записи не изменены.'),
        findsOneWidget,
      );
      expect(find.widgetWithText(SnackBarAction, 'Повторить'), findsOneWidget);
      expect(find.text('Стираю данные…'), findsNothing);
      expect(wiped, isFalse);
      expect(v.get('note:1'), 'Секрет');
      expect(v.key, oldKey);
      expect(secureValues['local.v1'], oldKey);

      blocking.deleteSync();
      await t.tap(find.widgetWithText(SnackBarAction, 'Повторить'));
      await t.pumpAndSettle();
      expect(find.text('Стереть все данные?'), findsOneWidget);
      await t.tap(find.text('Продолжить'));
      await t.pumpAndSettle();
      await t.enterText(
        find.byKey(const ValueKey('wipe-confirm-field')),
        wipeConfirmWord,
      );
      await t.pump();
      await t.tap(find.byKey(const ValueKey('wipe-confirm-button')));
      await waitFor(t, find.text('Все данные на этом устройстве стёрты'));
      for (var i = 0; i < 5; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }

      expect(find.text('Все данные на этом устройстве стёрты'), findsWidgets);
      expect(wiped, isTrue);
      expect(v.rows, isEmpty);
      expect(v.key, isNot(oldKey));
      expect(secureValues['local.v1'], v.key);
    });

    testWidgets('большой шрифт: плитка и диалоги без переполнения', (t) async {
      final handle = t.ensureSemantics();
      await pumpShell(t, size: const Size(320, 640), textScale: 2);
      await openWipeTile(t);

      final tile = find.byKey(const ValueKey('wipe-data'));
      expect(t.getSize(tile).height, greaterThanOrEqualTo(48));
      await t.tap(tile);
      await t.pumpAndSettle();
      expect(find.text('Стереть все данные?'), findsOneWidget);
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));

      await t.tap(find.text('Продолжить'));
      await t.pumpAndSettle();
      expect(find.text('Подтвердите стирание'), findsOneWidget);
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));

      await t.enterText(
        find.byKey(const ValueKey('wipe-confirm-field')),
        wipeConfirmWord,
      );
      await t.pump();
      expect(
        t
            .widget<FilledButton>(
              find.byKey(const ValueKey('wipe-confirm-button')),
            )
            .onPressed,
        isNotNull,
      );
      await t.tap(find.text('Отмена'));
      await t.pumpAndSettle();
      handle.dispose();
    });
  });

  test('слово подтверждения: регистр и пробелы не важны', () {
    expect(wipeConfirmMatches('СТЕРЕТЬ'), isTrue);
    expect(wipeConfirmMatches(' стереть '), isTrue);
    expect(wipeConfirmMatches('Стереть'), isTrue);
    expect(wipeConfirmMatches('стереть всё'), isFalse);
    expect(wipeConfirmMatches(''), isFalse);
  });
}
