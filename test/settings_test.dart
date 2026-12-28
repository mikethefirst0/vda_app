import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  Future<void> pumpShell(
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

  testWidgets('Новый пароль: отмена не сохраняет замок', (t) async {
    await pumpShell(t);
    final result = setupLock();
    await t.pumpAndSettle();
    expect(find.text('Новый пароль • от 8 символов'), findsOneWidget);

    await t.tap(find.text('Отмена'));
    await t.pumpAndSettle();
    expect(await result, isFalse);
    expect(v.get('_lock'), isNull);
    expect(find.text('Пароль слишком короткий или не совпал'), findsNothing);
  });

  testWidgets('Короткий пароль отклоняется без второго вопроса', (t) async {
    await pumpShell(t);
    final result = await setupLock(first: '1234567');
    await t.pumpAndSettle();
    expect(result, isFalse);
    expect(v.get('_lock'), isNull);
    expect(find.text('Повторите пароль'), findsNothing);
    expect(find.text('Пароль слишком короткий или не совпал'), findsOneWidget);
  });

  testWidgets('Пароль должен совпасть при повторе', (t) async {
    await pumpShell(t);
    final result = setupLock(first: 'correct horse');
    await t.pumpAndSettle();
    expect(find.text('Повторите пароль'), findsOneWidget);

    await t.enterText(find.byType(TextFormField), 'different pass');
    await t.tap(find.text('Готово'));
    await t.pumpAndSettle();
    expect(await result, isFalse);
    expect(v.get('_lock'), isNull);
    expect(find.text('Пароль слишком короткий или не совпал'), findsOneWidget);
  });

  testWidgets('Выключение пароля спрашивает текущий пароль и уважает отмену', (
    t,
  ) async {
    v.put('_lock', {'salt': 'salt', 'hash': 'hash'}, history: false);
    await pumpShell(t);
    settings();
    await t.pumpAndSettle();

    expect(find.text('Установить пароль'), findsNothing);
    expect(find.text('Выключить пароль'), findsOneWidget);
    await t.tap(find.text('Выключить пароль'));
    await t.pumpAndSettle();
    expect(find.text('Текущий пароль'), findsOneWidget);

    await t.tap(find.text('Отмена'));
    await t.pumpAndSettle();
    expect(v.get('_lock'), isNotNull);
    expect(find.text('Выключить пароль'), findsOneWidget);
    expect(find.text('Неверный пароль'), findsNothing);
  });

  testWidgets(
    'Данные и доступ: пароль, переключатели и проверка локальной сети',
    (t) async {
      await pumpShell(t);
      settings();
      await t.pumpAndSettle();

      expect(find.text('Данные и доступ'), findsOneWidget);
      expect(find.text('Внешний вид и шрифт'), findsOneWidget);
      expect(find.text('Главный экран'), findsOneWidget);
      expect(find.text('Мои ежедневники'), findsOneWidget);
      expect(find.text('Напоминания'), findsOneWidget);
      expect(find.text('Итог дня'), findsOneWidget);
      expect(find.text('Приватность'), findsOneWidget);

      await t.tap(find.text('Установить пароль'));
      await t.pumpAndSettle();
      expect(find.text('Новый пароль • от 8 символов'), findsOneWidget);
      await t.tap(find.text('Отмена'));
      await t.pumpAndSettle();
      expect(v.get('_lock'), isNull);

      await t.tap(find.text('Установить пароль'));
      await t.pumpAndSettle();
      await t.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextFormField),
        ),
        '1234567',
      );
      await t.tap(find.text('Готово'));
      await t.pumpAndSettle();
      expect(
        find.text('Пароль слишком короткий или не совпал'),
        findsOneWidget,
      );
      expect(find.text('Установить пароль'), findsOneWidget);
      expect(v.get('_lock'), isNull);

      final scroll = find.byType(Scrollable).first;
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();

      await t.scrollUntilVisible(
        find.text('Группы до входа'),
        250,
        scrollable: scroll,
      );
      await t.pumpAndSettle();
      expect(
        t
            .widget<SwitchListTile>(
              find.widgetWithText(SwitchListTile, 'Группы до входа'),
            )
            .value,
        isFalse,
      );
      await t.tap(find.text('Группы до входа'));
      await t.pumpAndSettle();
      expect(v.get('_public'), isTrue);
      expect(
        t
            .widget<SwitchListTile>(
              find.widgetWithText(SwitchListTile, 'Группы до входа'),
            )
            .value,
        isTrue,
      );

      await t.scrollUntilVisible(
        find.text('Новая кризисная до входа'),
        200,
        scrollable: scroll,
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Новая кризисная до входа'));
      await t.pumpAndSettle();
      expect(v.get('_quick'), isTrue);

      await t.scrollUntilVisible(
        find.text(L.settingsAdvancedTitle),
        300,
        scrollable: scroll,
      );
      await t.tap(find.text(L.settingsAdvancedTitle));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text(L.settingsLanStart),
        300,
        scrollable: scroll,
      );
      await t.pumpAndSettle();
      expect(find.text(L.settingsLanHead), findsOneWidget);
      final fields = find.byType(TextFormField);
      expect(fields, findsNWidgets(2));
      expect(find.text(L.settingsLanKeyLabel), findsOneWidget);
      expect(find.text(L.settingsLanHostLabel), findsOneWidget);
      expect(find.text(L.settingsLanBooksTitle), findsOneWidget);

      await t.enterText(fields.at(0), 'short');
      await t.enterText(fields.at(1), '8.8.8.8');
      await t.tap(find.text(L.settingsLanStart));
      await t.pumpAndSettle();
      expect(find.text(L.errorLanStart), findsOneWidget);
      expect(v.pairing, isNull);
      expect(v.status, 'Выключено');
      expect(find.text(L.settingsLanStop), findsNothing);

      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text(L.aboutLine(appVersion)),
        300,
        scrollable: scroll,
      );
      expect(find.text(L.aboutLine(appVersion)), findsOneWidget);
    },
  );
}
