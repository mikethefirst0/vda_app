import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/book.dart';
import 'package:vda_app/vault.dart';
import 'package:vda_app/main.dart';

void main() {
  test('Проверка чтений из канала за 25 декабря', () async {
    final data = parseDaily(
      await File('build/day-import.html').readAsString(),
      DateTime(2026, 12, 25),
    );
    expect(data.length, 2);
    expect(data['ВДА']['published'], '2026-12-25');
    expect(data['Внутренний ребёнок']['url'], endsWith('/12242'));
  }, skip: !File('build/day-import.html').existsSync());
  test('Два чтения на день: без смешения дат', () {
    String message(int number, String title, int day) =>
        '<div class="tgme_widget_message" data-post="vda_vesna/$number"><div class="tgme_widget_message_text">$title<br><mark>$day</mark> декабря.<br>${"Тест ".padRight(150, "т")}</div></div>';
    final page =
        message(1, 'Ежедневник ВДА', 25) +
        message(2, 'Ежедневные утверждения для Внутреннего Ребёнка', 25) +
        message(3, 'Ежедневник ВДА', 15);
    final data = parseDaily(page, DateTime(2026, 12, 25));
    expect(data.length, 2);
    expect(data['ВДА']['url'], endsWith('/1'));
    expect(parseDaily(page, DateTime(2026, 12, 5)), isEmpty);
  });
  test('Книги хранятся отдельно и читаются после перезапуска', () async {
    final dir = await Directory.systemTemp.createTemp('volumes');
    try {
      final v = Vault()
        ..file = File('${dir.path}/journal')
        ..key = randomKey();
      v.put('book:0', {'title': 'test'}, history: false);
      await v.queue;
      expect(v.failed, false);
      final volume = dir.listSync().singleWhere(
        (f) => f.path.endsWith('.volume'),
      );
      final before = volume.statSync().modified;
      v.put('note:one', 'hello');
      await v.queue;
      expect(volume.statSync().modified, before);
      final disk = await v.readJournal();
      expect(disk['book:0']['v']['title'], 'test');
      expect(disk['note:one']['v'], 'hello');
    } finally {
      await dir.delete(recursive: true);
    }
  });
  for (final filename in ['БКК_ВДА.epub', 'ЖТ_ВДА.epub']) {
    test(filename, () async {
      final b = parseBook(await File(filename).readAsBytes());
      final chapters = b['chapters'] as List;
      final tasks = b['tasks'] as List;
      final counts = [
        for (int n = 1; n <= 12; n++) tasks.where((t) => t['step'] == n).length,
      ];
      final heads = chapters
          .where(
            (ch) => RegExp(
              r'^Глава\s+\d+',
              caseSensitive: false,
            ).hasMatch(ch['title']),
          )
          .length;
      printOnFailure(
        'sections=${chapters.length} heads=$heads steps=${b["steps"]} counts=$counts',
      );
      // ignore: avoid_print
      print(
        '$filename: sections=${chapters.length} heads=$heads steps=${b["steps"]} counts=$counts',
      );
      expect(chapters.length, greaterThan(100));
      if (filename.startsWith('ЖТ')) {
        v.rows = {
          'book:1': {'v': b},
        };
        addTearDown(() => v.rows = {});
        expect(
          sourceSections(r'^Молитва (Третьего|Пятого|Седьмого) Шага'),
          hasLength(4),
        );
        expect(sourceSections(r'^Служение . это любовь'), isNotEmpty);
        expect(hasInventory, isTrue);
        expect(b['steps'].length, 12);
        expect(counts.take(4), [45, 43, 29, 12]);
        expect(counts[9], 14);
        expect(b['tables'].keys.toSet(), {'1', '5', '6', '7', '8', '9', '10'});
        expect(b['tables']['9'].length, 2);
        expect(
          tasks.map((t) => "${t['c']}:${t['i']}").toSet().length,
          tasks.length,
        );
      }
    }, skip: !File(filename).existsSync());
  }
}
