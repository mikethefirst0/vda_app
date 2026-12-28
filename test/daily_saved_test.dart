import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  test('saved t.me feeds hide the refresh prompt', () {
    final names = ['ВДА', 'Внутренний ребёнок'];
    expect(dailySaved(names, {'ВДА': {}}, '28.12'), isFalse);
    expect(
      dailySaved(names, {'ВДА': {}, 'Внутренний ребёнок': {}}, '28.12'),
      isTrue,
    );
  });

  test('a loaded EPUB daily book with this date counts as saved', () {
    v.rows['book:2'] = {
      'v': {
        'dates': {'28.12': 3},
      },
      't': 1,
      'u': 'a',
      'h': [],
    };
    expect(dailySaved(['ВДА', 'Мой EPUB'], {}, '28.12'), isTrue);
    expect(dailySaved(['ВДА', 'Мой EPUB'], {}, '29.12'), isFalse);
    expect(dailySaved(['Мой EPUB'], {}, '29.12'), isFalse);
  });
}
