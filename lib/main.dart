import 'dart:typed_data';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:path_provider/path_provider.dart';
import 'package:archive/archive.dart';
import 'package:xml/xml.dart';
import 'package:html/parser.dart' as web;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart' show SchedulerPhase;
import 'package:flutter/services.dart'
    show
        Clipboard,
        ClipboardData,
        HapticFeedback,
        MethodChannel,
        MissingPluginException,
        PlatformException,
        SystemChrome,
        SystemUiMode,
        SystemUiOverlayStyle;
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:qr_flutter/qr_flutter.dart' as qr;
import 'package:mobile_scanner/mobile_scanner.dart' as scan;
import 'package:cryptography/cryptography.dart' show SecretKey, SecretBox;
import 'package:crypto/crypto.dart' show sha256, Digest;

import 'l10n/app_localizations.dart';
import 'vault.dart';
import 'book.dart';
import 'file_limits.dart';
import 'group_texts.dart';
part 'group_reader.dart';
part 'reader_ui.dart';
part 'work.dart';
part 'weeks.dart';
part 'step_day.dart';
part 'parts.dart';
part 'home_blocks.dart';
part 'week_review.dart';
part 'calm.dart';
part 'practice.dart';
part 'forms.dart';
part 'traits.dart';
part 'reading.dart';
part 'reading_design.dart';
part 'settings.dart';
part 'wipe.dart';
part 'journey.dart';
part 'style.dart';
part 'tokens.dart';
part 'haptics.dart';
part 'navigation.dart';
part 'pressable.dart';
part 'annotations.dart';
part 'emotions.dart';
part 'step_tools.dart';
part 'meeting_tools.dart';
part 'support.dart';
part 'reminders.dart';
part 'insights.dart';
part 'quotes.dart';
part 'notebook.dart';
part 'preambles.dart';
part 'timer.dart';
part 'today.dart';
part 'book_transfer.dart';
part 'shortcuts.dart';
part 'search.dart';
part 'welcome.dart';
part 'host_mode.dart';
part 'evening.dart';
part 'biometrics.dart';
part 'meeting_schedule.dart';
part 'privacy.dart';
part 'backup_reminder.dart';
part 'qr_transfer.dart';
part 'updater.dart';
part 'l10n.dart';
part 'typography.dart';

final v = Vault();
Completer<void>? unlockGate;
Future<void> afterUnlock() async {
  while (unlockGate != null) {
    await unlockGate!.future;
  }
}

final nav = GlobalKey<NavigatorState>();
final msg = GlobalKey<ScaffoldMessengerState>();
void say(String s) => msg.currentState
  ?..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(s)));
void removeWithUndo(String id, String message) {
  final before = v.get(id);
  if (before == null) {
    return;
  }
  v.put(id, null);
  msg.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: L.undo,
          onPressed: () => v.put(id, before),
        ),
      ),
    );
}

String booksNotOpened(int n) => n == 1
    ? 'Одна книга не открылась и скрыта из библиотеки. Остальные записи на месте — её можно добавить заново.'
    : 'Не открылось книг: $n. Они скрыты из библиотеки, остальные записи на месте — книги можно добавить заново.';

/// Opens the encrypted vault and prepares the bundled data. Returns false when
/// the vault could not be opened, so the user can retry instead of restarting.
Future<bool> openVault() async {
  try {
    await v.init();
  } catch (_) {
    return false;
  }
  try {
    migrateBackupPrefs();
  } catch (_) {
    debugPrint('Backup preferences migration postponed');
  }
  try {
    await importPersonalBooks();
  } catch (_) {
    debugPrint('Personal import postponed');
  }
  return true;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (await openVault()) {
    runApp(const App());
  } else {
    runApp(StorageErrorApp(onRetry: openVault));
  }
}

/// Shown when the vault could not be opened at start. Offers a retry so the
/// error screen is not a dead end.
class StorageErrorApp extends StatefulWidget {
  const StorageErrorApp({super.key, required this.onRetry, this.onOpened});

  /// Tries to open the vault again; true means the app can be shown.
  final Future<bool> Function() onRetry;

  /// Called after a successful retry; defaults to starting the real app.
  final VoidCallback? onOpened;

  @override
  State<StorageErrorApp> createState() => _StorageErrorAppState();
}

class _StorageErrorAppState extends State<StorageErrorApp> {
  bool retrying = false;
  bool failed = false;

