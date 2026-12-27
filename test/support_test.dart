import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

Finder selectableText(String value) =>
    find.byWidgetPredicate((w) => w is SelectableText && w.data == value);

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  Future<void> pumpShell(
    WidgetTester t, {
    Size size = const Size(420, 1600),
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

  test('Просьба собирается только из заполненных полей', () {
    expect(requestText({}), '');
    expect(
      requestText({
        requestFields[0]: '  страх  ',
        requestFields[1]: 'отдых',
        requestFields[2]: ' Можешь побыть рядом? ',
      }),
      'Сейчас я чувствую: страх. Мне важно: отдых. Можешь побыть рядом?',
    );
    expect(
      requestText({requestFields[0]: '   ', requestFields[1]: 5}),
      'Мне важно: 5.',
    );
    expect(
      requestText({requestFields[2]: 'Помоги, пожалуйста'}),
      'Помоги, пожалуйста',
    );
  });

  test('Номер для звонка: 112, пробелы и недопустимые значения', () {
    expect(dialNumber('112'), '112');
    expect(dialNumber(' 1-1-2 '), '112');
    expect(dialNumber('8 (999) 123-45-67'), '89991234567');
    expect(dialNumber('+7 (999) 123-45-67'), '+79991234567');
    expect(dialNumber('12345'), '12345');
    expect(dialNumber('1234'), isNull);
    expect(dialNumber('1234567890123456'), isNull);
    expect(dialNumber('8 999 abc'), isNull);
    expect(dialNumber(''), isNull);
  });

  testWidgets('Звонок с неверным номером подсказывает проверить карточку', (
    t,
  ) async {
    await pumpShell(t);
    await openPeer('abc');
    await t.pumpAndSettle();
    expect(find.text('Проверьте номер в карточке контакта'), findsOneWidget);
  });

  testWidgets('Без приложения связи номер предлагается скопировать', (t) async {
    await pumpShell(t);
    await t.runAsync(() => openPeer('+7 (999) 123-45-67'));
    await t.pumpAndSettle();
    expect(
      find.text(
        'Нет подходящего приложения. Номер можно скопировать из карточки.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Попутчики: карточки контактов, кнопки связи и редактор', (
    t,
  ) async {
    v.put('_peer:1', {
      peerFields[0]: 'Аня',
      peerFields[1]: '8 (999) 123-45-67',
      peerFields[2]: 'вечером',
      peerFields[3]: '   ',
    });
    v.put('_peer:2', {
      peerFields[0]: '   ',
      peerFields[1]: '123',
      peerFields[2]: 'утром',
    });
    await pumpShell(t);
    peers();
    await t.pumpAndSettle();

    expect(find.text('Попутчики'), findsOneWidget);
    expect(
      find.text(
        'Только на этом устройстве. Звонок и отправка сообщения требуют вашего действия в приложении связи.',
      ),
      findsOneWidget,
    );
    expect(find.text('Аня'), findsOneWidget);
    expect(selectableText('8 (999) 123-45-67'), findsOneWidget);
    expect(find.text('вечером'), findsOneWidget);
    expect(find.text('Контакт'), findsOneWidget);
    expect(selectableText('123'), findsOneWidget);
    expect(find.text('утром'), findsOneWidget);
    expect(find.text('Набрать'), findsOneWidget);
    expect(find.text('Черновик SMS'), findsOneWidget);
    expect(find.text('Добавить контакт'), findsOneWidget);

    final anyaCard = find.ancestor(
      of: find.text('Аня'),
      matching: find.byType(Card),
    );
    await t.tap(
      find.descendant(
        of: anyaCard,
        matching: find.byTooltip('Изменить контакт'),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Контакт поддержки'), findsOneWidget);
    expect(
      t.widget<TextField>(find.byType(TextField).first).controller!.text,
      'Аня',
    );
    await t.pageBack();
    await t.pumpAndSettle();

    await t.tap(find.text('Добавить контакт'));
    await t.pumpAndSettle();
    expect(find.text('Контакт поддержки'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is SelectableText &&
            (w.data ?? '').contains('Указывайте только согласованные контакты'),
      ),
      findsOneWidget,
    );
    for (final f in peerFields) {
      expect(find.text(f), findsOneWidget);
    }
    expect(
      t.widget<TextField>(find.byType(TextField).first).controller!.text,
      isEmpty,
    );
  });

  testWidgets('Черновик SMS: отмена молчит, текст уходит в приложение связи', (
    t,
  ) async {
    await pumpShell(t);
    peers();
    await t.pumpAndSettle();

    draftFor('89991234567', requests.first);
    await t.pumpAndSettle();
    expect(find.text('Черновик SMS • проверьте текст'), findsOneWidget);
    expect(find.text(requests.first), findsOneWidget);
    await t.tap(find.text('Отмена'));
    await t.pumpAndSettle();
    expect(
      find.text(
        'Нет подходящего приложения. Номер можно скопировать из карточки.',
      ),
      findsNothing,
    );

    draftFor('89991234567', requests.first);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField), 'Помоги, пожалуйста');
    await t.tap(find.text('Готово'));
    await t.pumpAndSettle();
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await t.pumpAndSettle();
    expect(
      find.text(
        'Нет подходящего приложения. Номер можно скопировать из карточки.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Экран поддержки: пустой план, подсказка и входы', (t) async {
    await pumpShell(t);
    support();
    await t.pumpAndSettle();

    expect(find.text('Мне нужна поддержка'), findsOneWidget);
    expect(find.text('Тихая пауза'), findsOneWidget);
    expect(find.text('Позвонить 112'), findsOneWidget);
    expect(
      find.textContaining('Если удобно, почувствуйте опору под ногами'),
      findsOneWidget,
    );
    expect(find.text('Составить план поддержки'), findsOneWidget);
    expect(find.text('От чувства к просьбе'), findsOneWidget);
    expect(find.text('Попутчики'), findsOneWidget);
    expect(find.text('Добавить контакт'), findsOneWidget);
    expect(
      find.textContaining('При угрозе жизни или здоровью звоните 112'),
      findsOneWidget,
    );

    await t.tap(find.text('Составить план поддержки'));
    await t.pumpAndSettle();
    expect(find.text('Мой план поддержки'), findsOneWidget);
    for (final f in supportFields) {
      expect(find.text(f), findsOneWidget);
    }
    await t.pageBack();
    await t.pumpAndSettle();

    await t.tap(find.text('От чувства к просьбе'));
    await t.pumpAndSettle();
    expect(find.text(requestFields[0]), findsOneWidget);
    expect(find.text(requestFields[1]), findsOneWidget);
    expect(find.text(requestFields[2]), findsOneWidget);
    expect(find.text('Моя формулировка'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Безопасность'), findsOneWidget);
  });

  testWidgets('Сохранённый план поддержки скрывает подсказку и пустые поля', (
    t,
  ) async {
    v.put('support:plan', {
      supportFields[0]: 'Замечаю напряжение в плечах',
      supportFields[1]: '   ',
      supportFields[3]: 'Спокойствие',
      supportFields[4]: 'Позвонить другу',
    });
    await pumpShell(t);
    support();
    await t.pumpAndSettle();

    expect(
      find.textContaining('Если удобно, почувствуйте опору под ногами'),
      findsNothing,
    );
    expect(find.text('Изменить план поддержки'), findsOneWidget);
    expect(find.text('Составить план поддержки'), findsNothing);
    expect(selectableText('Замечаю напряжение в плечах'), findsOneWidget);
    expect(find.text(supportFields[0]), findsOneWidget);
    expect(find.text(supportFields[1]), findsNothing);
    expect(selectableText('Спокойствие'), findsOneWidget);
    expect(find.text(supportFields[4]), findsOneWidget);
    expect(selectableText('Позвонить другу'), findsOneWidget);
  });
}
