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
part 'settings.dart';
part 'wipe.dart';
part 'journey.dart';
part 'style.dart';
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
part 'book_transfer.dart';
part 'shortcuts.dart';
part 'search.dart';
part 'welcome.dart';
part 'host_mode.dart';
part 'evening.dart';
part 'biometrics.dart';
part 'meeting_schedule.dart';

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
          label: 'Отменить',
          onPressed: () => v.put(id, before),
        ),
      ),
    );
}

String booksNotOpened(int n) => n == 1
    ? 'Одна книга не открылась и скрыта из библиотеки. Остальные записи на месте — её можно добавить заново.'
    : 'Не открылось книг: $n. Они скрыты из библиотеки, остальные записи на месте — книги можно добавить заново.';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await v.init();
    try {
      await importPersonalBooks();
    } catch (_) {
      debugPrint('Personal import postponed');
    }
    runApp(const App());
  } catch (_) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              'Хранилище не открыто. Проверьте системную связку ключей. Данные не перезаписаны.',
            ),
          ),
        ),
      ),
    );
  }
}

const appVersion = '2.1.0';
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
Widget head(String s) => Padding(
  padding: const EdgeInsets.fromLTRB(6, 10, 4, 5),
  child: Text(
    s,
    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
  ),
);
Widget tile(
  String title,
  VoidCallback tap, {
  String? sub,
  IconData icon = Icons.chevron_right,
  bool enabled = true,
}) => Card(
  child: ListTile(
    enabled: enabled,
    title: Text(title),
    subtitle: sub == null ? null : Text(sub),
    trailing: Icon(icon),
    onTap: enabled ? tap : null,
  ),
);
Widget list(List<Widget> items) => Align(
  alignment: Alignment.topCenter,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 840),
    child: ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 70),
      children: items,
    ),
  ),
);
Future<T?> page<T>(
  String title,
  Widget Function() body, {
  String? annotations,
}) => nav.currentState!.push<T>(
  MaterialPageRoute(
    builder: (c) => Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (annotations != null)
            IconButton(
              tooltip: 'Закладки и заметки',
              onPressed: () => openAnnotations(annotations),
              icon: const Icon(Icons.bookmarks_outlined),
            ),
        ],
      ),
      body: ListenableBuilder(listenable: v, builder: (_, _) => body()),
    ),
  ),
);
Future<String?> ask(
  String title, {
  String initial = '',
  bool secret = false,
}) async {
  var value = initial;
  return showDialog<String>(
    context: nav.currentContext!,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: TextFormField(
        initialValue: value,
        autofocus: true,
        obscureText: secret,
        maxLines: secret ? 1 : 4,
        onChanged: (s) => value = s,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, value.trim()),
          child: const Text('Готово'),
        ),
      ],
    ),
  );
}