  Future<void> retry() async {
    if (retrying) {
      return;
    }
    setState(() {
      retrying = true;
      failed = false;
    });
    var ok = false;
    try {
      ok = await widget.onRetry();
    } catch (_) {
      ok = false;
    }
    if (!mounted) {
      return;
    }
    if (ok) {
      (widget.onOpened ?? () => runApp(const App()))();
      return;
    }
    setState(() {
      retrying = false;
      failed = true;
    });
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: effectiveLocale(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: appTheme(Brightness.light),
    darkTheme: appTheme(Brightness.dark),
    home: Builder(
      builder: (context) {
        final theme = Theme.of(context);
        final c = theme.colorScheme;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.asset(
                            'assets/opora.png',
                            width: 72,
                            height: 72,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        L.storageOpenError,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        L.storageOpenRetryHint,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: c.onSurfaceVariant,
                        ),
                      ),
                      StateSwitch(
                        child: !failed
                            ? const SizedBox.shrink()
                            : Container(
                                key: const ValueKey('failed'),
                                margin: const EdgeInsets.only(top: 16),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: c.errorContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  L.storageOpenRetryFailed,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: c.onErrorContainer),
                                ),
                              ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: retrying ? null : retry,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        icon: StateSwitch(
                          alignment: Alignment.center,
                          child: retrying
                              ? const SizedBox(
                                  key: ValueKey('retrying'),
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.refresh),
                        ),
                        label: Text(L.storageRetry),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

const appVersion = '3.3.0';
const green = Color(0xff255948);
const books = [
  'Большая красная книга',
  'Жёлтая тетрадь',
  'Ежедневник',
  'Путеводитель по любящему родителю',
];
const feelings = [
  'Страх',
  'Обида',
  'Беспомощность',
  'Стыд',
  'Пустота',
  'Злость',
  'Тревога',
  'Грусть',
  'Одиночество',
  'Вина',
  'Растерянность',
  'Боль',
  'Усталость',
  'Недоверие',
  'Зависть',
  'Разочарование',
  'Спокойствие',
  'Облегчение',
  'Радость',
  'Нежность',
  'Гордость',
  'Интерес',
  'Надежда',
  'Благодарность',
];
const crisis = [
  'Ситуация',
  'Мои чувства',
  'Мысли',
  'Внутренний Критик',
  'Любящий родитель',
  'Что можно сделать',
];
const hints = [
  'Кратко: что произошло.',
  'Страх, обида, беспомощность, стыд, пустота.',
  'Что именно промелькнуло в голове в этот момент.',
  'Как в этой ситуации проявляется критика к самому себе.',
  'Какая поддержка или ресурс могла бы помочь прямо сейчас.',
  'Конкретный шаг, фраза или мысль для снижения напряжения.',
];
String uid() => DateTime.now().microsecondsSinceEpoch.toString();
String stamp(int n) =>
    DateTime.fromMicrosecondsSinceEpoch(n).toString().substring(0, 16);

/// Section heading: the theme's `titleLarge` with a consistent rhythm (more
/// air above than below, so a heading belongs to the content under it).
Widget head(String s) => Padding(
  padding: const EdgeInsets.fromLTRB(Space.xxs, Space.md, Space.xxs, Space.xs),
  child: Semantics(
    header: true,
    child: Builder(
      builder: (context) =>
          Text(s, style: Theme.of(context).textTheme.titleLarge),
    ),
  ),
);
Widget tile(
  String title,
  VoidCallback tap, {
  String? sub,
  IconData icon = Icons.chevron_right,
  bool enabled = true,
}) => Pressable(
  enabled: enabled,
  child: Card(
    child: ListTile(
      enabled: enabled,
      title: Text(title),
      subtitle: sub == null ? null : Text(sub),
      trailing: Icon(icon),
      onTap: enabled ? withTap(tap) : null,
    ),
  ),
);
Widget list(List<Widget> items) => Align(
  alignment: Alignment.topCenter,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 840),
    child: ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 70),
      children: [
        for (final (i, w) in items.indexed) Entrance(index: i, child: w),
      ],
    ),
  ),
);

