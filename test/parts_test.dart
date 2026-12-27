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
    t.view.physicalSize = shots ? const Size(720, 1560) : const Size(360, 780);
    t.view.devicePixelRatio = shots ? 2 : 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
  }

  Future<void> press(WidgetTester t, Finder f) async {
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

  test('Диалог: один на день, реплики читаются обратно', () {
    final day = DateTime(2026, 12, 25, 10);
    final id = addTalk('Внутренний ребёнок', parentVoice, 'Я рядом.', day);
    expect(
      addTalk(
        'Внутренний ребёнок',
        'Внутренний ребёнок',
        'Мне\n\n\nстрашно',
        day,
      ),
      id,
    );
    expect(talkLines(v.get(id)['Диалог']), [
      (parentVoice, 'Я рядом.'),
      ('Внутренний ребёнок', 'Мне\nстрашно'),
    ]);
    expect(talkToday('Внутренний ребёнок', day), id);
    expect(talkToday('Внутренний подросток', day), isNull);
    final next = day.add(const Duration(days: 1));
    expect(talkToday('Внутренний ребёнок', next), isNull);
    expect(
      addTalk('Внутренний ребёнок', parentVoice, 'Привет', next),
      isNot(id),
    );
    expect(v.ids('talk:'), hasLength(2));
    expect(
      v.export(false).keys.where((k) => k.startsWith('talk:')),
      hasLength(2),
    );
  });

  testWidgets('Карта частей: диалог, очередь говорящих, своя часть', (t) async {
    await start(t);
    await press(t, find.text('Практики'));
    await t.ensureVisible(find.text('Карта внутренних частей'));
    await t.pumpAndSettle();
    await press(t, find.text('Карта внутренних частей'));
    expect(find.byKey(const ValueKey('part-kid')), findsOneWidget);
    expect(find.byKey(const ValueKey('part-love')), findsOneWidget);
    await shot(t, '20-map');
    await press(t, find.byKey(const ValueKey('part-kid')));
    expect(find.text('Говорит: $parentVoice'), findsOneWidget);
    await press(t, find.text(parentOpeners.first));
    expect(find.text('Говорит: Внутренний ребёнок'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('talk-input')), 'Мне страшно');
    await press(t, find.byTooltip('Добавить реплику'));
    expect(find.text('Мне страшно'), findsOneWidget);
    expect(find.text('Говорит: $parentVoice'), findsOneWidget);
    final id = talkToday('Внутренний ребёнок')!;
    expect(talkLines(v.get(id)['Диалог']), [
      (parentVoice, parentOpeners.first),
      ('Внутренний ребёнок', 'Мне страшно'),
    ]);
    await shot(t, '21-talk');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('Добавить часть'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await press(t, find.text('Добавить часть'));
    await t.enterText(find.byType(TextFormField), 'Контролёр');
    await press(t, find.text('Готово'));
    expect(innerParts().last.$2, 'Контролёр');
    await t.drag(find.byType(ListView).first, const Offset(0, 900));
    await t.pumpAndSettle();
    expect(find.text('Контролёр'), findsOneWidget);
    await shot(t, '23-map-custom');
  });

  testWidgets('Читалка: во весь экран и обратно', (t) async {
    pref('book:0', {
      'id': 'x',
      'chapters': [
        {
          'title': 'Первый раздел',
          'lines': ['Первый раздел', 'Текст для чтения во весь экран.'],
        },
      ],
    });
    await start(t);
    readBook(0);
    await t.pumpAndSettle();
    expect(find.text('Большая красная книга'), findsOneWidget);
    await press(t, find.byTooltip('Во весь экран'));
    expect(find.text('Большая красная книга'), findsNothing);
    expect(find.byTooltip('Поиск'), findsNothing);
    expect(
      find.text('Текст для чтения во весь экран.', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('1 / 1 • Первый раздел'), findsOneWidget);
    expect(v.get('_fullread'), isTrue);
    await shot(t, '22-full');
    await press(t, find.byTooltip('Показать панель'));
    expect(find.byTooltip('Поиск'), findsOneWidget);
    expect(v.get('_fullread'), isFalse);
  });
}
