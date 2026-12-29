import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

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

  Map<String, dynamic> preamble(String title, String text) => {
    'title': title,
    'text': text,
    'speaker': false,
    'source': 'manual',
  };

  testWidgets('Преамбула следует тону страницы', (t) async {
    pref('_rtheme', 'Ночь');
    await start(t);
    openSpeakerPreamble();
    await t.pumpAndSettle();
    expect(
      t.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      const Color(0xff121212),
    );
    final theme = Theme.of(t.element(find.text(L.preSpeakerTitle)));
    expect(theme.brightness, Brightness.dark);
    expect(theme.colorScheme.surface, const Color(0xff121212));
    expect(theme.colorScheme.onSurface, const Color(0xffd9d4cb));
    expect(theme.colorScheme.onSurfaceVariant, const Color(0xff9d978e));
    expect(
      appTheme(Brightness.light).colorScheme.surface,
      isNot(const Color(0xff121212)),
    );
    final title = t.widget<Text>(find.text(L.preSpeakerTitle));
    expect(title.style?.color, const Color(0xff9d978e));
    final para = t.widget<SelectableText>(find.byType(SelectableText).first);
    expect(para.style?.color, const Color(0xffd9d4cb));
    expect(para.style?.fontSize, typeSize);
  });

  testWidgets('Оформление из преамбулы меняет тон и шрифт', (t) async {
    await start(t);
    openSpeakerPreamble();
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
    await tap(t, find.byTooltip('Уменьшить шрифт'));
    expect(v.get('_size'), before);
  });

  testWidgets('Закладки и заметки преамбулы следуют тону страницы', (t) async {
    pref('_rtheme', 'Серая');
    pref(
      'preamble:77',
      preamble('Своя преамбула', 'Первый абзац\nВторой абзац'),
    );
    pref('bookmark:preamble-77:0:0', {
      'c': 0,
      'i': 0,
      'preview': 'Первый абзац',
      'title': 'Закладка в преамбуле',
    });
    pref('note:preamble-77:0:1', {
      'c': 0,
      'i': 1,
      'preview': 'Второй абзац',
      'title': 'Заметка к преамбуле',
      'Комментарий': 'Моя заметка',
    });
    await start(t);
    openPreamble('77');
    await t.pumpAndSettle();
    await tap(t, find.byTooltip('Закладки и заметки'));
    expect(find.text('Закладки и заметки'), findsOneWidget);
    final list = Theme.of(t.element(find.text('Закладки и заметки')));
    expect(list.brightness, Brightness.dark);
    expect(list.scaffoldBackgroundColor, const Color(0xff48484b));
    expect(list.colorScheme.onSurface, const Color(0xffeeeeee));
    expect(list.colorScheme.onSurfaceVariant, const Color(0xffd4d4d8));
    await tap(t, find.text('Закладка в преамбуле'));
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
  });

  testWidgets('Тон «Как в приложении» оставляет преамбуле тему приложения', (
    t,
  ) async {
    await start(t);
    openSpeakerPreamble();
    await t.pumpAndSettle();
    final app = appTheme(Brightness.light).colorScheme;
    final theme = Theme.of(t.element(find.text(L.preSpeakerTitle)));
    expect(theme.colorScheme.surface, app.surface);
    expect(theme.colorScheme.onSurface, app.onSurface);
    expect(
      t.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      app.surface,
    );
  });

  testWidgets('Своя преамбула открывается в оформлении читателя', (t) async {
    pref('_rtheme', 'Бумага');
    pref(
      'preamble:77',
      preamble('Наша преамбула', 'Первый абзац\nВторой абзац'),
    );
    pref('bookmark:preamble-77:0:1', {
      'c': 0,
      'i': 1,
      'preview': 'Второй абзац',
      'title': 'Закладка из своей преамбулы',
    });
    await start(t);
    openPreamble('77');
    await t.pumpAndSettle();
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.text('Наша преамбула'), findsOneWidget);
    expect(
      find.textContaining('Первый абзац', findRichText: true),
      findsWidgets,
    );
    expect(
      find.textContaining('Второй абзац', findRichText: true),
      findsWidgets,
    );
    expect(find.text(L.preSpeakerBadge), findsNothing);
    expect(find.text('Изменить'), findsOneWidget);
    expect(find.text('Экспортировать'), findsOneWidget);
    expect(find.text('Удалить'), findsOneWidget);
    expect(
      t.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      const Color(0xfff8f1e3),
    );
    await tap(t, find.byTooltip('Закладки и заметки'));
    expect(find.text('Закладка из своей преамбулы'), findsOneWidget);
  });

  testWidgets('Публичная преамбула скрывает оформление и закладки', (t) async {
    pref('_rtheme', 'Бумага');
    await start(t);
    openSpeakerPreamble(public: true);
    await t.pumpAndSettle();
    expect(find.text(L.preSpeakerTitle), findsOneWidget);
    expect(find.byTooltip('Оформление'), findsNothing);
    expect(find.byTooltip('Закладки и заметки'), findsNothing);
    expect(find.byType(SelectableText), findsWidgets);
    expect(
      t.widget<SelectableText>(find.byType(SelectableText).first).data,
      contains('Добро пожаловать на спикерское собрание'),
    );
    expect(find.text('Изменить'), findsNothing);
    expect(find.text('Удалить'), findsNothing);
    await t.scrollUntilVisible(
      find.text(L.preHintSpeaker),
      400,
      scrollable: find.byType(Scrollable).last,
      maxScrolls: 60,
    );
    await t.pumpAndSettle();
    expect(find.text(L.preHintSpeaker), findsOneWidget);
    expect(
      t.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      const Color(0xfff8f1e3),
    );
  });
}
