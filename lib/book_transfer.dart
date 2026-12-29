part of 'main.dart';

const litresUrl = 'https://www.litres.ru/';
String litresSearchUrl(String query) =>
    Uri.https('www.litres.ru', '/search/', {'q': query}).toString();

final bookImporting = ValueNotifier<bool>(false);
bool _bookImportActive = false;

Data? _bookAt(int slot) {
  final b = v.get('book:$slot');
  return b is Data ? b : null;
}

List<int> savedBookSlots() {
  final slots = <int>{};
  for (final key in v.rows.keys) {
    if (!key.startsWith('book:')) {
      continue;
    }
    final slot = int.tryParse(key.substring(5));
    if (slot != null && slot >= 0 && _bookAt(slot) != null) {
      slots.add(slot);
    }
  }
  final out = slots.toList()..sort();
  return out;
}

List<int> extraBookSlots() =>
    savedBookSlots().where((slot) => slot >= books.length).toList();

String bookTitle(int slot, [Data? book]) {
  if (slot >= 0 && slot < books.length) {
    return bookSlotLabel(slot);
  }
  final data = book ?? _bookAt(slot);
  final saved = (data?['name'] as String?)?.trim() ?? '';
  if (saved.isNotEmpty) {
    return saved;
  }
  final title = (data?['title'] as String?)?.trim() ?? '';
  if (title.isNotEmpty && title != 'EPUB') {
    return title;
  }
  return slot >= books.length
      ? L.bookNumbered(slot - books.length + 1)
      : L.bookGeneric;
}

String cleanEpubName(String filename, Data book) {
  var name = filename.trim();
  if (name.toLowerCase().endsWith('.epub')) {
    name = name.substring(0, name.length - 5);
  }
  name = name.replaceAll(RegExp(r'[\s_]+'), ' ').trim();
  if (name.isNotEmpty) {
    return name;
  }
  final title = (book['title'] as String?)?.trim() ?? '';
  if (title.isNotEmpty && title != 'EPUB') {
    return title;
  }
  return L.bookGeneric;
}

int? matchBookSlot(String filename, Data book) {
  String norm(Object? value) =>
      '${value ?? ''}'.toLowerCase().replaceAll('ё', 'е');
  final name = norm(filename).replaceAll(RegExp(r'\.epub$'), '');
  final text = '$name ${norm(book['title'])}';
  bool token(String value) => RegExp(
    '(^|[^а-яa-z0-9])${RegExp.escape(value)}'
    r'([^а-яa-z0-9]|$)',
  ).hasMatch(text);

  if (text.contains('красн') ||
      token('бкк') ||
      token('brb') ||
      text.contains('big red')) {
    return 0;
  }
  if (text.contains('желт') ||
      text.contains('тетрад') ||
      token('жт') ||
      text.contains('yellow')) {
    return 1;
  }
  if (text.contains('ежедневн') || text.contains('дневник') || token('daily')) {
    return 2;
  }
  if (text.contains('путеводител') ||
      text.contains('любящ') ||
      text.contains('parent')) {
    return 3;
  }
  final dates = (book['dates'] as Map?)?.length ?? 0;
  if (dates >= 10) {
    return 2;
  }
  final steps = (book['steps'] as Map?)?.length ?? 0;
  final tasks = (book['tasks'] as List?)?.length ?? 0;
  if (steps >= 8 && tasks > 0) {
    return 1;
  }
  return null;
}

class EpubCandidate {
  EpubCandidate(this.filename, this.book);
  final String filename;
  final Data book;
  String get id => book['id'] as String;
}

class EpubPlanItem {
  EpubPlanItem(this.candidate, this.slot, {required this.replaces});
  final EpubCandidate candidate;
  final int slot;
  final bool replaces;
}

class EpubPlan {
  final List<EpubPlanItem> items = [];
  final List<String> skipped = [];
}

const extraBookChoice = -1;

void assignEpubDestination(List<int> destinations, int index, int choice) {
  final previous = destinations[index];
  if (choice != extraBookChoice) {
    for (var j = 0; j < destinations.length; j++) {
      if (j != index && destinations[j] == choice) {
        destinations[j] = previous;
      }
    }
  }
  destinations[index] = choice;
}

