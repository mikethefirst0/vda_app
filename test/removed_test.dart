import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  test('Убранная сразу после записи запись сохраняет последнюю версию', () {
    final id = 'cr:${uid()}';
    final data = {'Что случилось': 'Тяжёлый вечер'};
    v.put(id, data);
    v.put(id, null);
    expect(v.get(id), isNull);
    expect(v.rows[id]['h'].first['v'], data);
    expect(removedIds(), [id]);
    expect(removedPreview(id), 'Тяжёлый вечер');
  });

  test('Вернуть запись: снова в журнале и пропадает из убранных', () {
    final id = 'meeting:${uid()}';
    final data = {'Заметка': 'Мысль'};
    v.put(id, data);
    v.put(id, null);
    restoreRecord(id);
    expect(v.get(id), data);
    expect(journalIds(), contains(id));
    expect(removedIds(), isEmpty);
  });

  test('Служебные ключи, книги и не-журнальные записи не показываются', () {
    for (final id in ['_lock', '_peer:x', 'book:5', 'favorite:x']) {
      v.put(id, {'a': 'b'});
      v.put(id, null);
    }
    expect(removedIds(), isEmpty);
  });

  testWidgets('Экран «Недавно убранные» возвращает запись', (t) async {
    final id = 'cr:${uid()}';
    v.put(id, {'Что случилось': 'Запись для возврата'});
    v.put(id, null);
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        scaffoldMessengerKey: msg,
        home: const Scaffold(),
      ),
    );
    removedRecords();
    await t.pumpAndSettle();
    expect(find.textContaining('Запись для возврата'), findsOneWidget);
    await t.tap(find.text('Вернуть'));
    await t.pumpAndSettle();
    expect(find.text('Запись возвращена'), findsOneWidget);
    expect(v.get(id), isNotNull);
    expect(
      find.text('Здесь появятся записи, которые вы убрали из списка.'),
      findsOneWidget,
    );
  });
}
