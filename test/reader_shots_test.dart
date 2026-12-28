// Reader screenshots for design review. Run:
// flutter test test/reader_shots_test.dart --update-goldens --dart-define=SHOTS=true
// Output goes to build/reader_shots/ (ignored by git).
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

const shots = bool.fromEnvironment('SHOTS');

Future<void> load(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final file = File(f);
    if (file.existsSync()) {
      loader.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
  }
  await loader.load();
}

Future<void> fonts() async {
  await load('Roboto', [
    'C:/Windows/Fonts/segoeui.ttf',
    'C:/Windows/Fonts/segoeuib.ttf',
    'C:/Windows/Fonts/seguisb.ttf',
  ]);
  await load('Georgia', [
    'C:/Windows/Fonts/georgia.ttf',
    'C:/Windows/Fonts/georgiab.ttf',
  ]);
  await load('MaterialIcons', [
    'C:/src/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
}

/// Demo text written for these screenshots; not ACA literature.
const paragraphs = [
  'Утро начинается не с будильника, а с первого честного вопроса: как я себя чувствую? Иногда ответ приходит сразу, иногда приходится немного подождать, прислушаться к телу и дыханию.',
  'Можно не торопиться. Чашка чая, окно, несколько спокойных вдохов. Ничего не нужно заслуживать, чтобы позволить себе эту паузу.',
  'Когда внутри шумно, полезно записать три слова, которые описывают состояние. Не объяснять и не оценивать — только назвать.',
  'Потом стоит выбрать одно маленькое дело на сегодня. Не план на всю жизнь, а один шаг, который действительно по силам.',
  'Если день пойдёт не так, это не провал. Это просто день, в котором можно снова вернуться к себе и начать с того места, где вы сейчас.',
  'Вечером полезно оглянуться назад и заметить хотя бы одно мгновение, когда стало чуть легче. Такие мгновения складываются в опору.',
];

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    pref('book:0', {
      'id': 'demo',
      'chapters': [
        for (final title in [
          'Вступление',
          'Тихое утро',
          'Слова для чувств',
          'Один маленький шаг',
          'Вечерний взгляд назад',
        ])
          {
            'title': title,
            'lines': [title, ...paragraphs, ...paragraphs.reversed],
          },
      ],
    });
    pref('pos:demo', 1);
  });

  Future<void> open(WidgetTester t) async {
    await fonts();
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
    readBook(0);
    await t.pumpAndSettle();
  }

  Future<void> shot(WidgetTester t, String name) => expectLater(
    find.byType(App),
    matchesGoldenFile('../build/reader_shots/$name.png'),
  );

  testWidgets('reader shots', (t) async {
    await open(t);
    await shot(t, '1-default');

    pref('_rtheme', 'Бумага');
    pref('_font', 'Книжный');
    await t.pumpAndSettle();
    await shot(t, '2-paper-serif');

    await t.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await t.pumpAndSettle();
    await shot(t, '3-paper-scrolled');

    await t.tap(find.byTooltip('Оформление'));
    await t.pumpAndSettle();
    await shot(t, '4-sheet');
    await t.tapAt(const Offset(180, 60));
    await t.pumpAndSettle();
    expect(find.text('Тема страницы'), findsNothing);

    pref('_rtheme', 'Ночь');
    await t.pumpAndSettle();
    await t.drag(find.byType(CustomScrollView), const Offset(0, -6000));
    await t.pumpAndSettle();
    await shot(t, '5-night-end');

    pref('_rtheme', 'Серая');
    pref('_font', 'Системный');
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.format_list_bulleted));
    await t.pumpAndSettle();
    await shot(t, '6-contents');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();

    pref('_rtheme', 'Белая');
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Во весь экран'));
    await t.pumpAndSettle();
    await shot(t, '7-full-white');
  }, skip: !shots);
}
