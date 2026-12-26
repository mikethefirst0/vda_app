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
String requestText(Map data) {
  final f = (data[requestFields[0]] ?? '').toString().trim();
  final n = (data[requestFields[1]] ?? '').toString().trim();
  final r = (data[requestFields[2]] ?? '').toString().trim();
  return [
    if (f.isNotEmpty) 'Сейчас я чувствую: $f.',
    if (n.isNotEmpty) 'Мне важно: $n.',
    if (r.isNotEmpty) r,
  ].join(' ');
}

void composeRequest([List<String> initial = const []]) {
  final id = 'request:${uid()}';
  edit(
    id,
    'От чувства к просьбе',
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
  label: const Text('Позвонить 112'),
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
    say('Проверьте номер в карточке контакта');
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
  say('Нет подходящего приложения. Номер можно скопировать из карточки.');
}

void peerEditor([String? id]) => edit(
  id ?? '_peer:${uid()}',
  'Контакт поддержки',
  peerFields,
  focusFirst: true,
  intro: 'Указывайте только согласованные контакты. Данные остаются на этом устройстве и не входят в резервную копию.',
);
void draftFor(String num, String initial) async {
  final text = await ask('Черновик SMS • проверьте текст', initial: initial);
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
                        title.trim().isEmpty ? 'Контакт' : title,
                        style: Theme.of(c).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Изменить контакт',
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
                        label: const Text('Набрать'),
                      ),
                      TextButton.icon(
                        onPressed: () => draftFor(number, requests.first),
                        icon: const Icon(Icons.sms_outlined),
                        label: const Text('Черновик SMS'),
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
    label: const Text('Добавить контакт'),
  ),
];
void peers() => page(
  'Попутчики',
  () => list([
    const Text(
      'Только на этом устройстве. Звонок и отправка сообщения требуют вашего действия в приложении связи.',
    ),
    ...peerCards(),
  ]),
);
void support() => page('Мне нужна поддержка', () {
  final saved = v.get('support:plan') ?? {};
  return list([
    FilledButton.icon(
      onPressed: quiet,
      icon: const Icon(Icons.air),
      label: const Text('Тихая пауза'),
    ),
    const SizedBox(height: 8),
    emergencyCall(),
    if ((saved as Map).isEmpty)
      const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          'Если удобно, почувствуйте опору под ногами. Назовите три предмета вокруг. Что могло бы помочь прямо сейчас?',
        ),
      ),
    for (final f in supportFields)
      if ((saved[f] ?? '').toString().trim().isNotEmpty) ...[
        head(f),
        SelectableText(
          saved[f],
          style: TextStyle(fontSize: typeSize, height: leading),
        ),
      ],
    tile(
      saved.isEmpty ? 'Составить план поддержки' : 'Изменить план поддержки',
      () => edit(
        'support:plan',
        'Мой план поддержки',
        supportFields,
        focusFirst: true,
      ),
      icon: Icons.edit_outlined,
    ),
    tile(
      'От чувства к просьбе',
      () => composeRequest(),
      icon: Icons.chat_bubble_outline,
    ),
    head('Попутчики'),
    ...peerCards(),
    const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Text(
        'При угрозе жизни или здоровью звоните 112. Кнопка открывает телефон, приложение само помощь не вызывает.',
      ),
    ),
  ]);
});
