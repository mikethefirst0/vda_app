part of 'main.dart';

// Host mode: a guided checklist for the meeting host. The seven stages follow
// the official meeting format (`sample-meeting-format` in lib/group_texts.dart);
// each stage opens the right text or tool in one tap.
// Design notes: docs/design/host-mode.md.

/// One extra tool of a host stage. [id] is stable: it drives the localized
/// label ([hostActionLabel]) and the public-mode filter.
class HostAction {
  const HostAction(this.id, this.icon, this.open);

  final String id;
  final IconData icon;

  /// Opener that receives the public-mode flag (public keeps only built-in
  /// texts and the timer).
  final void Function(bool) open;

  String get label => hostActionLabel(id);
}

/// Action id of the personal notebook: hidden in public (locked) mode.
const hostActionNotebook = 'notebook';

String hostActionLabel(String id) => switch (id) {
  'serenity' => L.acaSerenityTitle,
  'problem' => L.acaProblemTitle,
  'traits' => L.kitTraits,
  'solution' => L.acaSolutionTitle,
  'steps' => L.kitTwelveSteps,
  'timer' => L.groupsTimer,
  hostActionNotebook => L.groupsNotebook,
  'traditions' => L.grTraditions,
  'promises' => L.grPromises,
  _ => L.hostClosingPrayer,
};

class HostStage {
  const HostStage(this.id, this.formatLine, this.actions);

  /// Stable stage id; the title and hint follow the UI language.
  final String id;

  /// Index of the first item of this stage in the official meeting format
  /// (`sample-meeting-format` in lib/group_texts.dart).
  final int formatLine;

  /// Extra tools of the stage.
  final List<HostAction> actions;

  String get title => hostStageTitle(id);
  String get hint => hostStageHint(id);
}

String hostStageTitle(String id) => switch (id) {
  'open' => L.hostStageOpenTitle,
  'readings' => L.hostStageReadingsTitle,
  'rules' => L.hostStageRulesTitle,
  'sharing' => L.hostStageSharingTitle,
  'tradition' => L.hostStageTraditionTitle,
  'announcements' => L.hostStageAnnouncementsTitle,
  _ => L.hostStageClosingTitle,
};

String hostStageHint(String id) => switch (id) {
  'open' => L.hostStageOpenHint,
  'readings' => L.hostStageReadingsHint,
  'rules' => L.hostStageRulesHint,
  'sharing' => L.hostStageSharingHint,
  'tradition' => L.hostStageTraditionHint,
  'announcements' => L.hostStageAnnouncementsHint,
  _ => L.hostStageClosingHint,
};

final hostStages = <HostStage>[
  HostStage('open', 0, [
    HostAction(
      'serenity',
      Icons.self_improvement,
      (p) => openGroup('aca-serenity-prayer', public: p),
    ),
  ]),
  HostStage('readings', 4, [
    HostAction(
      'problem',
      Icons.menu_book_outlined,
      (p) => openGroup('the_problem', public: p),
    ),
    HostAction('traits', Icons.menu_book_outlined, (p) => traitHub(public: p)),
    HostAction(
      'solution',
      Icons.menu_book_outlined,
      (p) => openGroup('the_solution', public: p),
    ),
    HostAction(
      'steps',
      Icons.menu_book_outlined,
      (p) => openGroup('12steps', public: p),
    ),
  ]),
  HostStage('rules', 5, []),
  HostStage('sharing', 11, [
    HostAction('timer', Icons.timer_outlined, (_) => openTimer()),
    HostAction(
      hostActionNotebook,
      Icons.edit_note_rounded,
      (p) => p ? null : meetingNotes(),
    ),
  ]),
  HostStage('tradition', 15, [
    HostAction(
      'traditions',
      Icons.menu_book_outlined,
      (p) => openGroup('12traditions', public: p),
    ),
  ]),
  HostStage('announcements', 17, []),
  HostStage('closing', 22, [
    HostAction(
      'promises',
      Icons.menu_book_outlined,
      (p) => openGroup('promises', public: p),
    ),
    HostAction(
      'closing',
      Icons.self_improvement,
      (p) => openGroup('aca-serenity-prayer', public: p),
    ),
  ]),
];

