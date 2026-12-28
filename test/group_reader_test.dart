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

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(400, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets('Групповой текст следует тону страницы', (t) async {
    pref('_rtheme', 'Ночь');
    await start(t);
    openGroup('12steps');
    await t.pumpAndSettle();
    expect(
      t.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      const Color(0xff121212),
    );
    final theme = Theme.of(t.element(find.text('12 Шагов').first));
    expect(theme.brightness, Brightness.dark);
    expect(theme.colorScheme.surface, const Color(0xff121212));
    expect(theme.colorScheme.onSurface, const Color(0xffd9d4cb));
    expect(theme.colorScheme.onSurfaceVariant, const Color(0xff9d978e));
    expect(
      appTheme(Brightness.light).colorScheme.surface,
      isNot(const Color(0xff121212)),
    );
    final para = t.widget<SelectableText>(find.byType(SelectableText).first);
    expect(para.style?.color, const Color(0xffd9d4cb));
    expect(para.style?.fontSize, typeSize);
    await tap(t, find.text('Следующий текст'));
    expect(find.text('12 Традиций'), findsOneWidget);
    expect(
      t.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      const Color(0xff121212),
    );
  });

  testWidgets('Оформление из группового читателя меняет тон и шрифт', (
    t,
  ) async {
    await start(t);
    openGroup('12steps');
    await t.pumpAndSettle();
    await tap(t, find.byTooltip('Оформление'));
    await tap(t, find.bySemanticsLabel('Тема страницы: Бумага'));
    expect(v.get('_rtheme'), 'Бумага');
    expect(
      t.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      const Color(0xfff8f1e3),
    );
    final before = typeSize;
    await tap(t, find.byTooltip('Увеличить шрифт'));
    expect(v.get('_size'), before + 1);
    final para = t.widget<SelectableText>(find.byType(SelectableText).first);
    expect(para.style?.fontSize, before + 1);
  });

  testWidgets('Закладки и заметки группового читателя следуют тону страницы', (
    t,
  ) async {
    pref('_rtheme', 'Серая');
    pref('bookmark:group-12steps:0:1', {
      'c': 0,
      'i': 1,
      'preview': readings['12steps']![1],
      'title': 'Закладка в шаге',
    });
    pref('note:group-12steps:0:2', {
      'c': 0,
      'i': 2,
      'preview': readings['12steps']![2],
      'title': 'Заметка к шагу',
      'Комментарий': 'Моя заметка',
    });
    await start(t);
    openGroup('12steps');
    await t.pumpAndSettle();
    await tap(t, find.byTooltip('Закладки и заметки'));
    expect(find.text('Закладки и заметки'), findsOneWidget);
    final list = Theme.of(t.element(find.text('Закладки и заметки')));
    expect(list.brightness, Brightness.dark);
    expect(list.scaffoldBackgroundColor, const Color(0xff48484b));
    expect(list.colorScheme.onSurface, const Color(0xffeeeeee));
    expect(list.colorScheme.onSurfaceVariant, const Color(0xffc2c2c6));
    await tap(t, find.text('Закладка в шаге'));
    expect(find.text('Фрагмент'), findsOneWidget);
    final fragment = Theme.of(t.element(find.text('Фрагмент')));
    expect(fragment.scaffoldBackgroundColor, const Color(0xff48484b));
    expect(fragment.colorScheme.onSurface, const Color(0xffeeeeee));
    await tap(t, find.byType(BackButton));
    expect(find.text('Закладки и заметки'), findsOneWidget);
    await tap(t, find.textContaining('Моя заметка'));
    expect(find.text('Заметка'), findsOneWidget);
    expect(find.text('Комментарий'), findsOneWidget);
    final editor = Theme.of(t.element(find.text('Заметка')));
    expect(editor.scaffoldBackgroundColor, const Color(0xff48484b));
    expect(editor.colorScheme.onSurface, const Color(0xffeeeeee));
    await tap(t, find.byType(BackButton));
    expect(
      Theme.of(
        t.element(find.text('Закладки и заметки')),
      ).scaffoldBackgroundColor,
      const Color(0xff48484b),
    );
  });

  testWidgets('Тон «Как в приложении» оставляет читателю тему приложения', (
    t,
  ) async {
    await start(t);
    openGroup('12steps');
    await t.pumpAndSettle();
    final app = appTheme(Brightness.light).colorScheme;
    final theme = Theme.of(t.element(find.text('12 Шагов').first));
    expect(theme.colorScheme.surface, app.surface);
    expect(theme.colorScheme.onSurface, app.onSurface);
    expect(
      t.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      app.surface,
    );
  });

  testWidgets('Мой список открывается в оформлении читателя', (t) async {
    pref('_rtheme', 'Бумага');
    pref('bookmark:group-custom:4:1', {
      'c': 4,
      'i': 1,
      'preview': readings['laundry_list']![1],
      'title': 'Пункт из моего списка',
    });
    await start(t);
    openGroup('custom', parts: ['laundry_list', 'other-list']);
    await t.pumpAndSettle();
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.text('Мой список'), findsOneWidget);
    expect(
      t.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      const Color(0xfff8f1e3),
    );
    expect(find.text('14 характерных особенностей'), findsWidgets);
    expect(find.text('Другой список'), findsWidgets);
    expect(find.text('Следующий текст'), findsNothing);
    expect(find.text('Предыдущий текст'), findsNothing);
    await tap(t, find.byTooltip('Закладки и заметки'));
    expect(find.text('Пункт из моего списка'), findsOneWidget);
  });

  testWidgets('Публичный читатель скрывает оформление и закладки', (t) async {
    pref('_rtheme', 'Бумага');
    await start(t);
    openGroup('the_problem', public: true);
    await t.pumpAndSettle();
    expect(find.text('Проблема'), findsOneWidget);
    expect(find.byTooltip('Оформление'), findsNothing);
    expect(find.byTooltip('Закладки и заметки'), findsNothing);
    expect(find.byTooltip('Предыдущий пункт'), findsOneWidget);
    expect(find.byTooltip('Следующий пункт'), findsOneWidget);
    expect(find.text('Предыдущий текст'), findsOneWidget);
    expect(find.text('Следующий текст'), findsOneWidget);
    expect(
      t.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      const Color(0xfff8f1e3),
    );
    final count = readings['the_problem']!.length;
    expect(find.text('1 / $count'), findsOneWidget);
    await tap(t, find.byTooltip('Следующий пункт'));
    expect(find.text('2 / $count'), findsOneWidget);
  });

  testWidgets('В начало и границы пунктов работают как в читалке', (t) async {
    await start(t);
    openGroup('12steps');
    await t.pumpAndSettle();
    final toStart = find.widgetWithIcon(IconButton, Icons.first_page);
    expect(t.widget<IconButton>(toStart).onPressed, isNull);
    await tap(t, find.byTooltip('Следующий пункт'));
    await tap(t, find.byTooltip('Следующий пункт'));
    expect(find.text('3 / 12'), findsOneWidget);
    expect(t.widget<IconButton>(toStart).onPressed, isNotNull);
    await tap(t, toStart);
    expect(find.text('1 / 12'), findsOneWidget);
    expect(t.widget<IconButton>(toStart).onPressed, isNull);
    await tap(t, find.byType(BackButton));
    openGroup('aca-serenity-prayer');
    await t.pumpAndSettle();
    final left = find.widgetWithIcon(IconButton, Icons.chevron_left);
    expect(t.widget<IconButton>(left).onPressed, isNull);
    final right = find.widgetWithIcon(IconButton, Icons.chevron_right);
    expect(t.widget<IconButton>(right).onPressed, isNotNull);
  });

  testWidgets('Номер пункта нажимается в области не меньше 48dp', (t) async {
    await start(t);
    openGroup('12steps');
    await t.pumpAndSettle();
    final badge = find
        .ancestor(
          of: find.descendant(
            of: find.byType(GroupReader),
            matching: find.text('2'),
          ),
          matching: find.byType(InkWell),
        )
        .first;
    final size = t.getSize(badge);
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    await tap(t, badge);
    expect(find.text('2 / 12'), findsOneWidget);
  });
}
