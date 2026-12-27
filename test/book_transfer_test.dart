import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

base class _FakeFile extends PlatformFile {
  _FakeFile(this.name, this.bytes) : uri = Uri.file('/fake/$name');

  @override
  final String name;
  final Uint8List bytes;

  @override
  final Uri uri;

  @override
  Never get xFile => throw UnimplementedError();

  @override
  int? lengthSync() => bytes.length;

  @override
  Future<int?> length() async => bytes.length;

  @override
  Future<Uint8List> readAsBytes() async => bytes;

  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(bytes);
}

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    bookImporting.value = false;
  });

  tearDown(() {
    bookImporting.value = false;
  });

  Future<void> pumpShell(WidgetTester t) async {
    t.view.physicalSize = const Size(420, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        scaffoldMessengerKey: msg,
        theme: appTheme(Brightness.light),
        home: const Scaffold(),
      ),
    );
    await t.pumpAndSettle();
  }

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

  test('Пакетный импорт пропускает второй файл на тот же штатный слот', () {
    final plan = planEpubImport(
      [
        EpubCandidate('БКК_ВДА.epub', {'id': 'red-a', 'title': 'БКК'}),
        EpubCandidate('Большая красная книга.epub', {
          'id': 'red-b',
          'title': 'Большая красная книга',
        }),
        EpubCandidate('мой_роман.epub', {'id': 'novel', 'title': 'Мой роман'}),
      ],
      {
        0: {'id': 'old-red'},
        4: {'id': 'old-extra'},
        6: {'id': 'old-extra-six'},
      },
      firstExtraSlot: 6,
    );

    expect(plan.items.map((item) => item.slot), [0, 7]);
    expect(plan.items.map((item) => item.replaces), [true, false]);
    expect(plan.skipped, hasLength(1));
    expect(
      plan.skipped.single,
      contains('для «Большая красная книга» уже выбран другой файл'),
    );
  });

  test('Выбор разделов: второе назначение на тот же слот пропускается', () {
    final plan = planEpubImportWithDestinations(
      [
        EpubCandidate('роман.epub', {'id': 'r', 'title': 'Роман'}),
        EpubCandidate('БКК_ВДА.epub', {'id': 'red', 'title': 'БКК'}),
      ],
      {},
      [0, 0],
    );
    expect(plan.items.map((item) => item.slot), [0]);
    expect(plan.items.single.candidate.id, 'r');
    expect(plan.items.single.replaces, isFalse);
    expect(plan.skipped, hasLength(1));
    expect(
      plan.skipped.single,
      contains('для «Большая красная книга» уже выбран другой файл'),
    );

    final extras = planEpubImportWithDestinations(
      [
        EpubCandidate('a.epub', {'id': 'a', 'title': 'A'}),
        EpubCandidate('b.epub', {'id': 'b', 'title': 'B'}),
      ],
      {
        4: {'id': 'old-four'},
        6: {'id': 'old-six'},
      },
      [extraBookChoice, extraBookChoice],
      firstExtraSlot: 4,
    );
    expect(extras.items.map((item) => item.slot), [5, 7]);
    expect(extras.items.every((item) => !item.replaces), isTrue);
  });

  test('Выбор разделов без открытого экрана возвращает null', () async {
    expect(await chooseEpubDestinations(const [], const []), isNull);
  });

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

  testWidgets(
    'Диалог «Куда добавить книги?» меняет местами выбранные разделы',
    (t) async {
      await pumpShell(t);
      final candidates = [
        EpubCandidate('Первый.epub', {'id': 'a', 'title': 'Первый'}),
        EpubCandidate('Второй.epub', {'id': 'b', 'title': 'Второй'}),
      ];
      final pending = chooseEpubDestinations(candidates, [0, extraBookChoice]);
      await t.pumpAndSettle();

      expect(find.text('Куда добавить книги?'), findsOneWidget);
      expect(
        find.textContaining('Выберите раздел для каждой книги'),
        findsOneWidget,
      );
      expect(find.text('Первый.epub'), findsOneWidget);
      expect(find.text('Второй.epub'), findsOneWidget);
      expect(find.byType(DropdownButton<int>), findsNWidgets(2));
      expect(
        t
            .widget<DropdownButton<int>>(find.byType(DropdownButton<int>).at(0))
            .value,
        0,
      );
      expect(
        t
            .widget<DropdownButton<int>>(find.byType(DropdownButton<int>).at(1))
            .value,
        extraBookChoice,
      );

      await t.tap(find.byType(DropdownButton<int>).at(1));
      await t.pumpAndSettle();
      await t.tap(find.text('Большая красная книга').last);
      await t.pumpAndSettle();

      expect(
        t
            .widget<DropdownButton<int>>(find.byType(DropdownButton<int>).at(0))
            .value,
        extraBookChoice,
      );
      expect(
        t
            .widget<DropdownButton<int>>(find.byType(DropdownButton<int>).at(1))
            .value,
        0,
      );
      await t.tap(find.text('Загрузить'));
      await t.pumpAndSettle();
      expect(await pending, [extraBookChoice, 0]);

      final cancelled = chooseEpubDestinations(candidates, [
        2,
        extraBookChoice,
      ]);
      await t.pumpAndSettle();
      await t.tap(find.text('Отмена'));
      await t.pumpAndSettle();
      expect(await cancelled, isNull);
    },
  );

  testWidgets('Подтверждение замены книг: отмена, фон и согласие', (t) async {
    pref('book:4', {'id': 'old-novel', 'name': 'Мой роман'});
    await pumpShell(t);
    final items = [
      EpubPlanItem(
        EpubCandidate('red-new.epub', {'id': 'red', 'title': 'БКК'}),
        0,
        replaces: true,
      ),
      EpubPlanItem(
        EpubCandidate('novel-new.epub', {'id': 'novel', 'title': 'Роман'}),
        4,
        replaces: true,
      ),
    ];

    var pending = confirmBookReplacements(items);
    await t.pumpAndSettle();
    expect(find.text('Заменить книги?'), findsOneWidget);
    expect(
      find.textContaining('Новые файлы займут места уже загруженных книг'),
      findsOneWidget,
    );
    expect(find.text('Большая красная книга ← red-new.epub'), findsOneWidget);
    expect(find.text('Мой роман ← novel-new.epub'), findsOneWidget);
    await t.tap(find.text('Отмена'));
    await t.pumpAndSettle();
    expect(await pending, isFalse);

    pending = confirmBookReplacements(items);
    await t.pumpAndSettle();
    await t.tapAt(const Offset(2, 2));
    await t.pumpAndSettle();
    expect(await pending, isFalse);

    pending = confirmBookReplacements(items);
    await t.pumpAndSettle();
    await t.tap(find.text('Заменить'));
    await t.pumpAndSettle();
    expect(await pending, isTrue);
  });

  testWidgets('Удаление книги: отмена сохраняет, подтверждение стирает', (
    t,
  ) async {
    pref('book:4', {'id': 'novel', 'name': 'Мой роман', 'chapters': []});
    await pumpShell(t);

    unawaited(deleteBook(4));
    await t.pumpAndSettle();
    expect(
      find.text('Удалить книгу из библиотеки? Заметки и цитаты сохранятся.'),
      findsOneWidget,
    );
    await t.tap(find.text('Отмена'));
    await t.pumpAndSettle();
    expect(v.get('book:4'), isNotNull);

    unawaited(deleteBook(4));
    await t.pumpAndSettle();
    await t.tap(find.text('Да'));
    await t.pumpAndSettle();
    expect(v.get('book:4'), isNull);
    expect(find.text('Книга удалена'), findsOneWidget);
  });

  testWidgets('Импорт EPUB: отчёт о неподходящих файлах и блокировка повтора', (
    t,
  ) async {
    await pumpShell(t);
    final pending = importEpubFiles([
      _FakeFile('notes.pdf', Uint8List(0)),
      _FakeFile('cover.txt', Uint8List.fromList([1])),
    ]);
    await t.pumpAndSettle();

    expect(find.text('Книги не загружены'), findsOneWidget);
    expect(find.text('Не загружено: 2'), findsOneWidget);
    expect(find.textContaining('notes.pdf: нужен файл EPUB'), findsOneWidget);
    expect(find.textContaining('cover.txt: нужен файл EPUB'), findsOneWidget);
    expect(bookImporting.value, isTrue);

    await importEpubFiles([_FakeFile('ignored.txt', Uint8List(0))]);
    expect(find.text('Книги не загружены'), findsOneWidget);
    expect(find.textContaining('ignored.txt'), findsNothing);

    await t.tap(find.text('Понятно'));
    await t.pumpAndSettle();
    await pending;
    expect(bookImporting.value, isFalse);

    await importEpubFiles(const []);
    expect(bookImporting.value, isFalse);
  });
}