/// Which preamble the host reads: the official meeting format, the built-in
/// speaker preamble, or a custom preamble (`preamble:<uid>`).
const hostOfficial = 'official', hostSpeaker = 'speaker';

/// Preamble choices in host mode. Public (locked) mode keeps only built-in
/// texts, so custom preambles never show there.
List<String> hostChoices({bool public = false}) => [
  hostOfficial,
  hostSpeaker,
  if (!public) ...[
    ...preambleIds(speaker: true),
    ...preambleIds(speaker: false),
  ],
];

String hostChoiceLabel(String choice) => switch (choice) {
  hostOfficial => L.hostPreambleOfficial,
  hostSpeaker => L.hostPreambleSpeaker,
  _ => '${((v.get(choice) as Map?)?['title'] ?? L.hostPreambleCustom)}',
};

/// The saved choice (`_host_preamble`), falling back to the official format
/// when it is missing or not available in the current mode.
String hostChoice({bool public = false}) {
  final saved = v.get('_host_preamble');
  return saved is String && hostChoices(public: public).contains(saved)
      ? saved
      : hostOfficial;
}

void openHostText(String choice, int formatLine, {bool public = false}) {
  if (choice == hostOfficial) {
    openGroup('sample-meeting-format', start: formatLine, public: public);
  } else if (choice == hostSpeaker) {
    openSpeakerPreamble(public: public);
  } else {
    openPreamble(choice.substring('preamble:'.length));
  }
}

/// Sharing-time presets offered in host mode. Applying one resets the shared
/// timer (it also remembers the duration as `_timer`), unless a countdown is
/// already running — the same rule as on the timer page.
const hostSharePresets = [120, 180, 240, 300];

bool applyHostSharePreset(int seconds) {
  if (meetingTimer.running) {
    return false;
  }
  meetingTimer.reset(seconds);
  return true;
}

/// How long a saved host-mode checklist stays valid. An old meeting must not
/// leak into the next one, so `_host` expires after six hours.
const hostProgressTtl = Duration(hours: 6);

/// Saved checklist state: stages marked done and the highlighted stage.
class HostProgress {
  const HostProgress(this.done, this.current);

  final Set<int> done;
  final int current;
}

/// Reads the checklist saved in the device-only `_host` record. Returns null
/// when nothing was saved, the record is corrupted, or it is older than
/// [hostProgressTtl]. Unknown stage indices are dropped and `current` is
/// clamped, so a damaged record never breaks the screen.
HostProgress? loadHostProgress([DateTime? now]) {
  final raw = v.get('_host');
  if (raw is! Map) {
    return null;
  }
  final ts = raw['ts'];
  final current = raw['current'];
  final done = raw['done'];
  if (ts is! int || current is! int || done is! List) {
    return null;
  }
  final elapsed = (now ?? DateTime.now()).millisecondsSinceEpoch - ts;
  if (elapsed < 0 || elapsed > hostProgressTtl.inMilliseconds) {
    return null;
  }
  final marks = <int>{
    for (final i in done)
      if (i is int && i >= 0 && i < hostStages.length) i,
  };
  return HostProgress(marks, current.clamp(0, hostStages.length - 1));
}

/// Saves the checklist to the device-only `_host` record (`_` keeps it out of
/// export, backup and LAN sync). `ts` is refreshed on every change.
void saveHostProgress(Set<int> done, int current, [DateTime? now]) {
  pref('_host', {
    'ts': (now ?? DateTime.now()).millisecondsSinceEpoch,
    'done': done.toList()..sort(),
    'current': current.clamp(0, hostStages.length - 1),
  });
}

void clearHostProgress() => pref('_host', null);

/// Vault prefix for per-group meeting templates. No leading underscore, so
/// templates are encrypted and travel with backups and exports like preambles.
const hostTemplatePrefix = 'hostTemplate:';

/// Sharing time used by a template when its saved value is unknown or the
/// current timer duration is not one of [hostSharePresets].
const hostShareFallback = 180;

