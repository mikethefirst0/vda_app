import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    welcomeEnabled = true;
  });
  tearDown(() => welcomeEnabled = false);

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(360, 780);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
  }

  testWidgets('Пустое хранилище: знакомство и «Пропустить»', (t) async {
    await start(t);
    expect(find.text('Ваше личное пространство'), findsOneWidget);
    await t.tap(find.text('Пропустить'));
    await t.pumpAndSettle();
    expect(v.get('_welcomed'), true);
    expect(find.text('Ваше личное пространство'), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('Есть записи: знакомство не показывается', (t) async {
    v.put('cr:${uid()}', {'Что случилось': 'Запись'});
    await start(t);
    expect(find.text('Ваше личное пространство'), findsNothing);
    expect(v.get('_welcomed'), true);
  });

  testWidgets('Уже знаком: не показывается повторно', (t) async {
    pref('_welcomed', true);
    await start(t);
    expect(find.text('Ваше личное пространство'), findsNothing);
  });

  testWidgets('Три шага и набор «Я новичок» сохраняет главный экран', (
    t,
  ) async {
    await start(t);
    await t.tap(find.text('Далее'));
    await t.pumpAndSettle();
    expect(find.text('Защитить вход?'), findsOneWidget);
    await t.tap(find.text('Позже'));
    await t.pumpAndSettle();
    expect(find.text('Что показывать на главной?'), findsOneWidget);
    await t.tap(find.text('Я новичок'));
    await t.pumpAndSettle();
    expect(homeOrder(), newcomerHome);
    // Новичок получает мягкий «Итог дня» на главной вместе с главным набором.
    expect(homeOrder(), contains('evening'));
    expect(find.textContaining('вечерний «Итог дня»'), findsOneWidget);
    await t.tap(find.text('Начать'));
    await t.pumpAndSettle();
    expect(v.get('_welcomed'), true);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('«Я в программе» возвращает обычный главный экран', (t) async {
    await start(t);
    await t.tap(find.text('Далее'));
    await t.pumpAndSettle();
    await t.tap(find.text('Позже'));
    await t.pumpAndSettle();
    await t.tap(find.text('Я новичок'));
    await t.pumpAndSettle();
    await t.tap(find.text('Я в программе'));
    await t.pumpAndSettle();
    expect(homeOrder(), homeDefault);
    expect(homeOrder(), isNot(contains('evening')));
  });
}
