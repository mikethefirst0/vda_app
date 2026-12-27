import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  test('Свой вопрос добавляется один раз и хранится в пуле шага', () {
    expect(step(), 1);
    expect(roundId(), 'first');
    expect(roundName(), 'Первый круг');
    expect(scope(), 'first:1');

    addQuestion('Первый вопрос', 'own:1');
    addQuestion('Повтор с тем же ключом', 'own:1');
    addQuestion('Второй вопрос', 'own:2');

    final pool = v.get('pool:first:1') as List;
    expect(pool, hasLength(2));
    expect(pool.map((q) => q['key']), ['own:1', 'own:2']);
    expect(pool.map((q) => q['text']), ['Первый вопрос', 'Второй вопрос']);
  });

  test('Шаг, круг и дорожка меняют область пула', () {
    pref('_step', 5);
    expect(step(), 5);
    expect(scope(), 'first:5');

    pref('_round', 'second');
    expect(roundId(), 'second');
    expect(roundName(), 'Первый круг');
    pref('round:second', 'Второй круг');
    expect(roundName(), 'Второй круг');
    expect(scope(), 'second:5');

    pref('_track', 'parent');
    expect(scope(), 'second:lp:1');
  });

  test('Анонс записи: заметка важнее остальных полей', () {
    pref('note:1', {
      'Заголовок': 'Вопрос',
      'Заметка': '  Главная мысль  ',
      'Ещё': 'Текст',
    });
    expect(preview('note:1'), '  Главная мысль  ');
  });

  test('Анонс записи: пустая заметка уступает первому непустому тексту', () {
    pref('note:2', {
      'Заметка': '',
      'Пусто': '',
      'Число': 5,
      'Первое': 'Первый текст',
      'Второе': 'Второй текст',
    });
    expect(preview('note:2'), 'Первый текст');

    pref('note:3', {
      'Число': 5,
      'Список': ['а'],
      'Текст': 'Есть',
    });
    expect(preview('note:3'), 'Есть');

    pref('note:4', {'Число': 5, 'Пусто': ''});
    expect(preview('note:4'), 'Без названия');

    pref('note:5', {'Заметка': 'Без пробелов'});
    expect(preview('note:5'), 'Без пробелов');
  });

  test('Анонс записи: заметка из пробелов не скрывает пустоту', () {
    pref('note:6', {'Заметка': '   ', 'Пусто': '  \n '});
    expect(preview('note:6'), 'Без названия');

    pref('note:7', {'Заметка': '  ', 'Текст': '  Есть  '});
    expect(preview('note:7'), '  Есть  ');
  });
}
