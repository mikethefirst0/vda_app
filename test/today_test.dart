import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    unlockGate = null;
    welcomeEnabled = false;
    pref('_locale', 'ru');
  });

  Future<void> start(
    WidgetTester t, {
    Size size = const Size(360, 2400),
    double scale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    t.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
  }

  test('greeting follows the hour', () {
    String at(int hour) => greeting(DateTime(2026, 12, 29, hour));
    expect(at(4), 'Доброй ночи');
    expect(at(5), 'Доброе утро');
    expect(at(12), 'Добрый день');
    expect(at(17), 'Добрый вечер');
    expect(at(23), 'Доброй ночи');
  });

  test('header date names the weekday in both languages', () {
    final day = DateTime(2026, 12, 29);
    expect(weekdayDateText(day), 'Вторник, 29 декабря');
    pref('_locale', 'en');
    expect(weekdayDateText(day), 'Tuesday, 29 December');
  });

  testWidgets('home opens with the header above the day card', (t) async {
    await start(t);
    final header = find.byType(TodayHeader);
    expect(header, findsOneWidget);
    expect(find.text(weekdayDateText(DateTime.now())), findsOneWidget);
    expect(
      t.getBottomLeft(header).dy,
      lessThanOrEqualTo(
        t.getTopLeft(find.byTooltip('Настроить ежедневники')).dy,
      ),
    );
    // Every grouped tile has a subtitle and a touch target of 48 or more.
    for (final title in ['Тихая пауза', 'Карточки самоуспокоения']) {
      final tile = find.widgetWithText(ListTile, title);
      expect(t.widget<ListTile>(tile).subtitle, isNotNull);
      expect(t.getSize(tile).height, greaterThanOrEqualTo(48));
    }
  });

  for (final brightness in Brightness.values) {
    testWidgets('no overflow at 200% text, ${brightness.name}', (t) async {
      pref('_home', [...homeBlocks.keys]);
      pref('_evening_hour', 0);
      await start(
        t,
        size: const Size(320, 700),
        scale: 2,
        brightness: brightness,
      );
      expect(t.takeException(), isNull);
      for (var i = 0; i < 12; i++) {
        await t.drag(find.byType(ListView).first, const Offset(0, -500));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }
    });
  }
}
