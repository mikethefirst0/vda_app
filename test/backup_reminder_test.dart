import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

class _FakeSavePicker extends FilePickerPlatform {
  _FakeSavePicker(this.result);

  final Uri? result;
  Uint8List? saved;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    saved = bytes;
    return result;
  }
}

void seedRecord(String id, DateTime at) {
  v.rows[id] = {
    'v': {'Ситуация': 'запись'},
    't': at.microsecondsSinceEpoch,
    'u': 'u-$id',
    'h': <dynamic>[],
  };
}

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    unlockGate = null;
  });

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
  }

  group('backupReminderDue', () {
    final now = DateTime(2026, 12, 27, 12);

    test('без записей не напоминает', () {
      expect(
        backupReminderDue(
          now: now,
          firstRecord: null,
          lastBackup: null,
          snoozedUntil: null,
        ),
        isFalse,
      );
      expect(
        backupReminderDue(
          now: now,
          firstRecord: null,
          lastBackup: now.subtract(const Duration(days: 100)),
          snoozedUntil: null,
        ),
        isFalse,
      );
    });

    test('без копии напоминает через 3 дня после первой записи', () {
      DateTime at(int days) => now.subtract(Duration(days: days));
      expect(
        backupReminderDue(
          now: now,
          firstRecord: now,
          lastBackup: null,
          snoozedUntil: null,
        ),
        isFalse,
      );
      expect(
        backupReminderDue(
          now: now,
          firstRecord: at(2),
          lastBackup: null,
          snoozedUntil: null,
        ),
        isFalse,
      );
      expect(
        backupReminderDue(
          now: now,
          firstRecord: at(3),
          lastBackup: null,
          snoozedUntil: null,
        ),
        isTrue,
      );
    });

    test('после копии напоминает через 30 дней', () {
      final first = now.subtract(const Duration(days: 100));
      expect(
        backupReminderDue(
          now: now,
          firstRecord: first,
          lastBackup: now.subtract(const Duration(days: 29)),
          snoozedUntil: null,
        ),
        isFalse,
      );
      expect(
        backupReminderDue(
          now: now,
          firstRecord: first,
          lastBackup: now.subtract(const Duration(days: 30)),
          snoozedUntil: null,
        ),
        isTrue,
      );
    });

    test('«Позже» скрывает напоминание до срока', () {
      final first = now.subtract(const Duration(days: 10));
      expect(
        backupReminderDue(
          now: now,
          firstRecord: first,
          lastBackup: null,
          snoozedUntil: now.add(const Duration(minutes: 1)),
        ),
        isFalse,
      );
      expect(
        backupReminderDue(
          now: now,
          firstRecord: first,
          lastBackup: null,
          snoozedUntil: now.subtract(const Duration(minutes: 1)),
        ),
        isTrue,
      );
    });
  });

  test('oldestRecordTime: самая старая запись, без настроек и удалённых', () {
    expect(oldestRecordTime(), isNull);
    final old = DateTime(2026, 12, 1, 9);
    seedRecord('cr:old', old);
    seedRecord('cr:new', DateTime(2026, 12, 20, 9));
    v.put('_home', ['day']);
    v.rows['journal:gone'] = {
      'v': null,
      't': old.subtract(const Duration(days: 5)).microsecondsSinceEpoch,
      'u': 'u-gone',
      'h': <dynamic>[],
    };
    expect(
      oldestRecordTime(),
      DateTime.fromMicrosecondsSinceEpoch(old.microsecondsSinceEpoch),
    );
  });

  test(
    'markBackupSaved и snoozeBackupReminder хранят настройки только локально',
    () {
      final now = DateTime(2026, 12, 27, 12);
      seedRecord('cr:old', now.subtract(const Duration(days: 10)));
      expect(backupReminderDueNow(now), isTrue);

      snoozeBackupReminder(now);
      expect(
        v.get('_backup_later'),
        now.add(const Duration(days: 7)).microsecondsSinceEpoch,
      );
      expect(backupReminderDueNow(now.add(const Duration(days: 6))), isFalse);
      expect(backupReminderDueNow(now.add(const Duration(days: 8))), isTrue);

      final saved = now.add(const Duration(days: 8));
      markBackupSaved(saved);
      expect(v.get('_backup_at'), saved.microsecondsSinceEpoch);
      expect(v.get('_backup_later'), isNull);
      expect(
        backupReminderDueNow(saved.add(const Duration(days: 29))),
        isFalse,
      );
      expect(backupReminderDueNow(saved.add(const Duration(days: 30))), isTrue);

      // Prefs never leave the device in a backup file or LAN exchange.
      expect(v.export(true).keys.where((k) => k.startsWith('_')), isEmpty);
    },
  );

  testWidgets('Главная напоминает о копии, «Позже» скрывает на неделю', (
    t,
  ) async {
    seedRecord('cr:old', DateTime.now().subtract(const Duration(days: 5)));
    await start(t);

    final card = find.byKey(backupReminderKey);
    expect(card, findsOneWidget);
    expect(find.text('Сделайте резервную копию'), findsOneWidget);
    expect(
      find.textContaining('Записи пока хранятся только на этом устройстве'),
      findsOneWidget,
    );
    expect(find.text('Создать копию'), findsOneWidget);
    // The reminder is the first card on the Today tab, above the blocks.
    expect(
      t.getTopLeft(card).dy,
      lessThan(t.getTopLeft(find.text('Заполнить кризисную')).dy),
    );

    final before = DateTime.now();
    await t.tap(find.text('Позже'));
    await t.pumpAndSettle();
    expect(card, findsNothing);
    final later = DateTime.fromMicrosecondsSinceEpoch(
      v.get('_backup_later') as int,
    );
    expect(later.difference(before).inDays, inInclusiveRange(6, 8));
    expect(backupReminderDueNow(later.add(const Duration(minutes: 1))), isTrue);
    expect(
      backupReminderDueNow(later.subtract(const Duration(minutes: 1))),
      isFalse,
    );
    expect(v.export(true).keys.where((k) => k.startsWith('_')), isEmpty);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'Напоминание о копии: английские подписи и дата последней копии',
    (t) async {
      pref('_locale', 'en');
      seedRecord('cr:old', DateTime.now().subtract(const Duration(days: 40)));
      final last = DateTime.now().subtract(const Duration(days: 35));
      pref('_backup_at', last.microsecondsSinceEpoch);
      await start(t);

      expect(find.text('Back up your records'), findsOneWidget);
      expect(
        find.text(
          'Last backup: ${dateText(last)}. '
          'Save a new copy to a computer or USB drive.',
        ),
        findsOneWidget,
      );
      expect(find.text('Later'), findsOneWidget);
      expect(find.text('Create backup'), findsOneWidget);
      expect(find.text('Позже'), findsNothing);
      expect(find.text('Сделайте резервную копию'), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    '«Создать копию» с главной сохраняет файл, дату и показывает ключ',
    (t) async {
      final original = FilePickerPlatform.instance;
      final picker = _FakeSavePicker(Uri.file('/fake/opora.vda'));
      FilePickerPlatform.instance = picker;
      addTearDown(() => FilePickerPlatform.instance = original);
      seedRecord('cr:old', DateTime.now().subtract(const Duration(days: 5)));
      await start(t);
      expect(find.byKey(backupReminderKey), findsOneWidget);

      await t.tap(find.text('Создать копию'));
      await t.pumpAndSettle();
      expect(find.text('Фраза для копии • от 12 символов'), findsOneWidget);
      await t.enterText(find.byType(TextFormField).last, 'моя длинная фраза');
      await t.tap(find.text('Готово'));
      await t.pumpAndSettle();
      expect(find.text('Повторите фразу'), findsOneWidget);
      await t.enterText(find.byType(TextFormField).last, 'моя длинная фраза');
      await t.tap(find.text('Готово'));
      await t.pump();

      // The real backup runs PBKDF2 in a background isolate.
      for (var i = 0; i < 150 && picker.saved == null; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await t.pump();
      }
      expect(picker.saved, isNotNull);
      final raw =
          jsonDecode(utf8.decode(picker.saved!)) as Map<String, dynamic>;
      expect(raw.keys, containsAll(['salt', 'pass', 'code', 'data']));

      for (
        var i = 0;
        i < 40 && find.text('Ключ для этой копии').evaluate().isEmpty;
        i++
      ) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await t.pumpAndSettle();
      }
      expect(find.text('Ключ для этой копии'), findsOneWidget);
      expect(
        find.text('Сохраните отдельно. Подойдёт или этот ключ, или фраза.'),
        findsOneWidget,
      );
      expect(v.get('_backup_at'), isA<int>());
      expect(v.get('_backup_later'), isNull);

      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      expect(find.byKey(backupReminderKey), findsNothing);
      expect(backupReminderDueNow(), isFalse);
      expect(t.takeException(), isNull);
    },
  );
}