/// A saved per-group preset for host mode: which preamble the host reads and
/// how long each person may share.
class HostTemplate {
  const HostTemplate(this.id, this.name, this.preamble, this.share);

  final String id, name, preamble;
  final int share;
}

/// Saved templates sorted by name. Damaged records are skipped, an unknown or
/// deleted preamble falls back to the official format, and a sharing time
/// outside [hostSharePresets] falls back to [hostShareFallback].
List<HostTemplate> hostTemplates() {
  final choices = hostChoices();
  final result = <HostTemplate>[];
  for (final id in v.ids(hostTemplatePrefix)) {
    final raw = v.get(id);
    if (raw is! Map) {
      continue;
    }
    final name = '${raw['name'] ?? ''}'.trim();
    if (name.isEmpty) {
      continue;
    }
    final preamble = raw['preamble'];
    final share = raw['share'];
    result.add(
      HostTemplate(
        id,
        name,
        preamble is String && choices.contains(preamble)
            ? preamble
            : hostOfficial,
        share is int && hostSharePresets.contains(share)
            ? share
            : hostShareFallback,
      ),
    );
  }
  result.sort((a, b) {
    final c = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    return c != 0 ? c : a.id.compareTo(b.id);
  });
  return result;
}

/// Saves a new template (or updates the one with [id]) and returns its key.
/// The name is trimmed and must not be empty; the preamble and sharing time are
/// normalized the same way [hostTemplates] reads them.
String saveHostTemplate({
  String? id,
  required String name,
  required String preamble,
  required int share,
}) {
  final clean = name.trim();
  if (clean.isEmpty) {
    throw ArgumentError.value(name, 'name', 'Template name must not be empty');
  }
  final choices = hostChoices();
  // Random ids avoid collisions when two templates are created in the same
  // clock tick (`uid()` is time-based).
  final key = id ?? '$hostTemplatePrefix${randomKey()}';
  pref(key, {
    'name': clean,
    'preamble': choices.contains(preamble) ? preamble : hostOfficial,
    'share': hostSharePresets.contains(share) ? share : hostShareFallback,
  });
  return key;
}

/// Removes a template and forgets it as the selected one. Keys outside the
/// template prefix are never touched.
void deleteHostTemplate(String id) {
  if (!id.startsWith(hostTemplatePrefix)) {
    return;
  }
  pref(id, null);
  if (v.get('_host_template') == id) {
    pref('_host_template', null);
  }
}

/// The template last applied in host mode (`_host_template`), if it still
/// exists. Device-only, like the checklist progress.
HostTemplate? selectedHostTemplate() {
  final saved = v.get('_host_template');
  for (final t in hostTemplates()) {
    if (t.id == saved) {
      return t;
    }
  }
  return null;
}

Future<HostTemplate?> hostTemplatesPage() => page<HostTemplate>(
  L.hostTemplatesTitle,
  () => Builder(
    builder: (context) {
      final theme = Theme.of(context);
      final templates = hostTemplates();
      return list([
        Text(L.hostTemplatesIntro, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => editHostTemplate(),
          icon: const Icon(Icons.add),
          label: Text(L.hostTemplateNew),
        ),
        const SizedBox(height: 8),
        if (templates.isEmpty)
          emptyState(Icons.event_note_outlined, L.hostTemplatesEmpty),
        for (final t in templates)
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    leading: const Icon(Icons.groups_outlined),
                    title: Text(t.name),
                    subtitle: Text(
                      '${hostChoiceLabel(t.preamble)} • ${durationLabel(t.share)}',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: () => Navigator.pop(context, t),
                          icon: const Icon(Icons.check, size: 18),
                          label: Text(L.hostTemplateApply),
                        ),
                        TextButton.icon(
                          onPressed: () => editHostTemplate(t),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: Text(L.editAction),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            if (await confirm(
                              L.hostTemplateDeleteConfirm(t.name),
                            )) {
                              deleteHostTemplate(t.id);
                            }
                          },
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: Text(L.deleteAction),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 10),
        Text(L.hostTemplatesNote, style: theme.textTheme.bodySmall),
      ]);
    },
  ),
);

