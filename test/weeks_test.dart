import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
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

  Future<void> reach(WidgetTester t, Finder f) async {
    await t.scrollUntilVisible(
      f,
      250,
      scrollable: find
          .descendant(
            of: find.byType(ListView).first,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await press(t, f);
  }

  void seed(int count) => pref('pool:first:1', [
    for (int i = 1; i <= count; i++) {'key': 'q$i', 'text': 'Вопрос $i'},
  ]);
  List<List<String>> keys() => [
    for (final w in planOf('first:1')) [for (final q in w) q['key'] as String],
  ];

  test('Недели по три вопроса, перенос сохраняет ответ', () {
    seed(7);
    expect(keys(), [
      ['q1', 'q2', 'q3'],
      ['q4', 'q5', 'q6'],
      ['q7'],
    ]);
    final first = materialize('first:1', 0);
    v.put('a:$first:1', {'Ответ': 'Мой ответ'});
    final plan = planOf('first:1');
    plan[2].add(plan[0].removeAt(1));
    applyPlan('first:1', plan);
    expect(keys(), [
      ['q1', 'q3'],
      ['q4', 'q5', 'q6'],
      ['q7', 'q2'],
    ]);
    final ids = weekIds('first:1');
    expect(ids, hasLength(3));
    expect(ids.first, first);
    expect(v.get('a:${ids[2]}:1')['Ответ'], 'Мой ответ');
    expect(v.get('a:$first:1'), isNull);
    expect(remaining('first:1'), isEmpty);
    expect(current(), first);
  });

  test('Перемешивание не трогает отвеченные, размер недели меняется', () {
    seed(8);
    final first = materialize('first:1', 0);
    v.put('a:$first:0', {'Ответ': 'Готово'});
    final mixed = shuffled(planOf('first:1'), Random(4));
    expect(mixed.map((w) => w.length), [3, 3, 2]);
    expect(mixed[0][0]['key'], 'q1');
    expect(mixed.expand((w) => w).map((q) => q['key']).toSet(), hasLength(8));
    applyPlan('first:1', chunk(mixed.expand((w) => w).toList(), 2));
    expect(keys().map((w) => w.length), [2, 2, 2, 2]);
    expect(v.get('a:$first:0')['Ответ'], 'Готово');
    final plan = planOf('first:1')..removeLast();
    applyPlan('first:1', plan);
    expect(weekIds('first:1'), hasLength(3));
    expect(keys().expand((w) => w), hasLength(6));
  });

  test('Старые подборки идут первыми неделями по времени создания', () {
    seed(5);
    v.put('set:first:1:200', [
      {'key': 'q2', 'text': 'Вопрос 2'},
    ]);
    v.put('set:first:1:100', [
      {'key': 'q1', 'text': 'Вопрос 1'},
    ]);
    expect(weekIds('first:1'), ['set:first:1:100', 'set:first:1:200']);
    expect(keys(), [
      ['q1'],
      ['q2'],
      ['q3', 'q4', 'q5'],
    ]);
    expect(weekIndex('first:1', weeksOf('first:1')), 2);
  });

  test('Главы путеводителя становятся разделами дорожки', () {
    pref('_track', 'parent');
    expect(scope(), 'first:lp:1');
    expect(sourcePool(), hasLength(6));
    pref('book:3', {
      'id': 'guide-test',
      'chapters': [
        for (final title in ['Введение', 'Глава 1. А', 'Вопросы', 'Глава 2. Б'])
          {
            'title': title,
            'lines': [title],
          },
        {
          'title': 'Глава 3. В',
          'lines': ['Глава 3. В'],
        },
      ],
      'questions': [
        {'c': 0, 'i': 1, 'text': 'Вне глав?'},
        {'c': 2, 'i': 1, 'text': 'Первый вопрос?'},
        {'c': 3, 'i': 1, 'text': 'Второй вопрос?'},
      ],
    });
    expect(parentUnits(), ['Глава 1. А', 'Глава 2. Б', 'Глава 3. В']);
    expect(scope(), 'first:lpg:1');
    expect(pool().single['text'], 'Первый вопрос?');
    pref('_unit', 2);
    expect(pool().single['text'], 'Второй вопрос?');
    expect(unitShort(), 'Глава 2');
  });

  testWidgets('Шаги: недели, план и перенос вопроса стрелкой', (t) async {
    seed(7);
    await start(t);
    await press(t, find.text('Шаги'));
    expect(find.text('Неделя 1 из 3'), findsOneWidget);
    expect(find.text('Вопрос 1'), findsOneWidget);
    await press(t, find.byTooltip('Следующая неделя'));
    expect(find.text('Неделя 2 из 3'), findsOneWidget);
    expect(find.text('Вопрос 4'), findsOneWidget);
    expect(find.text('Вопрос 1'), findsNothing);
    expect(v.ids('set:first:1:'), isEmpty);
    await t.enterText(find.byType(TextField).first, 'Ответ недели 2');
    await t.pump(const Duration(milliseconds: 600));
    await t.pumpAndSettle();
    expect(v.ids('set:first:1:'), hasLength(2));
    expect(v.get('a:${current()}:0')['Ответ'], 'Ответ недели 2');
    await press(t, find.text('План'));
    expect(find.text('Неделя 2 • текущая'), findsOneWidget);
    await press(t, find.byKey(const ValueKey('up-1-0')));
    expect(keys(), [
      ['q1', 'q2', 'q3', 'q4'],
      ['q5', 'q6'],
      ['q7'],
    ]);
    expect(v.get('a:${weekIds("first:1").first}:3')['Ответ'], 'Ответ недели 2');
    expect(find.text('Неделя 1 • текущая'), findsOneWidget);
    await press(t, find.byKey(const ValueKey('menu-2-0')));
    await press(t, find.text('В неделю 2'));
    expect(keys(), [
      ['q1', 'q2', 'q3', 'q4'],
      ['q5', 'q6', 'q7'],
    ]);
    await t.drag(find.byType(ReorderableListView), const Offset(0, 3000));
    await t.pumpAndSettle();
    await press(t, find.byTooltip('Вопросов в неделе'));
    await press(t, find.text('По 2 в неделе').last);
    expect(keys().map((w) => w.length), [2, 2, 2, 1]);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.textContaining('из 4'), findsOneWidget);
  });

  testWidgets('Переключатель дорожки открывает вопросы любящего родителя', (
    t,
  ) async {
    seed(3);
    await start(t);
    await press(t, find.text('Шаги'));
    await press(t, find.text('Любящий родитель'));
    expect(parentTrack, isTrue);
    expect(find.text(parentQuestions[0][0]), findsOneWidget);
    expect(find.text('Вопрос 1'), findsNothing);
    expect(find.text('Неделя 1 из 2'), findsOneWidget);
    expect(find.textContaining('Инструменты шага'), findsNothing);
    await t.enterText(find.byType(TextField).first, 'Дома у окна');
    await t.pump(const Duration(milliseconds: 600));
    await t.pumpAndSettle();
    expect(v.ids('set:first:lp:1:'), hasLength(1));
    expect(v.ids('set:first:1:'), isEmpty);
    await press(t, find.text('Жёлтая тетрадь'));
    expect(find.text('Вопрос 1'), findsOneWidget);
    expect(find.text('Дома у окна'), findsNothing);
  });

  testWidgets('Итог недели, общий прогресс и страница ответов', (t) async {
    seed(4);
    await start(t);
    await press(t, find.text('Шаги'));
    expect(find.text('Итог недели'), findsNothing);
    await t.enterText(find.byType(TextField).first, 'Ответ 1');
    await t.pump(const Duration(milliseconds: 600));
    await t.pumpAndSettle();
    for (int i = 1; i < 3; i++) {
      v.put('a:${current()}:$i', {'Ответ': 'Ответ ${i + 1}'});
    }
    await t.pumpAndSettle();
    expect(find.text('Ответы: 3 из 3 • всего 3 из 4'), findsOneWidget);
    expect(stepProgress(weeksOf('first:1')), (3, 4));
    await reach(t, find.text('Итог недели'));
    await t.enterText(find.byType(TextField).first, 'Стало спокойнее');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(v.get('weeknote:${current()}')[weekNote.first], 'Стало спокойнее');
    await reach(t, find.textContaining('Мои ответы'));
    expect(find.text('Ответ 2'), findsOneWidget);
    expect(find.textContaining('Стало спокойнее'), findsOneWidget);
    expect(find.text('Неделя 2'), findsNothing);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.drag(find.byType(ListView).first, const Offset(0, 3000));
    await t.pumpAndSettle();
    await reach(t, find.text('Неделя завершена • к неделе 2'));
    expect(find.text('Вопрос 4'), findsOneWidget);
  });

  test(
    'Перетаскивание: между неделями, в новую неделю, заголовки на месте',
    () {
      List<List<Map<String, dynamic>>> plan() => [
        [
          {'key': 'a'},
          {'key': 'b'},
        ],
        [
          {'key': 'c'},
        ],
      ];
      List<List<String>> ids(List<List<Map<String, dynamic>>> p) => [
        for (final w in p)
          if (w.isNotEmpty) [for (final q in w) q['key'] as String],
      ];
      // строки: 0 заголовок, 1 a, 2 b, 3 заголовок, 4 c, 5 новая неделя
      expect(ids(dragMove(plan(), 1, 4)), [
        ['b'],
        ['c', 'a'],
      ]);
      expect(ids(dragMove(plan(), 4, 1)), [
        ['c', 'a', 'b'],
      ]);
      expect(ids(dragMove(plan(), 2, 5)), [
        ['a'],
        ['c'],
        ['b'],
      ]);
      expect(ids(dragMove(plan(), 2, 0)), [
        ['b', 'a'],
        ['c'],
      ]);
      expect(ids(dragMove(plan(), 0, 4)), ids(plan()));
    },
  );

  test('Прогресс по шагам для списка выбора', () {
    seed(4);
    expect(progressLabel(1), '');
    final id = materialize('first:1', 0);
    v.put('a:$id:0', {'Ответ': 'Есть'});
    expect(progressAt(1), (1, 4));
    expect(progressLabel(1), '1/4');
    expect(progressLabel(2), '');
    pref('pool:first:3', [
      {'key': 'z', 'text': 'Один'},
    ]);
    v.put('set:first:3:1', [
      {'key': 'z', 'text': 'Один'},
    ]);
    v.put('a:set:first:3:1:0', {'Ответ': 'Готово'});
    expect(progressLabel(3), '✓');
  });

  test('Практика по времени суток и отметка за сегодня', () {
    expect(ritualNow(DateTime(2026, 12, 25, 8)).$1, 'morning');
    expect(ritualNow(DateTime(2026, 12, 25, 13)).$1, 'thanks');
    expect(ritualNow(DateTime(2026, 12, 25, 21)).$1, 'review');
    final day = DateTime(2026, 12, 25, 9);
    expect(ritualDone('morning', day), isFalse);
    v.put('tool:morning:${day.microsecondsSinceEpoch}', {'Поле': 'Запись'});
    expect(ritualDone('morning', day), isTrue);
    expect(ritualDone('morning', day.add(const Duration(days: 1))), isFalse);
    expect(ritualDone('review', day), isFalse);
  });

  test('Текст ответов шага: только недели с ответами', () {
    seed(4);
    final id = materialize('first:1', 0);
    v.put('a:$id:1', {'Ответ': 'Раз', 'Мои чувства': 'Страх'});
    expect(
      answersText('first:1'),
      'Неделя 1\n\nВопрос 2\nРаз\nМои чувства: Страх',
    );
  });

  testWidgets('План: отмена возвращает порядок и ответ', (t) async {
    seed(6);
    final id = materialize('first:1', 0);
    v.put('a:$id:0', {'Ответ': 'На месте'});
    await start(t);
    await press(t, find.text('Шаги'));
    await press(t, find.text('План'));
    expect(find.text('Отменить'), findsNothing);
    await press(t, find.byKey(const ValueKey('down-0-0')));
    await press(t, find.byKey(const ValueKey('down-0-1')));
    await press(t, find.byKey(const ValueKey('down-0-2')));
    expect(keys().first, ['q2', 'q3']);
    await t.drag(find.byType(ReorderableListView), const Offset(0, 3000));
    await t.pumpAndSettle();
    await press(t, find.text('Отменить'));
    expect(keys().first, ['q2', 'q3', 'q1']);
    expect(v.get('a:$id:2')['Ответ'], 'На месте');
    expect(find.text('Отменить'), findsNothing);
  });

  testWidgets('План: вопрос перетаскивается удержанием', (t) async {
    seed(6);
    await start(t);
    await press(t, find.text('Шаги'));
    await press(t, find.text('План'));
    final g = await t.startGesture(t.getCenter(find.text('Вопрос 1')));
    await t.pump(const Duration(milliseconds: 700));
    for (int i = 0; i < 12; i++) {
      await g.moveBy(const Offset(0, 30));
      await t.pump(const Duration(milliseconds: 50));
    }
    await g.up();
    await t.pumpAndSettle();
    final after = keys();
    expect(after.first.first, isNot('q1'));
    expect(after.expand((w) => w).toSet(), hasLength(6));
    expect(find.text('Отменить'), findsOneWidget);
  });

  testWidgets('Таймер: следующий выступающий перезапускает отсчёт', (t) async {
    await start(t);
    openTimer();
    await t.pumpAndSettle();
    expect(find.text('Следующий выступающий'), findsNothing);
    await press(t, find.text('Начать'));
    await press(t, find.text('Следующий выступающий'));
    expect(meetingTimer.speaker, 2);
    await t.scrollUntilVisible(find.text('Высказывание 2'), -200);
    await t.pumpAndSettle();
    expect(find.text('Высказывание 2'), findsOneWidget);
    expect(find.text('Пауза'), findsOneWidget);
    await press(t, find.text('Пауза'));
    await press(t, find.text('Сбросить'));
    expect(find.text('Высказывание 2'), findsNothing);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
  });

  testWidgets('Таймер 3:30 и подстройка по 10 и 30 секунд', (t) async {
    await start(t);
    openTimer();
    await t.pumpAndSettle();
    await press(t, find.text('3:30'));
    expect(find.text('03:30'), findsOneWidget);
    await press(t, find.text('2:30'));
    expect(find.text('02:30'), findsOneWidget);
    await press(t, find.text('+10 с'));
    await press(t, find.text('+30 с'));
    expect(find.text('03:10'), findsOneWidget);
    expect(v.get('_timer'), 190);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    openTimer();
    await t.pumpAndSettle();
    expect(find.text('03:10'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
  });

  testWidgets('Группы: Проблема и 14 черт идут отдельными пунктами', (t) async {
    await start(t);
    await press(t, find.text('Группы'));
    expect(find.text('Проблема'), findsOneWidget);
    expect(find.textContaining('Или 14'), findsNothing);
    expect(find.text('14 характерных особенностей'), findsOneWidget);
  });

  testWidgets('План: пустой план, свой вопрос и отмена', (t) async {
    pref('pool:first:1', []);
    await start(t);
    weekPlan();
    await t.pumpAndSettle();
    expect(
      find.text('Вопросов пока нет. Добавьте свой или выберите из книги.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('week-new')), findsNothing);
    await press(t, find.text('Вопрос'));
    expect(find.text('Текст вопроса'), findsOneWidget);
    await press(t, find.text('Отмена'));
    expect(planOf('first:1'), isEmpty);
    await press(t, find.text('Вопрос'));
    await t.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      'Свой вопрос',
    );
    await press(t, find.text('Готово'));
    expect(planOf('first:1').single.single['text'], 'Свой вопрос');
    expect(planOf('first:1').single.single['key'], isNot(startsWith('q')));
    expect(find.text('Свой вопрос'), findsOneWidget);
    expect(find.byKey(const ValueKey('week-new')), findsOneWidget);
    await press(t, find.text('Отменить'));
    expect(planOf('first:1'), isEmpty);
    expect(
      find.text('Вопросов пока нет. Добавьте свой или выберите из книги.'),
      findsOneWidget,
    );
  });

  testWidgets('План: перемешать, порядок, правка, стрелки, перенос и убрать', (
    t,
  ) async {
    seed(7);
    await start(t);
    await press(t, find.text('Шаги'));
    await press(t, find.text('План'));
    Future<void> planPress(Finder f) async {
      if (f.evaluate().isEmpty) {
        await t.drag(find.byType(ReorderableListView), const Offset(0, 3000));
        await t.pumpAndSettle();
        if (f.evaluate().isEmpty) {
          await t.scrollUntilVisible(
            f,
            150,
            scrollable: find.byType(Scrollable).first,
          );
          await t.pumpAndSettle();
        }
      }
      await press(t, f);
    }

    await press(t, find.text('Перемешать'));
    expect(find.text('Вопросы без ответа перемешаны'), findsOneWidget);
    expect(keys().map((w) => w.length), [3, 3, 1]);
    expect(keys().expand((w) => w).toSet(), {
      'q1',
      'q2',
      'q3',
      'q4',
      'q5',
      'q6',
      'q7',
    });
    final mixed = keys().expand((w) => w).toList();
    await planPress(find.text('По порядку'));
    expect(keys(), [
      mixed.sublist(0, 3),
      mixed.sublist(3, 6),
      mixed.sublist(6),
    ]);
    await planPress(find.byKey(const ValueKey('menu-2-0')));
    await press(t, find.text('Убрать').last);
    expect(keys(), [mixed.sublist(0, 3), mixed.sublist(3, 6)]);
    for (final text in ['Свой вопрос', 'Ещё вопрос']) {
      await planPress(find.text('Вопрос'));
      await t.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextFormField),
        ),
        text,
      );
      await press(t, find.text('Готово'));
    }
    expect(keys().map((w) => w.length), [3, 3, 2]);
    await planPress(find.byKey(const ValueKey('menu-0-0')));
    await press(t, find.text('Изменить текст'));
    await t.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      'Новый текст',
    );
    await press(t, find.text('Готово'));
    expect(planOf('first:1')[0][0]['text'], 'Новый текст');
    expect(find.text('Новый текст'), findsOneWidget);
    await planPress(find.byKey(const ValueKey('menu-0-1')));
    await press(t, find.text('В новую неделю'));
    expect(keys().map((w) => w.length), [2, 3, 2, 1]);
    expect(keys().last, [mixed[1]]);
    await planPress(find.byKey(const ValueKey('down-0-0')));
    expect(keys()[0], [mixed[2], mixed[0]]);
    await planPress(find.byKey(const ValueKey('up-0-1')));
    expect(keys()[0], [mixed[0], mixed[2]]);
    await planPress(find.byKey(const ValueKey('up-1-0')));
    expect(keys().take(2), [
      [mixed[0], mixed[2], mixed[3]],
      [mixed[4], mixed[5]],
    ]);
    await planPress(find.byKey(const ValueKey('down-0-2')));
    expect(keys().take(2), [
      [mixed[0], mixed[2]],
      [mixed[3], mixed[4], mixed[5]],
    ]);
  });
  testWidgets('План: отвеченный вопрос убирается с подтверждением', (t) async {
    seed(3);
    final id = materialize('first:1', 0);
    v.put('a:$id:0', {'Ответ': 'Мой ответ'});
    await start(t);
    await press(t, find.text('Шаги'));
    await press(t, find.text('План'));
    await press(t, find.byKey(const ValueKey('menu-0-0')));
    await press(t, find.text('Убрать').last);
    expect(find.text('Убрать вопрос вместе с ответом?'), findsOneWidget);
    await press(t, find.text('Отмена'));
    expect(keys(), [
      ['q1', 'q2', 'q3'],
    ]);
    await press(t, find.byKey(const ValueKey('menu-0-0')));
    await press(t, find.text('Убрать').last);
    await press(t, find.text('Да'));
    expect(keys(), [
      ['q2', 'q3'],
    ]);
    expect(v.get('a:$id:0'), isNull);
  });

  testWidgets('План: «Открыть» переключает текущую неделю', (t) async {
    seed(6);
    await start(t);
    await press(t, find.text('Шаги'));
    await press(t, find.text('План'));
    expect(find.text('Неделя 1 • текущая'), findsOneWidget);
    await press(t, find.text('Открыть'));
    expect(v.get('_week:first:1'), 1);
    expect(find.text('Неделя 2 из 2'), findsOneWidget);
  });

  testWidgets('Мои ответы: «Без ответа» и копирование в буфер', (t) async {
    seed(4);
    final id = materialize('first:1', 0);
    v.put('a:$id:0', {'Ответ': 'Мой ответ'});
    String? copied;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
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
    await start(t);
    await press(t, find.text('Шаги'));
    await reach(t, find.textContaining('Мои ответы'));
    expect(find.text('Мой ответ'), findsOneWidget);
    expect(find.text('Без ответа'), findsNWidgets(2));
    await press(t, find.text('Скопировать ответы'));
    expect(copied, answersText('first:1'));
    expect(
      find.text('Ответы скопированы. Буфер обмена виден другим приложениям.'),
      findsOneWidget,
    );
  });
}
