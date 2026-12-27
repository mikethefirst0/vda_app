part of 'main.dart';

const supportFields = [
  'Как я замечаю, что мне трудно',
  'Что помогает мне вернуться в настоящее',
  'Куда я могу перейти, чтобы быть в безопасности',
  'Какие слова мне важно услышать',
  'Мой следующий небольшой шаг',
];
const peerFields = [
  'Имя или псевдоним',
  'Телефон',
  'Когда можно связаться',
  'О чём можно попросить',
];
const requestFields = [
  'Мои чувства',
  'Что мне сейчас нужно',
  'О чём я хочу попросить',
];
const needs = [
  'Безопасность',
  'Отдых',
  'Принятие',
  'Ясность',
  'Близость',
  'Пространство',
  'Уважение',
  'Поддержка',
  'Выбор',
  'Тишина',
  'Забота',
  'Движение',
];
const requests = [
  'Можешь послушать меня пять минут без советов?',
  'Можем договориться о времени для разговора?',
  'Мне нужна пауза. Давай вернёмся к этому позже.',
  'Можешь просто побыть рядом?',
];
String requestText(Map data) => composeRequestText(data);

void composeRequest([List<String> initial = const []]) {
  final id = 'request:${uid()}';
  edit(
    id,
    L.practiceRequestTitle,
    requestFields,
    past: 'request',
    seed: {'Мои чувства': initial.join(', ')},
    request: true,
    focusFirst: initial.isEmpty,
  );
}

Widget emergencyCall() => OutlinedButton.icon(
  onPressed: () => openPeer('112'),
  icon: const Icon(Icons.phone_in_talk_outlined),
  label: Text(L.supCall112),
);

String? dialNumber(String raw) {
  final number = raw.replaceAll(RegExp(r'[\s().-]'), '');
  if (number == '112') {
    return number;
  }
  return RegExp(r'^\+?[0-9]{5,15}$').hasMatch(number) ? number : null;
}

Future<void> openPeer(String number, {String? body}) async {
  final safe = dialNumber(number);
  if (safe == null) {
    say(L.supBadNumber);
    return;
  }
  final uri = body == null
      ? Uri(scheme: 'tel', path: safe)
      : Uri(
          scheme: 'sms',
          path: safe,
          query: 'body=${Uri.encodeComponent(body)}',
        );
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      return;
    }
  } catch (_) {}
  say(L.supNoApp);
}

void peerEditor([String? id]) => edit(
  id ?? '_peer:${uid()}',
  L.supPeerTitle,
  peerFields,
  focusFirst: true,
  intro: L.supPeerIntro,
);
void draftFor(String num, String initial) async {
  final text = await ask(L.supDraftTitle, initial: initial);
  if (text != null && text.isNotEmpty) {
    await openPeer(num, body: text);
  }
}

List<Widget> peerCards() => [
  for (final id in v.ids('_peer:'))
    Builder(
      builder: (c) {
        final item = v.get(id);
        final number = (item[peerFields[1]] ?? '') as String;
        final title = (item[peerFields[0]] ?? '') as String;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title.trim().isEmpty ? L.supFallbackContact : title,
                        style: Theme.of(c).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: L.supEditContact,
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => peerEditor(id),
                    ),
                  ],
                ),
                if (number.isNotEmpty) SelectableText(number),
                for (final field in peerFields.skip(2))
                  if ((item[field] ?? '').toString().trim().isNotEmpty)
                    Text(item[field]),
                if (dialNumber(number) != null)
                  Wrap(
                    children: [
                      TextButton.icon(
                        onPressed: () => openPeer(number),
                        icon: const Icon(Icons.phone_outlined),
                        label: Text(L.supDial),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            draftFor(number, requestPhrases.first),
                        icon: const Icon(Icons.sms_outlined),
                        label: Text(L.supSms),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    ),
  OutlinedButton.icon(
    onPressed: () => peerEditor(),
    icon: const Icon(Icons.person_add_outlined),
    label: Text(L.supAddContact),
  ),
];
void peers() => page(
  L.practicePeers,
  () => list([
    Text(L.supPeersIntro),
    ...peerCards(),
  ]),
);
void support() => page(L.homeNeedSupport, () {
  final saved = v.get('support:plan') ?? {};
  return list([
    FilledButton.icon(
      onPressed: quiet,
      icon: const Icon(Icons.air),
      label: Text(L.tooltipQuiet),
    ),
    const SizedBox(height: 8),
    emergencyCall(),
    if ((saved as Map).isEmpty)
      Padding(
        padding: const EdgeInsets.all(12),
        child: Text(L.supEmptyHint),
      ),
    for (final f in supportFields)
      if ((saved[f] ?? '').toString().trim().isNotEmpty) ...[
        head(fieldLabel(f)),
        SelectableText(
          saved[f],
          style: TextStyle(fontSize: typeSize, height: leading),
        ),
      ],
    tile(
      saved.isEmpty ? L.supPlanCreate : L.supPlanEdit,
      () => edit(
        'support:plan',
        L.practiceSupportPlan,
        supportFields,
        focusFirst: true,
      ),
      icon: Icons.edit_outlined,
    ),
    tile(
      L.practiceRequestTitle,
      () => composeRequest(),
      icon: Icons.chat_bubble_outline,
    ),
    head(L.practicePeers),
    ...peerCards(),
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(L.supFooter),
    ),
  ]);
});