Future<void> editHostTemplate([HostTemplate? template]) => page<void>(
  template == null ? L.hostTemplateNew : L.hostTemplateEdit,
  () => _HostTemplateEditor(template: template),
);

class _HostTemplateEditor extends StatefulWidget {
  const _HostTemplateEditor({this.template});

  final HostTemplate? template;

  @override
  State<_HostTemplateEditor> createState() => _HostTemplateEditorState();
}

class _HostTemplateEditorState extends State<_HostTemplateEditor> {
  late final nameCtrl = TextEditingController(
    text: widget.template?.name ?? '',
  );
  late String preamble = widget.template?.preamble ?? hostChoice();
  late int share =
      widget.template?.share ??
      (hostSharePresets.contains(meetingTimer.total)
          ? meetingTimer.total
          : hostShareFallback);
  String? error;

  @override
  void dispose() {
    nameCtrl.dispose();
    super.dispose();
  }

  void finish() {
    final name = nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => error = L.hostTemplateNameRequired);
      return;
    }
    saveHostTemplate(
      id: widget.template?.id,
      name: name,
      preamble: preamble,
      share: share,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return list([
      TextField(
        controller: nameCtrl,
        autofocus: widget.template == null,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: L.hostTemplateNameLabel,
          hintText: L.hostTemplateNameHint,
          errorText: error,
        ),
        onChanged: (_) {
          if (error != null) {
            setState(() => error = null);
          }
        },
      ),
      const SizedBox(height: 16),
      Text(L.preFallback, style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final c in hostChoices())
            ChoiceChip(
              label: Text(hostChoiceLabel(c)),
              selected: preamble == c,
              onSelected: (_) => setState(() => preamble = c),
            ),
        ],
      ),
      const SizedBox(height: 16),
      Text(L.hostShareTimeTitle, style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final n in hostSharePresets)
            ChoiceChip(
              label: Text(durationLabel(n)),
              selected: share == n,
              onSelected: (_) => setState(() => share = n),
            ),
        ],
      ),
      const SizedBox(height: 8),
      Text(L.hostTemplateEditorNote, style: theme.textTheme.bodySmall),
      const SizedBox(height: 14),
      FilledButton.icon(
        onPressed: finish,
        icon: const Icon(Icons.check),
        label: Text(L.save),
      ),
    ]);
  }
}

void hostMode({bool public = false}) =>
    page(L.hostModeTitle, () => HostMode(public: public));

class HostMode extends StatefulWidget {
  const HostMode({super.key, this.public = false});
  final bool public;
  @override
  State<HostMode> createState() => _HostModeState();
}

class _HostModeState extends State<HostMode> {
  // In the regular (unlocked) mode the marks survive leaving the screen, app
  // locks and restarts for six hours (`_host`). Public mode keeps them in
  // memory only and never reads or writes the private record.
  final done = <int>{};
  int current = 0;
  late String choice = hostChoice(public: widget.public);

  // The last template applied in the regular mode (`_host_template`). Public
  // mode never shows or reads group templates.
  HostTemplate? template;

  @override
  void initState() {
    super.initState();
    if (!widget.public) {
      final saved = loadHostProgress();
      if (saved != null) {
        done.addAll(saved.done);
        current = saved.current;
      }
      template = selectedHostTemplate();
    }
  }

  Future<void> openTemplates() async {
    final picked = await hostTemplatesPage();
    if (!mounted) {
      return;
    }
    if (picked != null) {
      applyTemplate(picked);
    } else {
      // The template could have been edited or removed on that page.
      setState(() => template = selectedHostTemplate());
    }
  }

  /// Applies a template: switches the preamble and sets the sharing time. A
  /// countdown that is already running is never reset (same rule as chips).
  void applyTemplate(HostTemplate t) {
    final available = hostChoices(public: widget.public);
    final next = available.contains(t.preamble) ? t.preamble : hostOfficial;
    final timed = applyHostSharePreset(t.share);
    setState(() {
      choice = next;
      template = t;
    });
    if (!widget.public) {
      pref('_host_preamble', next);
      pref('_host_template', t.id);
    }
    say(
      timed
          ? L.hostTemplateApplied(t.name)
          : L.hostTemplateAppliedRunning(t.name),
    );
  }

