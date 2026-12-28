import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  Future<void> pumpShell(WidgetTester t) async {
    t.view.physicalSize = const Size(420, 1800);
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

  testWidgets(
    'options(): первый вариант выбран по умолчанию и выбор сохраняется',
    (t) async {
      await pumpShell(t);
      page(
        'Проверка выбора',
        () => list([
          options('_pick', ['Альфа', 'Бета', 'Гамма']),
        ]),
      );
      await t.pumpAndSettle();

      ChoiceChip chip(String label) =>
          t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label));
      expect(chip('Альфа').selected, isTrue);
      expect(chip('Бета').selected, isFalse);

      await t.tap(find.text('Бета'));
      await t.pumpAndSettle();

      expect(v.get('_pick'), 'Бета');
      expect(chip('Альфа').selected, isFalse);
      expect(chip('Бета').selected, isTrue);
    },
  );

  testWidgets('Внешний вид: тема, палитра, фон, переходы, шрифт и чтение', (
    t,
  ) async {
    await pumpShell(t);
    appearance();
    await t.pumpAndSettle();

    expect(find.text('Внешний вид'), findsOneWidget);
    expect(find.text('Тёплый фон бумаги'), findsOneWidget);
    expect(find.text('Плавные переходы'), findsOneWidget);
    expect(find.text('Свайп в книге'), findsOneWidget);
    expect(find.text('Масштаб интерфейса'), findsOneWidget);
    expect(find.text('Чтение • 19 пт'), findsOneWidget);
    expect(find.text('Межстрочный интервал  1.38'), findsOneWidget);
    expect(typeSize, 19);
    expect(leading, 1.38);
    expect(motion, isTrue);
    expect(transition, const Duration(milliseconds: 280));

    Future<void> tapText(String label) async {
      final f = find.text(label);
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    expect(
      t
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Системная'))
          .selected,
      isTrue,
    );
    await tapText('Тёмная');
    expect(v.get('_theme'), 'Тёмная');
    expect(
      t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Тёмная')).selected,
      isTrue,
    );

    expect(
      t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Вишня')).selected,
      isTrue,
    );
    await tapText('Море');
    expect(v.get('_palette'), 'Море');
    expect(
      t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Море')).selected,
      isTrue,
    );

    final paper = find.widgetWithText(SwitchListTile, 'Тёплый фон бумаги');
    await t.ensureVisible(paper);
    await t.tap(paper);
    await t.pumpAndSettle();
    expect(v.get('_paper'), isTrue);

    final smooth = find.widgetWithText(SwitchListTile, 'Плавные переходы');
    await t.ensureVisible(smooth);
    await t.tap(smooth);
    await t.pumpAndSettle();
    expect(v.get('_motion'), isFalse);
    expect(motion, isFalse);
    expect(transition, Duration.zero);

    await tapText('Раздел');
    expect(v.get('_swipe'), 'Раздел');

    await tapText('Моно');
    expect(v.get('_font'), 'Моно');
    expect(familyName, isNotNull);

    await tapText('110%');
    expect(v.get('_scale'), '110%');

    final sliders = find.byType(Slider);
    expect(sliders, findsNWidgets(2));
    await t.ensureVisible(sliders.first);
    t.widget<Slider>(sliders.first).onChanged!(25);
    await t.pumpAndSettle();
    expect(v.get('_size'), 25);
    expect(typeSize, 25);
    expect(find.text('Чтение • 25 пт'), findsOneWidget);

    await t.ensureVisible(sliders.last);
    t.widget<Slider>(sliders.last).onChanged!(1.8);
    await t.pumpAndSettle();
    expect(v.get('_leading'), 1.8);
    expect(leading, 1.8);
    expect(find.text('Межстрочный интервал  1.80'), findsOneWidget);

    final light = appTheme(Brightness.light);
    expect(light.scaffoldBackgroundColor, const Color(0xfffff5e0));
    expect(light.textTheme.bodyMedium?.fontFamily, familyName);
    final dark = appTheme(Brightness.dark);
    expect(dark.scaffoldBackgroundColor, isNot(const Color(0xfffff5e0)));
  });

  testWidgets(
    'Мои ежедневники: порядок, скрытие, перетаскивание и автозагрузка',
    (t) async {
      pref('_hide:ВДА', true);
      await pumpShell(t);
      manageFeeds();
      await t.pumpAndSettle();

      expect(find.text('Мои ежедневники'), findsOneWidget);
      expect(find.text('Порядок чтения'), findsOneWidget);
      expect(find.text('Загружать при открытии приложения'), findsOneWidget);
      Finder card(String name) => find.byKey(ValueKey(name));
      Finder inCard(String name, String text) =>
          find.descendant(of: card(name), matching: find.text(text));

      expect(inCard('ВДА', 'Скрыт'), findsOneWidget);
      expect(inCard('Внутренний ребёнок', 'Основной'), findsOneWidget);
      expect(inCard('Мой EPUB', 'Книга не загружена'), findsOneWidget);
      expect(find.text('Загрузить свой EPUB'), findsOneWidget);

      await t.tap(find.text('ВДА'));
      await t.pumpAndSettle();
      expect((v.get('_order') as List).first, 'ВДА');
      expect(v.get('_hide:ВДА'), isFalse);
      expect(inCard('ВДА', 'Основной'), findsOneWidget);

      final hideChild = find.descendant(
        of: card('Внутренний ребёнок'),
        matching: find.byType(Switch),
      );
      await t.ensureVisible(hideChild);
      await t.tap(hideChild);
      await t.pumpAndSettle();
      expect(v.get('_hide:Внутренний ребёнок'), isTrue);
      expect(inCard('Внутренний ребёнок', 'Скрыт'), findsOneWidget);

      final reorderable = t.widget<ReorderableListView>(
        find.byType(ReorderableListView),
      );
      reorderable.onReorderItem!(0, 2);
      await t.pumpAndSettle();
      expect(v.get('_order'), ['Внутренний ребёнок', 'Мой EPUB', 'ВДА']);

      final now = DateTime.now();
      pref('_lastDay', '${now.year}-${now.month}-${now.day}');
      final auto = find.widgetWithText(
        SwitchListTile,
        'Загружать при открытии приложения',
      );
      await t.ensureVisible(auto);
      await t.tap(auto);
      await t.pumpAndSettle();
      expect(v.get('_autoDay'), isTrue);
      expect(fetching, isFalse);
      await t.tap(auto);
      await t.pumpAndSettle();
      expect(v.get('_autoDay'), isFalse);
    },
  );

  test(
    'Обновление ленты не запускается без автозагрузки и повторно за сегодня',
    () async {
      await refreshFeed();
      expect(fetching, isFalse);
      expect(v.get('_lastDay'), isNull);

      pref('_autoDay', true);
      final now = DateTime.now();
      pref('_lastDay', '${now.year}-${now.month}-${now.day}');
      await refreshFeed();
      expect(fetching, isFalse);

      pref('_lastDay', null);
      pref('_hide:ВДА', true);
      pref('_hide:Внутренний ребёнок', true);
      pref('book:2', {'id': 'daily', 'dates': {}, 'chapters': []});
      await refreshFeed();
      expect(fetching, isFalse);
    },
  );

  test(
    'excerpt(): пустой текст, тема из первой строки и обрезка длинной цитаты',
    () {
      expect(excerpt('').topic, '');
      expect(excerpt('').quote, '');
      expect(excerpt('25 декабря.').quote, '');

      expect(
        excerpt('Первая строка\nВторая строка\nТретья строка', epub: true),
        (topic: 'Первая строка', quote: 'Вторая строка'),
      );
      final plain = excerpt('Первая строка\nВторая строка\nТретья строка');
      expect(plain.topic, 'Третья строка');
      expect(plain.quote, '');

      expect(excerpt('25 декабря.\n«Короткая мысль.»\nЕщё строка.'), (
        topic: '',
        quote: '«Короткая мысль.»',
      ));
      expect(
        excerpt(
          'Ежедневник ВДА.\n25 декабря.\nТема без точки.\n'
          'Первое предложение. Второе предложение.',
        ),
        (topic: 'Тема без точки', quote: 'Первое предложение.'),
      );

      final longQuote = '«${List.generate(40, (i) => 'слово$i').join(' ')}»';
      final cut = excerpt('25 декабря.\nТема дня.\n$longQuote');
      expect(cut.topic, 'Тема дня');
      expect(cut.quote.endsWith('…'), isTrue);
      expect(cut.quote.length, lessThanOrEqualTo(110));
      expect(cut.quote, isNot(contains('слово39')));
    },
  );
}