/// Pushes a page with a `ListenableBuilder` body. `title` may be a `String`
/// or a `String Function()` for titles that follow the UI language.
Future<T?> page<T>(
  Object title,
  Widget Function() body, {
  String? annotations,
  bool reader = false,
}) => nav.currentState!.push<T>(
  MaterialPageRoute(
    builder: (c) {
      Widget scaffold() => Scaffold(
        appBar: AppBar(
          title: ListenableBuilder(
            listenable: v,
            builder: (_, _) =>
                Text(title is String Function() ? title() : title as String),
          ),
          actions: [
            if (annotations != null)
              IconButton(
                tooltip: L.tooltipBookmarks,
                onPressed: () => openAnnotations(annotations, reader: reader),
                icon: const Icon(Icons.bookmarks_outlined),
              ),
          ],
        ),
        body: ListenableBuilder(listenable: v, builder: (_, _) => body()),
      );
      if (!reader) {
        return scaffold();
      }
      // Sub-pages opened from the book reader follow its page tone.
      return ListenableBuilder(
        listenable: v,
        builder: (c, _) =>
            Theme(data: readerTheme(Theme.of(c)), child: scaffold()),
      );
    },
  ),
);
Future<String?> ask(
  String title, {
  String initial = '',
  bool secret = false,
  bool reader = false,
}) async {
  var value = initial;
  return showDialog<String>(
    context: nav.currentContext!,
    builder: (c) {
      final dialog = AlertDialog(
        title: Text(title),
        content: TextFormField(
          initialValue: value,
          autofocus: true,
          obscureText: secret,
          maxLines: secret ? 1 : 4,
          onChanged: (s) => value = s,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(L.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(c, value.trim()),
            child: Text(L.done),
          ),
        ],
      );
      // Dialogs opened from the book reader follow its page tone.
      return reader
          ? Theme(data: readerTheme(Theme.of(c)), child: dialog)
          : dialog;
    },
  );
}

Future<bool> confirm(String title) async =>
    await showDialog<bool>(
      context: nav.currentContext!,
      builder: (c) => AlertDialog(
        title: Text(title),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(L.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(L.yes),
          ),
        ],
      ),
    ) ??
    false;
final pendingCommits = <void Function()>{};
void flushPending() {
  for (final c in pendingCommits.toList()) {
    c();
  }
}