  void persist() {
    if (!widget.public) {
      saveHostProgress(done, current);
    }
  }

  void choose(String value) {
    setState(() => choice = value);
    if (!widget.public) {
      pref('_host_preamble', value);
    }
  }

  void toggleDone(int i) {
    setState(() {
      if (!done.remove(i)) {
        done.add(i);
        current = (i + 1).clamp(0, hostStages.length - 1);
      }
    });
    persist();
  }

  void selectCurrent(int i) {
    setState(() => current = i);
    persist();
  }

  void resetProgress() {
    setState(() {
      done.clear();
      current = 0;
    });
    if (!widget.public) {
      clearHostProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final allDone = done.length == hostStages.length;
    return list([
      Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      L.hostPreambleCardTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (!widget.public)
                    IconButton(
                      tooltip: template == null
                          ? L.hostTemplatesTitle
                          : L.hostTemplateTooltip(template!.name),
                      onPressed: openTemplates,
                      icon: const Icon(Icons.groups_outlined),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in hostChoices(public: widget.public))
                    ChoiceChip(
                      label: Text(hostChoiceLabel(c)),
                      selected: choice == c,
                      onSelected: (_) => choose(c),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                choice == hostOfficial
                    ? L.hostOfficialHint
                    : L.hostPreambleHint,
                style: theme.textTheme.bodySmall,
              ),
              const Divider(height: 28),
              ListenableBuilder(
                listenable: meetingTimer,
                builder: (context, _) {
                  final t = meetingTimer;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        L.hostShareTimeTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final n in hostSharePresets)
                            ChoiceChip(
                              label: Text(durationLabel(n)),
                              selected: n == t.total,
                              onSelected: t.running
                                  ? null
                                  : (_) => applyHostSharePreset(n),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t.running
                            ? L.hostTimerRunningNote
                            : L.hostTimerStartNote,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(6, 14, 0, 0),
        child: Row(
          children: [
            Expanded(
              child: Text(
                L.hostProgress(done.length, hostStages.length),
                style: theme.textTheme.titleSmall,
              ),
            ),
            TextButton(
              onPressed: done.isEmpty ? null : resetProgress,
              child: Text(L.hostResetMarks),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(left: 6),
        child: Text(
          widget.public ? L.hostMarksPublicNote : L.hostMarksSavedNote,
          style: theme.textTheme.bodySmall,
        ),
      ),
      const SizedBox(height: 8),
      for (final (i, s) in hostStages.indexed)
        Card(
          color: i == current ? scheme.secondaryContainer : null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 8, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  leading: IconButton(
                    tooltip: done.contains(i)
                        ? L.hostMarkUndone
                        : L.hostMarkDone,
                    onPressed: () => toggleDone(i),
                    icon: Icon(
                      done.contains(i)
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: done.contains(i) ? scheme.primary : null,
                    ),
                  ),
                  title: Text('${i + 1}. ${s.title}'),
                  subtitle: Text(s.hint),
                  onTap: () => selectCurrent(i),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () => openHostText(
                          choice,
                          s.formatLine,
                          public: widget.public,
                        ),
                        icon: const Icon(
                          Icons.record_voice_over_outlined,
                          size: 18,
                        ),
                        label: Text(
                          choice == hostOfficial
                              ? L.hostHostText
                              : L.preFallback,
                        ),
                      ),
                      for (final a in s.actions)
                        if (!(widget.public && a.id == hostActionNotebook))
                          OutlinedButton.icon(
                            onPressed: () => a.open(widget.public),
                            icon: Icon(a.icon, size: 18),
                            label: Text(a.label),
                          ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      if (allDone)
        Card(
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(L.hostAllDone, textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text(L.hostAllDoneNote, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
    ]);
  }
}
