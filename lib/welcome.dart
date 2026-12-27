part of 'main.dart';

const newcomerHome = ['day', 'crisis', 'quiet', 'calm', 'evening'];

/// The welcome is for fresh installs only: existing users with any personal
/// data never see it and are marked as welcomed silently.
/// Tests turn this off globally in 	est/flutter_test_config.dart.
bool welcomeEnabled = true;

bool needsWelcome() {
  if (!welcomeEnabled || v.get('_welcomed') != null) {
    return false;
  }
  final hasData = v.rows.keys.any(
    (k) => !k.startsWith('_') && v.get(k) != null,
  );
  if (hasData) {
    pref('_welcomed', true);
    return false;
  }
  return true;
}

void finishWelcome() => pref('_welcomed', true);

Future<void> showWelcome() async {
  await nav.currentState?.push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => const Welcome(),
    ),
  );
  finishWelcome();
}

class Welcome extends StatefulWidget {
  const Welcome({super.key});
  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  final pages = PageController();
  int index = 0;
  String preset = 'program';

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  void close() {
    finishWelcome();
    Navigator.of(context).pop();
  }

  void next() {
    if (index == 2) {
      close();
      return;
    }
    pages.nextPage(duration: transition, curve: Curves.easeOutCubic);
  }

  void choose(String value) {
    setState(() => preset = value);
    pref('_home', value == 'newcomer' ? newcomerHome : null);
  }

  Widget step(String title, List<Widget> body) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
    children: [
      Text(title, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 16),
      ...body,
    ],
  );

  Widget point(IconData icon, String text) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(text),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: false,
      title: const Text('Моя опора'),
      actions: [TextButton(onPressed: close, child: const Text('Пропустить'))],
    ),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: PageView(
              controller: pages,
              onPageChanged: (i) => setState(() => index = i),
              children: [
                step('Ваше личное пространство', [
                  point(
                    Icons.lock_outline,
                    'Записи хранятся только на этом устройстве и зашифрованы.',
                  ),
                  point(
                    Icons.person_off_outlined,
                    'Без аккаунтов и рекламы. Перенести данные на другое устройство можно через вашу сеть Wi‑Fi, без интернета.',
                  ),
                  point(
                    Icons.info_outline,
                    'Независимое приложение, не официальный материал ВДА (ACA).',
                  ),
                ]),
                step('Защитить вход?', [
                  const Text(
                    'Пароль на вход спрашивается при запуске и при возвращении в приложение. Запомните его: восстановить пароль нельзя. Поставить или выключить его можно в настройках.',
                  ),
                  const SizedBox(height: 20),
                  if (v.get('_lock') == null) ...[
                    FilledButton.icon(
                      onPressed: () async {
                        if (await setupLock() && mounted) {
                          setState(() {});
                          next();
                        }
                      },
                      icon: const Icon(Icons.password),
                      label: const Text('Задать пароль'),
                    ),
                    TextButton(onPressed: next, child: const Text('Позже')),
                  ] else
                    point(Icons.check_circle_outline, 'Пароль задан'),
                ]),
                step('Что показывать на главной?', [
                  const Text('Выбор можно поменять в любой момент.'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Я новичок'),
                        selected: preset == 'newcomer',
                        onSelected: (_) => choose('newcomer'),
                      ),
                      ChoiceChip(
                        label: const Text('Я в программе'),
                        selected: preset == 'program',
                        onSelected: (_) => choose('program'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    preset == 'newcomer'
                        ? 'Только главное: чтение дня, кризисная, тихая пауза, карточки самоуспокоения и вечерний «Итог дня».'
                        : 'Все блоки: шаги, практики, обзор недели и дерево опор.',
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: homeBuilder,
                    icon: const Icon(Icons.dashboard_customize_outlined),
                    label: const Text('Настроить подробно'),
                  ),
                ]),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == index
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: next,
                  child: Text(index == 2 ? 'Начать' : 'Далее'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
