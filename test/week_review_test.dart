import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  test('Сводка недели учитывает ответы по шагам и итоги недель', () {
    final monday = weekStart(DateTime(2026, 12, 23, 15));
    int at(int day, int hour) =>
        DateTime(2026, 12, day, hour).microsecondsSinceEpoch;
    Map<String, dynamic> row(dynamic value, int t) => {
      'v': value,
      't': t,
      'h': <dynamic>[],
    };

    v.rows['a:plan:0'] = row({'Ответ': 'Да'}, at(21, 9));
    v.rows['a:plan:1'] = row({'Ответ': '   '}, at(22, 9));
    v.rows['a:plan:2'] = row({'Ответ': 'Прошлая неделя'}, at(14, 9));
    v.rows['weeknote:3'] = row({'Итог': 'Меньше спешки'}, at(23, 20));
    v.rows['weeknote:4'] = row({'Итог': ''}, at(24, 20));
    v.rows['weeknote:5'] = row({'Итог': 'Старое'}, at(5, 20));

    final stats = WeekStats(monday);
    expect(stats.entries, isEmpty);
    expect(stats.answers, 1);
    expect(stats.notes, ['weeknote:3']);
    expect(stats.empty, isFalse);

    final other = WeekStats(DateTime(2026, 12, 7));
    expect(other.entries, isEmpty);
    expect(other.answers, 0);
    expect(other.notes, isEmpty);
    expect(other.empty, isTrue);
  });

  testWidgets('Обзор недели показывает ответы и итоги, листает недели', (
    t,
  ) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final now = DateTime.now();
    v.put('check:${now.microsecondsSinceEpoch}', {
      'Мои чувства': 'Страх',
      '_topics': ['Работа'],
    });
    v.put('a:plan:0', {'Ответ': 'Да'});
    v.put('weeknote:3', {'Итог': 'Меньше спешки', 'Пусто': '  ', 'Балл': 5});

    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        scaffoldMessengerKey: msg,
        theme: appTheme(Brightness.light),
        home: const Scaffold(body: WeekReview()),
      ),
    );
    await t.pumpAndSettle();

    expect(find.textContaining('ответов по шагам: 1'), findsOneWidget);
    expect(find.text('Чувства'), findsOneWidget);
    expect(find.text('Страх • 1'), findsOneWidget);
    expect(find.text('Метки ситуаций'), findsOneWidget);
    expect(find.text('Работа • 1'), findsOneWidget);
    expect(find.text('Практики'), findsOneWidget);
    expect(find.text('Итоги недель по шагам'), findsOneWidget);
    expect(find.text('Итог: Меньше спешки'), findsOneWidget);
    expect(find.textContaining('Пусто:'), findsNothing);
    expect(find.textContaining('Балл:'), findsNothing);

    await t.tap(find.byTooltip('Предыдущая неделя'));
    await t.pumpAndSettle();
    expect(find.textContaining('За эту неделю записей нет'), findsOneWidget);

    await t.tap(find.byTooltip('Следующая неделя'));
    await t.pumpAndSettle();
    expect(find.text('Итог: Меньше спешки'), findsOneWidget);
  });
}