List<EpubCandidate> eligibleEpubCandidates(
  List<EpubCandidate> candidates,
  Map<int, Data> existing,
  List<String> problems,
) {
  final existingIds = <String>{};
  for (final book in existing.values) {
    final id = book['id'];
    if (id is String) {
      existingIds.add(id);
    }
  }
  final batchIds = <String>{};
  final out = <EpubCandidate>[];
  for (final candidate in candidates) {
    final id = candidate.id;
    if (existingIds.contains(id)) {
      problems.add(L.transferAlreadyInLibrary(candidate.filename));
      continue;
    }
    if (!batchIds.add(id)) {
      problems.add(L.transferDuplicateFile(candidate.filename));
      continue;
    }
    out.add(candidate);
  }
  return out;
}

List<int> proposeEpubDestinations(
  List<EpubCandidate> candidates,
  Map<int, Data> existing, {
  int? firstExtraSlot,
}) {
  final taken = existing.keys.toSet();
  final claimedFixed = <int>{};
  var nextExtra = firstExtraSlot ?? books.length;
  final out = <int>[];
  for (final candidate in candidates) {
    final known = matchBookSlot(candidate.filename, candidate.book);
    if (known != null && !claimedFixed.contains(known)) {
      claimedFixed.add(known);
      out.add(known);
      continue;
    }
    while (taken.contains(nextExtra)) {
      nextExtra++;
    }
    taken.add(nextExtra);
    out.add(extraBookChoice);
  }
  return out;
}

EpubPlan planEpubImportWithDestinations(
  List<EpubCandidate> candidates,
  Map<int, Data> existing,
  List<int> destinations, {
  int? firstExtraSlot,
}) {
  assert(candidates.length == destinations.length);
  final plan = EpubPlan();
  final taken = existing.keys.toSet();
  final claimedFixed = <int>{};
  for (var i = 0; i < candidates.length; i++) {
    final candidate = candidates[i];
    final destination = destinations[i];
    if (destination >= 0 && destination < books.length) {
      if (claimedFixed.contains(destination)) {
        plan.skipped.add(
          L.transferSlotTaken(candidate.filename, bookSlotLabel(destination)),
        );
        continue;
      }
      claimedFixed.add(destination);
      plan.items.add(
        EpubPlanItem(
          candidate,
          destination,
          replaces: taken.contains(destination),
        ),
      );
      taken.add(destination);
      continue;
    }
    var slot = firstExtraSlot ?? books.length;
    while (taken.contains(slot)) {
      slot++;
    }
    taken.add(slot);
    plan.items.add(EpubPlanItem(candidate, slot, replaces: false));
  }
  return plan;
}

EpubPlan planEpubImport(
  List<EpubCandidate> candidates,
  Map<int, Data> existing, {
  int? firstExtraSlot,
}) {
  final plan = EpubPlan();
  final taken = <int>{};
  final existingIds = <String>{};
  for (final entry in existing.entries) {
    taken.add(entry.key);
    final id = entry.value['id'];
    if (id is String) {
      existingIds.add(id);
    }
  }
  final batchIds = <String>{};
  final claimedInBatch = <int>{};
  for (final candidate in candidates) {
    final id = candidate.id;
    if (existingIds.contains(id)) {
      plan.skipped.add(L.transferAlreadyInLibrary(candidate.filename));
      continue;
    }
    if (!batchIds.add(id)) {
      plan.skipped.add(L.transferDuplicateFile(candidate.filename));
      continue;
    }
    final known = matchBookSlot(candidate.filename, candidate.book);
    if (known != null) {
      if (claimedInBatch.contains(known)) {
        plan.skipped.add(
          L.transferSlotTaken(candidate.filename, bookSlotLabel(known)),
        );
        continue;
      }
      claimedInBatch.add(known);
      plan.items.add(
        EpubPlanItem(candidate, known, replaces: taken.contains(known)),
      );
      taken.add(known);
      continue;
    }
    var slot = firstExtraSlot ?? books.length;
    while (taken.contains(slot)) {
      slot++;
    }
    taken.add(slot);
    plan.items.add(EpubPlanItem(candidate, slot, replaces: false));
  }
  return plan;
}

