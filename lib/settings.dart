part of 'main.dart';

const backupSavedKey = '_backup_at';

/// Last time a backup file was saved on this device; private and never exported.
DateTime? lastBackupAt([DateTime? now]) {
  final raw = v.get(backupSavedKey);
  if (raw is! int || raw <= 0) {
    return null;
  }
  try {
    final at = DateTime.fromMicrosecondsSinceEpoch(raw);
    return at.isAfter(now ?? DateTime.now()) ? null : at;
  } on ArgumentError {
    return null;
  }
}

void markBackupSaved([DateTime? now]) =>
    pref(backupSavedKey, (now ?? DateTime.now()).microsecondsSinceEpoch);

String backupSavedLabel(DateTime at, [DateTime? now]) {
  final current = now ?? DateTime.now();
  final days = DateTime.utc(
    current.year,
    current.month,
    current.day,
  ).difference(DateTime.utc(at.year, at.month, at.day)).inDays;
  final day = days == 0
      ? 'сегодня'
      : days == 1
      ? 'вчера'
      : '${dateLabel(at)}${at.year == current.year ? '' : ' ${at.year}'}';
  String two(int n) => n.toString().padLeft(2, '0');
  return '$day, ${two(at.hour)}:${two(at.minute)}';
}

String backupStatusLabel([DateTime? now]) {
  final at = lastBackupAt(now);
  return at == null
      ? 'Копия ещё не создавалась'
      : 'Последняя копия: ${backupSavedLabel(at, now)}';
}

void backupKeyPage(String code) => page(
  'Ключ для этой копии',
  () => list([
    const Text(
      'Файл копии сохранён. Сохраните этот ключ или фразу отдельно от файла: без них копию не открыть.',
    ),
    const SizedBox(height: 8),
    SelectableText(
      code,
      key: const ValueKey('backup-key'),
      minLines: 3,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontFamily: 'monospace',
        fontSize: 16,
        height: 1.5,
      ),
    ),
    const SizedBox(height: 12),
    OutlinedButton.icon(
      key: const ValueKey('copy-backup-key'),
      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
      onPressed: () async {
        try {
          await Clipboard.setData(ClipboardData(text: code));
          say('Ключ скопирован. Буфер обмена виден другим приложениям.');
        } catch (_) {
          say('Не удалось скопировать. Выделите ключ вручную.');
        }
      },
      icon: const Icon(Icons.copy_outlined),
      label: const Text('Скопировать ключ'),
    ),
  ]),
);

/// Asks for a new app password (twice) and saves it. Returns true on success.
Future<bool> setupLock({String? first}) async {
  final p = first ?? await ask('Новый пароль • от 8 символов', secret: true);
  if (p == null) {
    return false;
  }
  if (p.length < 8 || await ask('Повторите пароль', secret: true) != p) {
    say('Пароль слишком короткий или не совпал');
    return false;
  }
  final salt = randomKey();
  v.put('_lock', {
    'salt': salt,
    'hash': await password(p, salt),
  }, history: false);
  return true;
}

