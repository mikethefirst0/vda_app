import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

Finder selectableContaining(String part) => find.byWidgetPredicate(
  (w) =>
      w is SelectableText &&
      ((w.data ?? w.textSpan?.toPlainText() ?? '').contains(part)),
);

const hurtFields = [
  'Кто',
  'Ситуация',
  'Мои чувства',
  'Последствия',
  'Что мне было нужно',
  'Мои границы',
];

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  Future<void> pumpShell(
    WidgetTester t, {
    Size size = const Size(420, 2000),
  }) async {
    t.view.physicalSize = size;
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

  test('FamilyLinks рисует связи и пропускает отсутствующие точки', () {
    const points = {
      'a': Offset(10, 20),
      'b': Offset(30, 20),
      'c': Offset(50, 90),
    };
    final painter = FamilyLinks(points, [
      {'_a': 'a', '_b': 'b'},
      {'_a': 'a', '_b': 'c'},
      {'_a': 'a', '_b': 'missing'},
      {'_a': 'missing', '_b': 'b'},
    ]);
    expect(painter.shouldRepaint(FamilyLinks(points, const [])), isTrue);
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    painter.paint(canvas, const ui.Size(120, 120));
    expect(recorder.endRecording(), isNotNull);
  });

  testWidgets('Семейное дерево: пустое состояние и форма человека', (t) async {
    await pumpShell(t);
    family();
    await t.pumpAndSettle();

    expect(find.text('Семейное дерево'), findsOneWidget);
    expect(find.text('Добавить человека'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Фильтр по семейной модели'), findsOneWidget);
    expect(find.text('Связать двух людей'), findsNothing);
    expect(find.textContaining('Поколение '), findsNothing);

    await t.tap(find.text('Добавить человека'));
    await t.pumpAndSettle();
    expect(find.text('Человек'), findsOneWidget);
    expect(
      selectableContaining('Используйте псевдонимы. Поколение: 0 для себя'),
      findsOneWidget,
    );
    for (final f in personFields) {
      expect(find.text(f), findsOneWidget);
    }
    expect(find.byType(TextField), findsNWidgets(6));
  });

  testWidgets('Семейное дерево: поколения, фильтр, карточки и связи', (
    t,
  ) async {
    v.put('person:a', {
      personFields[0]: 'Я',
      personFields[1]: '0',
      personFields[3]: 'Контроль',
    });
    v.put('person:b', {
      personFields[0]: 'Мама',
      personFields[1]: '1',
      personFields[3]: 'Избегание',
    });
    v.put('person:c', {personFields[0]: 'Без модели'});
    v.put('person:d', {personFields[1]: '0'});
    v.put('edge:1', {
      '_a': 'person:b',
      '_b': 'person:a',
      'Родство': 'мать',
      'Близость, конфликт, контакт': 'доверие',
    });
    await pumpShell(t, size: const Size(420, 2400));
    family();
    await t.pumpAndSettle();

    expect(find.text('Поколение 1'), findsOneWidget);
    expect(find.text('Поколение 0'), findsOneWidget);
    expect(find.text('Я'), findsNWidgets(2));
    expect(find.text('Мама'), findsNWidgets(2));
    expect(find.text('Без модели'), findsNWidgets(2));
    expect(find.text('Без имени'), findsNWidgets(2));
    expect(find.widgetWithText(ActionChip, 'Я'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Мама'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Без имени'), findsOneWidget);
    expect(find.text('Связать двух людей'), findsOneWidget);
    expect(find.text('Мама → Я'), findsOneWidget);
    expect(find.text('мать • доверие'), findsOneWidget);

    await t.enterText(find.byType(TextField), 'КОНТРОЛЬ');
    await t.pumpAndSettle();
    expect(find.widgetWithText(ActionChip, 'Я'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Мама'), findsNothing);
    expect(find.widgetWithText(ActionChip, 'Без модели'), findsNothing);
    expect(find.widgetWithText(ActionChip, 'Без имени'), findsNothing);
    expect(find.text('Поколение 1'), findsOneWidget);
    expect(find.text('Поколение 0'), findsOneWidget);
    expect(find.text('Мама → Я'), findsOneWidget);

    await t.enterText(find.byType(TextField), '');
    await t.pumpAndSettle();
    expect(find.widgetWithText(ActionChip, 'Мама'), findsOneWidget);

    await t.tap(find.widgetWithText(ActionChip, 'Мама'));
    await t.pumpAndSettle();
    expect(find.text('Человек'), findsOneWidget);
    expect(
      t.widget<TextField>(find.byType(TextField).first).controller!.text,
      'Мама',
    );
    await t.pageBack();
    await t.pumpAndSettle();

    await t.tap(find.text('Мама → Я'));
    await t.pumpAndSettle();
    expect(find.text('Связь'), findsOneWidget);
    expect(find.text('Родство'), findsOneWidget);
    expect(find.text('Близость, конфликт, контакт'), findsOneWidget);
    final edgeFields = t.widgetList<TextField>(find.byType(TextField)).toList();
    expect(edgeFields, hasLength(2));
    expect(edgeFields[0].controller!.text, 'мать');
    expect(edgeFields[1].controller!.text, 'доверие');
  });

  testWidgets('Связь двух людей: отмена на любом шаге и создание', (t) async {
    v.put('person:a', {personFields[0]: 'Я'});
    v.put('person:b', {personFields[0]: 'Мама'});
    await pumpShell(t, size: const Size(420, 2000));
    family();
    await t.pumpAndSettle();

    await t.tap(find.text('Связать двух людей'));
    await t.pumpAndSettle();
    expect(find.text('Кто?'), findsOneWidget);
    expect(find.text('Я'), findsOneWidget);
    expect(find.text('Мама'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Кто?'), findsNothing);

    await t.tap(find.text('Связать двух людей'));
    await t.pumpAndSettle();
    await t.tap(find.text('Я'));
    await t.pumpAndSettle();
    expect(find.text('С кем?'), findsOneWidget);
    expect(find.text('Я'), findsNothing);
    expect(find.text('Мама'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('С кем?'), findsNothing);
    expect(find.byType(TextField), findsOneWidget);

    await t.tap(find.text('Связать двух людей'));
    await t.pumpAndSettle();
    await t.tap(find.text('Я'));
    await t.pumpAndSettle();
    await t.tap(find.text('Мама'));
    await t.pumpAndSettle();
    expect(find.text('Я → Мама'), findsOneWidget);
    expect(find.text('Родство'), findsOneWidget);
    expect(find.text('Близость, конфликт, контакт'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets('Дерево черт: листья, переключение и общие кнопки', (t) async {
    expect(traitRows, hasLength(14));
    await pumpShell(t, size: const Size(420, 1800));
    page<void>('Дерево', () => const SingleChildScrollView(child: Tree()));
    await t.pumpAndSettle();

    expect(find.byKey(const ValueKey('leaf-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('leaf-13')), findsOneWidget);
    expect(
      find.text(
        'Зелёный лист — опора. Нажатие покажет черту красным. Удержание открывает полный текст.',
      ),
      findsOneWidget,
    );
    expect(find.text('Показать все черты'), findsOneWidget);
    expect(find.text(traitRows[0][1]), findsOneWidget);
    expect(find.text(traitRows[0][0]), findsNothing);
    expect(find.text(traitRows[13][1]), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('leaf-0')));
    await t.pumpAndSettle();
    expect(find.text(traitRows[0][0]), findsOneWidget);
    expect(find.text(traitRows[0][1]), findsNothing);
    expect(find.text(traitRows[13][1]), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('leaf-0')));
    await t.pumpAndSettle();
    expect(find.text(traitRows[0][1]), findsOneWidget);
    expect(find.text(traitRows[0][0]), findsNothing);
    expect(find.text('Показать все черты'), findsOneWidget);

    await t.tap(find.text('Показать все черты'));
    await t.pumpAndSettle();
    expect(find.text('Показать все опоры'), findsOneWidget);
    expect(find.text(traitRows[0][0]), findsOneWidget);
    expect(find.text(traitRows[0][1]), findsNothing);
    expect(find.text(traitRows[13][0]), findsOneWidget);

    await t.tap(find.text('Показать все опоры'));
    await t.pumpAndSettle();
    expect(find.text('Показать все черты'), findsOneWidget);
    expect(find.text(traitRows[0][1]), findsOneWidget);
    expect(find.text(traitRows[13][1]), findsOneWidget);
    expect(find.text(traitRows[13][0]), findsNothing);
  });

  testWidgets('Инвентаризация обид: список, таблица и свои колонки', (t) async {
    v.put('hurt:first:1', {
      'Кто': 'Мама',
      'Ситуация': 'Ссора',
      'Заметка': 'Крик',
    });
    await pumpShell(t, size: const Size(420, 2000));
    inventory();
    await t.pumpAndSettle();

    expect(find.text('Шаг 4 • обиды'), findsOneWidget);
    expect(find.text('Новая ситуация'), findsOneWidget);
    expect(find.text('Таблица'), findsOneWidget);
    expect(find.text('Добавить колонку'), findsOneWidget);
    expect(find.byType(DataTable), findsNothing);
    expect(find.text('Крик'), findsOneWidget);
    expect(find.text('Мама'), findsNothing);
    expect(find.text('Ссора'), findsOneWidget);

    await t.tap(find.text('Таблица'));
    await t.pumpAndSettle();
    expect(find.byType(DataTable), findsOneWidget);
    expect(find.text('Мама'), findsOneWidget);
    expect(find.text('Ссора'), findsOneWidget);
    for (final f in hurtFields) {
      expect(find.text(f), findsOneWidget);
    }

    await t.tap(find.text('Добавить колонку'));
    await t.pumpAndSettle();
    expect(find.text('Название'), findsOneWidget);
    await t.enterText(find.byType(TextFormField), 'Триггер');
    await t.tap(find.text('Готово'));
    await t.pumpAndSettle();
    expect(v.get('cols:first'), [...hurtFields, 'Триггер']);
    expect(find.text('Триггер'), findsOneWidget);

    await t.tap(find.text('Добавить колонку'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField), 'Кто');
    await t.tap(find.text('Готово'));
    await t.pumpAndSettle();
    expect(v.get('cols:first'), hasLength(7));
    expect(find.text('Кто'), findsOneWidget);
  });

  testWidgets('Инвентаризация обид: быстрая запись ведёт к списку', (t) async {
    await pumpShell(t, size: const Size(420, 2000));
    inventory(quick: true);
    await t.pumpAndSettle();

    expect(find.text('Инвентаризация обид'), findsOneWidget);
    for (final f in hurtFields) {
      expect(find.text(f), findsOneWidget);
    }
    expect(find.byType(TextField), findsNWidgets(6));
    expect(find.text('Все ситуации и таблица'), findsOneWidget);

    await t.tap(find.text('Все ситуации и таблица'));
    await t.pumpAndSettle();
    expect(find.text('Шаг 4 • обиды'), findsOneWidget);
    expect(find.text('Новая ситуация'), findsOneWidget);
  });

  testWidgets('Ущерб и возмещение: список, выбор только имени и поля', (
    t,
  ) async {
    v.put('hurt:first:1', {'Кто': 'Брат', 'Ситуация': 'Ссора'});
    v.put('person:a', {personFields[0]: 'Мама'});
    v.put('repair:first:1', {
      'Кому': 'Сестра',
      'Готовность': 'готов',
      'Заметка': 'Позвонить',
    });
    await pumpShell(t, size: const Size(420, 2200));
    amends();
    await t.pumpAndSettle();

    expect(find.text('Ущерб и возмещение'), findsOneWidget);
    expect(find.text('С чистого листа'), findsOneWidget);
    expect(find.text('Выбрать только имя'), findsOneWidget);
    expect(find.text('Позвонить'), findsOneWidget);
    expect(find.text('Сестра'), findsNothing);
    expect(find.text('готов'), findsOneWidget);

    await t.tap(find.text('Выбрать только имя'));
    await t.pumpAndSettle();
    expect(find.text('Без переноса обиды'), findsOneWidget);
    expect(find.text('Брат'), findsOneWidget);
    expect(find.text('Мама'), findsOneWidget);
    expect(find.text('Сестра'), findsNothing);

    await t.tap(find.text('Брат'));
    await t.pumpAndSettle();
    expect(find.text('Шаги 8 и 9'), findsOneWidget);
    expect(
      selectableContaining(
        'Это не требование связаться с человеком. Если есть риск вреда, можно отложить действие и обсудить альтернативы.',
      ),
      findsOneWidget,
    );
    final fields = t.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields, hasLength(7));
    expect(fields.first.controller!.text, 'Брат');
  });

  testWidgets('Быстрое возмещение открывает поля и ссылку на список', (
    t,
  ) async {
    await pumpShell(t, size: const Size(420, 2200));
    amends(quick: true);
    await t.pumpAndSettle();

    expect(find.text('Шаги 8 и 9'), findsOneWidget);
    expect(
      selectableContaining('Если есть риск вреда, можно отложить контакт.'),
      findsOneWidget,
    );
    expect(find.text('Список и выбор имени'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(7));

    await t.tap(find.text('Список и выбор имени'));
    await t.pumpAndSettle();
    expect(find.text('Ущерб и возмещение'), findsOneWidget);
    expect(find.text('С чистого листа'), findsOneWidget);
  });
}
