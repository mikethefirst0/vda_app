// Скриншоты для README. Запуск:
// flutter test test/shots_test.dart --update-goldens --dart-define=SHOTS=true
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

/// Демонстрационные вопросы. Авторские, не текст литературы ВДА.
const demo = [
  'В каких ситуациях на этой неделе я чувствовал бессилие?',
  'Что я делал, чтобы не замечать своих чувств?',
  'Кому я могу рассказать об этом без страха осуждения?',
  'Какие семейные правила я до сих пор выполняю?',
  'Где я беру на себя чужую ответственность?',
  'Что помогает мне остановиться и выдохнуть?',
  'За что я могу поблагодарить себя сегодня?',
];

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    // The demo vault is already backed up, so the reminder stays out of shots.
    pref('_backup_at', DateTime.now().microsecondsSinceEpoch);
    pref('pool:first:1', [
      for (int i = 0; i < demo.length; i++) {'key': 'q$i', 'text': demo[i]},
    ]);
    final now = DateTime.now();
    final monday = weekStart(now);
    int at(int day, int hour) =>
        monday.add(Duration(days: day, hours: hour)).microsecondsSinceEpoch;
    final last = now.difference(monday).inDays;
    final feelings = [
      'Тревога, усталость',
      'Тревога',
      'Спокойствие',
      'Радость',
    ];
    for (int i = 0; i <= last && i < feelings.length; i++) {
      v.put('cr:${at(i, 9)}', {'Мои чувства': feelings[i]});
    }
    v.put('check:${at(0, 8)}', {'Мои чувства': 'Благодарность'});
  });

  Future<void> start(WidgetTester t) async {
    await fonts();
    t.view.physicalSize = const Size(720, 1560);
    t.view.devicePixelRatio = 2;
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

  Future<void> shot(WidgetTester t, String name) => expectLater(
    find.byType(App),
    matchesGoldenFile('../docs/screenshots/$name.png'),
  );

  Future<void> answer(WidgetTester t, String text) async {
    await t.enterText(find.byType(TextField).first, text);
    await t.pump(const Duration(milliseconds: 600));
    await t.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pumpAndSettle();
  }

  testWidgets('01 Главная', (t) async {
    await start(t);
    await shot(t, '01-home');
    await t.scrollUntilVisible(
      find.text('Настроить главный экран'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await press(t, find.text('Настроить главный экран'));
    await shot(t, '02-builder');
  }, skip: !shots);

  testWidgets('03 Шаги и план', (t) async {
    await start(t);
    await press(t, find.text('Шаги'));
    await answer(
      t,
      'Когда снова согласился на то, чего не хотел. Заметил это только вечером.',
    );
    await shot(t, '03-steps');
    await press(t, find.text('План'));
    await shot(t, '04-plan');
  }, skip: !shots);

  testWidgets('05 Любящий родитель', (t) async {
    await start(t);
    await press(t, find.text('Шаги'));
    await press(t, find.text('Любящий родитель'));
    await answer(t, 'Дома у окна, с чашкой чая. Там мне спокойно.');
    await shot(t, '05-parent');
  }, skip: !shots);

  testWidgets('06 Карта частей и диалог', (t) async {
    await start(t);
    await press(t, find.text('Практики'));
    await press(t, find.text('Карта внутренних частей'));
    await shot(t, '06-parts');
    await press(t, find.byKey(const ValueKey('part-kid')));
    await press(t, find.text(parentOpeners.first));
    await t.enterText(
      find.byKey(const ValueKey('talk-input')),
      'Мне страшно, что на меня рассердятся.',
    );
    await press(t, find.byTooltip('Добавить реплику'));
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pumpAndSettle();
    await shot(t, '07-talk');
  }, skip: !shots);

  testWidgets('08 Карточки и обзор недели', (t) async {
    await start(t);
    await press(t, find.text('Карточки самоуспокоения'));
    await shot(t, '08-calm');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await press(t, find.text('Обзор недели'));
    await shot(t, '09-week');
  }, skip: !shots);

  testWidgets('10 Группы и таймер', (t) async {
    await start(t);
    await press(t, find.text('Группы'));
    await shot(t, '10-groups');
    openTimer();
    await t.pumpAndSettle();
    await press(t, find.text('3:30'));
    await shot(t, '11-timer');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
  }, skip: !shots);

  testWidgets('12 Дерево опор', (t) async {
    await start(t);
    await t.scrollUntilVisible(
      find.text('Дерево опор'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await press(t, find.text('Дерево опор'));
    await t.drag(find.byType(ListView).first, const Offset(0, -600));
    await t.pumpAndSettle();
    await shot(t, '12-tree');
  }, skip: !shots);
}
