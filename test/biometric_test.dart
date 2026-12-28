import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';
import 'package:vda_app/vault.dart';

/// Scripted stand-in for the `opora/biometrics` channel.
class FakeBio {
  bool available = true;
  bool throws = false;
  List<String> replies = ['ok'];
  final List<String> calls = [];

  int get prompts => calls.where((c) => c == 'authenticate').length;

  Future<Object?> handle(MethodCall call) async {
    calls.add(call.method);
    if (throws) {
      throw PlatformException(code: 'boom');
    }
    if (call.method == 'available') {
      return available;
    }
    if (call.method == 'authenticate') {
      return replies.length > 1 ? replies.removeAt(0) : replies.first;
    }
    return null;
  }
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
  });

  void mockBio(WidgetTester t, FakeBio bio) {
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

  Future<void> startApp(
    WidgetTester t, {
    Size size = const Size(360, 820),
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
  }

  /// Lets real async work (refreshFeed, password hashing) finish.
  Future<void> waitFor(WidgetTester t, bool Function() done) async {
    // Generous real-time budget: password hashing is slow on loaded machines.
    for (var i = 0; i < 150 && !done(); i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await t.pump();
    }
    await t.pumpAndSettle();
  }

  /// Lets `refreshFeed()` (real async) finish after the UI is unlocked.
  Future<void> waitUnlocked(WidgetTester t) =>
      waitFor(t, () => find.text('Личное пространство').evaluate().isEmpty);

  Future<void> pumpShell(WidgetTester t) async {
    t.view.physicalSize = const Size(420, 1800);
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

  Future<void> openSettings(WidgetTester t) async {
    await pumpShell(t);
    settings();
    await t.pumpAndSettle();
  }

  bool switchOn(WidgetTester t) => t
      .widget<SwitchListTile>(find.byKey(const ValueKey('biometric-switch')))
      .value;

  group('Настройка и канал', () {
    test('Вход по отпечатку требует пароль и не попадает в экспорт', () {
      pref(biometricKey, true);
      expect(biometricEnabled(), isFalse);
      v.put('_lock', lockRow, history: false);
      expect(biometricEnabled(), isTrue);
      expect(v.export(false).containsKey(biometricKey), isFalse);
      expect(v.export(true).containsKey(biometricKey), isFalse);
      v.put('_lock', null, history: false);
      expect(biometricEnabled(), isFalse);
    });

    test(
      'Без нативного канала биометрия недоступна и не открывает вход',
      () async {
        expect(await biometricAvailable(), isFalse);
        expect(await biometricUnlock(), BiometricOutcome.error);
      },
    );

    testWidgets('Канал: доступность и исходы запроса', (t) async {
      final bio = FakeBio();
      mockBio(t, bio);

      expect(await biometricAvailable(), isTrue);
      bio.available = false;
      expect(await biometricAvailable(), isFalse);

      bio.replies = ['ok'];
      expect(await biometricUnlock(), BiometricOutcome.success);
      bio.replies = ['cancelled'];
      expect(await biometricUnlock(), BiometricOutcome.cancelled);
      bio.replies = ['error'];
      expect(await biometricUnlock(), BiometricOutcome.error);
      bio.replies = ['unexpected'];
      expect(await biometricUnlock(), BiometricOutcome.error);

      bio.throws = true;
      expect(await biometricAvailable(), isFalse);
      expect(await biometricUnlock(), BiometricOutcome.error);
      expect(bio.calls, [
        'available',
        'available',
        'authenticate',
        'authenticate',
        'authenticate',
        'authenticate',
        'available',
        'authenticate',
      ]);
    });
  });

  group('Экран блокировки', () {
    testWidgets('Холодный запуск: отпечаток открывает приложение сам', (
      t,
    ) async {
      v.put('_lock', lockRow, history: false);
      pref(biometricKey, true);
      final bio = FakeBio();
      mockBio(t, bio);
      final gate = Completer<void>();
      unlockGate = gate;

      await startApp(t);
      await waitUnlocked(t);

      expect(find.text('Личное пространство'), findsNothing);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(gate.isCompleted, isTrue);
      expect(unlockGate, isNull);
      expect(bio.prompts, 1);
    });

    testWidgets('Отмена автозапроса оставляет замок, кнопка открывает вход', (
      t,
    ) async {
      v.put('_lock', lockRow, history: false);
      pref(biometricKey, true);
      final bio = FakeBio()..replies = ['cancelled', 'ok'];
      mockBio(t, bio);

      await startApp(t);
      expect(find.text('Личное пространство'), findsOneWidget);
      expect(find.text('Открыть по отпечатку'), findsOneWidget);
      expect(
        find.text('Не удалось подтвердить. Введите пароль.'),
        findsNothing,
      );
      expect(bio.prompts, 1);

      // Автозапрос не повторяется сам по себе.
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
      expect(bio.prompts, 1);

      await t.tap(find.byKey(const ValueKey('biometric-unlock')));
      await waitUnlocked(t);
      expect(find.text('Личное пространство'), findsNothing);
      expect(bio.prompts, 2);
    });

    testWidgets(
      'Ошибка автозапроса молчит, по тапу поясняет и пароль работает',
      (t) async {
        v.put('_lock', lockRow, history: false);
        pref(biometricKey, true);
        final bio = FakeBio()..replies = ['error', 'error'];
        mockBio(t, bio);

        await startApp(t);
        expect(find.text('Личное пространство'), findsOneWidget);
        expect(
          find.text('Не удалось подтвердить. Введите пароль.'),
          findsNothing,
        );
        expect(bio.prompts, 1);

        await t.tap(find.byKey(const ValueKey('biometric-unlock')));
        await t.pumpAndSettle();
        expect(
          find.text('Не удалось подтвердить. Введите пароль.'),
          findsOneWidget,
        );
        expect(find.text('Личное пространство'), findsOneWidget);
        expect(bio.prompts, 2);

        await t.tap(find.text('Открыть'));
        await t.pumpAndSettle();
        expect(find.text('Пароль приложения'), findsOneWidget);
        await t.enterText(find.byType(TextFormField), 'secret');
        await t.tap(find.text('Готово'));
        await waitUnlocked(t);
        expect(find.text('Личное пространство'), findsNothing);
        expect(bio.prompts, 2);
      },
    );

    testWidgets('Без включённой настройки нет запроса и нет кнопки отпечатка', (
      t,
    ) async {
      v.put('_lock', lockRow, history: false);
      final bio = FakeBio();
      mockBio(t, bio);

      await startApp(t);
      expect(find.text('Личное пространство'), findsOneWidget);
      expect(find.byKey(const ValueKey('biometric-unlock')), findsNothing);
      expect(find.text('Открыть по отпечатку'), findsNothing);
      expect(bio.prompts, 0);

      await t.tap(find.text('Открыть'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextFormField), 'secret');
      await t.tap(find.text('Готово'));
      await waitUnlocked(t);
      expect(find.text('Личное пространство'), findsNothing);
      expect(bio.prompts, 0);
    });

    testWidgets(
      'Пауза блокирует, возврат снова спрашивает отпечаток и открывает',
      (t) async {
        v.put('_lock', lockRow, history: false);
        pref(biometricKey, true);
        final bio = FakeBio()..replies = ['ok', 'cancelled', 'ok'];
        mockBio(t, bio);

        await startApp(t);
        await waitUnlocked(t);
        expect(find.text('Личное пространство'), findsNothing);
        expect(bio.prompts, 1);

        // На паузе кадры не рисуются и запрос не показывается.
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await t.pumpAndSettle();
        expect(bio.prompts, 1);
        expect(find.text('Личное пространство'), findsNothing);

        // Возврат: замок снова на экране, автозапрос отменён — вход по кнопке.
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await t.pumpAndSettle();
        expect(find.text('Личное пространство'), findsOneWidget);
        expect(bio.prompts, 2);
        expect(find.text('Открыть по отпечатку'), findsOneWidget);

        await t.tap(find.byKey(const ValueKey('biometric-unlock')));
        await waitUnlocked(t);
        expect(find.text('Личное пространство'), findsNothing);
        expect(bio.prompts, 3);
      },
    );

    testWidgets('Экран блокировки с отпечатком: доступность и крупный шрифт', (
      t,
    ) async {
      v.put('_lock', lockRow, history: false);
      pref(biometricKey, true);
      final bio = FakeBio()..replies = ['cancelled'];
      mockBio(t, bio);
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final handle = t.ensureSemantics();

      await startApp(t, size: const Size(320, 640));
      expect(find.text('Личное пространство'), findsOneWidget);
      expect(find.text('Открыть по отпечатку'), findsOneWidget);
      expect(t.takeException(), isNull);

      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });
  });

  group('Настройки', () {
    testWidgets(
      'Переключатель подтверждает включение и выключается без запроса',
      (t) async {
        v.put('_lock', lockRow, history: false);
        final bio = FakeBio();
        mockBio(t, bio);
        await openSettings(t);

        final sw = find.byKey(const ValueKey('biometric-switch'));
        expect(find.text('Вход по отпечатку'), findsOneWidget);
        expect(
          find.text(
            'Быстрый вход на этом устройстве. Пароль остаётся запасным входом.',
          ),
          findsOneWidget,
        );
        expect(switchOn(t), isFalse);

        await t.tap(sw);
        await t.pumpAndSettle();
        expect(v.get(biometricKey), isTrue);
        expect(switchOn(t), isTrue);
        expect(find.text('Вход по отпечатку включён'), findsOneWidget);
        expect(bio.prompts, 1);

        await t.tap(sw);
        await t.pumpAndSettle();
        expect(v.get(biometricKey), isNull);
        expect(biometricEnabled(), isFalse);
        expect(switchOn(t), isFalse);
        expect(bio.prompts, 1);
        await t.pump(const Duration(seconds: 5));
      },
    );

    testWidgets('Отмена и ошибка при включении не включают вход', (t) async {
      v.put('_lock', lockRow, history: false);
      final bio = FakeBio()..replies = ['cancelled', 'error'];
      mockBio(t, bio);
      await openSettings(t);

      final sw = find.byKey(const ValueKey('biometric-switch'));
      await t.tap(sw);
      await t.pumpAndSettle();
      expect(v.get(biometricKey), isNull);
      expect(find.text('Вход по отпечатку не включён'), findsOneWidget);
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();

      await t.tap(sw);
      await t.pumpAndSettle();
      expect(v.get(biometricKey), isNull);
      expect(
        find.text(
          'Отпечаток не подтверждён. Вход по паролю работает как раньше.',
        ),
        findsOneWidget,
      );
      expect(switchOn(t), isFalse);
      await t.pump(const Duration(seconds: 5));
    });

    testWidgets('Недоступный отпечаток скрывает выключенный переключатель', (
      t,
    ) async {
      v.put('_lock', lockRow, history: false);
      final bio = FakeBio()..available = false;
      mockBio(t, bio);
      await openSettings(t);

      expect(find.text('Группы до входа'), findsOneWidget);
      expect(find.text('Вход по отпечатку'), findsNothing);
      expect(find.byKey(const ValueKey('biometric-switch')), findsNothing);
    });

    testWidgets('Включённый, но недоступный отпечаток можно выключить', (
      t,
    ) async {
      v.put('_lock', lockRow, history: false);
      pref(biometricKey, true);
      final bio = FakeBio()..available = false;
      mockBio(t, bio);
      await openSettings(t);

      expect(
        find.text(
          'Отпечаток сейчас недоступен. Вход по паролю работает как раньше.',
        ),
        findsOneWidget,
      );
      expect(switchOn(t), isTrue);

      await t.tap(find.byKey(const ValueKey('biometric-switch')));
      await t.pumpAndSettle();
      expect(v.get(biometricKey), isNull);
      expect(find.text('Группы до входа'), findsOneWidget);
      expect(find.text('Вход по отпечатку'), findsNothing);
    });

    testWidgets('Выключение пароля очищает вход по отпечатку', (t) async {
      v.put('_lock', lockRow, history: false);
      pref(biometricKey, true);
      final bio = FakeBio();
      mockBio(t, bio);
      await openSettings(t);

      await t.tap(find.text('Выключить пароль'));
      await t.pumpAndSettle();
      expect(find.text('Текущий пароль'), findsOneWidget);
      await t.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextFormField),
        ),
        'secret',
      );
      await t.tap(find.text('Готово'));
      await waitFor(t, () => v.get('_lock') == null);

      expect(v.get('_lock'), isNull);
      expect(v.get(biometricKey), isNull);
      expect(find.text('Установить пароль'), findsOneWidget);
      expect(find.text('Группы до входа'), findsOneWidget);
      expect(find.text('Вход по отпечатку'), findsNothing);
    });
  });
}
