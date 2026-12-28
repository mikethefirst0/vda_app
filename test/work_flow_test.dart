import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

Finder selectableContaining(String part) => find.byWidgetPredicate(
  (w) =>
      w is SelectableText &&
      ((w.data ?? w.textSpan?.toPlainText() ?? '').contains(part)),
);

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

  Future<void> pumpSteps(
    WidgetTester t, {
    Size size = const Size(420, 1900),
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        scaffoldMessengerKey: msg,
        theme: appTheme(Brightness.light),
        home: Scaffold(
          body: ListenableBuilder(listenable: v, builder: (_, _) => steps()),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> pumpTools(
    WidgetTester t, {
    Size size = const Size(420, 1200),
  }) async {
    t.view.physicalSize = size;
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
            builder: (_, _) => list(questionTools()),
          ),
        ),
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

  Future<void> submit(WidgetTester t, String value) async {
    await t.enterText(find.byType(TextFormField), value);
    await t.pump();
    await t.tap(find.text('Готово'));
    await t.pumpAndSettle();
  }

  testWidgets(
    'Выбор вопросов: без книги показывает подсказку для обеих дорожек',
    (t) async {
      await pumpShell(t);
      selectQuestions();
      await t.pumpAndSettle();
      expect(
        find.text(
          'Сначала загрузите Жёлтую тетрадь или добавьте вопросы вручную',
        ),
        findsOneWidget,
      );

      pref('_track', 'parent');
      selectQuestions();
      await t.pumpAndSettle();
      expect(
        find.text(
          'Сначала загрузите путеводитель в разделе «Книги» или добавьте вопросы вручную',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Выбор вопросов из Жёлтой тетради фильтрует по шагу и добавляет отмеченные',
    (t) async {
      pref('pool:first:1', [
        {'key': 'yellow:0:0', 'text': 'Уже в очереди'},
      ]);
      pref('book:1', {
        'id': 'yellow',
        'chapters': [
          {
            'title': 'Глава 1',
            'lines': ['Текст'],
            'step': 1,
          },
          {
            'title': 'Глава 2',
            'lines': ['Текст'],
            'step': 2,
          },
        ],
        'steps': {'1': 0},
        'questions': [
          {'c': 0, 'i': 0, 'text': 'Первый вопрос'},
          {'c': 0, 'i': 1, 'text': 'Второй вопрос'},
          {'c': 1, 'i': 0, 'text': 'Чужой шаг'},
        ],
      });
      await pumpShell(t);
      selectQuestions();
      await t.pumpAndSettle();

      expect(find.text('Пункты • Шаг 1'), findsOneWidget);
      expect(find.text('Первый вопрос'), findsOneWidget);
      expect(find.text('Второй вопрос'), findsOneWidget);
      expect(find.text('Чужой шаг'), findsNothing);

      await press(t, find.text('Первый вопрос'));
      await press(t, find.text('Второй вопрос'));
      expect(find.text('Добавить: 2'), findsOneWidget);
      await press(t, find.text('Первый вопрос'));
      expect(find.text('Добавить: 1'), findsOneWidget);
      await press(t, find.text('Первый вопрос'));
      expect(find.text('Добавить: 2'), findsOneWidget);
      await press(t, find.text('Добавить: 2'));

      expect(find.text('Пункты • Шаг 1'), findsNothing);
      final pool = v.get('pool:first:1') as List;
      expect(pool.map((q) => q['key']), ['yellow:0:0', 'yellow:0:1']);
      expect(pool.last['text'], 'Второй вопрос');
    },
  );

  testWidgets('Выбор вопросов из путеводителя на дорожке родителя', (t) async {
    pref('_track', 'parent');
    pref('book:3', {
      'id': 'guide',
      'chapters': [
        {
          'title': 'Глава 1',
          'lines': ['Текст'],
        },
      ],
      'questions': [
        {'c': 0, 'i': 0, 'text': 'Вопрос путеводителя'},
      ],
    });
    await pumpShell(t);
    selectQuestions();
    await t.pumpAndSettle();

    expect(find.text('Пункты • Тема 1'), findsOneWidget);
    await press(t, find.text('Вопрос путеводителя'));
    expect(find.text('Добавить: 1'), findsOneWidget);
    await press(t, find.text('Добавить: 1'));
    final pool = v.get('pool:first:lp:1') as List;
    final added = pool.where((q) => q['key'] == 'guide:0:0').toList();
    expect(added, hasLength(1));
    expect(added.single['text'], 'Вопрос путеводителя');
  });

  testWidgets(
    'Малая группа: без недели не открывается, а с неделей показывает ответы и режимы',
    (t) async {
      await pumpShell(t);
      meeting();
      await t.pumpAndSettle();
      expect(find.textContaining('Малая группа'), findsNothing);

      pref('pool:first:1', [
        {'key': 'q1', 'text': 'Вопрос 1'},
        {'key': 'q2', 'text': 'Вопрос 2'},
      ]);
      final week = materialize('first:1', 0);
      v.put('a:$week:0', {'Ответ': 'Мой ответ', 'Пусто': '', 'Число': 5});
      meeting();
      await t.pumpAndSettle();

      expect(find.text('Малая группа • Шаг 1'), findsOneWidget);
      expect(find.text('Вопрос 1'), findsOneWidget);
      expect(find.text('Вопрос 2'), findsNothing);
      expect(selectableContaining('Мой ответ'), findsOneWidget);
      expect(selectableContaining('Пусто'), findsNothing);
      expect(selectableContaining('5'), findsNothing);

      await press(t, find.text('Пункт 2'));
      expect(find.text('Вопрос 1'), findsNothing);
      expect(find.text('Вопрос 2'), findsOneWidget);
      expect(selectableContaining('Мой ответ'), findsNothing);

      await press(t, find.text('Общий лист'));
      expect(find.text('Вопрос 1'), findsOneWidget);
      expect(find.text('Вопрос 2'), findsOneWidget);
      expect(find.text('Пункт 1'), findsNothing);
      expect(find.text('Пункт 2'), findsNothing);
      expect(selectableContaining('Мой ответ'), findsOneWidget);

      await press(t, find.text('Что я готов прочитать'));
      expect(find.text('Что я готов прочитать'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();

      await press(t, find.text('Ответить или дополнить').first);
      expect(find.text('Пункт 1'), findsOneWidget);
      expect(find.text('Вопрос 1'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();

      await press(t, find.text('Скрыть ответы'));
      expect(find.text('Ответить или дополнить'), findsNothing);
      expect(find.text('Что я готов прочитать'), findsNothing);
      expect(selectableContaining('Мой ответ'), findsNothing);
      expect(find.text('Вопрос 1'), findsOneWidget);

      await press(t, find.text('Заметка после встречи'));
      expect(find.text('После встречи'), findsOneWidget);
      expect(find.text('Что откликнулось'), findsOneWidget);
      expect(find.text('Что хочу попробовать'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
    },
  );

  testWidgets('Ручной вопрос: добавление, пустой ввод и отмена', (t) async {
    await pumpShell(t);

    final added = manualQuestion();
    await t.pumpAndSettle();
    expect(find.text('Текст пункта'), findsOneWidget);
    await submit(t, 'Свой вопрос');
    await added;
    expect((v.get('pool:first:1') as List).single['text'], 'Свой вопрос');

    final empty = manualQuestion();
    await t.pumpAndSettle();
    await submit(t, '');
    await empty;
    expect(v.get('pool:first:1'), hasLength(1));

    final cancelled = manualQuestion();
    await t.pumpAndSettle();
    await t.tap(find.text('Отмена'));
    await t.pumpAndSettle();
    await cancelled;
    expect(v.get('pool:first:1'), hasLength(1));
  });

  testWidgets('Очередь вопросов: переименование в неделе, удаление и отмена', (
    t,
  ) async {
    pref('pool:first:1', [
      {'key': 'q1', 'text': 'Первый вопрос'},
      {'key': 'q2', 'text': 'Второй вопрос'},
    ]);
    final week = materialize('first:1', 0);
    v.put('set:first:1:extra', [
      {'key': 'q9', 'text': 'Другой'},
    ]);
    await pumpTools(t);

    await press(t, find.text('Проверить очередь • 2'));
    expect(find.text('Очередь'), findsOneWidget);
    expect(find.text('Первый вопрос'), findsOneWidget);
    expect(find.text('Второй вопрос'), findsOneWidget);

    await press(t, find.text('Первый вопрос'));
    expect(find.text('Изменить или очистить для удаления'), findsOneWidget);
    await submit(t, 'Обновлённый вопрос');

    expect(v.get('pool:first:1')[0]['text'], 'Обновлённый вопрос');
    expect(v.get(week)[0]['text'], 'Обновлённый вопрос');
    expect(v.get(week)[1]['text'], 'Второй вопрос');
    expect(v.get('set:first:1:extra')[0]['text'], 'Другой');

    await press(t, find.text('Второй вопрос'));
    await submit(t, '');
    final pool = v.get('pool:first:1') as List;
    expect(pool, hasLength(1));
    expect(pool.single['text'], 'Обновлённый вопрос');

    await press(t, find.text('Обновлённый вопрос'));
    await t.tap(find.text('Отмена'));
    await t.pumpAndSettle();
    expect(v.get('pool:first:1'), hasLength(1));
  });

  testWidgets(
    'Своя тема на дорожке родителя добавляется и не дублируется пустой',
    (t) async {
      pref('_track', 'parent');
      await pumpTools(t);

      expect(find.text('Выбрать вопросы из путеводителя'), findsOneWidget);
      expect(find.text('Добавить свою тему'), findsOneWidget);

      await press(t, find.text('Добавить свою тему'));
      expect(find.text('Название темы'), findsOneWidget);
      await submit(t, '  Моя тема  ');
      expect(v.get('lpunits'), ['Моя тема']);
      expect(unit(), 9);
      expect(parentUnits().last, 'Моя тема');

      await press(t, find.text('Добавить свою тему'));
      await submit(t, '   ');
      expect(v.get('lpunits'), hasLength(1));

      await press(t, find.text('Добавить свою тему'));
      await t.tap(find.text('Отмена'));
      await t.pumpAndSettle();
      expect(v.get('lpunits'), hasLength(1));
    },
  );

  testWidgets('Круг: выбор существующего и создание нового', (t) async {
    pref('round:second', 'Второй круг');
    await pumpShell(t);

    chooseRound();
    await t.pumpAndSettle();
    expect(find.text('Продолжить или начать заново'), findsOneWidget);
    expect(find.text('Первый круг'), findsOneWidget);
    expect(find.text('Второй круг'), findsOneWidget);
    expect(find.text('Новый круг'), findsOneWidget);

    await press(t, find.text('Второй круг'));
    expect(roundId(), 'second');
    expect(find.text('Продолжить или начать заново'), findsNothing);

    chooseRound();
    await t.pumpAndSettle();
    await press(t, find.text('Новый круг'));
    expect(find.text('Название круга'), findsOneWidget);
    await submit(t, '');
    expect(roundId(), 'second');
    expect(find.text('Продолжить или начать заново'), findsOneWidget);

    await press(t, find.text('Новый круг'));
    await t.tap(find.text('Отмена'));
    await t.pumpAndSettle();
    expect(find.text('Продолжить или начать заново'), findsOneWidget);

    await press(t, find.text('Новый круг'));
    await submit(t, 'Третий круг');
    expect(find.text('Продолжить или начать заново'), findsNothing);
    expect(roundName(), 'Третий круг');
    expect(roundId(), isNot('second'));
    expect(roundId(), isNot('first'));
    expect(step(), 1);
    expect(unit(), 1);
  });

  testWidgets(
    'Шаги: пустой шаг, размышление и сворачиваемая запись черновика',
    (t) async {
      await pumpSteps(t);

      expect(
        find.text('Для размышления • авторская подсказка'),
        findsOneWidget,
      );
      expect(find.text(prompt()), findsOneWidget);
      expect(find.text('Добавить свой вопрос'), findsOneWidget);
      expect(find.text('Инструменты шага 1'), findsOneWidget);
      expect(find.text('Упражнение 1 • семейное дерево'), findsOneWidget);

      await press(t, find.byTooltip('Развернуть ответ'));
      expect(find.text('Мои размышления'), findsOneWidget);
      expect(find.text('Запись'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();

      await t.enterText(find.byType(TextField).first, 'Черновик мысли');
      await t.pump();
      await t.pumpWidget(const SizedBox());
      await t.pump();
      expect(v.get('reflection:first:1')['Запись'], 'Черновик мысли');
    },
  );

  testWidgets('Шаги: переключение шага, упражнения и материалы', (t) async {
    pref('book:1', {
      'id': 'yellow',
      'chapters': [
        {
          'title': 'Глава 1',
          'lines': ['Текст главы'],
        },
      ],
      'steps': {'4': 0},
      'tasks': [
        {'step': 4, 'c': 0, 'i': 0, 'section': 'Раздел', 'text': 'Задание'},
      ],
    });
    await pumpSteps(t);

    await press(t, find.byType(DropdownButton<int>));
    await t.tap(find.text('Шаг 2').last);
    await t.pumpAndSettle();
    expect(step(), 2);
    expect(find.text('Инструменты шага 2'), findsOneWidget);
    expect(find.text('Упражнение 1 • семейное дерево'), findsNothing);

    pref('_step', 4);
    await t.pumpAndSettle();
    expect(find.text('Инструменты шага 4'), findsOneWidget);
    expect(find.text('Упражнения и таблицы из тетради'), findsOneWidget);
    expect(find.text('Семейное дерево'), findsOneWidget);
    expect(find.text('Инвентаризация обид'), findsOneWidget);

    await press(t, find.text('Инструменты шага 4'));
    expect(find.text('Шаг 4 • инструменты'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();

    await press(t, find.text('Упражнения и таблицы из тетради'));
    expect(find.text('Шаг 4 • упражнения'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();

    await press(t, find.text('Семейное дерево'));
    expect(find.text('Семейное дерево'), findsOneWidget);
    expect(find.text('Добавить человека'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();

    await press(t, find.text('Инвентаризация обид'));
    expect(find.text('Шаг 4 • обиды'), findsOneWidget);
    expect(find.text('Новая ситуация'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();

    pref('_step', 8);
    await t.pumpAndSettle();
    await press(t, find.text('Ущерб и возмещение'));
    expect(find.text('С чистого листа'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();

    pref('_step', 10);
    await t.pumpAndSettle();
    await press(t, find.text('Вечерний обзор'));
    expect(find.text('Сегодня'), findsOneWidget);
    expect(find.text('За что я себе благодарен?'), findsOneWidget);
    expect(find.text('Где мне было трудно?'), findsOneWidget);
    expect(find.text('Что можно исправить завтра?'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();

    await press(t, find.text('Материалы по шагу'));
    await press(t, find.widgetWithText(ListTile, 'Жёлтая тетрадь'));
    expect(find.textContaining('Раздел 1 из 1'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
  });

  testWidgets('Шаги дорожки родителя: темы, практики и материалы', (t) async {
    pref('_track', 'parent');
    pref('_unit', 9);
    v.put('lpunits', ['Своя тема']);
    await pumpSteps(t);

    expect(find.text('Своя тема'), findsOneWidget);
    expect(find.text('Практики любящего родителя'), findsOneWidget);
    expect(find.textContaining('Инструменты шага'), findsNothing);
    expect(find.text('Для размышления • авторская подсказка'), findsOneWidget);

    await press(t, find.byType(DropdownButton<int>));
    await t.tap(find.text('1. Безопасное место').last);
    await t.pumpAndSettle();
    expect(unit(), 1);
    expect(find.text('Неделя 1 из 2'), findsOneWidget);
    expect(find.text(parentQuestions[0][0]), findsOneWidget);
    expect(find.text('Практики любящего родителя'), findsOneWidget);

    await press(t, find.text('Практики любящего родителя'));
    expect(find.text('Безопасное место'), findsOneWidget);
    expect(find.text('Где я могу выдохнуть?'), findsOneWidget);
    await press(t, find.text('Безопасное место'));
    expect(find.text('Безопасное место'), findsOneWidget);
    expect(find.text('Где я могу выдохнуть?'), findsOneWidget);
    expect(
      find.text('Что я могу изменить вокруг себя прямо сейчас?'),
      findsOneWidget,
    );
    await t.pageBack();
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();

    await press(t, find.text('Материалы'));
    expect(find.text('Путеводитель по любящему родителю'), findsOneWidget);
    await press(t, find.text('Материалы любящего родителя'));
    expect(find.text('Путь любящего родителя'), findsOneWidget);
    expect(find.text('Импортировать путеводитель • EPUB'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();

    await press(t, find.text(prompt()));
    expect(find.text('Мои размышления'), findsOneWidget);
    expect(find.text('Запись'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
  });

  testWidgets(
    'Шаги: невыполненная неделя переводит вперёд, а ответ по схеме открывает форму',
    (t) async {
      pref('pool:first:1', [
        for (int i = 1; i <= 4; i++) {'key': 'q$i', 'text': 'Вопрос $i'},
      ]);
      final week = materialize('first:1', 0);
      v.put('a:$week:0', {'Ответ': 'Готово'});
      await pumpSteps(t);

      expect(find.text('Ответы: 1 из 3 • всего 1 из 4'), findsOneWidget);
      await press(t, find.text('Перейти к неделе 2'));
      expect(find.text('Неделя 2 из 2'), findsOneWidget);
      expect(find.text('Вопрос 4'), findsOneWidget);

      pref('_week:first:1', 0);
      await t.pumpAndSettle();
      expect(find.text('Неделя 1 из 2'), findsOneWidget);

      await press(t, find.byTooltip('Развернуть ответ').first);
      expect(find.text('Пункт 1'), findsOneWidget);
      expect(find.text('Готово'), findsOneWidget);
      expect(find.text('Ответ по схеме'), findsOneWidget);
      expect(
        t
            .widget<SwitchListTile>(
              find.widgetWithText(SwitchListTile, 'Ответ по схеме'),
            )
            .value,
        isFalse,
      );
      await t.pageBack();
      await t.pumpAndSettle();

      await press(t, find.text('Ответ по схеме').first);
      expect(find.text('Пункт 1'), findsOneWidget);
      expect(
        t
            .widget<SwitchListTile>(
              find.widgetWithText(SwitchListTile, 'Ответ по схеме'),
            )
            .value,
        isTrue,
      );
      await t.pageBack();
      await t.pumpAndSettle();
    },
  );
}