void edit(
  String id,
  String title,
  List<String> fields, {
  String? intro,
  List<String>? tips,
  Data? seed,
  bool answer = false,
  bool guidedStart = false,
  bool request = false,
  String? past,
  bool focusFirst = false,
  List<Widget> Function()? extra,
  bool reader = false,
}) {
  final data = Map<String, dynamic>.from(v.get(id) ?? seed ?? {});
  final kind = id.split(':').first;
  final meeting = kind == 'meeting';
  final controls = {
    for (final f in fields) f: TextEditingController(text: data[f] ?? ''),
  };
  bool guided = guidedStart || data['guided'] == true;
  if (guidedStart) {
    data['guided'] = true;
  }
  Timer? timer;
  bool dirty = v.get(id) == null && (seed?.isNotEmpty ?? false);
  void commit() {
    timer?.cancel();
    if (dirty) {
      v.put(id, {...data});
      dirty = false;
    }
  }

  pendingCommits.add(commit);

  void change() {
    dirty = true;
    timer?.cancel();
    timer = Timer(const Duration(milliseconds: 600), commit);
  }

  void addWord(String field, bool need, String word) {
    final ctrl = controls[field]!;
    data[field] = ctrl.text = need
        ? {
            ...ctrl.text
                .split(',')
                .map((x) => x.trim())
                .where((x) => x.isNotEmpty),
            word,
          }.join(', ')
        : [if (ctrl.text.isNotEmpty) ctrl.text, word].join(' ');
    change();
  }

  page<void>(
    title,
    () => StatefulBuilder(
      builder: (c, set) => PopScope(
        onPopInvokedWithResult: (ok, _) {
          if (ok) {
            commit();
            pendingCommits.remove(commit);
          }
        },
        child: list([
          if (intro != null)
            SelectableText(
              intro,
              style: const TextStyle(fontSize: 19, height: 1.5),
            ),
          if (answer)
            SwitchListTile(
              value: guided,
              onChanged: (x) => set(() {
                data['guided'] = guided = x;
                change();
              }),
              title: Text(L.stepGuidedAnswer),
            ),
          for (final (i, f) in fields.indexed)
            if (!answer || i == 0 || guided) ...[
              head(fieldLabel(f)),
              if (tips != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(tips[i]),
                ),
              TextField(
                autofocus: i == 0 && focusFirst,
                controller: controls[f],
                minLines: answer && i == 0 ? 5 : 2,
                decoration: request && f == requestFields[2]
                    ? InputDecoration(hintText: L.editOneActionHint)
                    : null,
                maxLines: null,
                onChanged: (x) {
                  data[f] = x;
                  change();
                },
              ),
              if (request && i > 0)
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    for (final word in (i == 1 ? needWords : requestPhrases))
                      if (i == 1)
                        ActionChip(
                          label: Text(word),
                          onPressed: () => addWord(f, true, word),
                        )
                      else
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            shape: const StadiumBorder(),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () => addWord(f, false, word),
                          child: Text(word, textAlign: TextAlign.left),
                        ),
                  ],
                ),
              if (f == 'Мои чувства')
                Wrap(
                  spacing: 6,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.donut_large, size: 17),
                      label: Text(L.editAllFeelings),
                      onPressed: () async {
                        final selected = await openFeelings(pick: true);
                        if (!c.mounted ||
                            selected == null ||
                            selected.isEmpty) {
                          return;
                        }
                        final ctrl = controls[f]!;
                        data[f] = ctrl.text = {
                          ...ctrl.text
                              .split(',')
                              .map((s) => s.trim())
                              .where((s) => s.isNotEmpty),
                          ...selected,
                        }.join(', ');
                        change();
                      },
                    ),
                    for (final x in feelingsUi.take(8))
                      ActionChip(
                        label: Text(x),
                        onPressed: () {
                          final ctrl = controls[f]!;
                          data[f] = ctrl.text = [
                            if (ctrl.text.isNotEmpty) ctrl.text,
                            x,
                          ].join(', ');
                          change();
                        },
                      ),
                  ],
                ),
            ],
          if ([
            'cr',
            'check',
            'critic',
            'evening',
            'request',
            'meeting',
          ].contains(kind))
            ExpansionTile(
              title: Text(meeting ? L.editTags : L.editSituationTags),
              subtitle: Text(
                (data['_topics'] as List?)?.join(' • ') ??
                    (meeting ? L.editTagsSubNotebook : L.editTagsSubReview),
              ),
              children: [
                Wrap(
                  spacing: 6,
                  children: [
                    for (final tag in <String>{
                      ...(meeting ? meetingTagOptionsUi : topicOptionsUi),
                      ...List<String>.from(data['_topics'] ?? []),
                    })
                      FilterChip(
                        label: Text(tag),
                        selected:
                            (data['_topics'] as List?)?.contains(tag) ?? false,
                        onSelected: (on) => set(() {
                          final updated = Set<String>.from(
                            data['_topics'] ?? [],
                          );
                          if (on) {
                            updated.add(tag);
                          } else {
                            updated.remove(tag);
                          }
                          data['_topics'] = updated.toList();
                          change();
                        }),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.add, size: 17),
                      label: Text(meeting ? L.editOwnTag : L.editOwnLabel),
                      onPressed: () async {
                        final tag = await ask(L.editTagPrompt);
                        if (tag == null || tag.isEmpty || !c.mounted) {
                          return;
                        }
                        set(() {
                          data['_topics'] = {
                            ...List<String>.from(data['_topics'] ?? []),
                            tag,
                          }.toList();
                          change();
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          if (request) ...[
            head(L.editMyWording),
            ListenableBuilder(
              listenable: Listenable.merge(controls.values.toList()),
              builder: (_, _) => SelectableText(
                composeRequestText(data).isEmpty
                    ? L.editRequestEmpty
                    : composeRequestText(data),
              ),
            ),
            Text(L.editRequestNote),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              commit();
              Navigator.pop(c);
            },
            child: Text(L.editSaveClose),
          ),
          if (extra != null) ...extra(),
          if (past != null && v.ids('$past:').any((k) => k != id)) ...[
            head(L.editAppendPast),
            for (final old in v.ids('$past:'))
              if (old != id)
                tile(
                  stamp(v.rows[old]['t']),
                  () {
                    commit();
                    edit(
                      old,
                      title,
                      fields,
                      tips: tips,
                      focusFirst: true,
                      reader: reader,
                    );
                  },
                  sub: preview(old),
                  icon: Icons.edit_outlined,
                ),
          ],
          if (v.rows[id] != null)
            TextButton(
              onPressed: () => page(
                L.editHistoryTitle,
                () => list([
                  for (final r in v.rows[id]['h'])
                    if (r['v'] is Map)
                      tile(
                        stamp(r['t']),
                        () async {
                          if (await confirm(L.editRestoreVersion)) {
                            timer?.cancel();
                            dirty = false;
                            v.put(id, r['v']);
                            nav.currentState!.pop();
                            nav.currentState!.pop();
                          }
                        },
                        sub: (r['v'] as Map).values.whereType<String>().join(
                          '\n',
                        ),
                      ),
                ]),
                reader: reader,
              ),
              child: Text(L.editVersionHistory),
            ),
          if (v.get(id) != null)
            TextButton(
              onPressed: () async {
                if (await confirm(L.editRemoveConfirm)) {
                  dirty = false;
                  timer?.cancel();
                  v.put(id, null);
                  nav.currentState!.pop();
                }
              },
              child: Text(L.editRemove),
            ),
        ]),
      ),
    ),
    reader: reader,
  ).whenComplete(commit);
}

