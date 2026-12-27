import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/url_launcher'),
          (call) async => false,
        );
  });

  tearDown(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(meetingReminderChannel, null);
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      null,
    );
  });

  MeetingPlan plan({
    String? id,
    String title = 'Вечерняя группа',
    int day = 3,
    int minute = 19 * 60,
    String place = '',
    String note = '',
    int lead = -1,
  }) => MeetingPlan(
    id: id,
    title: title,
    day: day,
    minute: minute,
    place: place,
    note: note,
    lead: lead,
  );

  Future<void> pumpShell(
    WidgetTester t, {
    Size size = const Size(360, 780),
    double textScale = 1,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        scaffoldMessengerKey: msg,
        theme: appTheme(Brightness.light),
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const Scaffold(),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> reveal(WidgetTester t, Finder f) async {
    await t.scrollUntilVisible(
      f,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
  }

  Future<void> mockMeetings(
    WidgetTester t, {
    bool available = true,
    bool allow = true,
    bool failSet = false,
    List<MethodCall>? calls,
  }) async {
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      meetingReminderChannel,
      (call) async {
        calls?.add(call);
        switch (call.method) {
          case 'available':
            return available;
          case 'allow':
            return allow;
          case 'set':
            if (failSet) {
              throw PlatformException(code: 'schedule');
            }
            return true;
          case 'cancel':
          case 'cancelAll':
            return true;
        }
        return null;
      },
    );
  }

  group('Модель расписания', () {
    test('fromRecord читает запись и отбрасывает мусор', () {
      final ok = MeetingPlan.fromRecord('meetingplan:1', {
        'title': '  Вечерняя группа ',
        'day': 3,
        'minute': 1140,
        'place': ' https://example.org/meet ',
        'note': ' Код 1234 ',
        'lead': 30,
      });
      expect(ok, isNotNull);
      expect(ok!.id, 'meetingplan:1');
      expect(ok.title, 'Вечерняя группа');
      expect(ok.day, 3);
      expect(ok.minute, 1140);
      expect(ok.place, 'https://example.org/meet');
      expect(ok.note, 'Код 1234');
      expect(ok.lead, 30);
      expect(ok.toMap(), {
        'title': 'Вечерняя группа',
        'day': 3,
        'minute': 1140,
        'place': 'https://example.org/meet',
        'note': 'Код 1234',
        'lead': 30,
      });

      // Необязательные поля и неизвестная задержка.
      final minimal = MeetingPlan.fromRecord('meetingplan:2', {
        'title': 'Группа',
        'day': 1,
        'minute': 0,
        'place': 42,
        'note': null,
        'lead': 45,
      });
      expect(minimal, isNotNull);
      expect(minimal!.place, '');
      expect(minimal.note, '');
      expect(minimal.lead, -1);

      expect(MeetingPlan.fromRecord('meetingplan:3', 'не карта'), isNull);
      expect(MeetingPlan.fromRecord('meetingplan:3', null), isNull);
      expect(
        MeetingPlan.fromRecord('meetingplan:3', {
          'title': '  ',
          'day': 1,
          'minute': 0,
        }),
        isNull,
      );
      expect(
        MeetingPlan.fromRecord('meetingplan:3', {
          'title': 'А',
          'day': 0,
          'minute': 0,
        }),
        isNull,
      );
      expect(
        MeetingPlan.fromRecord('meetingplan:3', {
          'title': 'А',
          'day': 8,
          'minute': 0,
        }),
        isNull,
      );
      expect(
        MeetingPlan.fromRecord('meetingplan:3', {
          'title': 'А',
          'day': 1,
          'minute': -1,
        }),
        isNull,
      );
      expect(
        MeetingPlan.fromRecord('meetingplan:3', {
          'title': 'А',
          'day': 1,
          'minute': 1440,
        }),
        isNull,
      );
      expect(
        MeetingPlan.fromRecord('meetingplan:3', {
          'title': 'А',
          'day': '1',
          'minute': 0,
        }),
        isNull,
      );
    });

    test('copyWith сохраняет поля и меняет выбранные', () {
      final base = plan(id: 'meetingplan:1', place: 'ул. Мира, 1', lead: 15);
      final off = base.copyWith(lead: -1);
      expect(off.id, 'meetingplan:1');
      expect(off.title, base.title);
      expect(off.place, 'ул. Мира, 1');
      expect(off.lead, -1);
      expect(base.lead, 15);
    });

    test(
      'meetingPlans сортирует по дню, времени и названию, пропуская битые',
      () {
        v.put('meetingplan:4', {
          'title': 'Пятница',
          'day': 5,
          'minute': 600,
          'lead': -1,
        });
        v.put('meetingplan:3', {
          'title': 'Вторник поздно',
          'day': 2,
          'minute': 1200,
          'lead': -1,
        });
        v.put('meetingplan:2', {
          'title': 'Вторник рано Б',
          'day': 2,
          'minute': 600,
          'lead': -1,
        });
        v.put('meetingplan:1', {
          'title': 'Вторник рано А',
          'day': 2,
          'minute': 600,
          'lead': -1,
        });
        v.put('meetingplan:bad', {'title': '', 'day': 9, 'minute': 0});
        v.put('meetingplan:bad2', 'строка');
        expect(meetingPlans().map((p) => p.title).toList(), [
          'Вторник рано А',
          'Вторник рано Б',
          'Вторник поздно',
          'Пятница',
        ]);
        expect(
          meetingPlans().every((p) => p.id!.startsWith('meetingplan:')),
          isTrue,
        );
      },
    );

    test('meetingLink принимает только http и https', () {
      expect(
        meetingLink('https://example.org/meet'),
        'https://example.org/meet',
      );
      expect(meetingLink(' http://example.org '), 'http://example.org');
      expect(meetingLink('ул. Мира, 1, каб. 5'), isNull);
      expect(meetingLink('ftp://example.org'), isNull);
      expect(meetingLink('https://'), isNull);
      expect(meetingLink(''), isNull);
    });

    test('запись попадает в экспорт, а служебные настройки — нет', () {
      v.put('meetingplan:1', plan(lead: 30).toMap());
      pref('_meeting_seen', 'x');
      final exported = v.export(true);
      expect(exported.keys, contains('meetingplan:1'));
      expect(exported.keys, isNot(contains('_meeting_seen')));
      // Префикс не входит в журнал практик, поэтому поиск и журнал его не видят.
      expect(journalIds(), isEmpty);
    });
  });

  group('Ближайшее собрание', () {
    // 2026-12-28 — понедельник.
    final now = DateTime(2026, 12, 28, 9);

    test('сегодня и на этой неделе', () {
      expect(
        nextMeetingAt(plan(day: 1, minute: 19 * 60), now),
        DateTime(2026, 12, 28, 19),
      );
      expect(
        nextMeetingAt(plan(day: 3, minute: 19 * 60), now),
        DateTime(2026, 12, 30, 19),
      );
      expect(
        nextMeetingAt(plan(day: 7, minute: 10 * 60), now),
        DateTime(2027, 1, 3, 10),
      );
    });

    test('идущее собрание остаётся текущим 90 минут', () {
      final on = plan(day: 1, minute: 8 * 60);
      // 8:00, прошёл ровно час — ещё идёт.
      expect(nextMeetingAt(on, now), DateTime(2026, 12, 28, 8));
      // Ровно в момент начала — тоже идёт.
      expect(
        nextMeetingAt(on, DateTime(2026, 12, 28, 8)),
        DateTime(2026, 12, 28, 8),
      );
      // Через 90 минут после начала — уже не идёт, ждём следующую неделю.
      expect(
        nextMeetingAt(on, DateTime(2026, 12, 28, 9, 30)),
        DateTime(2027, 1, 4, 8),
      );
      expect(
        nextMeetingAt(plan(day: 1, minute: 7 * 60), now),
        DateTime(2027, 1, 4, 7),
      );
      expect(meetingStarted(DateTime(2026, 12, 28, 8), now), isTrue);
      expect(meetingStarted(DateTime(2026, 12, 28, 19), now), isFalse);
    });

    test(
      'nextMeeting выбирает самое раннее и не ломается на пустом списке',
      () {
        expect(nextMeeting(now), isNull);
        v.put(
          'meetingplan:1',
          plan(id: 'meetingplan:1', day: 5, minute: 600).toMap(),
        );
        v.put(
          'meetingplan:2',
          plan(id: 'meetingplan:2', day: 2, minute: 1200).toMap(),
        );
        v.put(
          'meetingplan:3',
          plan(id: 'meetingplan:3', day: 1, minute: 20 * 60).toMap(),
        );
        final next = nextMeeting(now);
        expect(next, isNotNull);
        expect(next!.plan.id, 'meetingplan:3');
        expect(next.at, DateTime(2026, 12, 28, 20));
        // Одинаковое время — стабильно по названию.
        v.put(
          'meetingplan:4',
          plan(
            id: 'meetingplan:4',
            title: 'Ааа',
            day: 1,
            minute: 20 * 60,
          ).toMap(),
        );
        expect(nextMeeting(now)!.plan.title, 'Ааа');
      },
    );

    test('подписи: сейчас идёт, сегодня, завтра, день недели, дата', () {
      expect(meetingWhenLabel(DateTime(2026, 12, 28, 8), now), 'сейчас идёт');
      expect(
        meetingWhenLabel(DateTime(2026, 12, 28, 19), now),
        'сегодня в 19:00',
      );
      expect(
        meetingWhenLabel(DateTime(2026, 12, 29, 9, 30), now),
        'завтра в 09:30',
      );
      expect(
        meetingWhenLabel(DateTime(2026, 12, 31, 19), now),
        'в четверг в 19:00',
      );
      expect(
        meetingWhenLabel(DateTime(2026, 12, 30, 8), now),
        'в среду в 08:00',
      );
      expect(meetingWhenLabel(DateTime(2027, 1, 4, 7), now), '04.01 в 07:00');
    });

    test('сводка для плитки: пусто и с ближайшим', () {
      expect(
        meetingPlanSummary(now),
        'Добавьте день, время и ссылку своей группы',
      );
      v.put(
        'meetingplan:1',
        plan(title: 'Вечерняя группа', day: 1, minute: 10 * 60).toMap(),
      );
      expect(
        meetingPlanSummary(now),
        'Ближайшее: сегодня в 10:00 • Вечерняя группа',
      );
    });
  });

  group('Напоминания и сохранение', () {
    test('без системного канала собрание сохраняется как есть', () async {
      final err = await saveMeetingPlan(plan(lead: 30));
      expect(err, isNull);
      final stored = meetingPlans().single;
      expect(stored.id, startsWith('meetingplan:'));
      expect(stored.title, 'Вечерняя группа');
      expect(stored.lead, 30);
    });

    testWidgets('канал: доступность и успешное сохранение с напоминанием', (
      t,
    ) async {
      final calls = <MethodCall>[];
      await mockMeetings(t, calls: calls);
      expect(await meetingRemindersAvailable(), isTrue);
      final id = 'meetingplan:7';
      final err = await saveMeetingPlan(plan(id: id, lead: 30));
      expect(err, isNull);
      final set = calls.singleWhere((c) => c.method == 'set');
      expect(set.arguments, {
        'id': id,
        'day': 3,
        'minute': 19 * 60,
        'lead': 30,
        'title': 'Вечерняя группа',
      });
      expect(calls.any((c) => c.method == 'allow'), isTrue);
      expect(v.get(id)['lead'], 30);
      // Выключение напоминания снимает alarm.
      calls.clear();
      expect(await saveMeetingPlan(plan(id: id, lead: -1)), isNull);
      expect(calls.single.method, 'cancel');
      expect(calls.single.arguments, {'id': id});
      expect(v.get(id)['lead'], -1);
    });

    testWidgets(
      'канал: запрет уведомлений сохраняет собрание без напоминания',
      (t) async {
        final calls = <MethodCall>[];
        await mockMeetings(t, allow: false, calls: calls);
        final err = await saveMeetingPlan(plan(id: 'meetingplan:8', lead: 15));
        expect(err, meetingNoPermissionMessage);
        expect(calls.any((c) => c.method == 'set'), isFalse);
        expect(v.get('meetingplan:8')['lead'], -1);
        expect(v.get('meetingplan:8')['title'], 'Вечерняя группа');
      },
    );

    testWidgets('канал: ошибка планирования не теряет собрание', (t) async {
      await mockMeetings(t, failSet: true);
      final err = await saveMeetingPlan(plan(id: 'meetingplan:9', lead: 60));
      expect(err, meetingReminderFailedMessage);
      expect(v.get('meetingplan:9')['lead'], -1);
    });

    testWidgets('канал: недоступность и удаление', (t) async {
      await mockMeetings(t, available: false);
      expect(await meetingRemindersAvailable(), isFalse);
      final calls = <MethodCall>[];
      await mockMeetings(t, calls: calls);
      v.put('meetingplan:10', plan(id: 'meetingplan:10', lead: 30).toMap());
      await removeMeetingPlan('meetingplan:10');
      expect(v.get('meetingplan:10'), isNull);
      expect(calls.single.method, 'cancel');
      expect(calls.single.arguments, {'id': 'meetingplan:10'});
    });

    testWidgets('канал: исключение проверки доступности = false', (t) async {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        meetingReminderChannel,
        (call) async => throw PlatformException(code: 'boom'),
      );
      expect(await meetingRemindersAvailable(), isFalse);
    });
  });

  group('Экран «Мои собрания»', () {
    testWidgets(
      'Вкладка «Группы»: плитка видна в личном разделе и скрыта в публичном',
      (t) async {
        t.view.physicalSize = const Size(360, 780);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(
          MaterialApp(
            navigatorKey: nav,
            scaffoldMessengerKey: msg,
            theme: appTheme(Brightness.light),
            home: Scaffold(body: resources()),
          ),
        );
        await t.pumpAndSettle();
        expect(find.text('Мои собрания'), findsOneWidget);
        expect(
          find.text('Добавьте день, время и ссылку своей группы'),
          findsOneWidget,
        );
        await t.pumpWidget(
          MaterialApp(
            navigatorKey: nav,
            scaffoldMessengerKey: msg,
            theme: appTheme(Brightness.light),
            home: Scaffold(body: resources(public: true)),
          ),
        );
        await t.pumpAndSettle();
        expect(find.text('Мои собрания'), findsNothing);
      },
    );

    testWidgets('Пустое состояние, валидация и добавление собрания', (t) async {
      await mockMeetings(t, available: false);
      await pumpShell(t);
      meetingPlanPage();
      await t.pumpAndSettle();
      expect(find.text('Пока нет собраний'), findsOneWidget);
      expect(find.byKey(const ValueKey('meeting-add-empty')), findsOneWidget);
      expect(find.text('Сейчас идёт'), findsNothing);
      await t.tap(find.byKey(const ValueKey('meeting-add-empty')));
      await t.pumpAndSettle();
      expect(find.text('Новое собрание'), findsOneWidget);
      // Системных напоминаний без канала нет — переключатель скрыт.
      expect(find.byKey(const ValueKey('meeting-remind')), findsNothing);
      expect(find.text('19:00'), findsOneWidget);

      // Пустое название не сохраняется.
      final save = find.byKey(const ValueKey('meeting-save'));
      await reveal(t, save);
      await t.tap(save);
      await t.pumpAndSettle();
      expect(find.text('Укажите название собрания'), findsOneWidget);
      expect(meetingPlans(), isEmpty);
      expect(find.text('Новое собрание'), findsOneWidget);

      final targetDay = DateTime.now().weekday == 3 ? 4 : 3;
      await t.enterText(
        find.byKey(const ValueKey('meeting-title')),
        ' Вечерняя группа ',
      );
      await t.ensureVisible(find.byKey(ValueKey('meeting-day-$targetDay')));
      await t.tap(find.byKey(ValueKey('meeting-day-$targetDay')));
      await t.pumpAndSettle();
      await t.enterText(
        find.byKey(const ValueKey('meeting-place')),
        'https://example.org/meet',
      );
      await t.enterText(find.byKey(const ValueKey('meeting-note')), 'Код 1234');

      // Диалог выбора времени открывается и закрывается по «OK».
      await reveal(t, find.byKey(const ValueKey('meeting-time')));
      await t.tap(find.byKey(const ValueKey('meeting-time')));
      await t.pumpAndSettle();
      expect(find.text('OK'), findsOneWidget);
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();

      await reveal(t, save);
      await t.tap(save);
      await t.pumpAndSettle();

      final saved = meetingPlans().single;
      expect(saved.title, 'Вечерняя группа');
      expect(saved.day, targetDay);
      expect(saved.minute, 19 * 60);
      expect(saved.place, 'https://example.org/meet');
      expect(saved.note, 'Код 1234');
      expect(saved.lead, -1);

      expect(find.text('Ближайшее собрание'), findsOneWidget);
      expect(find.text('Вечерняя группа'), findsNWidgets(2));
      expect(find.text('Код 1234'), findsOneWidget);
      expect(
        find.text(
          '${meetingDaysShort[targetDay - 1]}, 19:00 • https://example.org/meet',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('meeting-open-link')), findsOneWidget);
      await reveal(t, find.byKey(const ValueKey('meeting-add-bottom')));
      expect(find.byKey(const ValueKey('meeting-add-bottom')), findsOneWidget);
      await reveal(t, find.byKey(const ValueKey('meeting-open-link')));

      await t.tap(find.byKey(const ValueKey('meeting-open-link')));
      await t.pumpAndSettle();
      expect(find.text('Не удалось открыть ссылку'), findsOneWidget);
    });

    testWidgets('Напоминание: переключатель, задержка, сохранение и удаление', (
      t,
    ) async {
      final calls = <MethodCall>[];
      await mockMeetings(t, calls: calls);
      v.put(
        'meetingplan:1',
        plan(
          id: 'meetingplan:1',
          title: 'Утренняя группа',
          day: 1,
          minute: 10 * 60,
          place: 'ул. Мира, 1',
          note: 'Второй этаж',
          lead: 30,
        ).toMap(),
      );
      await pumpShell(t);
      meetingPlanPage();
      await t.pumpAndSettle();

      expect(find.byIcon(Icons.notifications_active_outlined), findsOneWidget);
      expect(find.text('Ближайшее собрание'), findsOneWidget);
      expect(find.byKey(const ValueKey('meeting-open-link')), findsNothing);

      await t.tap(find.byKey(const ValueKey('meeting-meetingplan:1')));
      await t.pumpAndSettle();
      expect(find.text('Собрание'), findsOneWidget);
      final toggle = find.byKey(const ValueKey('meeting-remind'));
      expect(toggle, findsOneWidget);
      expect(find.text('За 30 минут до начала'), findsOneWidget);

      // Выключаем напоминание — чипы задержки исчезают.
      await reveal(t, toggle);
      await t.tap(toggle);
      await t.pumpAndSettle();
      expect(find.text('Выключено'), findsOneWidget);
      expect(find.byKey(const ValueKey('meeting-lead-15')), findsNothing);

      // Включаем снова — по умолчанию 30 минут, выбираем час.
      await t.tap(toggle);
      await t.pumpAndSettle();
      expect(find.text('За 30 минут до начала'), findsOneWidget);
      await reveal(t, find.byKey(const ValueKey('meeting-lead-60')));
      await t.tap(find.byKey(const ValueKey('meeting-lead-60')));
      await t.pumpAndSettle();
      expect(find.text('За 1 час до начала'), findsOneWidget);

      final save = find.byKey(const ValueKey('meeting-save'));
      await reveal(t, save);
      await t.tap(save);
      await t.pumpAndSettle();
      expect(v.get('meetingplan:1')['lead'], 60);
      final set = calls.lastWhere((c) => c.method == 'set');
      expect(set.arguments['lead'], 60);
      expect(set.arguments['id'], 'meetingplan:1');
      expect(find.byIcon(Icons.notifications_active_outlined), findsOneWidget);

      // Удаление с подтверждением.
      await reveal(t, find.byKey(const ValueKey('meeting-meetingplan:1')));
      await t.tap(find.byKey(const ValueKey('meeting-meetingplan:1')));
      await t.pumpAndSettle();
      await reveal(t, find.byKey(const ValueKey('meeting-delete')));
      await t.tap(find.byKey(const ValueKey('meeting-delete')));
      await t.pumpAndSettle();
      expect(find.text('Удалить собрание из расписания?'), findsOneWidget);
      expect(v.get('meetingplan:1'), isNotNull);
      await t.tap(find.text('Да'));
      await t.pumpAndSettle();
      expect(v.get('meetingplan:1'), isNull);
      expect(find.text('Собрание удалено'), findsOneWidget);
      expect(find.text('Пока нет собраний'), findsOneWidget);
      expect(calls.last.method, 'cancel');
      expect(calls.last.arguments, {'id': 'meetingplan:1'});
    });

    testWidgets(
      'Редактор: запрет уведомлений объясняет, что напоминание выключено',
      (t) async {
        await mockMeetings(t, allow: false);
        await pumpShell(t);
        meetingPlanPage();
        await t.pumpAndSettle();
        await t.tap(find.byKey(const ValueKey('meeting-add-empty')));
        await t.pumpAndSettle();
        await t.enterText(
          find.byKey(const ValueKey('meeting-title')),
          'Группа шага',
        );
        final toggle = find.byKey(const ValueKey('meeting-remind'));
        await reveal(t, toggle);
        await t.tap(toggle);
        await t.pumpAndSettle();
        expect(find.text('За 30 минут до начала'), findsOneWidget);
        final save = find.byKey(const ValueKey('meeting-save'));
        await reveal(t, save);
        await t.tap(save);
        await t.pumpAndSettle();
        expect(find.text(meetingNoPermissionMessage), findsOneWidget);
        final saved = meetingPlans().single;
        expect(saved.lead, -1);
        expect(find.byIcon(Icons.notifications_active_outlined), findsNothing);
        // Редактор закрыт, собрание осталось в списке.
        expect(find.text('Группа шага'), findsNWidgets(2));
      },
    );

    testWidgets(
      'Ошибка напоминания: «Повторить» включает его без дубля собрания',
      (t) async {
        final calls = <MethodCall>[];
        await mockMeetings(t, failSet: true, calls: calls);
        await pumpShell(t);
        meetingPlanPage();
        await t.pumpAndSettle();
        await t.tap(find.byKey(const ValueKey('meeting-add-empty')));
        await t.pumpAndSettle();
        await t.enterText(
          find.byKey(const ValueKey('meeting-title')),
          'Группа шага',
        );
        final toggle = find.byKey(const ValueKey('meeting-remind'));
        await reveal(t, toggle);
        await t.tap(toggle);
        await t.pumpAndSettle();
        final save = find.byKey(const ValueKey('meeting-save'));
        await reveal(t, save);
        await t.tap(save);
        await t.pumpAndSettle();
        expect(find.text(meetingReminderFailedMessage), findsOneWidget);
        expect(find.text('Повторить'), findsOneWidget);
        expect(meetingPlans().single.lead, -1);

        // Повтор при той же ошибке снова предлагает выход.
        await t.tap(find.text('Повторить'));
        await t.pumpAndSettle();
        expect(find.text(meetingReminderFailedMessage), findsOneWidget);
        expect(meetingPlans(), hasLength(1));

        // Канал починился — повтор включает напоминание у того же собрания.
        await mockMeetings(t, calls: calls);
        await t.tap(find.text('Повторить'));
        await t.pumpAndSettle();
        expect(find.text('Напоминание включено'), findsOneWidget);
        final saved = meetingPlans().single;
        expect(saved.lead, 30);
        final set = calls.lastWhere((c) => c.method == 'set');
        expect(set.arguments['id'], saved.id);
        expect(
          find.byIcon(Icons.notifications_active_outlined),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Без напоминаний на платформе — пояснение вместо переключателя',
      (t) async {
        await mockMeetings(t, available: false);
        v.put(
          'meetingplan:1',
          plan(
            id: 'meetingplan:1',
            title: 'Группа с телефона',
            lead: 30,
          ).toMap(),
        );
        await pumpShell(t);
        meetingPlanPage();
        await t.pumpAndSettle();
        await t.tap(find.byKey(const ValueKey('meeting-meetingplan:1')));
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('meeting-remind')), findsNothing);
        await reveal(t, find.textContaining('настроено на Android'));
        expect(find.textContaining('настроено на Android'), findsOneWidget);
      },
    );

    testWidgets('Доступность и крупный шрифт: список и редактор', (t) async {
      await mockMeetings(t);
      v.put(
        'meetingplan:1',
        plan(
          id: 'meetingplan:1',
          title: 'Очень длинное название вечерней группы поддержки',
          day: 1,
          minute: 10 * 60,
          place: 'https://example.org/very/long/meeting/link?code=123456789',
          note: 'Длинная заметка о том, как пройти и что взять с собой на собрание',
          lead: 30,
        ).toMap(),
      );
      final handle = t.ensureSemantics();
      await pumpShell(t);
      meetingPlanPage();
      await t.pumpAndSettle();
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await reveal(t, find.byKey(const ValueKey('meeting-meetingplan:1')));
      await t.tap(find.byKey(const ValueKey('meeting-meetingplan:1')));
      await t.pumpAndSettle();
      await reveal(t, find.byKey(const ValueKey('meeting-delete')));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('Крупный шрифт 200% на узком экране: список и редактор', (
      t,
    ) async {
      await mockMeetings(t);
      v.put(
        'meetingplan:1',
        plan(
          id: 'meetingplan:1',
          title: 'Очень длинное название вечерней группы поддержки',
          day: 1,
          minute: 10 * 60,
          place: 'https://example.org/very/long/meeting/link?code=123456789',
          note: 'Длинная заметка о том, как пройти и что взять с собой на собрание',
          lead: 30,
        ).toMap(),
      );
      await pumpShell(t, size: const Size(320, 640), textScale: 2);
      meetingPlanPage();
      await t.pumpAndSettle();
      await reveal(t, find.text('Ближайшее собрание'));
      expect(find.text('Ближайшее собрание'), findsOneWidget);
      expect(t.takeException(), isNull);
      await reveal(t, find.byKey(const ValueKey('meeting-meetingplan:1')));
      await t.tap(find.byKey(const ValueKey('meeting-meetingplan:1')));
      await t.pumpAndSettle();
      expect(find.text('День недели'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });
}
