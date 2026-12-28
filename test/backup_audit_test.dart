import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/main.dart';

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

  test(
    'markBackupSaved — единственный писатель: ставит время и снимает «Позже»',
    () {
      final now = DateTime(2026, 12, 28, 10, 30);
      seedRecord('cr:old', now.subtract(const Duration(days: 10)));
      snoozeBackupReminder(now);
      expect(v.get(backupLaterKey), isNotNull);
      expect(backupReminderDueNow(now), isFalse);

      final saved = now.add(const Duration(days: 1));
      markBackupSaved(saved);
      expect(v.get(backupSavedKey), saved.microsecondsSinceEpoch);
      expect(v.get(backupLaterKey), isNull);
      expect(lastBackupAt(saved), saved);
      expect(
        backupReminderDueNow(saved.add(const Duration(days: 29))),
        isFalse,
      );
      expect(backupReminderDueNow(saved.add(const Duration(days: 30))), isTrue);
    },
  );

  test('битые и будущие метки читаются как «копии нет» и в статусе, и в напоминании', () {
    final now = DateTime(2026, 12, 28, 12);
    seedRecord('cr:old', now.subtract(const Duration(days: 10)));
    for (final bad in [
      '2026-12-28',
      0,
      -1,
      1.5,
      true,
      {'t': 1},
      9223372036854775807,
    ]) {
      v.put(backupSavedKey, bad, history: false);
      expect(lastBackupAt(now), isNull, reason: '$bad');
      expect(backupReminderDueNow(now), isTrue, reason: '$bad');
    }

    // Будущая метка остаётся в хранилище, но до неё читатель её не доверяет:
    // и статус, и напоминание считают, что копии ещё не было.
    final future = now.add(const Duration(days: 1));
    v.put(backupSavedKey, future.microsecondsSinceEpoch, history: false);
    expect(v.get(backupSavedKey), future.microsecondsSinceEpoch);
    expect(lastBackupAt(now), isNull);
    expect(lastBackupAt(future), future);
    expect(backupReminderDueNow(now), isTrue);
    expect(backupReminderDueNow(future), isFalse);
  });

  test(
    'migrateBackupPrefs убирает значения, которые не могут быть временем',
    () {
      for (final bad in [
        '2026-12-28',
        0,
        -1,
        1.5,
        true,
        {'t': 1},
        9223372036854775807,
      ]) {
        v.put(backupSavedKey, bad, history: false);
        v.put(backupLaterKey, bad, history: false);
        migrateBackupPrefs();
        expect(v.get(backupSavedKey), isNull, reason: '$bad');
        expect(v.get(backupLaterKey), isNull, reason: '$bad');
      }

      // Битая дата копии не трогает осмысленную паузу «Позже».
      final until = DateTime(2027, 1, 4, 12);
      v.put(backupSavedKey, 'вчера', history: false);
      v.put(backupLaterKey, until.microsecondsSinceEpoch, history: false);
      migrateBackupPrefs();
      expect(v.get(backupSavedKey), isNull);
      expect(v.get(backupLaterKey), until.microsecondsSinceEpoch);
    },
  );

  test('migrateBackupPrefs снимает устаревшую паузу, нажатую до копии', () {
    final pressed = DateTime(2026, 12, 1, 9);
    final until = pressed.add(const Duration(days: backupLaterDays));
    final saved = pressed.add(const Duration(days: 2));
    seedRecord('cr:old', pressed.subtract(const Duration(days: 10)));
    v.put(backupLaterKey, until.microsecondsSinceEpoch, history: false);
    v.put(backupSavedKey, saved.microsecondsSinceEpoch, history: false);

    migrateBackupPrefs();
    expect(v.get(backupLaterKey), isNull);
    expect(v.get(backupSavedKey), saved.microsecondsSinceEpoch);
    expect(backupReminderDueNow(saved.add(const Duration(days: 29))), isFalse);
    expect(backupReminderDueNow(saved.add(const Duration(days: 30))), isTrue);
  });

  test('migrateBackupPrefs сохраняет свежую паузу и ничего не пишет в чистом хранилище', () {
    migrateBackupPrefs();
    expect(v.rows, isEmpty);

    final saved = DateTime(2026, 11, 1, 9);
    seedRecord('cr:old', saved);
    final pressed = DateTime(2026, 12, 5, 18);
    final until = pressed.add(const Duration(days: backupLaterDays));
    v.put(backupSavedKey, saved.microsecondsSinceEpoch, history: false);
    v.put(backupLaterKey, until.microsecondsSinceEpoch, history: false);
    final savedRow = Map<String, dynamic>.from(v.rows['_backup_at']!);
    final laterRow = Map<String, dynamic>.from(v.rows['_backup_later']!);

    migrateBackupPrefs();
    expect(v.get(backupLaterKey), until.microsecondsSinceEpoch);
    expect(v.get(backupSavedKey), saved.microsecondsSinceEpoch);
    expect(v.rows['_backup_at'], savedRow);
    expect(v.rows['_backup_later'], laterRow);
    expect(backupReminderDueNow(pressed.add(const Duration(days: 1))), isFalse);
    expect(
      backupReminderDueNow(until.subtract(const Duration(minutes: 1))),
      isFalse,
    );
    expect(backupReminderDueNow(until), isTrue);

    // Повторный запуск миграции ничего не меняет.
    migrateBackupPrefs();
    expect(v.rows['_backup_at'], savedRow);
    expect(v.rows['_backup_later'], laterRow);
  });
}
