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
    return L.sourceGroups;
  }
  if (scope.startsWith('meeting-')) {
    return L.sourceMeetingNotes;
  }
  if (scope.startsWith('preamble-')) {
    return L.sourcePreambles;
  }
  if (scope.startsWith('daily-')) {
    return L.sourceDaily;
  }
  return L.sourceBook;
}

void quoteShelf() {
  String query = '';
  bool starred = true;
  page(
    L.quotesTitle,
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
              segments: [
                ButtonSegment(value: true, label: Text(L.quotesFavorites)),
                ButtonSegment(value: false, label: Text(L.quotesBookmarks)),
              ],
              selected: {starred},
              onSelectionChanged: (s) => set(() => starred = s.first),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: L.quotesSearchHint,
            ),
            onChanged: (s) => set(() => query = s.trim().toLowerCase()),
          ),
          if (ids.isEmpty)
            emptyState(
              query.isNotEmpty
                  ? Icons.search_off
                  : starred
                  ? Icons.star_border_rounded
                  : Icons.bookmark_border,
              query.isNotEmpty
                  ? L.quotesNoMatches
                  : starred
                  ? L.quotesEmptyFavorites
                  : L.quotesEmptyBookmarks,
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
                return accentCard(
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
                              tooltip: has ? L.quotesUnstar : L.quotesStar,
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
                              child: Text(L.quotesOpenInBook),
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
                              child: Text(L.quotesOpenInGroup),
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
                              child: Text(L.quotesOpenNote),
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
                              child: Text(L.quotesOpenPreamble),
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

Widget quickAccess() => Builder(
  builder: (c) {
    final scheme = Theme.of(c).colorScheme;
    Widget action(String label, IconData icon, VoidCallback tap) => Expanded(
      child: Pressable(
        child: InkWell(
          borderRadius: Radii.cardR,
          onTap: withTap(tap),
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
                  child: Icon(
                    icon,
                    color: scheme.onSecondaryContainer,
                    size: 23,
                  ),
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
