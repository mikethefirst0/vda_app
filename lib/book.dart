import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';
import 'package:html/parser.dart' as html;
import 'package:path/path.dart' as p;
import 'package:crypto/crypto.dart';

import 'vault.dart';

const months = [
  'января',
  'февраля',
  'марта',
  'апреля',
  'мая',
  'июня',
  'июля',
  'августа',
  'сентября',
  'октября',
  'ноября',
  'декабря',
];
String dateLabel(DateTime d) => '${d.day} ${months[d.month - 1]}';
const maxEpubBytes = 12000000;

Data parseBook(Uint8List bytes) {
  if (bytes.length > maxEpubBytes) {
    throw FormatException('EPUB больше 12 МБ');
  }
  final zip = ZipDecoder().decodeBytes(bytes);
  if (zip.length > 4000 || zip.fold<int>(0, (s, f) => s + f.size) > 80000000) {
    throw FormatException('Слишком большой архив');
  }
  String read(String path) {
    final f = zip.findFile(path);
    if (f == null || f.size > 6000000) {
      throw FormatException('Не удалось открыть раздел EPUB');
    }
    return utf8.decode(f.content);
  }

  final root = XmlDocument.parse(read('META-INF/container.xml'))
      .descendantElements
      .firstWhere((e) => e.name.local == 'rootfile')
      .getAttribute('full-path')!;
  final doc = XmlDocument.parse(read(root));
  Iterable<XmlElement> tags(String name) =>
      doc.descendantElements.where((e) => e.name.local == name);
  final items = {
    for (final e in tags('item')) e.getAttribute('id'): e.getAttribute('href'),
  };
  final chapters = <Data>[], qs = <Data>[];
  final dates = <String, int>{};
  final tables = <String, List<List<String>>>{};
  final illustrations = <String, String>{};
  final number = RegExp(r'^\s*\d{1,3}[.)]\s*');
  for (final ref in tags('itemref')) {
    final href = items[ref.getAttribute('idref')];
    if (href == null) {
      continue;
    }
    final path = p.posix.normalize(
      p.posix.join(
        p.posix.dirname(root),
        Uri.decodeComponent(href.split('#').first),
      ),
    );
    final body = html.parse(read(path)).body!;
    for (final e in body.querySelectorAll('script,style,svg')) {
      e.remove();
    }
    var lines = <String>[];
    String title = '';
    void commit() {
      if (lines.isEmpty) {
        return;
      }
      final idx = chapters.length;
      chapters.add({
        'title': title.isEmpty ? lines.first.split('').take(65).join() : title,
        'lines': lines,
      });
      bool numbered = false;
      for (int j = 0; j < lines.length; j++) {
        final line = lines[j];
        final date = RegExp(
          r'^0?([1-9]|[12]\d|3[01])\s+([а-яё]+)(?:\s|$|[.,:])',
        ).firstMatch(line.toLowerCase());
        if (date != null && months.contains(date[2])) {
          dates.putIfAbsent('${date[1]} ${date[2]}', () => idx);
        }
        if (number.hasMatch(line)) {
          numbered = true;
          qs.add({'c': idx, 'i': j, 'text': line});
        } else if (line.contains('?')) {
          if (numbered && qs.isNotEmpty) {
            qs.last['text'] += '\n$line';
          } else {
            qs.add({'c': idx, 'i': j, 'text': line});
          }
        }
      }
      lines = [];
      title = '';
    }

    int exercise = 0;
    for (final el in body.querySelectorAll(
      'h1,h2,h3,h4,h5,h6,p,li,blockquote,div,table,img',
    )) {
      if (el.localName == 'img') {
        final src = el.attributes['src'];
        if (src != null) {
          final img = zip.findFile(
            p.posix.normalize(
              p.posix.join(p.posix.dirname(path), Uri.decodeComponent(src)),
            ),
          );
          if (img != null && img.size < 2500000) {
            final token = '[Иллюстрация ${illustrations.length + 1}]';
            illustrations[token] = base64Encode(img.content);
            lines.add(token);
          }
        }
        continue;
      }
      if (el.localName == 'table') {
        final headers =
            el
                .querySelector('tr')
                ?.querySelectorAll('td,th')
                .map((cell) => cell.text.replaceAll(RegExp(r'\s+'), ' ').trim())
                .where((t) => t.isNotEmpty)
                .toList() ??
            [];
        if (exercise > 0 && exercise <= 10 && headers.length >= 2) {
          final group = tables.putIfAbsent('$exercise', () => []);
          if (!group.any((row) => row.join() == headers.join())) {
            group.add(headers);
          }
        }
        continue;
      }
      if (el.parent?.localName == 'li') {
        continue;
      }
      if ((el.localName == 'div' || el.localName == 'blockquote') &&
          el.querySelector('p,li,h1,h2,h3,h4,div') != null) {
        continue;
      }
      var t = el.text.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (t.isEmpty) {
        continue;
      }
      if (title
              .toLowerCase()
              .replaceAll('ё', 'е')
              .startsWith('упражнения четвертого') &&
          number.hasMatch(t)) {
        exercise = int.parse(RegExp(r'^\d+').firstMatch(t)![0]!);
      }
      if (el.localName == 'li' &&
          el.parent?.localName == 'ol' &&
          !number.hasMatch(t)) {
        t = '${el.parent!.children.indexOf(el) + (int.tryParse(el.parent!.attributes['start'] ?? '') ?? 1)}. $t';
      }
      if (el.localName!.startsWith('h') ||
          RegExp(
            '^0?[0-9]{1,2} (?:${months.join("|")})(?: |\$)',
            caseSensitive: false,
          ).hasMatch(t)) {
        commit();
        title = t;
      }
      lines.add(t);
    }
    commit();
  }
  if (chapters.isEmpty) {
    throw FormatException('Нет читаемого текста');
  }
  final index = <String, int>{};
  final tasks = <Data>[];
  const ordinals = [
    'первый',
    'второй',
    'третий',
    'четвертый',
    'пятый',
    'шестой',
    'седьмой',
    'восьмой',
    'девятый',
    'десятый',
    'одиннадцатый',
    'двенадцатый',
  ];
  int step = 0;
  bool inQuestions = false;
  for (final (c, ch) in chapters.indexed) {
    final title = (ch['title'] as String)
        .toLowerCase()
        .replaceAll('ё', 'е')
        .trim();
    final ord = ordinals.indexWhere((word) => title == '$word шаг');
    if (ord >= 0) {
      step = ord + 1;
      index['$step'] = c;
      inQuestions = false;
    }
    if (title.startsWith('приложение ')) {
      step = 0;
    }
    if (step == 0) {
      continue;
    }
    ch['step'] = step;
    if (title.startsWith('вопросы первого шага') ||
        title.startsWith('вопросы и рекомендации по второму') ||
        title.startsWith('вопросы и информация к третьему')) {
      inQuestions = true;
    }
    if (title.startsWith('упражнения первого') ||
        title.startsWith('утверждения-медитации') ||
        title.startsWith('позитивные утверждения')) {
      inQuestions = false;
    }
    for (final (i, line) in (ch['lines'] as List).indexed) {
      if (i == 0) {
        continue;
      }
      if ((step <= 3 && inQuestions && number.hasMatch(line)) ||
          (step == 4 &&
              title.startsWith('упражнения четвертого') &&
              number.hasMatch(line)) ||
          (step == 10 && line.startsWith('•') && line.contains('?'))) {
        tasks.add({
          'step': step,
          'c': c,
          'i': i,
          'text': line,
          'section': ch['title'],
        });
      }
    }
  }
  return {
    'tables': tables,
    'illustrations': illustrations,
    'steps': index,
    'tasks': tasks,
    'id': sha256.convert(bytes).toString(),
    'chapters': chapters,
    'dates': dates,
    'questions': qs,
    'title': tags('title').firstOrNull?.innerText ?? 'EPUB',
  };
}