Future<void> applyEpubPlan(EpubPlan plan) async {
  await afterUnlock();
  for (final item in plan.items) {
    final data = Map<String, dynamic>.from(item.candidate.book);
    if (item.slot >= books.length) {
      data['name'] = cleanEpubName(item.candidate.filename, data);
    }
    v.put('book:${item.slot}', data, history: false);
  }
}

String _planItemTitle(EpubPlanItem item) {
  if (item.slot < books.length) {
    return bookSlotLabel(item.slot);
  }
  return cleanEpubName(item.candidate.filename, item.candidate.book);
}

Future<bool> confirmBookReplacements(List<EpubPlanItem> items) async {
  final result = await showDialog<bool>(
    context: nav.currentContext!,
    builder: (c) => AlertDialog(
      title: Text(L.transferReplaceTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(L.transferReplaceBody),
            const SizedBox(height: 12),
            for (final item in items) ...[
              Text(
                '${bookTitle(item.slot)} ← ${item.candidate.filename}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(L.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(L.replaceAction),
        ),
      ],
    ),
  );
  return result ?? false;
}

Future<List<int>?> chooseEpubDestinations(
  List<EpubCandidate> candidates,
  List<int> initial,
) {
  final ctx = nav.currentContext;
  if (ctx == null) {
    return Future.value(null);
  }
  final destinations = List<int>.from(initial);
  return showDialog<List<int>>(
    context: ctx,
    builder: (c) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(L.transferWhereTitle),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(L.transferWhereBody),
                const SizedBox(height: 12),
                for (var i = 0; i < candidates.length; i++) ...[
                  Text(
                    candidates[i].filename,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  InputDecorator(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        isExpanded: true,
                        value: destinations[i],
                        items: [
                          for (var slot = 0; slot < books.length; slot++)
                            DropdownMenuItem(
                              value: slot,
                              child: Text(bookSlotLabel(slot)),
                            ),
                          DropdownMenuItem(
                            value: extraBookChoice,
                            child: Text(L.libraryOtherBooks),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == null) {
                            return;
                          }
                          setState(() {
                            assignEpubDestination(destinations, i, value);
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(L.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(c, List<int>.from(destinations)),
            child: Text(L.loadAction),
          ),
        ],
      ),
    ),
  );
}

Future<void> _showBookImportReport(
  List<EpubPlanItem> saved,
  List<String> problems,
) async {
  final ctx = nav.currentContext;
  if (ctx == null) {
    return;
  }
  await showDialog<void>(
    context: ctx,
    builder: (c) => AlertDialog(
      title: Text(saved.isEmpty ? L.transferNoneLoaded : L.transferDone),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (saved.isNotEmpty) ...[
              Text(
                L.transferLoaded(saved.length),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              for (final item in saved)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('• ${_planItemTitle(item)}'),
                ),
            ],
            if (problems.isNotEmpty) ...[
              if (saved.isNotEmpty) const SizedBox(height: 12),
              Text(
                L.transferNotLoaded(problems.length),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              for (final problem in problems)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('• $problem'),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(L.ok)),
      ],
    ),
  );
}

Future<void> _pickAndImport({required bool multiple}) async {
  if (_bookImportActive) {
    say(L.transferBusy);
    return;
  }
  List<PlatformFile> files;
  try {
    if (multiple) {
      files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['epub'],
      );
    } else {
      final file = await FilePicker.pickFile();
      files = file == null ? const [] : [file];
    }
  } catch (_) {
    say(L.transferPickerFailed);
    return;
  }
  if (files.isEmpty) {
    return;
  }
  await importEpubFiles(files);
}

Future<void> importSingleEpub() => _pickAndImport(multiple: false);
Future<void> importEpubBatch() => _pickAndImport(multiple: true);

Future<void> importEpubFiles(List<PlatformFile> files) async {
  await afterUnlock();
  if (_bookImportActive || files.isEmpty) {
    return;
  }
  _bookImportActive = true;
  bookImporting.value = true;
  try {
    final errors = <String>[];
    final candidates = <EpubCandidate>[];
    for (final file in files) {
      if (!file.name.toLowerCase().endsWith('.epub')) {
        errors.add(L.transferNeedEpub(file.name));
        continue;
      }
      try {
        final bytes = await readPickedFile(
          file,
          maxBytes: maxEpubBytes,
          tooLargeMessage: L.transferFileTooLarge,
        );
        final b = await compute(parseBook, bytes);
        candidates.add(EpubCandidate(file.name, b));
      } on FileTooLargeException catch (e) {
        errors.add('${file.name}: ${e.message}');
      } catch (_) {
        errors.add(L.transferFileUnreadable(file.name));
      }
    }
    final existing = <int, Data>{
      for (final slot in savedBookSlots()) slot: _bookAt(slot)!,
    };
    final eligible = eligibleEpubCandidates(candidates, existing, errors);
    final plan = EpubPlan();
    await afterUnlock();
    if (eligible.isNotEmpty) {
      final proposed = proposeEpubDestinations(eligible, existing);
      var destinations = proposed;
      final needsChoice = eligible.any(
        (candidate) =>
            matchBookSlot(candidate.filename, candidate.book) != null,
      );
      if (needsChoice) {
        await afterUnlock();
        final chosen = await chooseEpubDestinations(eligible, proposed);
        if (chosen == null) {
          say(L.transferCancelled);
          return;
        }
        destinations = chosen;
      }
      final resolved = planEpubImportWithDestinations(
        eligible,
        existing,
        destinations,
      );
      plan.items.addAll(resolved.items);
      plan.skipped.addAll(resolved.skipped);
    }
    final replacements = plan.items.where((item) => item.replaces).toList();
    await afterUnlock();
    if (plan.items.isNotEmpty) {
      if (replacements.isNotEmpty &&
          !await confirmBookReplacements(replacements)) {
        say(L.transferCancelled);
        return;
      }
      await applyEpubPlan(plan);
    }
    final saved = plan.items;
    final problems = [...errors, ...plan.skipped];
    await afterUnlock();
    if (saved.isNotEmpty && problems.isEmpty) {
      if (saved.length == 1) {
        say(L.transferBookLoaded);
        readBook(saved.single.slot);
      } else {
        say(L.transferBooksLoaded(saved.length));
      }
      return;
    }
    if (saved.isEmpty && problems.isEmpty) {
      return;
    }
    await _showBookImportReport(saved, problems);
  } finally {
    _bookImportActive = false;
    bookImporting.value = false;
  }
}

Future<void> deleteBook(int slot) async {
  if (!await confirm(L.transferDeleteConfirm)) {
    return;
  }
  await afterUnlock();
  v.put('book:$slot', null, history: false);
  say(L.transferBookDeleted);
}

void bookTransfer() => page(
  L.transferTitle,
  () => list([
    Text(L.transferIntro),
    const SizedBox(height: 8),
    Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ValueListenableBuilder<bool>(
          valueListenable: bookImporting,
          builder: (context, busy, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                onPressed: busy ? null : importSingleEpub,
                icon: const Icon(Icons.file_open_outlined),
                label: StateSwitch(
                  alignment: Alignment.center,
                  child: Text(
                    busy ? L.transferImporting : L.transferImportOne,
                    key: ValueKey(busy),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: busy ? null : importEpubBatch,
                icon: const Icon(Icons.library_add_outlined),
                label: Text(L.transferImportMany),
              ),
            ],
          ),
        ),
      ),
    ),
    head(L.transferHowHead),
    Text(L.transferStep1),
    Text(L.transferStep2),
    Text(L.transferStep3),
    Text(L.transferStep4),
    Text(L.transferNote),
    head(L.transferBuyHead),
    tile(
      L.transferLitresCatalog,
      () => link(litresUrl),
      sub: L.transferLitresCatalogSub,
      icon: Icons.open_in_new,
    ),
    tile(
      L.transferLitresSearch,
      () => link(litresSearchUrl('Взрослые дети алкоголиков')),
      sub: L.transferLitresSearchSub,
      icon: Icons.open_in_new,
    ),
  ]),
);
