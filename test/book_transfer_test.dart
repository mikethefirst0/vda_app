import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    bookImporting.value = false;
  });

  test('Перенос узнаёт книги по имени, названию и содержанию', () {
    expect(matchBookSlot('БКК_ВДА.epub', {'title': 'БКК'}), 0);
    expect(matchBookSlot('book.epub', {'title': 'Жёлтая тетрадь'}), 1);
    expect(matchBookSlot('book.epub', {'title': 'Ежедневник ВДА'}), 2);
    expect(
      matchBookSlot('parent.epub', {
        'title': 'Путеводитель по любящему родителю',
      }),
      3,
    );
    expect(matchBookSlot('novel.epub', {'title': 'Мой роман'}), isNull);
    expect(
      matchBookSlot('unknown.epub', {
        'title': 'Без названия',
        'steps': {for (int i = 1; i <= 12; i++) '$i': i},
        'tasks': [1],
      }),
      1,
    );
    expect(
      matchBookSlot('unknown.epub', {
        'title': 'Без названия',
        'dates': {for (int i = 1; i <= 12; i++) 'день $i': i},
      }),
      2,
    );
  });

  test('Поиск на ЛитРес и чистое имя файла EPUB', () {
    final url = Uri.parse(litresSearchUrl('ВДА ежедневник'));
    expect(url.scheme, 'https');
    expect(url.host, 'www.litres.ru');
    expect(url.path, '/search/');
    expect(url.queryParameters['q'], 'ВДА ежедневник');
    expect(litresUrl, 'https://www.litres.ru/');

    expect(
      cleanEpubName('  Мой_роман.epub  ', {'title': 'Роман'}),
      'Мой роман',
    );
    expect(cleanEpubName('My   Book.EPUB', {'title': 'Роман'}), 'My Book');
    expect(cleanEpubName('.epub', {'title': ' Роман '}), 'Роман');
    expect(cleanEpubName('.epub', {'title': 'EPUB'}), 'Книга');
    expect(cleanEpubName('___', {'title': ''}), 'Книга');
  });

  test('Название книги: штатные имена, своё имя и запасной вариант', () {
    expect(bookTitle(0), 'Большая красная книга');
    expect(bookTitle(3), 'Путеводитель по любящему родителю');
    expect(bookTitle(4), 'Книга 1');
    expect(bookTitle(-1, {}), 'Книга');

    pref('book:4', {'name': '  Мой роман  '});
    expect(bookTitle(4), 'Мой роман');

    pref('book:5', {'title': ' Роман '});
    expect(bookTitle(5), 'Роман');

    pref('book:5', {'name': ' ', 'title': 'EPUB'});
    expect(bookTitle(5), 'Книга 2');
    expect(bookTitle(5, {'title': 'EPUB'}), 'Книга 2');
    expect(bookTitle(5, {'title': 'Роман'}), 'Роман');
  });

  test('Слоты книг: штатные, дополнительные и некорректные ключи', () {
    pref('book:0', {'title': 'Красная книга'});
    pref('book:4', {'name': 'Мой роман'});
    pref('book:7', 'не книга');
    pref('book:-1', {'title': 'Мимо'});
    pref('book:abc', {'title': 'Мимо'});
    pref('note:4', {'title': 'Не книга'});
    expect(savedBookSlots(), [0, 4]);
    expect(extraBookSlots(), [4]);
  });

  test('Пакетный импорт распределяет книги, заменяет и пропускает дубли', () {
    final existing = <int, Map<String, dynamic>>{
      0: {'id': 'red-old', 'title': 'Большая красная книга'},
    };
    final plan = planEpubImport([
      EpubCandidate('БКК_ВДА.epub', {'id': 'red-new', 'title': 'БКК'}),
      EpubCandidate('ЖТ_ВДА.epub', {'id': 'yellow', 'title': 'Жёлтая тетрадь'}),
      EpubCandidate('мой_роман.epub', {'id': 'novel', 'title': 'Мой роман'}),
      EpubCandidate('мой_роман.epub', {'id': 'novel', 'title': 'Мой роман'}),
      EpubCandidate('old.epub', {'id': 'red-old', 'title': 'Старая'}),
    ], existing);

    expect(plan.items.map((item) => item.slot), [0, 1, 4]);
    expect(plan.items.map((item) => item.replaces), [true, false, false]);
    expect(plan.skipped, hasLength(2));
    expect(plan.skipped[0], contains('выбран дважды'));
    expect(plan.skipped[1], contains('уже в библиотеке'));
  });

  test(
    'Импорт предлагает разложить несколько ежедневников по разным слотам',
    () {
      EpubCandidate daily(String filename, String id, String title) {
        return EpubCandidate(filename, {
          'id': id,
          'title': title,
          'dates': {for (int i = 1; i <= 12; i++) 'день $i': i},
        });
      }

      final candidates = [
        daily('Ежедневник ВДА.epub', 'smr', 'Ежедневник ВДА'),
        daily('Ежедневники ВДА (сборник).epub', 'collection', 'Сборник'),
        daily('Утверждения Рокель Лернер.epub', 'lerner', 'Утверждения'),
        daily('Мелоди Битти.epub', 'beattie', 'Мелоди Битти'),
      ];
      final existing = <int, Map<String, dynamic>>{
        4: {'id': 'extra-old', 'name': 'Старая книга'},
      };
      final proposed = proposeEpubDestinations(candidates, existing);
      expect(proposed, [2, extraBookChoice, extraBookChoice, extraBookChoice]);

      final plan = planEpubImportWithDestinations(
        candidates,
        existing,
        proposed,
      );
      expect(plan.items.map((item) => item.slot), [2, 5, 6, 7]);
      expect(plan.skipped, isEmpty);
      expect(plan.items.every((item) => !item.replaces), isTrue);

      assignEpubDestination(proposed, 1, 2);
      expect(proposed, [extraBookChoice, 2, extraBookChoice, extraBookChoice]);
      final chosen = planEpubImportWithDestinations(
        candidates,
        existing,
        proposed,
      );
      expect(chosen.items.map((item) => item.slot), [5, 2, 6, 7]);
      expect(chosen.items[1].candidate.id, 'collection');

      final replacing = planEpubImportWithDestinations(candidates, {
        2: {'id': 'old-daily'},
        4: {'id': 'extra-old'},
        5: {'id': 'extra-older'},
      }, proposed);
      expect(replacing.items[0].slot, 6);
      expect(replacing.items[1].slot, 2);
      expect(replacing.items[1].replaces, isTrue);
    },
  );

  test(
    'Отбор кандидатов пропускает дубли в пакете и уже загруженные файлы',
    () {
      final problems = <String>[];
      final eligible = eligibleEpubCandidates(
        [
          EpubCandidate('one.epub', {'id': 'one'}),
          EpubCandidate('one-copy.epub', {'id': 'one'}),
          EpubCandidate('old.epub', {'id': 'old'}),
          EpubCandidate('two.epub', {'id': 'two'}),
        ],
        {
          0: {'id': 'old'},
        },
        problems,
      );
      expect(eligible.map((candidate) => candidate.filename), [
        'one.epub',
        'two.epub',
      ]);
      expect(problems, hasLength(2));
      expect(problems[0], contains('выбран дважды'));
      expect(problems[1], contains('уже в библиотеке'));
    },
  );

  test(
    'Своя книга из плана сохраняется, подписывается и находится в цитатах',
    () async {
      final plan = planEpubImport([
        EpubCandidate('мой_роман.epub', {
          'id': 'novel',
          'title': 'Роман',
          'chapters': [
            {
              'title': 'Глава',
              'lines': ['Текст'],
            },
          ],
          'steps': {},
          'tasks': [],
          'dates': {},
          'questions': [],
          'tables': {},
          'illustrations': {},
        }),
      ], {});

      await applyEpubPlan(plan);

      expect(v.get('book:4')['name'], 'мой роман');
      expect(bookTitle(4), 'мой роман');
      expect(volumeSlot('novel'), 4);
      expect(quoteSource('novel'), 'мой роман');
    },
  );

  testWidgets(
    'Вкладка «Книги» открывает «Перенос книг» с инструкцией и ЛитРес',
    (t) async {
      t.view.physicalSize = const Size(360, 780);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(const App());
      await t.pumpAndSettle();

      await t.tap(find.text('Книги'));
      await t.pumpAndSettle();
      expect(find.text('Перенос книг'), findsOneWidget);
      await t.tap(find.text('Перенос книг'));
      await t.pumpAndSettle();

      expect(find.text('Перенос книг'), findsOneWidget);
      expect(find.text('Импортировать EPUB'), findsOneWidget);
      expect(find.text('Импортировать несколько EPUB'), findsOneWidget);

      await t.scrollUntilVisible(
        find.text(
          'Поддерживаются файлы EPUB до 12 МБ без DRM. Файлы читаются локально и не отправляются в сеть. Заметки привязаны к конкретному файлу; при замене книги они остаются у прежнего файла.',
        ),
        150,
      );
      expect(find.textContaining('EPUB до 12 МБ без DRM'), findsOneWidget);
      await t.scrollUntilVisible(find.text('ЛитРес • поиск книг ВДА'), 150);
      expect(find.text('ЛитРес • каталог'), findsOneWidget);
      expect(find.text('ЛитРес • поиск книг ВДА'), findsOneWidget);
    },
  );

  testWidgets('Своя книга открывается из библиотеки со своим названием', (
    t,
  ) async {
    pref('book:4', {
      'id': 'novel',
      'title': 'Роман',
      'name': 'Мой роман',
      'chapters': [
        {
          'title': 'Глава',
          'lines': ['Текст своей книги'],
        },
      ],
      'steps': {},
      'tasks': [],
      'dates': {},
      'questions': [],
      'tables': {},
      'illustrations': {},
    });
    t.view.physicalSize = const Size(360, 780);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();

    await t.tap(find.text('Книги'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Мой роман'), 150);
    await t.tap(find.text('Мой роман'));
    await t.pumpAndSettle();

    expect(find.text('Мой роман'), findsOneWidget);
    expect(find.text('Текст своей книги'), findsOneWidget);
  });
}
