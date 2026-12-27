import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';
import 'package:vda_app/group_texts.dart';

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

  test('Практики покрывают все двенадцать шагов', () {
    expect(stepExercises.keys, hasLength(17));
    expect(
      stepExercises.values.map((e) => e.$1).toSet(),
      equals({for (int n = 1; n <= 12; n++) n}),
    );
    for (final entry in stepExercises.entries) {
      expect(entry.value.$2.trim(), isNotEmpty, reason: entry.key);
      expect(entry.value.$3, isNotEmpty, reason: entry.key);
      for (final f in entry.value.$3) {
        expect(f.trim(), isNotEmpty, reason: entry.key);
      }
    }
    expect(stepExercises['review']!.$1, 10);
    expect(stepExercises['thanks']!.$1, 10);
    expect(stepExercises['principle']!.$1, 12);
  });

  test('sourceSections: порядок книг, пробелы, регистр и дубли', () {
    v.put('book:1', {
      'chapters': [
        {'title': '  Молитва   Пятого   Шага '},
        {'title': 'Обычная глава'},
      ],
    });
    v.put('book:0', {
      'chapters': [
        {'title': 'молитва пятого шага'},
        {'title': 'Молитва Третьего Шага'},
      ],
    });
    final res = sourceSections(r'^Молитва (Третьего|Пятого|Седьмого) Шага');
    expect(res, hasLength(2));
    expect(res[0].$1, 1);
    expect(res[0].$2, 0);
    expect(res[0].$3, 'Молитва Пятого Шага');
    expect(res[1].$1, 0);
    expect(res[1].$2, 1);
    expect(res[1].$3, 'Молитва Третьего Шага');

    v.rows = {};
    expect(sourceSections('.'), isEmpty);
  });

  test('hasInventory зависит от заданий десятого шага', () {
    expect(hasInventory, isFalse);
    v.put('book:1', {
      'tasks': [
        {'step': 4, 'text': 'Задание'},
      ],
    });
    expect(hasInventory, isFalse);
    v.put('book:1', {
      'tasks': [
        {'step': 10, 'text': 'Вопрос инвентаризации'},
      ],
    });
    expect(hasInventory, isTrue);
  });

  testWidgets('Инструменты 12 шагов: все шаги и их практики', (t) async {
    await pumpShell(t);
    allKits();
    await t.pumpAndSettle();

    expect(find.text('Инструменты 12 шагов'), findsOneWidget);
    for (int n = 1; n <= 12; n++) {
      expect(find.text('Шаг $n'), findsOneWidget);
    }
    expect(find.text('Что в моих силах'), findsOneWidget);
    expect(find.text('Список опор'), findsOneWidget);
    expect(find.text('Отпустить контроль'), findsOneWidget);
    expect(find.text('Инвентаризация страхов'), findsOneWidget);
    expect(find.text('Подготовка к разговору'), findsOneWidget);
    expect(find.text('Черта выживания и её цена'), findsOneWidget);
    expect(find.text('Моя просьба о помощи'), findsOneWidget);
    expect(find.text('Список готовности'), findsOneWidget);
    expect(find.text('Проверка перед возмещением'), findsOneWidget);
    expect(
      find.text(
        'Самоанализ в моменте • Ежедневная инвентаризация • Список благодарностей',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Утреннее намерение • Карточка поддержки'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Поделиться опытом • Моё служение • Принципы в повседневной жизни',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Шаг 12: передача опыта, служение и чтение источников', (
    t,
  ) async {
    v.put('book:0', {
      'chapters': [
        {'title': '  Основная   мысль Двенадцатого   Шага '},
        {'title': 'Отдавать то, что получили'},
        {'title': 'Посторонняя глава'},
      ],
      'steps': {'12': 5},
      'tasks': <dynamic>[],
    });
    v.put('book:1', {
      'chapters': [
        {'title': 'Служение — это любовь'},
        {'title': 'Ещё глава'},
      ],
    });
    await pumpShell(t, size: const Size(420, 2600));
    stepKit(12);
    await t.pumpAndSettle();

    expect(find.text('Шаг 12 • инструменты'), findsOneWidget);
    expect(find.text(readings['12steps']![11]), findsOneWidget);
    expect(find.text('Как передавать опыт'), findsOneWidget);
    expect(find.text('Что можно сделать для группы'), findsOneWidget);
    expect(find.text('Где проходит граница'), findsOneWidget);
    expect(find.textContaining('Говорите о том, что помогло'), findsOneWidget);
    expect(find.textContaining('Встретить новичка'), findsOneWidget);
    expect(find.textContaining('Спросите, хочет ли человек'), findsOneWidget);
    expect(find.text('Поделиться опытом'), findsOneWidget);
    expect(find.text('Моё служение'), findsOneWidget);
    expect(find.text('Принципы в повседневной жизни'), findsOneWidget);
    expect(find.text('Пример ведения собрания'), findsOneWidget);
    expect(find.text('Основная мысль Двенадцатого Шага'), findsOneWidget);
    expect(find.text('Отдавать то, что получили'), findsOneWidget);
    expect(find.text('Служение — это любовь'), findsOneWidget);
    expect(find.text('Посторонняя глава'), findsNothing);
    expect(find.text('Ещё глава'), findsNothing);
    expect(find.text(books[0]), findsNWidgets(2));
    expect(find.text(books[1]), findsOneWidget);
    expect(find.text('${books[0]} • шаг 12'), findsOneWidget);
    expect(find.text('${books[1]} • шаг 12'), findsNothing);
    expect(find.text('12 Шагов'), findsOneWidget);
  });

  testWidgets('Шаг 4: тетрадь и семейное дерево без книги', (t) async {
    await pumpShell(t, size: const Size(420, 1800));
    stepKit(4);
    await t.pumpAndSettle();

    expect(find.text('Шаг 4 • инструменты'), findsOneWidget);
    expect(find.text(readings['12steps']![3]), findsOneWidget);
    expect(find.text('Инвентаризация страхов'), findsOneWidget);
    expect(find.text('Семейное дерево'), findsOneWidget);
    expect(find.text('Инвентаризация обид'), findsOneWidget);
    expect(find.text('Таблицы из тетради'), findsNothing);
    expect(find.text('14 характерных особенностей'), findsNothing);
    expect(find.text('12 Шагов'), findsOneWidget);
  });

  testWidgets('Шаг 4 и 10 с Жёлтой тетрадью: таблицы и вопросы', (t) async {
    v.put('book:1', {
      'chapters': <dynamic>[],
      'tasks': [
        {'step': 4, 'text': 'Упражнение'},
        {'step': 10, 'text': 'Вопрос инвентаризации'},
      ],
      'tables': <String, dynamic>{},
    });
    await pumpShell(t, size: const Size(420, 2400));
    stepKit(4);
    await t.pumpAndSettle();
    expect(find.text('Таблицы из тетради'), findsOneWidget);

    await t.pageBack();
    await t.pumpAndSettle();
    stepKit(10);
    await t.pumpAndSettle();
    expect(find.text('Шаг 10 • инструменты'), findsOneWidget);
    expect(find.text('Самоанализ в моменте'), findsOneWidget);
    expect(find.text('Ежедневная инвентаризация'), findsOneWidget);
    expect(find.text('Список благодарностей'), findsOneWidget);
    expect(find.text('Вопросы Жёлтой тетради'), findsOneWidget);

    await t.tap(find.text('Вопросы Жёлтой тетради'));
    await t.pumpAndSettle();
    expect(find.text('Инвентаризация • шаг 10'), findsOneWidget);
    expect(find.text('Вопрос инвентаризации'), findsOneWidget);
    expect(find.text('Упражнение'), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('Инвентаризация без Жёлтой тетради открывает ежедневную', (
    t,
  ) async {
    await pumpShell(t, size: const Size(420, 2400));
    fullInventory();
    await t.pumpAndSettle();

    expect(find.text('10 • Ежедневная инвентаризация'), findsOneWidget);
    for (final f in stepExercises['review']!.$3) {
      expect(find.text(f), findsOneWidget);
    }
    expect(find.byType(TextField), findsNWidgets(7));
  });

  testWidgets('Шаг 9: предупреждение и список возмещения', (t) async {
    await pumpShell(t, size: const Size(420, 1800));
    stepKit(9);
    await t.pumpAndSettle();

    expect(
      find.text(
        'При риске вреда можно отложить контакт. Запись в списке не обязывает связываться с человеком.',
      ),
      findsOneWidget,
    );
    expect(find.text('Проверка перед возмещением'), findsOneWidget);
    expect(find.text('Список возмещения ущерба'), findsOneWidget);
    expect(find.text('Семейное дерево'), findsNothing);
    expect(find.text('Молитвы и медитации'), findsNothing);
  });

  testWidgets('Шаги 1, 6 и 11: свои и общие инструменты', (t) async {
    await pumpShell(t, size: const Size(420, 1800));

    stepKit(1);
    await t.pumpAndSettle();
    expect(find.text('Что в моих силах'), findsOneWidget);
    expect(find.text('Семейное дерево'), findsOneWidget);
    expect(find.text('Молитвы и медитации'), findsNothing);
    await t.pageBack();
    await t.pumpAndSettle();

    stepKit(6);
    await t.pumpAndSettle();
    expect(find.text('Черта выживания и её цена'), findsOneWidget);
    expect(find.text('14 характерных особенностей'), findsOneWidget);
    expect(find.text('Семейное дерево'), findsNothing);
    await t.pageBack();
    await t.pumpAndSettle();

    stepKit(11);
    await t.pumpAndSettle();
    expect(find.text('Утреннее намерение'), findsOneWidget);
    expect(find.text('Карточка поддержки'), findsOneWidget);
    expect(find.text('Тихая пауза'), findsOneWidget);
    expect(find.text('Молитвы и медитации'), findsOneWidget);
  });

  testWidgets('Молитвы и медитации: пустое состояние и найденные тексты', (
    t,
  ) async {
    await pumpShell(t, size: const Size(420, 2000));
    prayers();
    await t.pumpAndSettle();

    expect(find.text('Молитвы и медитации'), findsOneWidget);
    expect(find.text('Молитва о душевном покое'), findsOneWidget);
    expect(find.text('Базовый текст ВДА'), findsOneWidget);
    expect(
      find.text(
        'Загрузите свою БКК или Жёлтую тетрадь, чтобы открыть молитвы шагов 3, 5 и 7.',
      ),
      findsOneWidget,
    );
    expect(find.text('Молитвы по шагам'), findsNothing);
    expect(find.text('Тишина и размышление'), findsOneWidget);
    expect(find.text('Тихая пауза'), findsOneWidget);

    await t.pageBack();
    await t.pumpAndSettle();
    v.put('book:1', {
      'chapters': [
        {'title': 'Молитва Пятого Шага'},
        {'title': 'Обычный текст'},
      ],
    });
    v.put('book:0', {
      'chapters': [
        {'title': 'Молитва третьего   шага'},
        {'title': 'Только сегодня'},
        {'title': 'Прочее'},
      ],
    });
    prayers();
    await t.pumpAndSettle();

    expect(find.text('Молитвы по шагам'), findsOneWidget);
    expect(
      find.text(
        'Загрузите свою БКК или Жёлтую тетрадь, чтобы открыть молитвы шагов 3, 5 и 7.',
      ),
      findsNothing,
    );
    expect(find.text('Молитва Пятого Шага'), findsOneWidget);
    expect(find.text('Молитва третьего шага'), findsOneWidget);
    expect(find.text('Только сегодня'), findsOneWidget);
    expect(find.text('Прочее'), findsNothing);
    expect(find.text(books[0]), findsNWidgets(2));
    expect(find.text(books[1]), findsOneWidget);
  });
}
