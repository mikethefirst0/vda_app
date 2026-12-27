part of 'main.dart';

/// Личный блокнот: заметки, которые участник делает на группах.
/// Хранятся только на устройстве в общем зашифрованном хранилище.
const meetingNoteFields = ['Заметка', 'Группа'];
const meetingTagOptions = [
  'Шаг',
  'Традиция',
  'Опыт',
  'Чувства',
  'Вопрос',
  'Благодарность',
  'Служение',
  'Спонсор',
];

final compactAction = TextButton.styleFrom(
  visualDensity: VisualDensity.compact,
  padding: const EdgeInsets.symmetric(horizontal: 6),
  minimumSize: const Size(0, 40),
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
);

/// Избранная мысль из заметки живёт в «Моих цитатах» под своим ключом.
String meetingQuoteKey(String id) => 'favorite:meeting-${id.substring(8)}';

String meetingNoteGroup(String id) {
  final note = v.get(id);
  return note is Map ? '${note['Группа'] ?? ''}'.trim() : '';
}

String meetingNoteText(String id) {
  final note = v.get(id);
  return note is Map ? '${note['Заметка'] ?? ''}'.trim() : '';
}

String meetingNotePlace(String id) {
  final date = dayNumber(entryDay(id));
  final group = meetingNoteGroup(id);
  return group.isEmpty ? 'Группы • $date' : '$group • $date';
}

String meetingTime(String id) {
  final t = int.tryParse(id.split(':').last);
  if (t == null) {
    return '';
  }
  final d = DateTime.fromMicrosecondsSinceEpoch(t);
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

void editMeetingNote([String? id]) {
  final key = id ?? 'meeting:${uid()}';
  edit(
    key,
    'Заметка с группы',
    meetingNoteFields,
    focusFirst: v.get(key) == null,
  );
}

void toggleMeetingQuote(String id) {
  if (v.get(id) is! Map) {
    return;
  }
  final text = meetingNoteText(id);
  if (text.isEmpty) {
    say('Сначала напишите мысль');
    return;
  }
  final star = meetingQuoteKey(id);
  final has = v.get(star) != null;
  v.put(star, has ? null : {'preview': text, 'title': meetingNotePlace(id)});
  say(has ? 'Убрано из «Моих цитат»' : 'Сохранено в «Мои цитаты»');
}

Widget noteCard(BuildContext context, String id) {
  final text = meetingNoteText(id);
  final group = meetingNoteGroup(id);
  final time = meetingTime(id);
  final tags = topics(id).toList();
  final starred = v.get(meetingQuoteKey(id)) != null;
  final scheme = Theme.of(context).colorScheme;
  return Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: SelectableText(
              text.isEmpty ? 'Без текста' : text,
              style: const TextStyle(fontSize: 17, height: 1.4),
            ),
          ),
          if (group.isNotEmpty || time.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8, right: 8),
              child: Text(
                [
                  if (group.isNotEmpty) group,
                  if (time.isNotEmpty) time,
                ].join(' • '),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          if (tags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 8),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final tag in tags)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 4,
            children: [
              TextButton.icon(
                style: compactAction,
                onPressed: () => editMeetingNote(id),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Изменить'),
              ),
              TextButton.icon(
                style: compactAction,
                onPressed: () => toggleMeetingQuote(id),
                icon: Icon(
                  starred ? Icons.star_rounded : Icons.star_border_rounded,
                  size: 20,
                ),
                label: Text(starred ? 'В цитатах' : 'В цитаты'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void meetingNotes() {
  String query = '';
  String? tag;
  page(
    'Личный блокнот',
    () => StatefulBuilder(
      builder: (c, set) {
        final notes = v.ids('meeting:').where((id) => v.get(id) is Map).toList()
          ..sort((a, b) => b.compareTo(a));
        final tags = <String>{for (final id in notes) ...topics(id)}.toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
        final active = tag != null && tags.contains(tag) ? tag : null;
        bool matches(String id) {
          if (active != null && !topics(id).contains(active)) {
            return false;
          }
          if (query.isEmpty) {
            return true;
          }
          final note = v.get(id) as Map;
          final haystack =
              '${topics(id).join(' ')} ${note.values.whereType<String>().join(' ')}'
                  .toLowerCase();
          return haystack.contains(query);
        }

        final days = <DateTime, List<String>>{};
        for (final id in notes.where(matches)) {
          (days[entryDay(id)] ??= []).add(id);
        }
        final order = days.keys.toList()..sort((a, b) => b.compareTo(a));
        return list([
          FilledButton.icon(
            onPressed: () => editMeetingNote(),
            icon: const Icon(Icons.edit_note_rounded),
            label: const Text('Новая заметка'),
          ),
          const SizedBox(height: 10),
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Поиск по заметкам и тегам',
            ),
            onChanged: (s) => set(() => query = s.trim().toLowerCase()),
          ),
          if (tags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                ChoiceChip(
                  label: const Text('Все'),
                  selected: active == null,
                  onSelected: (_) => set(() => tag = null),
                ),
                for (final t in tags)
                  ChoiceChip(
                    label: Text(t),
                    selected: active == t,
                    onSelected: (_) => set(() => tag = t),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 6),
          if (notes.isEmpty)
            head(
              'Здесь появятся заметки с групп. Нажмите «Новая заметка», чтобы записать мысль.',
            )
          else if (order.isEmpty)
            head('Ничего не найдено'),
          for (final day in order) ...[
            head(dayNumber(day)),
            for (final id in days[day]!) noteCard(c, id),
          ],
          const SizedBox(height: 10),
          const Text(
            'Заметки хранятся только на устройстве. Их можно дополнить или убрать. Звёздочка переносит мысль в «Мои цитаты».',
          ),
        ]);
      },
    ),
  );
}
