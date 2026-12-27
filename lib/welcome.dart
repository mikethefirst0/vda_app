part of 'main.dart';

const newcomerHome = ['day', 'crisis', 'quiet', 'calm'];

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
      title: Text(L.appTitle),
      actions: [TextButton(onPressed: close, child: Text(L.welcomeSkip))],
    ),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: PageView(
              controller: pages,
              onPageChanged: (i) => setState(() => index = i),
              children: [
                step(L.welcomeSpaceTitle, [
                  point(
                    Icons.lock_outline,
                    L.welcomeSpaceLocal,
                  ),
                  point(
                    Icons.person_off_outlined,
                    L.welcomeSpaceNoAccount,
                  ),
                  point(
                    Icons.info_outline,
                    L.welcomeSpaceIndependent,
                  ),
                ]),
                step(L.welcomeLockTitle, [
                  Text(
                    L.welcomeLockBody,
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
                      label: Text(L.welcomeSetPassword),
                    ),
                    TextButton(onPressed: next, child: Text(L.welcomeLater)),
                  ] else
                    point(Icons.check_circle_outline, L.welcomePasswordSet),
                ]),
                step(L.welcomeHomeTitle, [
                  Text(L.welcomeHomeBody),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(L.welcomeNewcomer),
                        selected: preset == 'newcomer',
                        onSelected: (_) => choose('newcomer'),
                      ),
                      ChoiceChip(
                        label: Text(L.welcomeProgram),
                        selected: preset == 'program',
                        onSelected: (_) => choose('program'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    preset == 'newcomer'
                        ? L.welcomeNewcomerDesc
                        : L.welcomeProgramDesc,
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: homeBuilder,
                    icon: const Icon(Icons.dashboard_customize_outlined),
                    label: Text(L.welcomeTune),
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
                  child: Text(index == 2 ? L.welcomeStart : L.welcomeNext),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