void settings({VoidCallback? onWiped}) {
  bool booksToo = false;
  String token = randomKey(), host = '';
  bool savingBackup = false, wiping = false;
  page(
    'Данные и доступ',
    () => StatefulBuilder(
      builder: (c, set) {
        Future<void> saveBackup() async {
          if (savingBackup) {
            return;
          }
          set(() => savingBackup = true);
          try {
            final p = await ask(
              'Фраза для копии • от 12 символов',
              secret: true,
            );
            if (p == null) {
              return;
            }
            if (p.length < 12 ||
                await ask('Повторите фразу', secret: true) != p) {
              say('Проверьте длину и совпадение');
              return;
            }
            final code = randomKey();
            final raw = await v.backup(p, code);
            await afterUnlock();
            final uri = await FilePicker.saveFile(
              fileName: 'opora-${uid()}.vda',
              bytes: utf8.encode(raw),
            );
            if (uri != null) {
              await afterUnlock();
              markBackupSaved();
              backupKeyPage(code);
            }
          } catch (_) {
            if (c.mounted) {
              msg.currentState
                ?..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: const Text('Копия не сохранена'),
                    action: SnackBarAction(
                      label: 'Повторить',
                      onPressed: saveBackup,
                    ),
                  ),
                );
            }
          } finally {
            if (c.mounted) {
              set(() => savingBackup = false);
            }
          }
        }

        Future<void> startWipe() async {
          if (wiping) {
            return;
          }
          if (!await _confirmWipeIntro()) {
            return;
          }
          if (!await _confirmWipeTyping()) {
            return;
          }
          if (!c.mounted) {
            return;
          }
          set(() => wiping = true);
          var ok = false;
          try {
            ok = await wipeAllData();
          } catch (_) {
            ok = false;
          }
          if (ok) {
            onWiped?.call();
          }
          if (!c.mounted) {
            return;
          }
          set(() => wiping = false);
          if (!ok) {
            msg.currentState
              ?..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: const Text(
                    'Не удалось стереть данные. Записи не изменены.',
                  ),
                  action: SnackBarAction(
                    label: 'Повторить',
                    onPressed: startWipe,
                  ),
                ),
              );
            return;
          }
          nav.currentState?.popUntil((r) => r.isFirst);
          say('Все данные на этом устройстве стёрты');
        }

        return list([
          tile('Внешний вид и шрифт', appearance, icon: Icons.palette_outlined),
          tile(
            'Главный экран',
            homeBuilder,
            icon: Icons.dashboard_customize_outlined,
          ),
          tile('Мои ежедневники', manageFeeds, icon: Icons.tune),
          tile('Напоминания', reminders, icon: Icons.notifications_none),
          tile(
            'Итог дня',
            eveningSettings,
            icon: Icons.nights_stay_outlined,
            sub: eveningOnHome()
                ? 'На главной после ${eveningHourLabel(eveningHour())}'
                : 'На главной выключен',
          ),
          head('Приватность'),
          tile(
            v.get('_lock') == null ? 'Установить пароль' : 'Выключить пароль',
            () async {
              final l = v.get('_lock');
              final p = await ask(
                l == null ? 'Новый пароль • от 8 символов' : 'Текущий пароль',
                secret: true,
              );
              if (p == null) {
                return;
              }
              if (l != null) {
                if (await password(p, l['salt']) == l['hash']) {
                  v.put('_lock', null, history: false);
                  pref(biometricKey, null);
                } else {
                  say('Неверный пароль');
                }
                return;
              }
              await setupLock(first: p);
            },

            sub: 'Блокировка интерфейса при запуске и паузе. На компьютере блокируйте вручную.',
          ),
          const BiometricTile(),
          for (final e in {
            '_public': 'Группы до входа',
            '_quick': 'Новая кризисная до входа',
          }.entries)
            SwitchListTile(
              title: Text(e.value),
              value: v.get(e.key) == true,
              onChanged: (x) => v.put(e.key, x),
            ),
          _wipeTile(c, wiping, startWipe),
          head('Резервная копия'),
          const Text(
            'Включает книги, записи и историю, но не настройки. Храните файл отдельно от ключа. Восстановление объединяет данные.',
          ),
          tile(
            'Создать защищённый файл',
            saveBackup,
            enabled: !savingBackup,
            icon: savingBackup ? Icons.hourglass_top : Icons.chevron_right,
            sub: savingBackup ? 'Сохраняю копию…' : backupStatusLabel(),
          ),
          for (final code in [false, true])
            tile(
              code ? 'Восстановить по ключу' : 'Восстановить по фразе',
              () async {
                try {
                  final f = await FilePicker.pickFile();
                  if (f == null) {
                    return;
                  }
                  await afterUnlock();
                  final p = await ask(
                    code ? 'Резервный ключ' : 'Фраза копии',
                    secret: true,
                  );
                  if (p == null ||
                      !await confirm('Объединить записи с этой копией?')) {
                    return;
                  }
                  await afterUnlock();
                  final data = await readPickedFile(
                    f,
                    maxBytes: maxBackupBytes,
                    tooLargeMessage: 'Копия больше 128 МБ',
                  );
                  await v.restore(utf8.decode(data), p, code);
                  await v.queue;
                  say(
                    v.failed
                        ? 'Не удалось записать на диск'
                        : 'Копия прочитана',
                  );
                } on FileTooLargeException catch (e) {
                  say(e.message);
                } catch (_) {
                  say('Не удалось открыть копию. Проверьте файл и ключ.');
                }
              },
            ),
          head('Локальная сеть • экспериментально'),
          Text(v.status),
          const Text(
            'На первом устройстве оставьте IP пустым. На втором укажите IP первого и тот же случайный ключ. Не отправляйте ключ посторонним. Обмен каждые 45 секунд, пока обе программы работают. После перезапуска подключите заново.',
          ),
          if (v.pairing == null) ...[
            TextFormField(
              initialValue: token,
              onChanged: (s) => token = s.trim(),
              decoration: const InputDecoration(
                labelText: 'Общий секретный ключ',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: host,
              onChanged: (s) => host = s.trim(),
              decoration: const InputDecoration(
                labelText: 'IPv4 первого устройства',
              ),
            ),
            SwitchListTile(
              title: const Text('Разрешаю обмен EPUB'),
              subtitle: const Text('Включить на обоих устройствах'),
              value: booksToo,
              onChanged: (x) => set(() => booksToo = x),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  await v.start(token, host, booksToo);
                } catch (_) {
                  await v.stop();
                  say('Проверьте IP, ключ и порт 47631');
                }
              },
              child: const Text('Включить обмен'),
            ),
          ] else ...[
            SelectableText(v.pairing!),
            FilledButton(onPressed: v.stop, child: const Text('Остановить')),
          ],
          const SizedBox(height: 18),
          const Text(
            'Моя опора $appVersion • независимое приложение, не официальный материал ВДА (ACA)',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5),
          ),
        ]);
      },
    ),
  );
}
