part of 'main.dart';

int? volumeSlot(String scope) {
  for (final slot in savedBookSlots()) {
    if (v.get('book:$slot')?['id'] == scope) {
      return slot;
    }
  }
  return null;
}

String quoteSource(String scope) {
  final slot = volumeSlot(scope);
  if (slot != null) {
    return bookTitle(slot);
  }
  if (scope.startsWith('group-')) {
    return 'Группы';
  }
  if (scope.startsWith('meeting-')) {
    return 'Заметки с группы';
  }
  if (scope.startsWith('preamble-')) {
    return 'Преамбулы';
  }
  if (scope.startsWith('daily-')) {
    return 'Ежедневник';
  }
  return 'Книга';
}

void quoteShelf() {
  String query = '';
  bool starred = true;
  page(
    'Мои цитаты',
    () => StatefulBuilder(
      builder: (c, set) {
        final prefix = starred ? 'favorite:' : 'bookmark:';
        final ids = v.ids(prefix).where((id) {
          final item = v.get(id);
          if (item is! Map) {
            return false;
          }
          return '${quoteSource(id.split(":")[1])} ${item["preview"]} ${item["title"]}'
              .toLowerCase()
              .contains(query);
        }).toList();
        return list([
          Center(
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: true, label: Text('Избранное')),
                ButtonSegment(value: false, label: Text('Закладки')),
              ],
              selected: {starred},
              onSelectionChanged: (s) => set(() => starred = s.first),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Текст или источник',
            ),
            onChanged: (s) => set(() => query = s.trim().toLowerCase()),
          ),
          if (ids.isEmpty)
            Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                query.isNotEmpty
                    ? 'Совпадений нет'
                    : starred
                    ? 'Выделите слова в книге, ежедневнике или тексте группы. В меню выделения выберите «В избранное». Или отметьте заметку звёздочкой в «Личном блокноте».'
                    : 'Пока нет закладок. Их можно добавить через выделение текста.',
              ),
            ),
          for (final id in ids)
            Builder(
              builder: (context) {
                final item = v.get(id);
                final scope = id.split(':')[1];
                final slot = volumeSlot(scope);
                final star = 'favorite:${id.substring(prefix.length)}';
                final has = v.get(star) != null;
                final quote = item['preview'] as String;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                quoteSource(scope),
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: has
                                  ? 'Убрать из избранного'
                                  : 'В избранное',
                              onPressed: () => v.put(star, has ? null : item),
                              icon: Icon(
                                has
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                              ),
                            ),
                          ],
                        ),
                        SelectableText(
                          quote,
                          style: TextStyle(fontSize: typeSize, height: leading),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item['title'] ?? '',
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (slot != null)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () =>
                                  readBook(slot, item['c'], item['i'], quote),
                              child: const Text('Открыть в книге'),
                            ),
                          ),
                        if (scope.startsWith('group-') &&
                            scope != 'group-custom')
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () => openGroup(
                                scope.substring(6),
                                start: item['i'],
                              ),
                              child: const Text('Открыть на группе'),
                            ),
                          ),
                        if (scope.startsWith('meeting-') &&
                            v.get('meeting:${scope.substring(8)}') != null)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () => editMeetingNote(
                                'meeting:${scope.substring(8)}',
                              ),
                              child: const Text('Открыть заметку'),
                            ),
                          ),
                        if (scope.startsWith('preamble-') &&
                            (scope == 'preamble-speaker' ||
                                v.get('preamble:${scope.substring(9)}') !=
                                    null))
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () => openPreamble(scope.substring(9)),
                              child: const Text('Открыть преамбулу'),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ]);
      },
    ),
  );
}

Widget stepSummary() {
  final id = current();
  final rows = id == null ? null : v.get(id);
  if (rows is! List || rows.isEmpty) {
    return Text('${unitShort()} • ${roundName()}');
  }
  final week = weekIndex(scope(), weeksOf(scope())) + 1;
  final done = List.generate(rows.length, (i) => v.get('a:$id:$i'))
      .where(
        (a) =>
            a is Map &&
            a.values.whereType<String>().any((s) => s.trim().isNotEmpty),
      )
      .length;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        L.stepSummaryLine(unitShort(), week, done, rows.length),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      const SizedBox(height: 5),
      LinearProgressIndicator(
        value: done / rows.length,
        borderRadius: BorderRadius.circular(6),
      ),
    ],
  );
}

Widget quickAccess() => Builder(
  builder: (c) {
    final scheme = Theme.of(c).colorScheme;
    Widget action(String label, IconData icon, VoidCallback tap) => Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: tap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: scheme.onSecondaryContainer, size: 23),
              ),
              const SizedBox(height: 5),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  style: Theme.of(c).textTheme.labelLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        action(
          L.quickHowAmI,
          Icons.mood_outlined,
          () => journal('check', L.checkTitle, practiceFields['check']!),
        ),
        action(L.quickCalendar, Icons.calendar_month_outlined, openCalendar),
        action(L.quickQuotes, Icons.format_quote_rounded, quoteShelf),
        action(L.quickCritic, Icons.record_voice_over_outlined, critic),
      ],
    );
  },
);
