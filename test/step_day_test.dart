import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    pref('_track', 'yellow');
    pref('_unit', 1);
    pref('_step', 1);
  });

  void seed(int count) => pref('pool:first:1', [
    for (int i = 1; i <= count; i++) {'key': 'q$i', 'text': 'Вопрос $i'},
  ]);

  Future<void> start(WidgetTester t, {Size size = const Size(360, 820)}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
  }

  test('Шаг дня выбирает первый неотвеченный вопрос недели', () {
    seed(5);
    final id = materialize('first:1', 0);
    v.put('a:$id:0', {'Ответ': 'Готово'});
    final f = stepFocus();
    expect(f.scope, 'first:1');
    expect(f.week, 0);
    expect(f.question, 1);
    expect(f.text, 'Вопрос 2');
    expect(f.record, 'a:$id:1');
    expect(f.done, 1);
    expect(f.total, 3);
    expect(f.reflection, isFalse);
    expect(f.finished, isFalse);
  });

  test('Пустой или пробельный ответ не считается отвеченным', () {
    seed(3);
    final id = materialize('first:1', 0);
    v.put('a:$id:0', {'Ответ': '   '});
    final f = stepFocus();
    expect(f.question, 0);
    expect(f.done, 0);
  });

  test('Завершённая неделя ведёт к следующей, все ответы — finished', () {
    seed(4);
    final first = materialize('first:1', 0);
    for (int i = 0; i < 3; i++) {
      v.put('a:$first:$i', {'Ответ': 'Ответ $i'});
    }
    var f = stepFocus();
    expect(f.week, 1);
    expect(f.question, 0);
    expect(f.text, 'Вопрос 4');
    expect(f.record, isNull);
    expect(f.done, 0);
    expect(f.total, 1);
    final second = materialize('first:1', 1);
    v.put('a:$second:0', {'Ответ': 'Последний'});
    f = stepFocus();
    expect(f.finished, isTrue);
    expect(f.week, 1);
    expect(f.done, 1);
    expect(f.total, 1);
  });

  test('Пропущенный вопрос позади текущей недели не теряется', () {
    seed(4);
    final first = materialize('first:1', 0);
    final second = materialize('first:1', 1);
    v.put('a:$first:0', {'Ответ': 'Готово'});
    v.put('a:$first:2', {'Ответ': 'Готово'});
    v.put('a:$second:0', {'Ответ': 'Готово'});
    pref('_week:first:1', 1);
    final f = stepFocus();
    expect(f.week, 0);
    expect(f.question, 1);
    expect(f.text, 'Вопрос 2');
    expect(f.record, 'a:$first:1');
  });

  test('Без вопросов показывается авторская подсказка', () {
    final f = stepFocus();
    expect(f.reflection, isTrue);
    expect(f.finished, isFalse);
    expect(f.text, prompt());
    expect(f.record, 'reflection:first:1');
    expect(f.total, 0);
  });

  test('Дорожка «Любящий родитель» использует свои главы и вопросы', () {
    pref('_track', 'parent');
    expect(scope(), 'first:lp:1');
    final id = materialize('first:lp:1', 0);
    v.put('a:$id:0', {'Ответ': 'Готово'});
    final f = stepFocus();
    expect(f.scope, 'first:lp:1');
    expect(f.text, parentQuestions.first[1]);
    expect(f.question, 1);
    expect(f.done, 1);
  });

  testWidgets(
    'Ответ с главной сохраняется, карточка ведёт к следующему вопросу',
    (t) async {
      seed(3);
      await start(t);
      expect(find.text('Шаг дня'), findsOneWidget);
      expect(find.text('Вопрос 1'), findsOneWidget);
      expect(find.text('0 из 3'), findsOneWidget);
      await t.tap(find.text('Ответить'));
      await t.pumpAndSettle();
      expect(find.text('Шаг 1 • вопрос 1'), findsOneWidget);
      expect(find.text('Вопрос 1'), findsOneWidget);
      await t.enterText(find.byType(TextField).first, 'Мой ответ');
      await t.ensureVisible(find.text('Сохранить и закрыть'));
      await t.pumpAndSettle();
      await t.tap(find.text('Сохранить и закрыть'));
      await t.pumpAndSettle();
      expect(v.get('a:${current()}:0')['Ответ'], 'Мой ответ');
      expect(find.text('Вопрос 2'), findsOneWidget);
      expect(find.text('1 из 3'), findsOneWidget);
    },
  );

  testWidgets('Заголовок карточки открывает вкладку «Шаги»', (t) async {
    seed(3);
    await start(t);
    await t.ensureVisible(find.text('Текущая работа по шагу'));
    await t.pumpAndSettle();
    await t.tap(find.text('Текущая работа по шагу'));
    await t.pumpAndSettle();
    expect(find.text('Жёлтая тетрадь'), findsOneWidget);
  });

  testWidgets('Когда всё отвечено, карточка открывает шаг', (t) async {
    seed(3);
    final id = materialize('first:1', 0);
    for (int i = 0; i < 3; i++) {
      v.put('a:$id:$i', {'Ответ': 'Ответ $i'});
    }
    await start(t);
    expect(find.text('Все вопросы шага отвечены'), findsOneWidget);
    await t.ensureVisible(find.text('Открыть шаг'));
    await t.pumpAndSettle();
    await t.tap(find.text('Открыть шаг'));
    await t.pumpAndSettle();
    expect(find.text('Читать на встрече'), findsOneWidget);
  });

  testWidgets('Крупный шрифт 200% на узком экране не ломает карточку', (
    t,
  ) async {
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    pref('pool:first:1', [
      {
        'key': 'long',
        'text':
            'Очень длинный вопрос о том, что сегодня помогает мне оставаться '
            'честным перед собой и просить поддержку у безопасных людей?',
      },
    ]);
    await start(t, size: const Size(320, 640));
    await t.scrollUntilVisible(
      find.text('Ответить'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    // The card slides in while it is scrolled to: aim again once it rests.
    await t.ensureVisible(find.text('Ответить', skipOffstage: false));
    await t.pumpAndSettle();
    expect(find.text('Ответить'), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.ensureVisible(find.text('Ответить'));
    await t.pumpAndSettle();
    await t.tap(find.text('Ответить'));
    await t.pumpAndSettle();
    expect(find.text('Шаг 1 • вопрос 1'), findsOneWidget);
    await t.scrollUntilVisible(
      find.byType(TextField),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Карточка «Шаг дня» проходит гайдлайны доступности', (t) async {
    seed(3);
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final handle = t.ensureSemantics();
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        scaffoldMessengerKey: msg,
        theme: appTheme(Brightness.light),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: StepTodayCard(onOpen: () {}),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });
}
