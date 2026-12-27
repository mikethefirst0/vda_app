part of 'main.dart';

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

void settings() {
  bool booksToo = false;
  String token = randomKey(), host = '';
  page(
    'Данные и доступ',
    () => StatefulBuilder(
      builder: (c, set) => list([
        tile('Внешний вид и шрифт', appearance, icon: Icons.palette_outlined),
        tile(
          'Главный экран',
          homeBuilder,
          icon: Icons.dashboard_customize_outlined,
        ),
        tile('Мои ежедневники', manageFeeds, icon: Icons.tune),
        tile('Напоминания', reminders, icon: Icons.notifications_none),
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
              } else {
                say('Неверный пароль');
              }
              return;
            }
            await setupLock(first: p);
          },

          sub: 'Блокировка интерфейса при запуске и паузе. На компьютере блокируйте вручную.',
        ),
        for (final e in {
          '_public': 'Группы до входа',
          '_quick': 'Новая кризисная до входа',
        }.entries)
          SwitchListTile(
            title: Text(e.value),
            value: v.get(e.key) == true,
            onChanged: (x) => v.put(e.key, x),
          ),
        if (previewSupported)
          SwitchListTile(
            title: const Text('Скрывать экран в недавних'),
            subtitle: Text(
              defaultTargetPlatform == TargetPlatform.android
                  ? 'В списке открытых приложений не видно записей. На Android 12 и более ранних версиях также запрещает снимки экрана.'
                  : 'В списке открытых приложений не видно записей.',
            ),
            value: hidePreview,
            onChanged: (x) => v.put('_hide_preview', x, history: false),
          ),
        head('Резервная копия'),
        const Text(
          'Включает книги, записи и историю, но не настройки. Храните файл отдельно от ключа. Восстановление объединяет данные.',
        ),
        tile('Создать защищённый файл', () async {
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
              page(
                'Ключ для этой копии',
                () => list([
                  const Text(
                    'Сохраните отдельно. Подойдёт или этот ключ, или фраза.',
                  ),
                  SelectableText(code),
                ]),
              );
            }
          } catch (_) {
            say('Копия не сохранена');
          }
        }),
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
                  v.failed ? 'Не удалось записать на диск' : 'Копия прочитана',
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
      ]),
    ),
  );
}