Future<bool> confirm(String title) async =>
    await showDialog<bool>(
      context: nav.currentContext!,
      builder: (c) => AlertDialog(
        title: Text(title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Да'),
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
              title: const Text('Ответ по схеме'),
            ),
          for (final (i, f) in fields.indexed)
            if (!answer || i == 0 || guided) ...[
              head(f),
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
                    ? const InputDecoration(
                        hintText: 'Одно конкретное действие',
                      )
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
                  children: [
                    for (final word in (i == 1 ? needs : requests))
                      ActionChip(
                        label: Text(word, maxLines: 3),
                        onPressed: () {
                          final ctrl = controls[f]!;
                          data[f] = ctrl.text = i == 1
                              ? {
                                  ...ctrl.text
                                      .split(',')
                                      .map((x) => x.trim())
                                      .where((x) => x.isNotEmpty),
                                  word,
                                }.join(', ')
                              : [
                                  if (ctrl.text.isNotEmpty) ctrl.text,
                                  word,
                                ].join(' ');
                          change();
                        },
                      ),
                  ],
                ),
              if (f == 'Мои чувства')
                Wrap(
                  spacing: 6,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.donut_large, size: 17),
                      label: const Text('Все чувства'),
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
                    for (final x in feelings.take(8))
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
              title: Text(meeting ? 'Теги' : 'Метки ситуации'),
              subtitle: Text(
                (data['_topics'] as List?)?.join(' • ') ??
                    (meeting
                        ? 'Необязательно • для поиска в блокноте'
                        : 'Необязательно • для личного обзора'),
              ),
              children: [
                Wrap(
                  spacing: 6,
                  children: [
                    for (final tag in <String>{
                      ...(meeting ? meetingTagOptions : topicOptions),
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
                      label: Text(meeting ? 'Свой тег' : 'Своя метка'),
                      onPressed: () async {
                        final tag = await ask('Короткая метка');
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
            head('Моя формулировка'),
            ListenableBuilder(
              listenable: Listenable.merge(controls.values.toList()),
              builder: (_, _) => SelectableText(
                requestText(data).isEmpty
                    ? 'Выберите слова или напишите свои.'
                    : requestText(data),
              ),
            ),
            const Text(
              'Текст остаётся в журнале. Автоматической отправки нет.',
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              commit();
              Navigator.pop(c);
            },
            child: const Text('Сохранить и закрыть'),
          ),
          if (extra != null) ...extra(),
          if (past != null && v.ids('$past:').any((k) => k != id)) ...[
            head('Дополнить прошлую запись'),
            for (final old in v.ids('$past:'))
              if (old != id)
                tile(
                  stamp(v.rows[old]['t']),
                  () {
                    commit();
                    edit(old, title, fields, tips: tips, focusFirst: true);
                  },
                  sub: preview(old),
                  icon: Icons.edit_outlined,
                ),
          ],
          if (v.rows[id] != null)
            TextButton(
              onPressed: () => page(
                'История',
                () => list([
                  for (final r in v.rows[id]['h'])
                    if (r['v'] is Map)
                      tile(
                        stamp(r['t']),
                        () async {
                          if (await confirm('Вернуть эту версию?')) {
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
              ),
              child: const Text('История версий'),
            ),
          if (v.get(id) != null)
            TextButton(
              onPressed: () async {
                if (await confirm(
                  'Убрать запись из списка? История сохранится.',
                )) {
                  dirty = false;
                  timer?.cancel();
                  v.put(id, null);
                  nav.currentState!.pop();
                }
              },
              child: const Text('Убрать из списка'),
            ),
        ]),
      ),
    ),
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
    meetingTimer.init();
    listenShortcuts(() => locked);
    if (!locked && needsWelcome()) {
      WidgetsBinding.instance.addPostFrameCallback((_) => showWelcome());
    }
    if (!locked) {
      unawaited(refreshFeed());
    }
    if (locked) {
      WidgetsBinding.instance.addPostFrameCallback((_) => maybeBiometric());
    }
  }

  @override
  void dispose() {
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
  void didChangeAppLifecycleState(AppLifecycleState state) {
    meetingTimer.handleLifecycle(state);
    if (state == AppLifecycleState.resumed && !locked) {
      setState(() {});
      unawaited(refreshFeed());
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
      say('Не удалось подтвердить. Введите пароль.');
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
    final p = await ask('Пароль приложения', secret: true);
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
      say('Неверный пароль');
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: v,
    builder: (_, _) => MaterialApp(
      navigatorKey: nav,
      scaffoldMessengerKey: msg,
      debugShowCheckedModeBanner: false,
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
              const Material(
                color: Colors.amber,
                child: SafeArea(
                  child: Text(
                    'Ошибка записи на диск. Не закрывайте приложение.',
                  ),
                ),
              ),
            if (v.unreadableBooks.isNotEmpty)
              Material(
                color: Colors.amber,
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                          child: Text(
                            booksNotOpened(v.unreadableBooks.length),
                            style: const TextStyle(color: Colors.black87),
                          ),
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.black87,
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
                    tooltip: 'Тихая пауза',
                    onPressed: locked ? null : quiet,
                    icon: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset('assets/opora.png'),
                    ),
                  )
                : null,
            title: Text(
              ['Моя опора', 'Библиотека', 'Шаги', 'Группы', 'Практики'][index],
            ),
            actions: locked
                ? []
                : [
                    if (index == 3)
                      IconButton(
                        tooltip: 'Личный блокнот',
                        onPressed: meetingNotes,
                        icon: const Icon(Icons.edit_note_rounded),
                      ),
                    IconButton(
                      tooltip: 'Поиск',
                      onPressed: globalSearch,
                      icon: const Icon(Icons.search),
                    ),
                    if (v.get('_lock') != null)
                      IconButton(
                        tooltip: 'Заблокировать',
                        onPressed: lock,
                        icon: const Icon(Icons.lock_outline),
                      ),
                    IconButton(
                      tooltip: 'Настройки',
                      onPressed: () =>
                          settings(onWiped: () => setState(() => index = 0)),
                      icon: const Icon(Icons.settings_outlined),
                    ),
                  ],
          ),
          body: locked
              ? list([
                  head('Личное пространство'),
                  FilledButton(
                    onPressed: unlockWithPassword,
                    child: const Text('Открыть'),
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
                        bioBusy
                            ? 'Подтвердите отпечаток…'
                            : 'Открыть по отпечатку',
                      ),
                    ),
                  ],
                  if (v.get('_public') == true)
                    tile(
                      'Группы',
                      () => page('Группы', () => resources(public: true)),
                    ),
                  if (v.get('_quick') == true)
                    tile(
                      'Новая кризисная',
                      () =>
                          edit('cr:${uid()}', 'Кризисная', crisis, tips: hints),
                    ),
                ])
              : [
                  () => home(() => setState(() => index = 2)),
                  library,
                  steps,
                  resources,
                  practice,
                ][index](),
          bottomNavigationBar: locked
              ? null
              : NavigationBar(
                  selectedIndex: index,
                  onDestinationSelected: (i) => setState(() => index = i),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.spa_outlined),
                      label: 'Сегодня',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.menu_book),
                      label: 'Книги',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.route_outlined),
                      label: 'Шаги',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.groups_outlined),
                      label: 'Группы',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.edit_note),
                      label: 'Практики',
                    ),
                  ],
                ),
        ),
      ),
    ),
  );
}
