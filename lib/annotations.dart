part of 'main.dart';

String compactReading(String s) =>
    s.replaceAll(RegExp(r'\n[ \t\r\n]*\n'), '\n').trim();

const _kinds = ['bookmark', 'note', 'mark'];
List<String> _records(String scope) => [
  for (final kind in _kinds)
    ...v.ids('$kind:$scope:').where((k) => v.get(k) != false),
];
Data _annotation(String key, List? chapters) {
  final parts = key.split(':');
  final c = int.parse(parts[2]), i = int.parse(parts[3]);
  final raw = v.get(key);
  final saved = raw is Map
      ? Map<String, dynamic>.from(raw)
      : <String, dynamic>{};
  return {
    'c': c,
    'i': i,
    'title': chapters?[c]['title'] ?? 'Фрагмент',
    'preview': chapters?[c]['lines'][i] ?? '',
    ...saved,
  };
}

void openAnnotations(
  String scope, {
  List? chapters,
  void Function(int, int, String)? jump,
}) {
  page(
    'Закладки и заметки',
    () => list([
      if (_records(scope).isEmpty)
        const Text(
          'Выделите фразу в тексте и выберите «Закладка», «Заметка» или «Маркер».',
        ),
      for (final kind in _kinds)
        if (v.ids('$kind:$scope:').any((k) => v.get(k) != false)) ...[
          head(
            {
              'bookmark': 'Закладки',
              'note': 'Заметки',
              'mark': 'Маркер',
            }[kind]!,
          ),
          for (final k
              in v.ids('$kind:$scope:').where((k) => v.get(k) != false))
            Builder(
              builder: (c) {
                final data = _annotation(k, chapters);
                final quote = data['preview'] as String;
                final note = kind == 'note';
                void open() {
                  Navigator.pop(c);
                  jump?.call(data['c'], data['i'], quote);
                }

                void change() =>
                    edit(k, 'Заметка', ['Комментарий'], intro: quote);
                return Card(
                  child: ListTile(
                    title: Text(
                      data['title'],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      note ? '$quote\n${data["Комментарий"] ?? ""}' : quote,
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: note
                        ? change
                        : jump != null
                        ? open
                        : () => page(
                            'Фрагмент',
                            () => list([SelectableText(quote)]),
                          ),
                    trailing: note && jump != null
                        ? IconButton(
                            tooltip: 'К тексту',
                            onPressed: open,
                            icon: const Icon(Icons.arrow_forward),
                          )
                        : note
                        ? null
                        : IconButton(
                            tooltip: 'Убрать',
                            onPressed: () =>
                                removeWithUndo(k, 'Отметка убрана'),
                            icon: const Icon(Icons.close),
                          ),
                  ),
                );
              },
            ),
        ],
    ]),
  );
}

Widget annotated({
  required String scope,
  required int chapter,
  required int index,
  required String text,
  required String title,
  required TextStyle style,
  String query = '',
  bool workbook = false,
  VoidCallback? onTap,
  TextAlign textAlign = TextAlign.start,
}) {
  final key = '$scope:$chapter:$index';
  final ids = [
    for (final kind in _kinds)
      if (v.get('$kind:$key') != null && v.get('$kind:$key') != false)
        '$kind:$key',
    ..._records(key),
  ];
  final ranges = <({String k, int a, int b})>[];
  for (final id in ids) {
    final parts = id.split(':');
    final a = parts.length == 6 ? int.tryParse(parts[4]) : 0;
    final b = parts.length == 6 ? int.tryParse(parts[5]) : text.length;
    if (a != null && b != null && a >= 0 && a < b && b <= text.length) {
      ranges.add((k: id, a: a, b: b));
    }
  }
  return Builder(
    builder: (context) {
      final colors = Theme.of(context).colorScheme;
      final boundaries = <int>{
        0,
        text.length,
        for (final r in ranges) ...[r.a, r.b],
      };
      final matches = query.isEmpty
          ? <RegExpMatch>[]
          : RegExp(
              RegExp.escape(query),
              caseSensitive: false,
              unicode: true,
            ).allMatches(text).toList();
      for (final m in matches) {
        boundaries.addAll([m.start, m.end]);
      }
      final cuts = boundaries.toList()..sort();
      final spans = <TextSpan>[];
      for (int n = 1; n < cuts.length; n++) {
        final l = cuts[n - 1], h = cuts[n];
        final active = {
          for (final r in ranges)
            if (r.a <= l && r.b >= h) r.k.split(':').first,
        };
        final hit = matches.any((m) => m.start <= l && m.end >= h);
        final note = active.contains('note');
        spans.add(
          TextSpan(
            text: text.substring(l, h),
            style: TextStyle(
              backgroundColor: hit
                  ? const Color(0xffffdf72)
                  : active.contains('mark')
                  ? colors.tertiaryContainer
                  : null,
              color: hit
                  ? const Color(0xff241500)
                  : active.contains('mark')
                  ? colors.onTertiaryContainer
                  : null,
              decoration: note || active.contains('bookmark')
                  ? TextDecoration.underline
                  : null,
              decorationStyle: note
                  ? TextDecorationStyle.dotted
                  : TextDecorationStyle.solid,
              decorationColor: colors.primary,
              decorationThickness: 1.5,
            ),
          ),
        );
      }
      return SelectableText.rich(
        TextSpan(children: spans),
        key: ValueKey(key),
        style: style,
        textAlign: textAlign,
        onTap: onTap,
        contextMenuBuilder: (ctx, state) {
          final sel = state.textEditingValue.selection;
          final a = sel.start, b = sel.end;
          final items = <ContextMenuButtonItem>[];
          if (a >= 0 && a < b && b <= text.length) {
            final quote = text.substring(a, b);
            final meta = {
              'c': chapter,
              'i': index,
              'preview': quote,
              'title': title,
            };
            final suffix = '$key:$a:$b';
            String? existing(String kind) {
              final exact = '$kind:$suffix';
              if (v.get(exact) != null) {
                return exact;
              }
              return ranges
                  .where(
                    (r) => r.k.startsWith('$kind:') && r.a <= a && r.b >= b,
                  )
                  .map((r) => r.k)
                  .firstOrNull;
            }

            void action(String label, VoidCallback f) => items.add(
              ContextMenuButtonItem(
                label: label,
                onPressed: () {
                  state.hideToolbar();
                  FocusScope.of(context).unfocus();
                  f();
                },
              ),
            );
            final bookmark = existing('bookmark'),
                note = existing('note'),
                mark = existing('mark');
            action(bookmark == null ? 'Закладка' : 'Убрать закладку', () {
              v.put(
                bookmark ?? 'bookmark:$suffix',
                bookmark == null ? meta : null,
              );
              say(bookmark == null ? 'Закладка добавлена' : 'Закладка убрана');
            });
            action(
              note == null ? 'Заметка' : 'Открыть заметку',
              () => edit(
                note ?? 'note:$suffix',
                'Заметка',
                ['Комментарий'],
                intro: note == null ? quote : v.get(note)['preview'] ?? text,
                seed: meta,
              ),
            );
            action(
              mark == null ? 'Маркер' : 'Снять маркер',
              () => v.put(mark ?? 'mark:$suffix', mark == null ? meta : null),
            );
            final favorite = 'favorite:$suffix';
            final already = v.get(favorite) != null;
            action(already ? 'Убрать из избранного' : 'В избранное', () {
              v.put(favorite, already ? null : meta);
              say(
                already ? 'Убрано из избранного' : 'Сохранено в «Мои цитаты»',
              );
            });
            if (workbook) {
              final guide = v.get('book:3')?['id'] == scope;
              action(guide ? 'В вопросы темы' : 'В шаг ${step()}', () {
                if (guide != parentTrack) {
                  pref('_track', guide ? 'parent' : 'yellow');
                }
                addQuestion(quote, suffix);
              });
            }
          }
          return AdaptiveTextSelectionToolbar.buttonItems(
            anchors: state.contextMenuAnchors,
            buttonItems: [...items, ...state.contextMenuButtonItems],
          );
        },
      );
    },
  );
}
