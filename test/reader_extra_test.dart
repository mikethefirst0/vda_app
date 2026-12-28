import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

const _png =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    pref('book:0', {
      'id': 'r',
      'chapters': [
        {
          'title': 'Первый',
          'lines': ['Первый', for (int i = 1; i <= 40; i++) 'Абзац номер $i'],
        },
        {
          'title': 'Второй',
          'lines': ['Второй', 'Начало второго'],
        },
      ],
    });
  });

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(400, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
    readBook(0);
    await t.pumpAndSettle();
  }

  testWidgets('Оглавление открывает выбранный раздел', (t) async {
    await start(t);
    await t.tap(find.byIcon(Icons.format_list_bulleted));
    await t.pumpAndSettle();
    expect(find.text('Оглавление'), findsWidgets);
    expect(find.text('Первый'), findsWidgets);
    await t.tap(find.text('Второй').last);
    await t.pumpAndSettle();
    expect(v.get('pos:r'), 1);
    expect(find.text('Конец книги'), findsOneWidget);
  });

  testWidgets('Поиск находит фразу, открывает место и сбрасывает запрос', (
    t,
  ) async {
    await start(t);
    await t.tap(find.byTooltip('Поиск'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField), 'Начало');
    await t.tap(find.text('Готово'));
    await t.pumpAndSettle();
    expect(find.text('Найдено: 1'), findsOneWidget);
    await t.tap(find.text('Второй').first);
    await t.pumpAndSettle();
    expect(v.get('pos:r'), 1);
    expect(v.get('posline:r'), 1);
    expect(find.byType(InputChip), findsOneWidget);
    expect(find.text('Начало'), findsOneWidget);
    t.widget<InputChip>(find.byType(InputChip)).onDeleted!();
    await t.pumpAndSettle();
    expect(find.byType(InputChip), findsNothing);
  });

  testWidgets('Поиск пустой строки и отсутствие совпадений', (t) async {
    await start(t);
    await t.tap(find.byTooltip('Поиск'));
    await t.pumpAndSettle();
    await t.tap(find.text('Готово'));
    await t.pumpAndSettle();
    expect(find.text('Найдено: 0'), findsNothing);

    await t.tap(find.byTooltip('Поиск'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField), 'нет такой фразы');
    await t.tap(find.text('Готово'));
    await t.pumpAndSettle();
    expect(find.text('Найдено: 0'), findsOneWidget);
    expect(find.text('В книге нет такой фразы'), findsOneWidget);
  });

  testWidgets('Горизонтальный свайп листает раздел и страницу', (t) async {
    pref('_swipe', 'Раздел');
    await start(t);
    await t.drag(find.byType(CustomScrollView), const Offset(-160, 0));
    await t.pumpAndSettle();
    expect(v.get('pos:r'), 1);

    pref('_swipe', 'Страница');
    pref('pos:r', 0);
    pref('posline:r', 0);
    await t.tap(find.byType(BackButton).last);
    await t.pumpAndSettle();
    readBook(0);
    await t.pumpAndSettle();
    expect(v.get('pos:r'), 0);
    await t.drag(find.byType(CustomScrollView), const Offset(-160, 0));
    await t.pumpAndSettle();
    expect(v.get('pos:r'), 0);
    expect(v.get('posline:r') as int, greaterThan(0));
  });

  testWidgets('Иллюстрация в книге открывается на весь экран', (t) async {
    pref('book:0', {
      'id': 'pic',
      'chapters': [
        {
          'title': 'Первая',
          'lines': ['Первая', 'Иллюстрация', 'Текст после'],
        },
      ],
      'illustrations': {'Иллюстрация': _png},
    });
    await start(t);
    expect(find.byType(Image), findsOneWidget);
    final detector = t.widget<GestureDetector>(
      find
          .ancestor(
            of: find.byType(Image),
            matching: find.byType(GestureDetector),
          )
          .first,
    );
    detector.onTap!();
    await t.pumpAndSettle();
    expect(find.text('Иллюстрация'), findsWidgets);
    expect(find.byType(InteractiveViewer), findsOneWidget);
  });

  testWidgets('Полноэкранное чтение запоминается и переключается', (t) async {
    pref('_fullread', true);
    await start(t);
    expect(find.byTooltip('Поиск'), findsNothing);
    expect(find.byTooltip('Показать панель'), findsOneWidget);
    await t.tap(find.byTooltip('Показать панель'));
    await t.pumpAndSettle();
    expect(v.get('_fullread'), isFalse);
    expect(find.byTooltip('Поиск'), findsOneWidget);

    pref('_fullread', true);
    nav.currentState!.pop();
    await t.pumpAndSettle();
    readBook(0);
    await t.pumpAndSettle();
    nav.currentState!.pop();
    await t.pumpAndSettle();
    expect(find.byType(Scaffold), findsWidgets);
  });
}
