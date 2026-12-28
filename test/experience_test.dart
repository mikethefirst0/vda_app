import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';
import 'package:vda_app/book.dart';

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
    await t.tap(f);
    await t.pumpAndSettle();
  }

  test('Контакты и расписание не попадают в экспорт', () {
    pref('_peer:test', {'Имя или псевдоним': 'Пример'});
    pref('_reminder:0', 540);
    pref('support:plan', {'Мой следующий небольшой шаг': 'Пауза'});
    expect(v.export(true).keys, ['support:plan']);
    expect(dialNumber('+7 (000) 111-22-33'), '+70001112233');
    expect(dialNumber('номер не задан'), isNull);
    expect(dialNumber('*100#'), isNull);
  });
  test('Напоминания выключены по умолчанию и настраиваются независимо', () {
    final now = DateTime(2026, 12, 25, 9, 15);
    expect(isDue(0, now), isFalse);
    pref('_reminder:0', 555);
    pref('_reminder:1', 1200);
    expect(isDue(0, now.subtract(const Duration(minutes: 1))), isFalse);
    expect(isDue(0, now), isTrue);
    expect(isDue(1, now), isFalse);
    pref('_seen:0', dayNumber(now));
    expect(isDue(0, now), isFalse);
    expect(isDue(0, DateTime(2026, 12, 26, 10)), isTrue);
    expect(timeLabel(555), '09:15');
  });
  testWidgets('План поддержки сохраняется и доступен с главной', (t) async {
    await start(t);
    await press(t, find.text('Мне нужна поддержка'));
    await press(t, find.text('Составить план поддержки'));
    await t.enterText(find.byType(TextField).first, 'Замечаю напряжение');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text('Замечаю напряжение'), findsOneWidget);
    expect(v.get('support:plan')[supportFields.first], 'Замечаю напряжение');
  });
  testWidgets('Из круга чувств к просьбе и записи в журнале', (t) async {
    await start(t);
    openFeelings();
    await t.pumpAndSettle();
    await press(t, find.text('Тревога'));
    await press(t, find.text('Подобрать потребность и просьбу'));
    expect(find.text('Тревога'), findsWidgets);
    await t.ensureVisible(find.text('Отдых'));
    await t.pumpAndSettle();
    await press(t, find.text('Отдых'));
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    final data = v.get(v.ids('request:').single);
    expect(requestText(data), 'Сейчас я чувствую: Тревога. Мне важно: Отдых.');
  });

  testWidgets('В режиме чтения остаются только отмеченные абзацы', (t) async {
    pref('a:example:0', {
      'Ответ': 'Первый абзац\n\nЛичное продолжение',
      'guided': true,
    });
    await start(t);
    prepareReading('example', 1);
    await t.pumpAndSettle();
    expect(find.text('Читать выбранное • 0'), findsOneWidget);
    await press(t, find.text('Первый абзац'));
    await press(t, find.text('Читать выбранное • 1'));
    expect(find.text('Первый абзац'), findsOneWidget);
    expect(find.text('Личное продолжение'), findsNothing);
    expect(v.get('a:example:0')['Ответ'], contains('Личное продолжение'));
  });
  testWidgets('Таймер: выбор длительности, пауза и сброс', (t) async {
    await start(t);
    openTimer();
    await t.pumpAndSettle();
    await press(t, find.text('5 мин'));
    expect(find.text('05:00'), findsOneWidget);
    await press(t, find.text('Начать'));
    await press(t, find.text('Пауза'));
    await press(t, find.text('Сбросить'));
    expect(find.text('Начать'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
  });

  testWidgets('Круг и поиск добавляют несколько слов без перезаписи', (
    t,
  ) async {
    await start(t);
    await press(t, find.text('Заполнить кризисную'));
    await t.enterText(find.byType(TextField).at(1), 'Усталость');
    await press(t, find.text('Все чувства'));
    await press(t, find.text('Злость').first);
    await press(t, find.text('Досада'));
    await press(t, find.text('Ветви'));
    expect(find.text('Тепло'), findsOneWidget);
    await press(t, find.text('Поиск'));
    await t.enterText(find.byType(TextField), 'благод');
    await t.pumpAndSettle();
    await press(t, find.text('Благодарность'));
    await press(t, find.text('Добавить в запись • 2'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Усталость, Досада, Благодарность'), findsOneWidget);
  });
  testWidgets('Шаг 12: личная запись о служении сохраняется в журнале', (
    t,
  ) async {
    await start(t);
    expect(stepExercises.values.map((e) => e.$1).toSet().length, 12);
    stepKit(12);
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('Моё служение'),
      280,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    await press(t, find.text('Моё служение'));
    await t.enterText(find.byType(TextField).first, 'Помощь со встречей');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await press(t, find.text('Практики'));
    await press(t, find.text('Журнал'));
    expect(find.text('Помощь со встречей'), findsOneWidget);
  });

  test('Счётчик календарных дней и короткое превью', () {
    expect(elapsedDays(DateTime(2024, 2, 28, 23), DateTime(2024, 3, 1)), 2);
    expect(elapsedDays(DateTime(2024, 2, 28), DateTime(2024, 2, 28, 21)), 0);
    expect(enteredDate('31.04.2025'), isNull);
    expect(enteredDate('29.02.2024'), DateTime(2024, 2, 29));
    expect([1, 2, 11, 21, 24, 115].map(daysLabel), [
      'день',
      'дня',
      'дней',
      'день',
      'дня',
      'дней',
    ]);
    final data = excerpt(
      'Ежедневник ВДА.\n25 декабря.\nБезмятежность.\n\n«Короткая цитата.»\nБКК, с. 442.\nПродолжение.',
    );
    expect(data.topic, 'Безмятежность');
    expect(data.quote, '«Короткая цитата.»');
  });
  testWidgets('Счётчик: ввод и изменение без создания дубля', (t) async {
    await start(t);
    await press(t, find.text('Практики'));
    await press(t, find.text('Счётчики'));
    await press(t, find.text('Добавить счётчик'));
    await t.enterText(find.byType(TextFormField).first, 'Моя дата');
    await t.enterText(find.byType(TextFormField).last, '01.01.2020');
    await press(t, find.text('Сохранить'));
    expect(find.text('С 01.01.2020'), findsOneWidget);
    await press(t, find.text('Моя дата'));
    await t.enterText(
      find.byType(TextFormField).last,
      dayNumber(DateTime.now()),
    );
    await press(t, find.text('Сохранить'));
    expect(find.text('0 дней'), findsOneWidget);
    expect(v.ids('date:'), hasLength(1));
    await press(t, find.text('Обзор'));
  });
  testWidgets('Журнал: фильтр кризисных и поиск по тексту', (t) async {
    pref('cr:old', {'Ситуация': 'Старая ситуация', 'Мысли': 'Что делать'});
    pref('check:old', {'Мои чувства': 'Радость'});
    await start(t);
    await press(t, find.text('Практики'));
    await press(t, find.text('Журнал'));
    expect(find.text('Радость'), findsOneWidget);
    await press(t, find.text('Кризисные'));
    expect(find.text('Радость'), findsNothing);
    await t.enterText(find.byType(TextField), 'делать');
    await t.pumpAndSettle();
    await press(t, find.text('Старая ситуация'));
    expect(find.text('Что делать'), findsOneWidget);
  });
  testWidgets('Книга скрывает импорт после загрузки', (t) async {
    pref('book:0', {
      'id': 'b',
      'chapters': [
        {
          'title': 'Глава',
          'lines': ['Текст'],
        },
      ],
    });
    await start(t);
    await press(t, find.text('Книги'));
    expect(find.text('Импорт EPUB'), findsNothing);
    expect(find.byTooltip('Действия с книгой'), findsOneWidget);
    await press(t, find.byTooltip('Действия с книгой'));
    expect(find.text('Заменить EPUB'), findsOneWidget);
  });

  testWidgets(
    'Вопросы открыты сразу, просмотр не расходует тройку, ответ сохраняется',
    (t) async {
      pref('pool:first:1', [
        for (int i = 1; i <= 5; i++) {'key': 'x$i', 'text': 'Вопрос $i'},
      ]);
      await start(t);
      await press(t, find.text('Шаги'));
      expect(find.text('Вопрос 1'), findsOneWidget);
      expect(current(), isNull);
      expect(find.text('Большая красная книга'), findsNothing);
      await t.enterText(find.byType(TextField).first, 'Начало ответа');
      await t.pump(const Duration(milliseconds: 600));
      await t.pumpAndSettle();
      expect(v.get('a:${current()}:0')['Ответ'], 'Начало ответа');
      expect(v.ids('set:first:1:'), hasLength(1));
      await press(t, find.text('Сегодня'));
      await press(t, find.text('Текущая работа по шагу'));
      expect(find.text('Начало ответа'), findsOneWidget);
      await t.enterText(find.byType(TextField).first, 'Продолжение');
      await t.pump(const Duration(milliseconds: 600));
      await t.pumpAndSettle();
      expect(v.get('a:${current()}:0')['Ответ'], 'Продолжение');
      expect(v.ids('set:first:1:'), hasLength(1));
    },
  );
  testWidgets('Практика: фокус на первом поле и дополнение без пустой записи', (
    t,
  ) async {
    pref('kid:old', {'Чего я испугался?': 'Прежний ответ'});
    await start(t);
    await press(t, find.text('Практики'));
    await t.ensureVisible(find.text('Внутренний ребёнок'));
    await t.pumpAndSettle();
    await press(t, find.text('Внутренний ребёнок'));
    expect(find.text('Новая запись'), findsNothing);
    expect(
      t
          .widget<EditableText>(find.byType(EditableText).first)
          .focusNode
          .hasFocus,
      true,
    );
    final previous = find.text('Прежний ответ');
    await t.ensureVisible(previous);
    await t.pumpAndSettle();
    await press(t, previous);
    await t.enterText(find.byType(TextField).first, 'Прежний ответ и новое');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(v.get('kid:old')['Чего я испугался?'], 'Прежний ответ и новое');
    expect(v.ids('kid:'), hasLength(1));
  });

  testWidgets('Чтение: свайп, совпадение, возврат к закладке', (t) async {
    pref('_swipe', 'Раздел');
    pref('book:0', {
      'id': 'sample',
      'chapters': [
        {
          'title': 'Первая',
          'lines': ['Первая', 'Начало'],
        },
        {
          'title': 'Вторая',
          'lines': [
            'Вторая',
            for (int i = 0; i < 42; i++) 'Абзац $i',
            'Нужная фраза в тексте',
            'Конец',
          ],
        },
      ],
    });
    await start(t);
    readBook(0);
    await t.pumpAndSettle();
    await t.drag(find.byType(CustomScrollView).last, const Offset(-230, 0));
    await t.pumpAndSettle();
    expect(v.get('pos:sample'), 1);
    await press(t, find.byTooltip('Поиск'));
    await t.enterText(find.byType(TextFormField), 'нужная фраза');
    await press(t, find.text('Готово'));
    await press(t, find.text('Вторая'));
    expect(
      find.text('Нужная фраза в тексте', findRichText: true),
      findsWidgets,
    );
    final span = foundText(
      'Нужная фраза в тексте',
      'нужная фраза',
      const ColorScheme.light(),
    );
    expect(span.children![1].style!.backgroundColor, isNotNull);
    expect(find.byTooltip('Добавить закладку'), findsNothing);
    final line = find.byKey(const ValueKey('sample:1:43'));
    await t.longPressAt(t.getTopLeft(line) + const Offset(24, 12));
    await t.pumpAndSettle();
    await press(t, find.text('Закладка'));
    expect(v.ids('bookmark:sample:'), hasLength(1));
    expect(v.get(v.ids('bookmark:sample:').first)['preview'], 'Нужная');
    await press(t, find.byTooltip('Предыдущий раздел'));
    await press(t, find.byTooltip('Закладки'));
    await press(t, find.text('Вторая'));
    expect(v.get('pos:sample'), 1);
  });
  testWidgets('Старые пометки, короткие отступы, заметка на выбранное слово', (
    t,
  ) async {
    pref('book:0', {
      'id': 'x',
      'chapters': [
        {
          'title': 'Тест',
          'lines': ['Тест', 'Слово после заголовка', 'Вторая строка'],
        },
      ],
    });
    pref('note:x:0:2', {'Комментарий': 'Старый комментарий'});
    pref('mark:x:0:2', true);
    await start(t);
    readBook(0);
    await t.pumpAndSettle();
    final a = find.byKey(const ValueKey('x:0:1')),
        b = find.byKey(const ValueKey('x:0:2'));
    expect(t.getTopLeft(b).dy - t.getBottomLeft(a).dy, lessThanOrEqualTo(4));
    expect(find.text('Старый комментарий'), findsNothing);
    await t.longPressAt(t.getTopLeft(a) + const Offset(20, 12));
    await t.pumpAndSettle();
    await press(t, find.text('Заметка'));
    await t.enterText(find.byType(TextField).last, 'Мой текст');
    await press(t, find.text('Сохранить и закрыть'));
    expect(v.get('note:x:0:1:0:5')['Комментарий'], 'Мой текст');
    await press(t, find.byTooltip('Закладки'));
    expect(find.textContaining('Старый комментарий'), findsOneWidget);
    expect(find.textContaining('Мой текст'), findsOneWidget);
  });
  testWidgets('До входа нельзя открыть личные заметки группы', (t) async {
    pref('_lock', {'salt': 'none'});
    pref('_public', true);
    await start(t);
    await press(t, find.text('Группы'));
    if (find.text('12 Шагов').evaluate().isEmpty) {
      await t.scrollUntilVisible(
        find.text('12 Шагов'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await t.ensureVisible(find.text('12 Шагов'));
    await t.pumpAndSettle();
    await press(t, find.text('12 Шагов'));
    expect(find.text('1 / 12'), findsOneWidget);
    expect(find.byTooltip('Закладки и заметки'), findsNothing);
    expect(find.byType(SelectableText), findsNothing);
  });
  testWidgets('Дерево: опоры зелёные по умолчанию, черты красные', (t) async {
    await start(t);
    await t.scrollUntilVisible(
      find.text('Дерево опор'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    await press(t, find.text('Дерево опор'));
    final leaf = find.byKey(const ValueKey('leaf-0'));
    await t.ensureVisible(leaf);
    await t.pumpAndSettle();
    Color fill() =>
        (t
                    .widget<AnimatedContainer>(
                      find.descendant(
                        of: leaf,
                        matching: find.byType(AnimatedContainer),
                      ),
                    )
                    .decoration
                as BoxDecoration)
            .color!;
    for (int i = 0; i < 14; i++) {
      expect(find.text(traitRows[i][1]), findsOneWidget);
      expect(find.text(traitRows[i][0]), findsNothing);
    }
    expect(fill().g, greaterThan(fill().r));
    await press(t, leaf);
    expect(find.text(traitRows[0][0]), findsOneWidget);
    expect(find.text(traitRows[0][1]), findsNothing);
    expect(fill().r, greaterThan(fill().g));
    await t.ensureVisible(find.text('Показать все опоры'));
    await t.pumpAndSettle();
    await press(t, find.text('Показать все опоры'));
    expect(find.text(traitRows[0][1]), findsOneWidget);
    expect(fill().g, greaterThan(fill().r));
  });
  testWidgets('Главная: черта 14, тёмная тема и скрытие первого дневника', (
    t,
  ) async {
    pref('_theme', 'Тёмная');
    pref('_reading:${dateLabel(DateTime.now())}', {
      'ВДА': {'text': 'ВДА\nДата\nПервый текст'},
      'Внутренний ребёнок': {'text': 'Второй текст'},
    });
    await start(t);
    expect(find.text('Первый текст'), findsOneWidget);
    expect(find.text('14'), findsNothing);
    await t.scrollUntilVisible(
      find.text('Дерево опор'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    await press(t, find.text('Дерево опор'));
    final last = find.byKey(const ValueKey('leaf-13'));
    await t.ensureVisible(last);
    await t.pumpAndSettle();
    await t.longPress(last);
    await t.pumpAndSettle();
    expect(find.text('14 / 14'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.drag(find.byType(ListView).first, const Offset(0, 2000));
    await t.pumpAndSettle();
    await press(t, find.byTooltip('Настроить ежедневники'));
    await press(
      t,
      find.descendant(
        of: find.byKey(const ValueKey('ВДА')),
        matching: find.byType(Switch),
      ),
    );
    expect(v.get('_hide:ВДА'), true);
    expect(v.get('_autoDay'), isNull);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text('Второй текст'), findsOneWidget);
  });
}
