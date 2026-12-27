part of 'main.dart';

class SearchHit {
  const SearchHit(this.group, this.title, this.snippet, this.open);
  final String group, title, snippet;
  final VoidCallback open;
}

const searchGroups = ['Записи', 'Цитаты и заметки', 'Преамбулы', 'Книги'];

String searchNorm(String s) => s.toLowerCase().replaceAll('ё', 'е');

String searchSnippet(String text, int at, int length) {
  final flat = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (flat.length <= 90) {
    return flat;
  }
  final start = (at - 35).clamp(0, flat.length);
  final end = (at + length + 45).clamp(0, flat.length);
  return '${start > 0 ? '…' : ''}${flat.substring(start, end).trim()}'
      '${end < flat.length ? '…' : ''}';
}

String _strings(Object? value) => switch (value) {
  String s => s,
  Map m =>
    m.entries
        .where((e) => !'${e.key}'.startsWith('_') || e.key == '_topics')
        .map((e) => _strings(e.value))
        .where((s) => s.isNotEmpty)
        .join(' '),
  List l => l.map(_strings).where((s) => s.isNotEmpty).join(' '),
  _ => '',
};

List<SearchHit> searchAll(String query, {int bookLimit = 30}) {
  final q = searchNorm(query.trim());
  if (q.length < 2) {
    return [];
  }
  final hits = <SearchHit>[];
  SearchHit? match(String group, String title, String text, VoidCallback open) {
    final flat = text.replaceAll(RegExp(r'\s+'), ' ');
    final at = searchNorm(flat).indexOf(q);
    return at < 0
        ? null
        : SearchHit(group, title, searchSnippet(flat, at, q.length), open);
  }

  void add(SearchHit? hit) {
    if (hit != null) {
      hits.add(hit);
    }
  }

  for (final id in journalIds()) {
    add(
      match(
        'Записи',
        entryTitle(id),
        '${entryTitle(id)} ${_strings(v.get(id))}',
        () => reopenEntry(id),
      ),
    );
  }
  for (final prefix in ['favorite:', 'note:', 'mark:', 'bookmark:']) {
    for (final id in v.ids(prefix)) {
      final row = v.get(id);
      if (row is! Map) {
        continue;
      }
      add(
        match(
          'Цитаты и заметки',
          '${row['title'] ?? 'Фрагмент'}',
          _strings(row),
          quoteShelf,
        ),
      );
    }
  }
  for (final id in v.ids('preamble:')) {
    final row = v.get(id);
    if (row is! Map) {
      continue;
    }
    add(
      match(
        'Преамбулы',
        '${row['title'] ?? 'Преамбула'}',
        '${row['title'] ?? ''} ${row['text'] ?? ''}',
        () => openPreamble(id.substring('preamble:'.length)),
      ),
    );
  }
  var bookHits = 0;
  final slots =
      v.rows.keys
          .where((k) => k.startsWith('book:') && v.get(k) is Map)
          .map((k) => int.tryParse(k.substring(5)))
          .whereType<int>()
          .toList()
        ..sort();
  for (final slot in slots) {
    final chapters = (v.get('book:$slot') as Map)['chapters'];
    if (chapters is! List) {
      continue;
    }
    for (var c = 0; c < chapters.length && bookHits < bookLimit; c++) {
      final lines = chapters[c]['lines'];
      if (lines is! List) {
        continue;
      }
      for (var i = 0; i < lines.length && bookHits < bookLimit; i++) {
        final line = '${lines[i]}';
        if (line.startsWith('[Иллюстрация')) {
          continue;
        }
        final hit = match(
          'Книги',
          '${bookTitle(slot)} • ${chapters[c]['title'] ?? ''}',
          line,
          () => readBook(slot, c, i, query.trim()),
        );
        if (hit != null) {
          hits.add(hit);
          bookHits++;
        }
      }
    }
  }
  return hits;
}

void globalSearch() => page('Поиск', () => const GlobalSearch());

class GlobalSearch extends StatefulWidget {
  const GlobalSearch({super.key});
  @override
  State<GlobalSearch> createState() => _GlobalSearchState();
}

class _GlobalSearchState extends State<GlobalSearch> {
  String query = '';
  List<SearchHit> hits = const [];
  Timer? wait;

  @override
  void dispose() {
    wait?.cancel();
    super.dispose();
  }

  void changed(String s) {
    wait?.cancel();
    wait = Timer(const Duration(milliseconds: 250), () {
      if (mounted) {
        setState(() {
          query = s.trim();
          hits = searchAll(query);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) => list([
    TextField(
      autofocus: true,
      decoration: const InputDecoration(
        hintText: 'Поиск по записям, цитатам и книгам',
        prefixIcon: Icon(Icons.search),
      ),
      onChanged: changed,
    ),
    const SizedBox(height: 8),
    if (query.length >= 2 && hits.isEmpty) const Text('Ничего не найдено'),
    if (query.length < 2)
      const Text('Введите хотя бы две буквы. Поиск идёт только на устройстве.'),
    for (final group in searchGroups)
      if (hits.any((h) => h.group == group)) ...[
        head(group),
        for (final h in hits.where((h) => h.group == group))
          Card(
            child: ListTile(
              title: Text(
                h.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                h.snippet,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: h.open,
            ),
          ),
      ],
  ]);
}
