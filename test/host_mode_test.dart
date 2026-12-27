import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/group_texts.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    meetingTimer.reset(180);
    pref('_timer_bubble', true);
    pref('_timer_notify', false);
  });

  tearDown(() {
    if (meetingTimer.running) {
      meetingTimer.toggle();
    }
    meetingTimer.reset(180);
  });

  Future<void> openHost(
    WidgetTester t, {
    bool public = false,
    Size size = const Size(360, 780),
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        scaffoldMessengerKey: msg,
        home: const Scaffold(),
      ),
    );
    hostMode(public: public);
    await t.pumpAndSettle();
  }

  Finder stageCard(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(Card)).first;

  Future<void> press(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  test('Этапы указывают на существующие пункты официального формата', () {
    final format = readings['sample-meeting-format']!;
    expect(hostStages, hasLength(7));
    var last = -1;
    for (final s in hostStages) {
      expect(s.formatLine, greaterThan(last));
      expect(s.formatLine, lessThan(format.length));
      last = s.formatLine;
    }
    expect(format[hostStages[0].formatLine], startsWith('Здравствуйте'));
    expect(format[hostStages[3].formatLine], startsWith('Сегодня на собрании'));
    expect(format[hostStages[5].formatLine], startsWith('Теперь пришло время'));
    expect(format[hostStages[6].formatLine], contains('Если позволяет время'));
  });

  testWidgets('Семь этапов: отметка пройденного и сброс', (t) async {
    await openHost(t);
    expect(find.text('1. Открытие'), findsOneWidget);
    expect(find.text('Пройдено 0 из 7'), findsOneWidget);
    await t.tap(find.byTooltip('Отметить пройденным').first);
    await t.pumpAndSettle();
    expect(find.byTooltip('Отметить не пройденным'), findsOneWidget);
    expect(find.text('Пройдено 1 из 7'), findsOneWidget);
    await t.tap(find.text('Сбросить отметки'));
    await t.pumpAndSettle();
    expect(find.text('Пройдено 0 из 7'), findsOneWidget);
    expect(find.byTooltip('Отметить не пройденным'), findsNothing);
  });

  testWidgets('Текст ведущего открывается с нужного пункта формата', (t) async {
    await openHost(t);
    await t.dragUntilVisible(
      find.text('4. Высказывания'),
      find.byType(ListView).first,
      const Offset(0, -200),
    );
    await t.pumpAndSettle();
    final card = stageCard('4. Высказывания');
    expect(
      find.descendant(of: card, matching: find.text('Личный блокнот')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Таймер')),
      findsOneWidget,
    );
    await t.tap(
      find.descendant(of: card, matching: find.text('Текст ведущего')),
    );
    await t.pumpAndSettle();
    expect(find.text('Официальная преамбула'), findsOneWidget);
    expect(
      find.text('12 / ${readings['sample-meeting-format']!.length}'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Сегодня на собрании', findRichText: true),
      findsWidgets,
    );
  });

  testWidgets('Спикерская преамбула: выбор сохраняется и открывается', (
    t,
  ) async {
    await openHost(t);
    await t.tap(find.text('Спикерская'));
    await t.pumpAndSettle();
    expect(v.get('_host_preamble'), hostSpeaker);
    await press(
      t,
      find.descendant(
        of: stageCard('1. Открытие'),
        matching: find.text('Преамбула'),
      ),
    );
    expect(find.text('Преамбула спикерского собрания'), findsWidgets);
  });

  testWidgets('Своя преамбула группы есть в выборе и открывается', (t) async {
    pref('preamble:g1', {
      'title': 'Наша группа',
      'text': 'Здравствуйте, это наша группа',
      'speaker': false,
      'source': 'manual',
    });
    await openHost(t);
    await t.tap(find.text('Наша группа'));
    await t.pumpAndSettle();
    expect(hostChoice(), 'preamble:g1');
    await press(
      t,
      find.descendant(
        of: stageCard('1. Открытие'),
        matching: find.text('Преамбула'),
      ),
    );
    expect(find.textContaining('это наша группа'), findsWidgets);
  });

  test(
    'В публичном режиме своих преамбул нет, сохранённый выбор сбрасывается',
    () {
      pref('preamble:g1', {'title': 'Наша группа', 'text': 'x'});
      pref('_host_preamble', 'preamble:g1');
      expect(hostChoices(public: true), [hostOfficial, hostSpeaker]);
      expect(hostChoice(public: true), hostOfficial);
      expect(hostChoice(), 'preamble:g1');
    },
  );

  testWidgets('Публичный режим: без своих преамбул и личного блокнота', (
    t,
  ) async {
    pref('preamble:g1', {'title': 'Наша группа', 'text': 'x'});
    pref('_host_preamble', 'preamble:g1');
    await openHost(t, public: true);
    expect(find.text('Наша группа'), findsNothing);
    await t.dragUntilVisible(
      find.text('4. Высказывания'),
      find.byType(ListView).first,
      const Offset(0, -200),
    );
    await t.pumpAndSettle();
    final card = stageCard('4. Высказывания');
    expect(
      find.descendant(of: card, matching: find.text('Личный блокнот')),
      findsNothing,
    );
    expect(
      find.descendant(of: card, matching: find.text('Таймер')),
      findsOneWidget,
    );
  });

  testWidgets('Пресет времени высказывания применяется к общему таймеру', (
    t,
  ) async {
    await openHost(t);
    expect(meetingTimer.total, 180);
    await t.tap(find.text('4 мин'));
    await t.pumpAndSettle();
    expect(meetingTimer.total, 240);
    expect(v.get('_timer'), 240);
  });

  test('Идущий таймер пресет не сбрасывает', () {
    meetingTimer.toggle();
    expect(meetingTimer.running, isTrue);
    expect(applyHostSharePreset(240), isFalse);
    expect(meetingTimer.total, 180);
  });

  testWidgets('После всех этапов появляется завершающая карточка', (t) async {
    await openHost(t, size: const Size(800, 4000));
    for (var i = 0; i < hostStages.length; i++) {
      await t.tap(find.byTooltip('Отметить пройденным').first);
      await t.pumpAndSettle();
    }
    expect(find.text('Пройдено 7 из 7'), findsOneWidget);
    expect(find.text('Все этапы пройдены.'), findsOneWidget);
    expect(find.text('Возвращайтесь! Программа работает!'), findsOneWidget);
  });

  testWidgets('Экран ведущего проходит гайдлайны доступности', (t) async {
    final handle = t.ensureSemantics();
    await openHost(t, size: const Size(360, 4000));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  group('Сохранение прогресса ведущего', () {
    test('Раундтрип, TTL 6 часов и очистка', () {
      final now = DateTime(2026, 12, 27, 19);
      expect(loadHostProgress(now), isNull);
      saveHostProgress({4, 1}, 2, now);
      expect(v.get('_host')['done'], [1, 4]);
      final saved = loadHostProgress(now.add(hostProgressTtl));
      expect(saved, isNotNull);
      expect(saved!.done, {1, 4});
      expect(saved.current, 2);
      // Older than six hours or stamped in the future: ignored.
      expect(
        loadHostProgress(
          now.add(hostProgressTtl).add(const Duration(milliseconds: 1)),
        ),
        isNull,
      );
      expect(
        loadHostProgress(now.subtract(const Duration(minutes: 1))),
        isNull,
      );
      clearHostProgress();
      expect(v.get('_host'), isNull);
      expect(loadHostProgress(now), isNull);
    });

    test('Битая запись не роняет экран, индексы и current чистятся', () {
      final now = DateTime(2026, 12, 27, 19);
      final ts = now.millisecondsSinceEpoch;
      for (final bad in <dynamic>[
        'oops',
        {
          'ts': ts,
          'done': [1],
          'current': '2',
        },
        {
          'ts': '$ts',
          'done': [1],
          'current': 2,
        },
        {'ts': ts, 'done': '1', 'current': 2},
        {'ts': ts, 'current': 2},
      ]) {
        pref('_host', bad);
        expect(loadHostProgress(now), isNull);
      }
      pref('_host', {
        'ts': ts,
        'done': [0, 0, hostStages.length, -1, '2', 3],
        'current': 99,
      });
      final cleaned = loadHostProgress(now)!;
      expect(cleaned.done, {0, 3});
      expect(cleaned.current, hostStages.length - 1);
      pref('_host', {'ts': ts, 'done': [], 'current': -5});
      expect(loadHostProgress(now)!.current, 0);
    });

    test('Приватный прогресс не попадает в экспорт', () {
      saveHostProgress({0}, 1);
      expect(v.export(false).containsKey('_host'), isFalse);
      expect(v.export(true).containsKey('_host'), isFalse);
    });

    testWidgets('Отметки и текущий этап переживают уход с экрана', (t) async {
      await openHost(t, size: const Size(800, 4000));
      await t.tap(find.byTooltip('Отметить пройденным').first);
      await t.pumpAndSettle();
      await t.tap(find.text('3. Новичкам и правила'));
      await t.pumpAndSettle();
      expect(loadHostProgress()!.done, {0});
      expect(loadHostProgress()!.current, 2);

      await t.pageBack();
      await t.pumpAndSettle();
      hostMode();
      await t.pumpAndSettle();

      expect(find.text('Пройдено 1 из 7'), findsOneWidget);
      expect(find.byTooltip('Отметить не пройденным'), findsOneWidget);
      expect(find.text('Отметки хранятся 6 часов.'), findsOneWidget);
      final scheme = Theme.of(t.element(find.text('3. Новичкам и правила')))
          .colorScheme;
      expect(
        t.widget<Card>(stageCard('3. Новичкам и правила')).color,
        scheme.secondaryContainer,
      );

      // A new mark refreshes the saved state.
      await t.tap(find.byTooltip('Отметить пройденным').first);
      await t.pumpAndSettle();
      expect(find.text('Пройдено 2 из 7'), findsOneWidget);
      expect(loadHostProgress()!.done, {0, 1});
    });

    testWidgets('Истёкший прогресс не восстанавливается, сброс его удаляет', (
      t,
    ) async {
      saveHostProgress(
        {0, 1, 2},
        3,
        DateTime.now().subtract(hostProgressTtl + const Duration(minutes: 1)),
      );
      await openHost(t);
      expect(find.text('Пройдено 0 из 7'), findsOneWidget);
      await t.tap(find.byTooltip('Отметить пройденным').first);
      await t.pumpAndSettle();
      expect(find.text('Пройдено 1 из 7'), findsOneWidget);
      expect(loadHostProgress()!.done, {0});
      expect(loadHostProgress()!.current, 1);

      await t.tap(find.text('Сбросить отметки'));
      await t.pumpAndSettle();
      expect(find.text('Пройдено 0 из 7'), findsOneWidget);
      expect(v.get('_host'), isNull);
    });

    testWidgets('Публичный режим не читает и не пишет приватный прогресс', (
      t,
    ) async {
      final ts = DateTime.now().millisecondsSinceEpoch;
      pref('_host', {
        'ts': ts,
        'done': [0, 1],
        'current': 2,
      });
      await openHost(t, public: true);
      expect(find.text('Пройдено 0 из 7'), findsOneWidget);
      expect(find.text('Отметки живут до выхода с экрана.'), findsOneWidget);
      await t.tap(find.byTooltip('Отметить пройденным').first);
      await t.pumpAndSettle();
      expect(find.text('Пройдено 1 из 7'), findsOneWidget);
      await t.tap(find.text('Сбросить отметки'));
      await t.pumpAndSettle();
      expect(find.text('Пройдено 0 из 7'), findsOneWidget);
      final after = v.get('_host') as Map;
      expect(after['ts'], ts);
      expect(after['done'], [0, 1]);
      expect(after['current'], 2);

      // The regular screen still sees its own saved progress.
      await t.pageBack();
      await t.pumpAndSettle();
      hostMode();
      await t.pumpAndSettle();
      expect(find.text('Пройдено 2 из 7'), findsOneWidget);
    });
  });
}
