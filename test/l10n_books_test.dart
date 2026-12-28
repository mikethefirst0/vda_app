import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void _setSystemLocale(List<Locale> locales) {
  final d = TestWidgetsFlutterBinding.instance.platformDispatcher;
  d.localeTestValue = locales.first;
  d.localesTestValue = locales;
}

Map<String, dynamic> _book(String id, {int chapters = 2, int lines = 6}) => {
  'id': id,
  'chapters': [
    for (var c = 0; c < chapters; c++)
      {
        'title': c == 0 ? 'Глава первая' : 'Глава вторая',
        'lines': [
          c == 0 ? 'Глава первая' : 'Глава вторая',
          for (var i = 1; i < lines; i++)
            'Строка номер $i раздела $c',
        ],
      },
  ],
};

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    unlockGate = null;
    welcomeEnabled = false;
    _setSystemLocale(const [Locale('ru')]);
  });

  tearDown(() {
    _setSystemLocale(const [Locale('ru')]);
    welcomeEnabled = false;
  });

  Future<void> start(
    WidgetTester t, [
    Size size = const Size(420, 3000),
  ]) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(KeyedSubtree(key: UniqueKey(), child: const App()));
    await t.pumpAndSettle();
  }

  Future<void> press(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> tab(WidgetTester t, String label) async {
    await t.tap(find.text(label));
    await t.pumpAndSettle();
  }

  group('English Books tab', () {
    testWidgets('library lists slots, notes and extra books in English', (
      t,
    ) async {
      v.put('_locale', 'en', history: false);
      pref('book:0', _book('r'));
      pref('pos:r', 0);
      pref('book:4', _book('novel', chapters: 3)..['name'] = 'My novel');
      pref('pos:novel', 1);
      await start(t);
      await tab(t, 'Books');
      for (final label in [
        'Transfer books',
        'How-to, your own EPUB files and batch import',
        'My quotes and bookmarks',
        'Daily readers • read by date',
        'Big Red Book',
        'Yellow Workbook',
        'Daily reader',
        'Loving Parent Guide',
        'Continue • section 1 of 2',
        'Continue • section 2 of 3',
        'Other books',
        'My novel',
        'Loving parent materials',
        'Originals are not modified. Marks are kept for a specific file. '
            'The translation edition is not verified automatically.',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.byTooltip('Book actions'), findsNWidgets(2));
      for (final ru in [
        'Перенос книг',
        'Мои цитаты и закладки',
        'Ежедневники • читать по дате',
        'Большая красная книга',
        'Жёлтая тетрадь',
        'Путеводитель по любящему родителю',
        'Продолжить • раздел 1 из 2',
        'Продолжить • раздел 2 из 2',
        'Другие книги',
        'Материалы любящего родителя',
        'Действия с книгой',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }
      // The book actions menu is English as well.
      await press(t, find.byTooltip('Book actions').first);
      expect(find.text('Replace EPUB'), findsWidgets);
      expect(find.text('Заменить EPUB'), findsNothing);
    });

    testWidgets('book transfer page is English', (t) async {
      v.put('_locale', 'en', history: false);
      await start(t);
      await tab(t, 'Books');
      await press(t, find.text('Transfer books'));
      for (final label in [
        'The app contains no books and does not download them from the '
            'internet. You can transfer your own EPUB files bought in official '
            'stores, for example LitRes.',
        'Import EPUB',
        'Import several EPUBs',
        'How to transfer a book',
        '1. Buy the book in an official store, for example LitRes.',
        '2. Download your own EPUB file without DRM to the device.',
        '3. Tap “Import EPUB” or “Import several EPUBs” and choose one or '
            'more files.',
        '4. The app suggests a section for each recognised book; if several '
            'match the same place, the extras can go to “Other books”. Unknown '
            'books go to “Other books” straight away.',
        'EPUB files up to 12 MB without DRM are supported. Files are read '
            'locally and are not sent over the network. Notes belong to a '
            'specific file; when a book is replaced they stay with the '
            'previous file.',
        'Buy books',
        'LitRes • catalogue',
        'Official e-book store',
        'LitRes • ACA book search',
        'Search by title or author',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      for (final ru in [
        'Импортировать EPUB',
        'Импортировать несколько EPUB',
        'Как перенести книгу',
        'Купить книги',
        'ЛитРес • каталог',
        'ЛитРес • поиск книг ВДА',
        'Официальный магазин электронных книг',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }
    });

    testWidgets('daily readers page is English', (t) async {
      v.put('_locale', 'en', history: false);
      await start(t);
      await tab(t, 'Books');
      await press(t, find.text('Daily readers • read by date'));
      for (final label in [
        'Daily reader',
        'My daily readers',
        'Change the order and visibility',
        'Choose a date',
        'Group reposts; the translation edition is not verified. Search by '
            'day and month; posts from earlier years may appear.',
        'Load your own EPUB edition',
        'RKO literature (Russian)',
        'Catalogue; the edition is not checked automatically',
        'ACA daily reading • English',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.textContaining('Read today • '), findsOneWidget);
      expect(
        find.text('Two texts from the Vesna group • loaded from t.me on tap'),
        findsOneWidget,
      );
      for (final ru in [
        'Мои ежедневники',
        'Настроить порядок и видимость',
        'Выбрать день',
        'Загрузить своё издание EPUB',
        'Литература РКО',
        'Ежедневное чтение ACA • английский',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }
    });
  });

  group('English reader', () {
    testWidgets('reader chrome, contents and search are English', (t) async {
      v.put('_locale', 'en', history: false);
      pref('book:0', _book('r'));
      await start(t);
      await tab(t, 'Books');
      await press(t, find.text('Big Red Book'));
      expect(find.byTooltip('Search'), findsOneWidget);
      expect(find.byTooltip('Appearance'), findsOneWidget);
      expect(find.byTooltip('Bookmarks'), findsOneWidget);
      expect(find.byTooltip('Full screen'), findsOneWidget);
      expect(find.textContaining('Section 1 of 2 · '), findsOneWidget);
      expect(
        find.text('Раздел 1 из 2', findRichText: true),
        findsNothing,
      );
      expect(find.textContaining('Раздел 1 из 2'), findsNothing);
      expect(find.byTooltip('Оформление'), findsNothing);
      expect(find.byTooltip('Во весь экран'), findsNothing);

      // Contents page.
      await press(t, find.byIcon(Icons.format_list_bulleted));
      expect(find.text('Contents'), findsOneWidget);
      expect(find.text('Глава вторая'), findsOneWidget);
      expect(find.text('Оглавление'), findsNothing);
      await press(t, find.byType(BackButton));

      // Search dialog and empty result page.
      await press(t, find.byTooltip('Search'));
      expect(find.text('Search in the book'), findsOneWidget);
      await t.enterText(
        find.byType(TextFormField),
        'нет такой фразы',
      );
      await t.tap(find.text('Done'));
      await t.pumpAndSettle();
      expect(find.text('Found: 0'), findsOneWidget);
      expect(find.text('No such phrase in the book'), findsOneWidget);
      expect(find.text('Найдено: 0'), findsNothing);
      await press(t, find.byType(BackButton));

      // End of the section and of the book.
      await t.drag(find.byType(CustomScrollView), const Offset(0, -9000));
      await t.pumpAndSettle();
      expect(find.textContaining('end of section'), findsOneWidget);
      expect(find.textContaining('конец раздела'), findsNothing);
      await press(t, find.text('Глава вторая'));
      expect(v.get('pos:r'), 1);
      expect(find.text('End of the book'), findsOneWidget);
      expect(find.text('Конец книги'), findsNothing);
    });

    testWidgets(
      'appearance sheet is English while stored values stay Russian',
      (t) async {
        v.put('_locale', 'en', history: false);
        pref('book:0', _book('r'));
        await start(t);
        await tab(t, 'Books');
        await press(t, find.text('Big Red Book'));
        await press(t, find.byTooltip('Appearance'));
        for (final label in [
          'Page tone',
          'Font',
          'Line spacing',
          'Margins',
          'Justify text',
          'Swipe turns by section',
          'Otherwise by screen',
          'Auto',
          'White',
          'Paper',
          'Gray',
          'Night',
          'System',
          'Book',
          'Mono',
          'Tight',
          'Loose',
          'Narrow',
          'Wide',
        ]) {
          expect(find.text(label), findsWidgets, reason: label);
        }
        expect(find.text('Normal'), findsNWidgets(2));
        expect(find.byTooltip('Decrease font size'), findsOneWidget);
        expect(find.byTooltip('Increase font size'), findsOneWidget);
        expect(find.text('Тема страницы'), findsNothing);
        expect(find.text('Шрифт'), findsNothing);
        expect(
          find.text('Межстрочный интервал'),
          findsNothing,
        );
        expect(find.text('Поля'), findsNothing);

        await press(t, find.bySemanticsLabel('Page tone: Paper'));
        expect(v.get('_rtheme'), 'Бумага');
        await press(t, find.text('Tight'));
        expect(v.get('_leading'), 1.2);
        await press(t, find.text('Book'));
        expect(v.get('_font'), 'Книжный');
        await press(t, find.text('Narrow'));
        expect(v.get('_margins'), 'Узкие');
        expect(find.bySemanticsLabel('Page tone: Paper'), findsOneWidget);
      },
    );
  });

  group('English quotes and marks', () {
    testWidgets('quote shelf shows translated sources and actions', (t) async {
      v.put('_locale', 'en', history: false);
      pref('book:0', _book('r'));
      pref('meeting:1', {'text': 'Мысль'});
      Map<String, dynamic> quote(String preview, int c, int i) => {
        'preview': preview,
        'title': 'Первый',
        'c': c,
        'i': i,
      };
      pref('favorite:r:0:0:0:5', quote('Любовь', 0, 0));
      pref('favorite:group-the_problem:0:0:0:5', quote('Группа', 0, 0));
      pref('favorite:meeting-1:0:0:0:5', quote('Заметка', 0, 0));
      pref(
        'favorite:preamble-speaker:0:0:0:5',
        quote('Преамбула', 0, 0),
      );
      pref('favorite:daily-x:0:0:0:5', quote('День', 0, 0));
      pref('favorite:book-x:0:0:0:5', quote('Текст', 0, 0));
      await start(t);
      await tab(t, 'Quotes');
      expect(find.text('My quotes'), findsOneWidget);
      expect(find.text('Favorites'), findsOneWidget);
      expect(find.text('Bookmarks'), findsOneWidget);
      expect(find.text('Text or source'), findsOneWidget);
      for (final source in [
        'Big Red Book',
        'Groups',
        'Meeting notes',
        'Preambles',
        'Daily reader',
        'Book',
      ]) {
        expect(find.text(source), findsOneWidget, reason: source);
      }
      expect(find.text('Open in book'), findsOneWidget);
      expect(find.text('Open in group'), findsOneWidget);
      expect(find.text('Open note'), findsOneWidget);
      expect(find.text('Open preamble'), findsOneWidget);
      expect(find.byTooltip('Remove from favorites'), findsNWidgets(6));
      for (final ru in [
        'Мои цитаты',
        'Избранное',
        'Текст или источник',
        'Группы',
        'Заметки с группы',
        'Преамбулы',
        'Открыть в книге',
        'Открыть на группе',
        'Открыть заметку',
        'Открыть преамбулу',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }
      // Empty bookmarks view.
      await press(t, find.text('Bookmarks'));
      expect(
        find.text('No bookmarks yet. You can add them by selecting text.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Пока нет закладок. Их можно добавить через выделение текста.',
        ),
        findsNothing,
      );
    });

    testWidgets('bookmarks and notes page is English', (t) async {
      v.put('_locale', 'en', history: false);
      pref('book:0', _book('r'));
      pref('bookmark:r:0:0', {
        'c': 0,
        'i': 0,
        'preview': 'Строка один',
        'title': 'Глава первая',
      });
      pref('note:r:0:1', {
        'c': 0,
        'i': 1,
        'preview': 'Строка два',
        'title': 'Глава первая',
        'Комментарий': 'Мысль',
      });
      pref('mark:r:0:2', {
        'c': 0,
        'i': 2,
        'preview': 'Строка три',
        'title': 'Глава первая',
      });
      await start(t);
      await tab(t, 'Books');
      await press(t, find.text('Big Red Book'));
      await press(t, find.byTooltip('Bookmarks'));
      expect(find.text('Bookmarks and notes'), findsOneWidget);
      expect(find.text('Bookmarks'), findsOneWidget);
      expect(find.text('Notes'), findsOneWidget);
      expect(find.text('Highlight'), findsOneWidget);
      expect(find.byTooltip('Go to text'), findsOneWidget);
      expect(find.byTooltip('Remove'), findsNWidgets(2));
      for (final ru in [
        'Закладки и заметки',
        'Закладки',
        'Заметки',
        'Маркер',
        'К тексту',
        'Убрать',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }
      // Note editor title and field label are English, stored field stays.
      await press(t, find.text('Строка два\nМысль'));
      expect(find.text('Note'), findsOneWidget);
      expect(find.text('Comment'), findsOneWidget);
      expect(find.text('Комментарий'), findsNothing);
      await press(t, find.byType(BackButton));

      // Removing a bookmark shows the English undo message.
      await press(t, find.byTooltip('Remove').first);
      expect(v.get('bookmark:r:0:0'), isNull);
      expect(find.text('Mark removed'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
    });
  });

  group('English display helpers', () {
    test('book, quote, reader and field labels are translated', () {
      v.put('_locale', 'en', history: false);
      expect(bookSlotLabel(0), 'Big Red Book');
      expect(bookSlotLabel(1), 'Yellow Workbook');
      expect(bookSlotLabel(2), 'Daily reader');
      expect(bookSlotLabel(3), 'Loving Parent Guide');
      expect(bookTitle(0), 'Big Red Book');
      expect(bookTitle(2), 'Daily reader');
      pref('book:4', {'id': 'novel', 'name': 'My novel', 'chapters': []});
      expect(bookTitle(4), 'My novel');
      expect(bookTitle(5, {'id': 'x', 'chapters': []}), 'Book 2');
      expect(bookTitle(-1), 'Book');
      expect(quoteSource('r'), 'Book');
      expect(quoteSource('group-the_problem'), 'Groups');
      expect(quoteSource('meeting-1'), 'Meeting notes');
      expect(quoteSource('preamble-speaker'), 'Preambles');
      expect(quoteSource('daily-x'), 'Daily reader');
      pref('book:0', _book('r'));
      expect(quoteSource('r'), 'Big Red Book');
      expect(readerToneLabel('Как в приложении'), 'Auto');
      expect(readerToneLabel('Белая'), 'White');
      expect(readerToneLabel('Бумага'), 'Paper');
      expect(readerToneLabel('Серая'), 'Gray');
      expect(readerToneLabel('Ночь'), 'Night');
      expect(readerToneLabel('Другое'), 'Другое');
      expect(fontOptionLabel('Системный'), 'System');
      expect(fontOptionLabel('Книжный'), 'Book');
      expect(fontOptionLabel('Моно'), 'Mono');
      expect(spacingOptionLabel('Плотно'), 'Tight');
      expect(spacingOptionLabel('Обычно'), 'Normal');
      expect(spacingOptionLabel('Свободно'), 'Loose');
      expect(marginOptionLabel('Узкие'), 'Narrow');
      expect(marginOptionLabel('Обычные'), 'Normal');
      expect(marginOptionLabel('Широкие'), 'Wide');
      expect(fieldLabel('Комментарий'), 'Comment');
      expect(fieldLabel('Ситуация'), 'Situation');
      expect(fieldLabel('Другое поле'), 'Другое поле');
      expect(
        L.readerSectionOf(1, 2, '5 min left'),
        'Section 1 of 2 · 5 min left',
      );
    });

    test('labels stay Russian in Russian', () {
      v.put('_locale', 'ru', history: false);
      expect(bookSlotLabel(0), 'Большая красная книга');
      expect(
        bookSlotLabel(3),
        'Путеводитель по любящему родителю',
      );
      expect(bookTitle(1), 'Жёлтая тетрадь');
      expect(bookTitle(5, {'id': 'x', 'chapters': []}), 'Книга 2');
      expect(bookTitle(-1), 'Книга');
      expect(quoteSource('group-the_problem'), 'Группы');
      expect(quoteSource('meeting-1'), 'Заметки с группы');
      expect(quoteSource('preamble-speaker'), 'Преамбулы');
      expect(quoteSource('daily-x'), 'Ежедневник');
      expect(quoteSource('other'), 'Книга');
      expect(readerToneLabel('Как в приложении'), 'Авто');
      for (final tone in ['Белая', 'Бумага', 'Серая', 'Ночь']) {
        expect(readerToneLabel(tone), tone);
      }
      expect(fontOptionLabel('Книжный'), 'Книжный');
      expect(spacingOptionLabel('Плотно'), 'Плотно');
      expect(marginOptionLabel('Широкие'), 'Широкие');
      expect(fieldLabel('Комментарий'), 'Комментарий');
      expect(
        L.readerSectionOf(1, 2, 'ещё 5 мин'),
        'Раздел 1 из 2 · ещё 5 мин',
      );
    });
  });
}