class App extends StatefulWidget {
  const App({super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> with WidgetsBindingObserver {
  int index = 0;
  bool locked = v.get('_lock') != null;
  bool bioBusy = false;
  bool bioTried = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // A cold start with a password is locked too: async flows must wait.
    if (locked) {
      unlockGate ??= Completer<void>();
    }
    listenPreview();
    meetingTimer.init();
    listenShortcuts(() => locked);
    if (!locked && needsWelcome()) {
      WidgetsBinding.instance.addPostFrameCallback((_) => showWelcome());
    }
    listenUpdateStatus();
    if (!locked) {
      unawaited(refreshFeed());
      unawaited(autoCheckUpdate());
    }
    if (locked) {
      WidgetsBinding.instance.addPostFrameCallback((_) => maybeBiometric());
    }
  }

  @override
  void dispose() {
    stopPreview();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void lock() {
    unlockGate ??= Completer<void>();
    nav.currentState?.popUntil((r) => r.isFirst);
    msg.currentState?.clearSnackBars();
    bioTried = false;
    bioBusy = false;
    setState(() {
      index = 0;
      locked = true;
    });
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    // Follow a system language change when no manual language is chosen.
    setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    meetingTimer.handleLifecycle(state);
    if (state == AppLifecycleState.resumed && !locked) {
      setState(() {});
      unawaited(refreshFeed());
      unawaited(autoCheckUpdate());
    }
    if (state == AppLifecycleState.resumed && locked) {
      // Coming back to the lock screen: offer the sensor again.
      WidgetsBinding.instance.addPostFrameCallback((_) => maybeBiometric());
    }
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      flushPending();
    }
    if (state == AppLifecycleState.paused && v.get('_lock') != null) {
      lock();
    }
  }

  /// Asks the sensor once per lock, only while the lock screen is visible.
  /// Later attempts happen when the person taps the fingerprint button.
  Future<void> maybeBiometric() async {
    if (!mounted || !locked || bioTried || bioBusy || !biometricEnabled()) {
      return;
    }
    bioTried = true;
    await runBiometric(announce: false);
  }

  Future<void> runBiometric({bool announce = true}) async {
    if (!mounted || !locked || bioBusy) {
      return;
    }
    setState(() => bioBusy = true);
    final outcome = await biometricUnlock();
    if (!mounted) {
      return;
    }
    setState(() => bioBusy = false);
    if (outcome == BiometricOutcome.success) {
      if (locked) {
        unlock();
      }
    } else if (outcome == BiometricOutcome.error && announce) {
      say(L.biometricFailedPassword);
    }
  }

  /// Opens the app after either the password or a biometric confirmation.
  void unlock() {
    bioTried = false;
    bioBusy = false;
    setState(() {
      locked = false;
      index = 0;
    });
    unawaited(refreshFeed());
    final gate = unlockGate;
    unlockGate = null;
    gate?.complete();
  }

  Future<void> unlockWithPassword() async {
    final p = await ask(L.lockPasswordPrompt, secret: true);
    if (!mounted) {
      return;
    }
    final l = v.get('_lock');
    if (p != null && l is Map && await password(p, l['salt']) == l['hash']) {
      if (!mounted) {
        return;
      }
      unlock();
    } else if (p != null) {
      say(L.wrongPassword);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: v,
    builder: (_, _) => MaterialApp(
      navigatorKey: nav,
      scaffoldMessengerKey: msg,
      debugShowCheckedModeBanner: false,
      locale: effectiveLocale(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      themeAnimationDuration: transition,
      themeMode: switch (v.get('_theme')) {
        'Светлая' => ThemeMode.light,
        'Тёмная' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      builder: (c, child) => ListenableBuilder(
        listenable: v,
        builder: (_, _) => Column(
          children: [
            if (v.failed)
              Material(
                color: Theme.of(c).colorScheme.errorContainer,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Theme.of(c).colorScheme.onErrorContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            L.diskWriteError,
                            style: TextStyle(
                              color: Theme.of(c).colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: v.save,
                          style: TextButton.styleFrom(
                            foregroundColor: Theme.of(c)
                                .colorScheme
                                .onErrorContainer,
                            minimumSize: const Size(48, 48),
                          ),
                          child: Text(L.storageRetry),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (v.unreadableBooks.isNotEmpty)
              Material(
                color: Theme.of(c).colorScheme.errorContainer,
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                          child: Text(
                            booksNotOpened(v.unreadableBooks.length),
                            style: TextStyle(
                              color: Theme.of(c).colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: Theme.of(c)
                              .colorScheme
                              .onErrorContainer,
                        ),
                        onPressed: v.dismissUnreadableBooks,
                        child: const Text('Понятно'),
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: MediaQuery(
                data: MediaQuery.of(c).copyWith(
                  textScaler: TextScaler.linear(
                    MediaQuery.textScalerOf(c).scale(1) *
                        (int.tryParse(
                              (v.get('_scale') ?? '100%').toString().replaceAll(
                                '%',
                                '',
                              ),
                            ) ??
                            100) /
                        100,
                  ),
                  disableAnimations:
                      !motion || MediaQuery.disableAnimationsOf(c),
                ),
                child: Stack(
                  children: [
                    child!,
                    const Positioned.fill(child: TimerBubbleLayer()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      home: ListenableBuilder(
        listenable: v,
        builder: (_, _) => Scaffold(
          appBar: AppBar(
            leading: index == 0
                ? IconButton(
                    tooltip: L.tooltipQuiet,
                    onPressed: locked ? null : quiet,
                    icon: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset('assets/opora.png'),
                    ),
                  )
                : null,
            title: Text(
              [
                L.titleHome,
                L.titleLibrary,
                L.titleSteps,
                L.titleGroups,
                L.titlePractices,
              ][index],
            ),
            actions: locked
                ? []
                : [
                    if (index == 3)
                      IconButton(
                        tooltip: L.tooltipNotebook,
                        onPressed: meetingNotes,
                        icon: const Icon(Icons.edit_note_rounded),
                      ),
                    IconButton(
                      tooltip: L.tooltipSearch,
                      onPressed: globalSearch,
                      icon: const Icon(Icons.search),
                    ),
                    if (v.get('_lock') != null)
                      IconButton(
                        tooltip: L.tooltipLock,
                        onPressed: lock,
                        icon: const Icon(Icons.lock_outline),
                      ),
                    IconButton(
                      tooltip: L.tooltipSettings,
                      onPressed: () =>
                          settings(onWiped: () => setState(() => index = 0)),
                      icon: const Icon(Icons.settings_outlined),
                    ),
                  ],
          ),
          body: locked
              ? list([
                  head(L.lockSpaceTitle),
                  FilledButton(
                    onPressed: unlockWithPassword,
                    child: Text(L.lockUnlock),
                  ),
                  if (biometricEnabled()) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      key: const ValueKey('biometric-unlock'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      onPressed: bioBusy ? null : () => runBiometric(),
                      icon: const Icon(Icons.fingerprint),
                      label: Text(
                        bioBusy ? L.biometricConfirming : L.biometricOpen,
                      ),
                    ),
                  ],
                  if (v.get('_public') == true)
                    tile(
                      L.titleGroups,
                      () => page(L.titleGroups, () => resources(public: true)),
                    ),
                  if (v.get('_quick') == true)
                    tile(
                      L.lockCrisisTile,
                      () => edit(
                        'cr:${uid()}',
                        L.crisisTitle,
                        crisis,
                        tips: crisisHints,
                      ),
                    ),
                ])
              : TabFade(
                  index: index,
                  child: [
                    () => home(() => setState(() => index = 2)),
                    library,
                    steps,
                    resources,
                    practice,
                  ][index](),
                ),
          bottomNavigationBar: locked
              ? null
              : appNavigationBar(
                  index: index,
                  onSelect: (i) => setState(() => index = i),
                ),
        ),
      ),
    ),
  );
}
