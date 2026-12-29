import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

const shots = bool.fromEnvironment('SHOTS');

Future<void> fonts() async {
  final text = FontLoader('Roboto');
  for (final f in ['segoeui.ttf', 'segoeuib.ttf', 'seguisb.ttf']) {
    final file = File('C:/Windows/Fonts/$f');
    if (file.existsSync()) {
      text.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
    }
  }
  await text.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File(
            'C:/src/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
          ).readAsBytesSync(),
        ),
      ),
    );
  await icons.load();
}

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });
  Future<void> start(WidgetTester t) async {
    if (shots) {
      await fonts();
    }
    t.view.physicalSize = shots ? const Size(720, 1560) : const Size(360, 1200);
    t.view.devicePixelRatio = shots ? 2 : 1;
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

  Future<void> shot(WidgetTester t, String name) async {
    if (shots) {
      await expectLater(
        find.byType(App),
        matchesGoldenFile('../build/shots/$name.png'),
      );
    }
  }

  test('Блоки главной: порядок по умолчанию, скрытие и возврат', () {
    expect(homeOrder(), homeDefault);
    expect(homeOrder(), isNot(contains('parts')));
    setHomeBlock('tree', false);
    expect(homeOrder(), isNot(contains('tree')));
    setHomeBlock('parts', true);
    expect(homeOrder().last, 'parts');
    pref('_home', ['step', 'нет такого', 'day']);
    expect(homeOrder(), ['step', 'day']);
    expect(v.export(true).keys, isNot(contains('_home')));
    pref('_home', null);
    expect(homeOrder(), homeDefault);
  });

  test('Сводка недели считает записи, чувства и ответы по шагам', () {
    final monday = weekStart(DateTime(2026, 12, 23, 15));
    expect(monday, DateTime(2026, 12, 21));
    expect(weekLabel(monday), '21–27 декабря');
    expect(weekLabel(DateTime(2026, 12, 28)), '28 декабря – 3 января');
    int at(int day, int hour) =>
        DateTime(2026, 12, day, hour).microsecondsSinceEpoch;
    v.put('cr:${at(21, 9)}', {'Мои чувства': 'Страх, обида'});
    v.put('cr:${at(23, 9)}', {'Мои чувства': 'страх'});
    v.put('check:${at(23, 20)}', {'Мои чувства': 'Радость'});
    v.put('cr:${at(27, 23)}', {'Ситуация': 'Вечер воскресенья'});
    v.put('cr:${at(28, 1)}', {'Мои чувства': 'Следующая неделя'});
    v.put('cr:${at(22, 1)}', {'Мои чувства': ''});
    v.put('review:${monday.microsecondsSinceEpoch}', {
      reviewFields.first: 'Не считается записью',
    });
    final stats = WeekStats(monday);
    expect(stats.entries, hasLength(4));
    expect(stats.perDay, [1, 0, 2, 0, 0, 0, 1]);
    expect(stats.activeDays, 3);
    expect(stats.feelings.first.key, 'Страх');
    expect(stats.feelings.first.value, hasLength(2));
    expect(stats.kinds.first.key, 'Кризисная');
    expect(WeekStats(DateTime(2026, 12, 14)).empty, isTrue);
  });

  testWidgets('Главная: новые блоки, настройка скрывает дерево', (t) async {
    await start(t);
    expect(find.text('Карточки самоуспокоения'), findsOneWidget);
    expect(find.text('Обзор недели'), findsOneWidget);
    await shot(t, '30-home');
    await t.scrollUntilVisible(
      find.text('Настроить главный экран'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await press(t, find.text('Настроить главный экран'));
    await shot(t, '31-builder');
    final row = find.byKey(const ValueKey('home-tree'));
    await t.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await press(t, find.descendant(of: row, matching: find.byType(Switch)));
    expect(homeOrder(), isNot(contains('tree')));
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.drag(find.byType(ListView).first, const Offset(0, -900));
    await t.pumpAndSettle();
    expect(find.text('Дерево опор'), findsNothing);
    expect(find.text('Настроить главный экран'), findsOneWidget);
  });

  testWidgets('Карточки самоуспокоения: листание и своя карточка', (t) async {
    await start(t);
    await press(t, find.text('Карточки самоуспокоения'));
    expect(find.text(calmCards.first.$1), findsOneWidget);
    expect(find.text('1 из ${calmCards.length}'), findsOneWidget);
    await shot(t, '32-calm');
    await press(t, find.byTooltip('Следующая карточка'));
    expect(find.text('2 из ${calmCards.length}'), findsOneWidget);
    await press(t, find.text('Своя карточка'));
    await t.enterText(find.byType(TextFormField), 'Обнять кота');
    await press(t, find.text('Готово'));
    expect(v.get('calm'), ['Обнять кота']);
    expect(find.text('Обнять кота'), findsOneWidget);
    expect(find.text('1 из ${calmCards.length + 1}'), findsOneWidget);
  });

  testWidgets('Обзор недели открывается с главной и сохраняет заметку', (
    t,
  ) async {
    final now = DateTime.now();
    v.put('cr:${now.microsecondsSinceEpoch}', {'Мои чувства': 'Тревога'});
    await start(t);
    await press(t, find.text('Обзор недели'));
    expect(find.text(weekLabel(weekStart(now))), findsOneWidget);
    expect(find.text('Тревога • 1'), findsOneWidget);
    await shot(t, '33-week');
    await press(t, find.text('Что я замечаю'));
    await t.enterText(find.byType(TextField).first, 'Больше пауз');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    final id = 'review:${weekStart(now).microsecondsSinceEpoch}';
    expect(v.get(id)[reviewFields.first], 'Больше пауз');
    await press(t, find.byTooltip('Предыдущая неделя'));
    expect(find.textContaining('За эту неделю записей нет'), findsOneWidget);
  });
}
