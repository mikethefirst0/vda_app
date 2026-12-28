import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    meetingTimer.reset(180);
    pref('_timer_bubble', true);
    pref('_timer_notify', false);
  });

  tearDown(() {
    meetingTimer.setBubbleEnabled(true);
    meetingTimer.reset(180);
  });

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(360, 780);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
  }

  Future<void> press(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets('Плавающий кружок: пауза, следующий и возврат к таймеру', (
    t,
  ) async {
    await start(t);
    openTimer();
    await t.pumpAndSettle();
    expect(find.text('Таймер'), findsOneWidget);
    final bubble = find.byKey(const ValueKey('timer-bubble'));
    expect(bubble, findsNothing);
    await press(t, find.text('Начать'));
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(bubble, findsOneWidget);
    expect(meetingTimer.running, isTrue);

    await t.tap(bubble);
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(meetingTimer.running, isFalse);
    expect(bubble, findsOneWidget);

    await t.tap(bubble);
    await t.pump(const Duration(milliseconds: 80));
    await t.tap(bubble);
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(meetingTimer.speaker, 2);
    expect(meetingTimer.running, isTrue);
    expect(bubble, findsOneWidget);

    await t.longPress(bubble);
    await t.pumpAndSettle();
    expect(find.text('Высказывание 2'), findsOneWidget);
    expect(bubble, findsNothing);

    await press(t, find.text('Сбросить'));
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(bubble, findsNothing);
  });

  testWidgets('Кружок и подсказки отключаются в настройках таймера', (t) async {
    await start(t);
    openTimer();
    await t.pumpAndSettle();
    await press(t, find.text('Начать'));
    expect(meetingTimer.bubbleEnabled, isTrue);
    final hint = find.textContaining(
      'Двойное нажатие сбрасывает время и переключает на следующего',
    );
    await t.scrollUntilVisible(hint, 200);
    await t.pumpAndSettle();
    expect(hint, findsOneWidget);
    expect(
      find.textContaining('Одно нажатие ставит таймер на паузу'),
      findsOneWidget,
    );
    final note = find.textContaining('Кружок внутри приложения работает везде');
    await t.scrollUntilVisible(note, 200);
    await t.pumpAndSettle();
    expect(note, findsOneWidget);
    final toggle = find.text('Плавающий кружок');
    await t.scrollUntilVisible(toggle, -200);
    await t.pumpAndSettle();
    expect(
      find.textContaining('остаётся после выхода с экрана таймера'),
      findsOneWidget,
    );
    await t.tap(toggle);
    await t.pumpAndSettle();
    expect(meetingTimer.bubbleEnabled, isFalse);
    expect(find.text('Управление кружком'), findsNothing);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('timer-bubble')), findsNothing);
    expect(find.text('Начать'), findsNothing);
    meetingTimer.setBubbleEnabled(true);
    meetingTimer.reset(meetingTimer.total);
    await t.pumpAndSettle();
  });

  Future<int> finishCounting(WidgetTester t, bool vibrate) async {
    var haptics = 0;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics++;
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
    pref('_timer_vibrate', vibrate);
    await t.pumpWidget(const MaterialApp(home: Scaffold()));
    meetingTimer.reset(30);
    meetingTimer.toggle();
    meetingTimer.finishNow();
    await t.pump(const Duration(seconds: 2));
    return haptics;
  }

  testWidgets('Вибрация в конце: три импульса, если включена', (t) async {
    expect(await finishCounting(t, true), 3);
  });

  testWidgets('Без вибрации по умолчанию', (t) async {
    expect(await finishCounting(t, false), 0);
  });

  testWidgets('Переключатель «Вибрация в конце» сохраняет настройку', (
    t,
  ) async {
    await start(t);
    openTimer();
    await t.pumpAndSettle();
    expect(find.text('Без звука и вибрации.'), findsOneWidget);
    await t.scrollUntilVisible(
      find.text('Вибрация в конце'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await press(t, find.text('Вибрация в конце'));
    await t.scrollUntilVisible(
      find.textContaining('вибрация, когда'),
      -200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(v.get('_timer_vibrate'), true);
    expect(
      find.text('Без звука • вибрация, когда время вышло.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Кружок перетаскивается с ограничением по краям, «следующий» с паузы запускает отсчёт',
    (t) async {
      await start(t);
      openTimer();
      await t.pumpAndSettle();
      await press(t, find.text('Начать'));
      await t.tap(find.byType(BackButton).last);
      await t.pumpAndSettle();

      final bubble = find.byKey(const ValueKey('timer-bubble'));
      expect(bubble, findsOneWidget);
      final before = t.getTopLeft(bubble);
      await t.drag(bubble, const Offset(-120, -80));
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      final moved = t.getTopLeft(bubble);
      expect(moved.dx, lessThan(before.dx));
      expect(moved.dy, lessThan(before.dy));
      expect(bubble, findsOneWidget);

      await t.drag(bubble, const Offset(1000, 1000));
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      final clamped = t.getTopLeft(bubble);
      expect(clamped.dx, closeTo(360 - 72 - 8, 0.01));
      expect(clamped.dy, closeTo(780 - 72 - 8, 0.01));
      expect(meetingTimer.running, isTrue);

      await t.tap(bubble);
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      expect(meetingTimer.running, isFalse);

      meetingTimer.next();
      await t.pump(const Duration(milliseconds: 100));
      expect(meetingTimer.running, isTrue);
      expect(meetingTimer.speaker, 2);
      expect(find.byKey(const ValueKey('timer-bubble')), findsOneWidget);

      meetingTimer.toggle();
      await t.pump();
      expect(meetingTimer.running, isFalse);
    },
  );
}
