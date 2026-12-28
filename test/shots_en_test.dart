// English screenshots for the README. Run:
// flutter test test/shots_en_test.dart --update-goldens --dart-define=SHOTS=true
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';
import 'package:vda_app/vault.dart';

const shots = bool.fromEnvironment('SHOTS');

/// Demo text written for these screenshots; not ACA literature.
const demoParagraphs = [
  'Утро начинается не с будильника, а с первого честного вопроса: как я себя чувствую? Иногда ответ приходит сразу, иногда приходится немного подождать, прислушаться к телу и дыханию.',
  'Можно не торопиться. Чашка чая, окно, несколько спокойных вдохов. Ничего не нужно заслуживать, чтобы позволить себе эту паузу.',
  'Когда внутри шумно, полезно записать три слова, которые описывают состояние. Не объяснять и не оценивать — только назвать.',
  'Потом стоит выбрать одно маленькое дело на сегодня. Не план на всю жизнь, а один шаг, который действительно по силам.',
  'Если день пойдёт не так, это не провал. Это просто день, в котором можно снова вернуться к себе и начать с того места, где вы сейчас.',
];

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
  late Map<String, dynamic> lockRow;

  setUpAll(() async {
    final salt = randomKey();
    lockRow = {'salt': salt, 'hash': await password('secret', salt)};
  });

  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    v.put('_locale', 'en', history: false);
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

  testWidgets('en-01 Today, builder and daily readers', (t) async {
    await start(t);
    await shot(t, 'en-01-home');
    await t.scrollUntilVisible(
      find.text('Customize home screen'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await press(t, find.text('Customize home screen'));
    await shot(t, 'en-02-builder');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.byTooltip('Set up daily readers'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await press(t, find.byTooltip('Set up daily readers'));
    await shot(t, 'en-03-readers');
  }, skip: !shots);

  testWidgets('en-10 English Groups tab', (t) async {
    await start(t);
    await press(t, find.text('Groups'));
    await shot(t, 'en-10-groups');
  }, skip: !shots);

  testWidgets('en-04 Books tab, transfer, reader and style', (t) async {
    pref('book:0', {
      'id': 'demo',
      'chapters': [
        for (final title in ['Вступление', 'Тихое утро', 'Один маленький шаг'])
          {
            'title': title,
            'lines': [title, ...demoParagraphs],
          },
      ],
    });
    pref('pos:demo', 1);
    pref('_rtheme', 'Бумага');
    await start(t);
    await t.tap(find.text('Books'));
    await t.pumpAndSettle();
    await shot(t, 'en-04-books');
    await press(t, find.text('Transfer books'));
    await shot(t, 'en-05-transfer');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await press(t, find.text('Big Red Book'));
    await shot(t, 'en-06-reader');
    await press(t, find.byTooltip('Appearance'));
    await shot(t, 'en-07-reader-style');
  }, skip: !shots);

  testWidgets('en-12 Quiet pause and reminders', (t) async {
    await start(t);
    await t.scrollUntilVisible(
      find.text('Quiet pause'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await t.ensureVisible(find.text('Quiet pause'));
    await t.pumpAndSettle();
    await t.tap(find.text('Quiet pause'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    // Stop the breathing animation so the frame is stable for the golden.
    await t.tap(find.text('Stop the motion'));
    await t.pumpAndSettle();
    await shot(t, 'en-12-quiet');
    await t.tap(find.text('Finish'));
    await t.pumpAndSettle();
    await press(t, find.byTooltip('Settings'));
    await press(t, find.text('Reminders'));
    await shot(t, 'en-13-reminders');
  }, skip: !shots);

  testWidgets('en-14 English Steps tab and week plan', (t) async {
    pref('pool:first:1', [
      for (int i = 1; i <= 4; i++)
        {'key': 'q$i', 'text': 'What can I no longer control? $i'},
    ]);
    await start(t);
    await press(t, find.text('Steps'));
    await shot(t, 'en-14-steps');
    await press(t, find.text('Plan'));
    await shot(t, 'en-15-plan');
  }, skip: !shots);

  testWidgets('en-08 Calming cards deck', (t) async {
    await start(t);
    await t.scrollUntilVisible(
      find.text('Calming cards'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await press(t, find.text('Calming cards'));
    await shot(t, 'en-08-calm');
  }, skip: !shots);

  testWidgets('en-09 Week in review', (t) async {
    final now = DateTime.now();
    pref('cr:${now.microsecondsSinceEpoch}', {
      'Мои чувства': 'Anxiety',
      'Что повторялось': 'Too much rushing',
    });
    await start(t);
    await t.scrollUntilVisible(
      find.text('Week in review'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await press(t, find.text('Week in review'));
    await shot(t, 'en-09-week');
  }, skip: !shots);

  testWidgets('en-16 Map of inner parts', (t) async {
    pref('_home', [...homeDefault, 'parts']);
    await start(t);
    await t.scrollUntilVisible(
      find.text('Map of inner parts'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await press(t, find.text('Map of inner parts'));
    await shot(t, 'en-16-parts');
  }, skip: !shots);

  testWidgets('en-17 Global search', (t) async {
    pref('meeting:${DateTime.now().microsecondsSinceEpoch}', {
      'Заметка': 'Talk to the sponsor before the next meeting',
    });
    await start(t);
    await t.tap(find.byTooltip('Search'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).first, 'sponsor');
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    await shot(t, 'en-17-search');
  }, skip: !shots);

  testWidgets('en-18 Practices overview, entry editor and feelings calendar', (
    t,
  ) async {
    final now = DateTime.now();
    pref('date:1000', {
      'name': 'Sobriety',
      'date': now.subtract(const Duration(days: 5)).toIso8601String(),
    });
    pref('cr:${now.microsecondsSinceEpoch}', {
      'Ситуация': 'Too many meetings before noon',
      'Мои чувства': 'Fear, Anxiety',
      'Мысли': 'I will not keep up with everything',
      'Что можно сделать': 'Take a ten-minute walk and breathe',
    });
    await start(t);
    await press(t, find.text('Practices'));
    await shot(t, 'en-18-practices');
    await press(t, find.text('Journal'));
    // The card title is the last occurrence (search, chips, then cards).
    await press(t, find.text('Crisis entry').last);
    await shot(t, 'en-19-editor');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await press(t, find.text('Overview'));
    await press(t, find.text('Feelings calendar'));
    await shot(t, 'en-20-calendar');
  }, skip: !shots);

  testWidgets('en-21 Groups timer and feelings', (t) async {
    await start(t);
    await press(t, find.text('Groups'));
    await t.scrollUntilVisible(
      find.text('Timer'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await press(t, find.text('Timer'));
    await shot(t, 'en-21-timer');
    await t.tap(find.byType(BackButton).last);
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('Feelings list'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await press(t, find.text('Feelings list'));
    await shot(t, 'en-22-feelings');
  }, skip: !shots);

  testWidgets('en-23 Personal notebook', (t) async {
    await start(t);
    await press(t, find.text('Groups'));
    await t.scrollUntilVisible(
      find.text('Personal notebook'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await press(t, find.text('Personal notebook'));
    await shot(t, 'en-23-notebook');
    await press(t, find.text('New note'));
    await t.enterText(
      find.byType(TextField).at(0),
      'Accepted what I heard today',
    );
    await t.enterText(find.byType(TextField).at(1), 'Online group');
    await t.pump(const Duration(seconds: 1));
    await press(t, find.text('Save and close'));
    await shot(t, 'en-24-notebook-note');
  }, skip: !shots);

  testWidgets('en-25 Group texts, trait hub and speaker preamble', (t) async {
    await start(t);
    openGroup('12steps');
    await t.pumpAndSettle();
    await shot(t, 'en-25-steps');
    await t.tap(find.byType(BackButton).last);
    await t.pumpAndSettle();
    traitHub();
    await t.pumpAndSettle();
    await shot(t, 'en-26-traits');
    await t.tap(find.byType(BackButton).last);
    await t.pumpAndSettle();
    openSpeakerPreamble();
    await t.pumpAndSettle();
    await shot(t, 'en-27-speaker');
  }, skip: !shots);

  testWidgets('en-28 Forms, support and request composer', (t) async {
    pref('person:me', {'Псевдоним': 'Me', 'Поколение': '0'});
    pref('person:mom', {
      'Псевдоним': 'Mom',
      'Поколение': '1',
      'Роль': 'Mother',
    });
    pref('person:dad', {
      'Псевдоним': 'Dad',
      'Поколение': '1',
      'Роль': 'Father',
    });
    await start(t);
    family();
    await t.pumpAndSettle();
    await shot(t, 'en-28-family');
    await t.tap(find.byType(BackButton).last);
    await t.pumpAndSettle();
    inventory();
    await t.pumpAndSettle();
    await shot(t, 'en-29-inventory');
    await press(t, find.text('Table'));
    await shot(t, 'en-30-inventory-table');
    await t.tap(find.byType(BackButton).last);
    await t.pumpAndSettle();
    amends();
    await t.pumpAndSettle();
    await shot(t, 'en-31-amends');
    await t.tap(find.byType(BackButton).last);
    await t.pumpAndSettle();
    support();
    await t.pumpAndSettle();
    await shot(t, 'en-32-support');
    await t.tap(find.byType(BackButton).last);
    await t.pumpAndSettle();
    composeRequest(const ['Fear', 'Shame']);
    await t.pumpAndSettle();
    await t.drag(find.byType(ListView).last, const Offset(0, -420));
    await t.pumpAndSettle();
    await shot(t, 'en-33-request');
  }, skip: !shots);

  testWidgets('en-34 Host mode', (t) async {
    await start(t);
    await press(t, find.text('Groups'));
    await press(t, find.text('Run a meeting'));
    await press(t, find.byTooltip('Mark as done').first);
    // Scroll just enough to bring the progress row and the first stage card
    // under the app bar.
    final firstStage = find.textContaining('1. ');
    for (var i = 0; i < 20; i++) {
      if (firstStage.evaluate().isNotEmpty &&
          t.getTopLeft(firstStage.first).dy >= 150) {
        break;
      }
      await t.drag(find.byType(Scrollable).first, const Offset(0, 40));
      await t.pumpAndSettle();
    }
    await shot(t, 'en-34-host');
  }, skip: !shots);

  testWidgets('en-35 My meetings', (t) async {
    v.put('meetingplan:1', {
      'title': 'Evening group',
      'day': 3,
      'minute': 19 * 60,
      'place': 'https://meet.example.org/evening',
      'note': 'Step four sharing',
      'lead': 30,
    });
    v.put('meetingplan:2', {
      'title': 'Saturday morning group',
      'day': 6,
      'minute': 10 * 60 + 30,
      'place': 'Library, 2nd floor',
      'note': '',
      'lead': -1,
    });
    await start(t);
    await press(t, find.text('Groups'));
    await press(t, find.text('My meetings'));
    await shot(t, 'en-35-meetings');
  }, skip: !shots);

  testWidgets('en-36 Step of the day', (t) async {
    const questions = [
      'What can I no longer control?',
      'Where do I still take on someone else’s responsibility?',
      'Who can I tell about this without fear of judgment?',
    ];
    pref('pool:first:1', [
      for (int i = 0; i < questions.length; i++)
        {'key': 'q$i', 'text': questions[i]},
    ]);
    pref('_home', ['step', 'day']);
    await start(t);
    await shot(t, 'en-36-step');
  }, skip: !shots);

  testWidgets('en-37 Day summary', (t) async {
    pref('_evening_hour', 0);
    pref('_home', ['evening', 'day']);
    final at8 = weekStart(DateTime.now())
        .add(const Duration(hours: 8))
        .microsecondsSinceEpoch;
    v.put('check:$at8', {
      'Мои чувства': 'Calm, gratitude',
      '_topics': ['Work', 'Evening'],
    });
    v.put('favorite:a', {'preview': 'One quiet evening is already self-care.'});
    await start(t);
    await shot(t, 'en-37-evening');
  }, skip: !shots);

  testWidgets('en-38 Erase all data', (t) async {
    await start(t);
    await press(t, find.byTooltip('Settings'));
    await t.scrollUntilVisible(
      find.text('Erase all data'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    await press(t, find.byKey(const ValueKey('wipe-data')));
    await shot(t, 'en-38-wipe');
  }, skip: !shots);

  testWidgets('en-39 Fingerprint unlock', (t) async {
    v.put('_lock', lockRow);
    pref(biometricKey, true);
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      biometricChannel,
      (call) async => call.method == 'available' ? true : 'cancelled',
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        biometricChannel,
        null,
      ),
    );
    await start(t);
    await shot(t, 'en-39-lock');
  }, skip: !shots);
}
