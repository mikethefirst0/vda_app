import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/main.dart';

/// Builds a Telegram channel widget message as rendered by t.me/s preview.
String post({
  String id = 'vda_vesna/1',
  String title = 'Ежедневник ВДА',
  String date = '25 декабря',
  String text = 'Размышление на сегодня. ',
  String? html,
  String? time,
  bool withText = true,
}) {
  final body = html ?? '$title<br>$date.<br>${text * 8}';
  return '<div class="tgme_widget_message" data-post="$id">'
      '${time == null ? '' : '<time datetime="$time"></time>'}'
      '${withText ? '<div class="tgme_widget_message_text">$body</div>' : ''}'
      '</div>';
}

void main() {
  test('Ссылка на канал: дата дня в запросе', () {
    final url = dayUrl(DateTime(2026, 12, 5));
    expect(url.scheme, 'https');
    expect(url.host, 't.me');
    expect(url.path, '/s/vda_vesna');
    expect(url.queryParameters, {'q': '5 декабря'});
    expect(dayUrl(DateTime(2027, 1, 31)).queryParameters['q'], '31 января');
  });

  test('Чтение из канала: переносы строк, дата публикации и ссылка', () {
    final page = post(
      id: 'vda_vesna/101',
      html:
          'Ежедневник ВДА<br/>25 декабря.<br />${'Первый абзац. ' * 10}'
          '<b>Второй абзац.</b>',
      time: '2026-12-25T06:00:00+00:00',
    );
    final data = parseDaily(page, DateTime(2026, 12, 25));
    expect(data.keys, ['ВДА']);
    final entry = data['ВДА'] as Map;
    expect(entry['url'], 'https://t.me/vda_vesna/101');
    expect(entry['published'], '2026-12-25');
    expect(entry['text'], startsWith('Ежедневник ВДА\n25 декабря.\n'));
    expect(entry['text'], contains('Первый абзац. Второй абзац.'));
    expect(entry['text'], endsWith('Второй абзац.'));
    expect(entry['text'], isNot(contains('<')));
  });

  test('Чтение из канала: чужие каналы, посты без текста и короткие', () {
    final page =
        post(id: 'other_channel/1', time: '2026-12-25T06:00:00+00:00') +
        post(id: 'vda_vesna/2', withText: false) +
        post(
          id: 'vda_vesna/3',
          html: 'Ежедневник ВДА<br>25 декабря.<br>Слишком коротко',
        ) +
        post(id: '12345', title: 'Ежедневник ВДА');
    expect(parseDaily(page, DateTime(2026, 12, 25)), isEmpty);
  });

  test('Чтение из канала: дата должна совпасть с днём и месяцем', () {
    var n = 0;
    String message(int day, [String month = 'декабря']) => post(
      id: 'vda_vesna/${++n}',
      html: 'Ежедневник ВДА<br>$day $month.<br>${'Текст ' * 25}',
    );

    expect(parseDaily(message(25), DateTime(2026, 12, 25)).keys, ['ВДА']);
    expect(parseDaily(message(25), DateTime(2026, 12, 5)), isEmpty);
    expect(parseDaily(message(5), DateTime(2026, 12, 25)), isEmpty);
    expect(parseDaily(message(15), DateTime(2026, 12, 5)), isEmpty);
    expect(parseDaily(message(25, 'ноября'), DateTime(2026, 12, 25)), isEmpty);
    expect(parseDaily(message(5), DateTime(2026, 12, 5)).keys, ['ВДА']);
    expect(parseDaily(message(2), DateTime(2026, 12, 2)).keys, ['ВДА']);
  });

  test('Чтение из канала: день с ведущим нулём принимается', () {
    final page = post(
      id: 'vda_vesna/7',
      html: 'Ежедневник ВДА<br>05 декабря.<br>${'Текст ' * 25}',
    );
    expect(parseDaily(page, DateTime(2026, 12, 5)).keys, ['ВДА']);
  });

  test('Чтение из канала: оба ежедневника и последний подходящий пост', () {
    final tail = 'Текст размышления. ' * 8;
    final page =
        post(
          id: 'vda_vesna/10',
          html: 'Ежедневник ВДА<br>25 декабря.<br>Старый выпуск. $tail',
        ) +
        post(
          id: 'vda_vesna/11',
          html: 'Ежедневник ВДА<br>25 декабря.<br>Новый выпуск. $tail',
          time: '2026-12-25T07:00:00+00:00',
        ) +
        post(
          id: 'vda_vesna/12',
          html:
              'Ежедневные утверждения для внутреннего ребёнка<br>25 декабря.'
              '<br>Утверждение. $tail',
        );
    final data = parseDaily(page, DateTime(2026, 12, 25));
    expect(data.keys.toSet(), {'ВДА', 'Внутренний ребёнок'});
    expect(data['ВДА']['url'], 'https://t.me/vda_vesna/11');
    expect(data['ВДА']['text'], contains('Новый выпуск.'));
    expect(data['ВДА']['text'], isNot(contains('Старый выпуск.')));
    expect(data['ВДА']['published'], '2026-12-25');
    expect(data['Внутренний ребёнок']['text'], contains('Утверждение.'));
    expect(data['Внутренний ребёнок']['published'], '');
  });

  test('Чтение из канала: регистр заголовка и буква «ё» не мешают', () {
    final tail = 'Текст размышления. ' * 8;
    final page =
        post(
          id: 'vda_vesna/30',
          html: 'ЕЖЕДНЕВНИК ВДА<br>25 декабря.<br>Заглавные буквы. $tail',
        ) +
        post(
          id: 'vda_vesna/31',
          html:
              'Ежедневные утверждения для Внутреннего Ребенка<br>25 декабря.'
              '<br>Без буквы ё. $tail',
        );
    final data = parseDaily(page, DateTime(2026, 12, 25));
    expect(data.keys.toSet(), {'ВДА', 'Внутренний ребёнок'});
    expect(data['ВДА']['text'], contains('Заглавные буквы.'));
    expect(data['Внутренний ребёнок']['text'], contains('Без буквы ё.'));
  });

  test('Чтение из канала: дата глубже заголовка не засчитывается', () {
    final page = post(
      id: 'vda_vesna/20',
      html:
          'Ежедневник ВДА<br>${'Вступление. ' * 15}25 декабря.<br>'
          '${'Текст ' * 25}',
    );
    expect(parseDaily(page, DateTime(2026, 12, 25)), isEmpty);
  });
}
