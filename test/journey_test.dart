import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';
import 'package:vda_app/book.dart';

Finder selectableContaining(String part) => find.byWidgetPredicate(
  (w) =>
      w is SelectableText &&
      ((w.data ?? w.textSpan?.toPlainText() ?? '').contains(part)),
);

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/url_launcher'),
          (call) async => false,
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/url_launcher'),
          null,
        );
  });

  Future<void> pumpShell(
    WidgetTester t, {
    Size size = const Size(420, 1600),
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

  test('Этапы пути любящего родителя: восемь шагов по три строки', () {
    expect(parentStages, hasLength(8));
    for (final stage in parentStages) {
      expect(stage, hasLength(3));
      for (final line in stage) {
        expect(line.trim(), isNotEmpty);
      }
    }
    expect(parentStages.first.first, 'Безопасное место');
    expect(parentStages.last.first, 'Ежедневная забота');
    expect(parentStages.last.last, 'Что я повторю завтра?');
  });

  testWidgets('Путь любящего родителя: пустое состояние и импорт', (t) async {
    await pumpShell(t);
    parentPath();
    await t.pumpAndSettle();

    expect(find.text('Путь любящего родителя'), findsOneWidget);
    expect(
      find.textContaining('Авторский маршрут для самостоятельной работы'),
      findsOneWidget,
    );
    expect(find.text('Импортировать путеводитель • EPUB'), findsOneWidget);
    expect(find.text('Открыть мой путеводитель'), findsNothing);
    expect(find.text('Вопросы по главам путеводителя'), findsNothing);
    expect(find.text('Рабочие листы и аудио ACA'), findsOneWidget);
    expect(
      find.text('Официальные дополнительные материалы на английском'),
      findsOneWidget,
    );
    expect(find.byType(SwitchListTile), findsNothing);
  });

  testWidgets('Путь любящего родителя: главы путеводителя включают вопросы', (
    t,
  ) async {
    v.put('book:3', {
      'id': 'journey-guide-1',
      'chapters': [
        {'title': 'Глава 1. Начало'},
        {'title': 'Глава 2. Продолжение'},
        {'title': 'Глава 3. Итог'},
      ],
      'questions': [],
    });
    await pumpShell(t);
    parentPath();
    await t.pumpAndSettle();

    expect(find.text('Открыть мой путеводитель'), findsOneWidget);
    expect(find.text('Импортировать путеводитель • EPUB'), findsNothing);
    expect(find.text('Вопросы по главам путеводителя'), findsOneWidget);
    expect(t.widget<SwitchListTile>(find.byType(SwitchListTile)).value, isTrue);

    await t.tap(find.text('Вопросы по главам путеводителя'));
    await t.pumpAndSettle();
    expect(v.get('_lpguide'), isFalse);
    expect(
      t.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );
  });

  testWidgets('Путь любящего родителя: подходящие главы книг и фильтр длины', (
    t,
  ) async {
    final longTitle =
        'Любящим родителем: ${List.filled(5, 'очень длинный заголовок').join(' ')}';
    expect(longTitle.length, greaterThan(100));
    v.put('book:1', {
      'id': 'journey-b1',
      'chapters': [
        {'title': 'Как стать любящим родителем'},
        {'title': 'Обычная глава'},
      ],
    });
    v.put('book:0', {
      'id': 'journey-b0',
      'chapters': [
        {'title': longTitle},
        {'title': 'Письмо любящим родителем'},
      ],
    });
    await pumpShell(t);
    parentPath();
    await t.pumpAndSettle();

    expect(find.text('Как стать любящим родителем'), findsOneWidget);
    expect(find.text(books[1]), findsOneWidget);
    expect(find.text('Письмо любящим родителем'), findsOneWidget);
    expect(find.text(books[0]), findsOneWidget);
    expect(find.text('Обычная глава'), findsNothing);
    expect(find.text(longTitle), findsNothing);
  });

  testWidgets('Тетрадь шага 4: упражнения, таблицы и мои записи', (t) async {
    v.put('book:1', {
      'id': 'journey-yellow',
      'tasks': [
        {'step': 3, 'text': 'Задание третьего шага', 'c': 0},
        {'step': 4, 'text': 'Упражнение про обиды', 'c': 5},
        {'step': 4, 'text': 'Второе упражнение', 'c': 7},
      ],
      'tables': {
        '1': [
          ['Кто', 'Что'],
        ],
      },
    });
    await pumpShell(t, size: const Size(420, 2000));
    workbookForms();
    await t.pumpAndSettle();

    expect(find.text('Шаг 4 • упражнения'), findsOneWidget);
    expect(find.text('Задание третьего шага'), findsNothing);
    expect(find.text('Упражнение про обиды'), findsOneWidget);
    expect(find.text('Второе упражнение'), findsOneWidget);
    expect(find.text('Открыть в тетради'), findsNWidgets(2));
    expect(find.text('Заполнить таблицу 1'), findsOneWidget);
    expect(find.text('Кто • Что'), findsOneWidget);
    expect(find.text('Заполнить таблицу 2'), findsNothing);
    expect(find.text('Мои записи'), findsNWidgets(2));

    await t.tap(find.text('Заполнить таблицу 1'));
    await t.pumpAndSettle();
    expect(find.text('Упражнение про обиды'), findsOneWidget);
    expect(find.text('Кто'), findsOneWidget);
    expect(find.text('Что'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets('Чтение дня: кэш канала, ссылка, мысли и закладки', (t) async {
    final day = DateTime(2026, 12, 27);
    final date = dateLabel(day);
    v.put('_reading:$date', {
      'ВДА': {
        'text': 'Первый абзац ежедневника.\n\nВторой абзац.',
        'url': 'https://t.me/vda_vesna/321',
        'published': '2026-12-27',
      },
    }, history: false);
    v.put('_hide:Внутренний ребёнок', true, history: false);
    await pumpShell(t, size: const Size(420, 1800));
    dayReading(day);
    await t.pumpAndSettle();

    expect(find.text('Чтение • $date'), findsOneWidget);
    expect(find.byTooltip('Закладки и заметки'), findsOneWidget);
    expect(find.text('Мои ежедневники'), findsOneWidget);
    expect(find.text('ВДА'), findsOneWidget);
    expect(
      selectableContaining('Первый абзац ежедневника.\nВторой абзац.'),
      findsOneWidget,
    );
    expect(find.text('Группа «Весна» • 2026-12-27'), findsOneWidget);
    expect(find.text('Мои мысли'), findsOneWidget);
    // The reading is cached, so the t.me refresh prompt is hidden.
    expect(find.text('Обновить с t.me'), findsNothing);
    expect(find.text('Посмотреть публикации в канале'), findsOneWidget);
    expect(find.text('Официальное чтение ACA • английский'), findsOneWidget);
    expect(find.textContaining('Не удалось получить чтение'), findsNothing);
  });

  testWidgets('Чтение дня: без данных канала показывается ошибка загрузки', (
    t,
  ) async {
    final day = DateTime(2026, 12, 27);
    final date = dateLabel(day);
    v.put('_reading:$date', <String, dynamic>{}, history: false);
    await pumpShell(t, size: const Size(420, 1200));
    dayReading(day);
    await t.pumpAndSettle();

    expect(
      find.textContaining('Не удалось получить чтение на эту дату'),
      findsOneWidget,
    );
    expect(find.text('Мои мысли'), findsNothing);
    expect(find.text('Обновить с t.me'), findsOneWidget);
  });

  testWidgets('Чтение дня: «Мой EPUB» открывается без запроса к сети', (
    t,
  ) async {
    final day = DateTime(2026, 12, 27);
    final date = dateLabel(day);
    v.put('_hide:ВДА', true, history: false);
    v.put('_hide:Внутренний ребёнок', true, history: false);
    v.put('book:2', {
      'id': 'journey-daily',
      'dates': {date: 1},
      'chapters': [
        {'title': 'Начало'},
        {'title': '27 декабря'},
      ],
    });
    await pumpShell(t, size: const Size(420, 1200));
    dayReading(day);
    await t.pumpAndSettle();

    expect(find.text('Мой EPUB'), findsOneWidget);
    expect(find.textContaining('Не удалось получить чтение'), findsNothing);
    expect(find.text('Обновить с t.me'), findsNothing);
    expect(find.text('Посмотреть публикации в канале'), findsOneWidget);
  });

  test('Импорт личных книг не выполняется вне Android', () async {
    await importPersonalBooks();
    expect(v.rows, isEmpty);
  });

  testWidgets('Путь любящего родителя: внешние материалы показывают ошибку', (
    t,
  ) async {
    await pumpShell(t);
    parentPath();
    await t.pumpAndSettle();

    await t.tap(find.text('Рабочие листы и аудио ACA'));
    await t.pumpAndSettle();
    expect(find.text('Не удалось открыть ссылку'), findsOneWidget);
  });

  testWidgets('Чтение дня: мысли сохраняются, ссылки показывают ошибку', (
    t,
  ) async {
    final day = DateTime(2026, 12, 27);
    final date = dateLabel(day);
    v.put('_reading:$date', {
      'ВДА': {
        'text': 'Первый абзац ежедневника.',
        'url': 'https://t.me/vda_vesna/321',
        'published': '2026-12-27',
      },
    }, history: false);
    v.put('_hide:Внутренний ребёнок', true, history: false);
    await pumpShell(t, size: const Size(420, 1800));
    dayReading(day);
    await t.pumpAndSettle();

    await t.tap(find.text('Мои мысли'));
    await t.pumpAndSettle();
    expect(find.text('Что откликнулось'), findsOneWidget);
    expect(find.text('Что попробую сегодня'), findsOneWidget);
    await t.enterText(find.byType(TextField).first, 'Помогло выдохнуть');
    await t.enterText(find.byType(TextField).last, 'Попробую паузу');
    await t.pageBack();
    await t.pumpAndSettle();
    final saved = v.get('reflection-day:2026:$date:ВДА');
    expect(saved['Что откликнулось'], 'Помогло выдохнуть');
    expect(saved['Что попробую сегодня'], 'Попробую паузу');

    for (final label in [
      'Группа «Весна» • 2026-12-27',
      'Посмотреть публикации в канале',
      'Официальное чтение ACA • английский',
    ]) {
      await t.tap(find.text(label));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('Не удалось открыть ссылку'), findsOneWidget);
    }
  });

  testWidgets('Чтение дня: плитка «Мой EPUB» открывает книгу на дате', (
    t,
  ) async {
    final day = DateTime(2026, 12, 27);
    final date = dateLabel(day);
    v.put('_hide:ВДА', true, history: false);
    v.put('_hide:Внутренний ребёнок', true, history: false);
    v.put('book:2', {
      'id': 'journey-daily-2',
      'dates': {date: 1},
      'chapters': [
        {
          'title': 'Начало',
          'lines': ['Первая глава'],
        },
        {
          'title': '27 декабря',
          'lines': ['Текст выбранного дня'],
        },
      ],
    });
    await pumpShell(t, size: const Size(400, 900));
    dayReading(day);
    await t.pumpAndSettle();

    await t.tap(find.text('Мой EPUB'));
    await t.pumpAndSettle();
    expect(selectableContaining('Текст выбранного дня'), findsOneWidget);
    expect(selectableContaining('Первая глава'), findsNothing);
  });

  testWidgets('Чтение дня: без кэша запрос к каналу завершается ошибкой', (
    t,
  ) async {
    final day = DateTime(2026, 12, 27);
    await pumpShell(t, size: const Size(420, 1200));
    dayReading(day);
    await t.pumpAndSettle();

    expect(
      find.textContaining('Не удалось получить чтение на эту дату'),
      findsOneWidget,
    );
    expect(find.text('Мои мысли'), findsNothing);
    await t.tap(find.text('Обновить с t.me'));
    await t.pump();
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await t.pumpAndSettle();
    expect(
      find.textContaining('Не удалось получить чтение на эту дату'),
      findsOneWidget,
    );
  });
}
