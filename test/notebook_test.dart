import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  test('Заметка с группы: журнал, теги и перенос мысли в цитаты', () {
    final id = 'meeting:${uid()}';
    pref(id, {
      'Заметка': 'Мысль с группы',
      'Группа': 'Онлайн',
      '_topics': ['Шаг', 'Опыт'],
    });
    expect(journalIds(), contains(id));
    expect(entryTitle(id), 'Заметка с группы');
    expect(preview(id), 'Мысль с группы');
    expect(topics(id), {'Шаг', 'Опыт'});
    toggleMeetingQuote(id);
    final key = meetingQuoteKey(id);
    final quote = v.get(key);
    expect(quote['preview'], 'Мысль с группы');
    expect(quote['title'], contains('Онлайн'));
    expect(quoteSource('meeting-${id.substring(8)}'), 'Заметки с группы');
    expect(v.ids('favorite:'), [key]);
    toggleMeetingQuote(id);
    expect(v.get(key), isNull);
    expect(v.ids('favorite:'), isEmpty);
  });

  testWidgets('Личный блокнот: новая заметка с тегом и цитатой', (t) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
    Future<void> press(String label) async {
      final f = find.text(label).first;
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await press('Группы');
    await t.tap(find.byTooltip('Личный блокнот'));
    await t.pumpAndSettle();
    expect(find.text('Новая заметка'), findsOneWidget);
    await press('Новая заметка');
    final fields = find.byType(TextField);
    await t.enterText(fields.at(0), 'Сегодня откликнулось слово о принятии');
    await t.enterText(fields.at(1), 'Онлайн-группа');
    await t.pump(const Duration(seconds: 1));
    await press('Теги');
    await press('Шаг');
    await t.pump(const Duration(seconds: 1));
    await press('Сохранить и закрыть');
    expect(
      find.textContaining('Сегодня откликнулось', findRichText: true),
      findsWidgets,
    );
    expect(find.textContaining('Онлайн-группа'), findsWidgets);
    expect(find.text('Шаг'), findsWidgets);

    await press('В цитаты');
    expect(v.ids('favorite:'), hasLength(1));
    final quote = v.get(v.ids('favorite:').single);
    expect(quote['preview'], 'Сегодня откликнулось слово о принятии');
    expect(quote['title'], contains('Онлайн-группа'));

    await press('Шаг');
    expect(
      find.textContaining('Сегодня откликнулось', findRichText: true),
      findsWidgets,
    );
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await press('Книги');
    await press('Мои цитаты и закладки');
    expect(find.text('Заметки с группы'), findsOneWidget);
    expect(find.text('Открыть заметку'), findsOneWidget);
    await press('Открыть заметку');
    expect(find.text('Заметка с группы'), findsOneWidget);
  });
}
