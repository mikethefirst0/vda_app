import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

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

  test('Статус резервной копии: даты, время, битые записи и приватность', () {
    final now = DateTime(2026, 12, 28, 1, 5);
    expect(backupStatusLabel(now), 'Копия ещё не создавалась');
    for (final bad in [
      null,
      '2026-12-28',
      0,
      -1,
      1.5,
      true,
      {'t': 1},
      9223372036854775807,
    ]) {
      v.put(backupSavedKey, bad, history: false);
      expect(lastBackupAt(now), isNull);
    }
    markBackupSaved(now.add(const Duration(minutes: 1)));
    expect(lastBackupAt(now), isNull, reason: 'время из будущего не доверяем');

    markBackupSaved(DateTime(2026, 12, 28, 0, 7));
    expect(backupStatusLabel(now), 'Последняя копия: сегодня, 00:07');

    markBackupSaved(DateTime(2026, 12, 27, 23, 59));
    expect(backupStatusLabel(now), 'Последняя копия: вчера, 23:59');

    markBackupSaved(DateTime(2026, 12, 20, 9, 5));
    expect(backupStatusLabel(now), 'Последняя копия: 20 декабря, 09:05');

    markBackupSaved(DateTime(2025, 12, 30, 23, 5));
    expect(
      backupStatusLabel(DateTime(2026, 1, 2, 10)),
      'Последняя копия: 30 декабря 2025, 23:05',
    );

    // Служебная дата не уходит в экспорт, резервную копию и LAN-обмен.
    expect(v.export(true).keys, isNot(contains(backupSavedKey)));
    expect(v.export(false).keys, isNot(contains(backupSavedKey)));
  });

  testWidgets('«Данные и доступ» показывают статус и обновляют его сразу', (
    t,
  ) async {
    await pumpShell(t);
    settings();
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('Создать защищённый файл'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    expect(find.text('Копия ещё не создавалась'), findsOneWidget);

    markBackupSaved();
    await t.pump();
    expect(find.text('Копия ещё не создавалась'), findsNothing);
    expect(find.textContaining('Последняя копия:'), findsOneWidget);
  });

  testWidgets('Ключ копии копируется только по нажатию и предупреждает', (
    t,
  ) async {
    String? copied;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpShell(t);
    backupKeyPage('reserve-key');
    await t.pumpAndSettle();
    expect(find.text('reserve-key'), findsOneWidget);
    expect(find.textContaining('Файл копии сохранён'), findsOneWidget);
    expect(copied, isNull);

    await t.tap(find.byKey(const ValueKey('copy-backup-key')));
    await t.pumpAndSettle();
    expect(copied, 'reserve-key');
    expect(
      find.text('Ключ скопирован. Буфер обмена виден другим приложениям.'),
      findsOneWidget,
    );
  });

  testWidgets('Ошибка буфера обмена предлагает выделить ключ вручную', (
    t,
  ) async {
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          throw PlatformException(code: 'clipboard');
        }
        return null;
      },
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpShell(t);
    backupKeyPage('reserve-key');
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('copy-backup-key')));
    await t.pumpAndSettle();
    expect(
      find.text('Не удалось скопировать. Выделите ключ вручную.'),
      findsOneWidget,
    );
  });

  testWidgets('Экран ключа: доступность и крупный шрифт', (t) async {
    final handle = t.ensureSemantics();
    await pumpShell(t);
    backupKeyPage('reserve-key');
    await t.pumpAndSettle();
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();

    await pumpShell(t, size: const Size(320, 640), textScale: 2);
    backupKeyPage('reserve-key-${List.filled(40, 'x').join()}');
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.byKey(const ValueKey('copy-backup-key')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    expect(find.text('Скопировать ключ'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
