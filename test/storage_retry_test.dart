import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';
import 'package:vda_app/vault.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    v.failed = false;
    unlockGate = null;
    welcomeEnabled = false;
  });

  Future<void> phone(WidgetTester t) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  testWidgets('Экран ошибки хранилища показывает «Повторить» и не сдаётся', (
    t,
  ) async {
    await phone(t);
    final pending = Completer<bool>();
    var attempts = 0;
    var opened = false;
    await t.pumpWidget(
      StorageErrorApp(
        onRetry: () {
          attempts++;
          return attempts == 1 ? pending.future : Future.value(true);
        },
        onOpened: () => opened = true,
      ),
    );
    expect(
      find.text(
        'Хранилище не открыто. Проверьте системную связку ключей. '
        'Данные не перезаписаны.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Данные на устройстве не изменены. Повторите попытку или '
        'перезапустите приложение.',
      ),
      findsOneWidget,
    );
    final retry = find.widgetWithText(FilledButton, 'Повторить');
    expect(retry, findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      find.text('Хранилище всё ещё не открывается. Попробуйте ещё раз.'),
      findsNothing,
    );

    // Retry in progress: progress ring, button disabled, repeated taps ignored.
    await t.tap(retry);
    await t.pump();
    expect(attempts, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(t.widget<FilledButton>(retry).onPressed, isNull);
    await t.tap(retry);
    await t.pump();
    expect(attempts, 1);

    // The attempt failed: inline note, button enabled again, still on screen.
    pending.complete(false);
    await t.pump();
    expect(opened, isFalse);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      find.text('Хранилище всё ещё не открывается. Попробуйте ещё раз.'),
      findsOneWidget,
    );
    expect(t.widget<FilledButton>(retry).onPressed, isNotNull);

    // Second attempt succeeds: the real app is started instead of the error.
    await t.tap(retry);
    await t.pump();
    expect(attempts, 2);
    expect(opened, isTrue);
  });

  testWidgets('Экран ошибки хранилища говорит по-английски', (t) async {
    await phone(t);
    v.put('_locale', 'en', history: false);
    var attempts = 0;
    await t.pumpWidget(
      StorageErrorApp(
        onRetry: () async {
          attempts++;
          return false;
        },
        onOpened: () {},
      ),
    );
    expect(
      find.text(
        'The storage could not be opened. Check the system keychain. '
        'Your data was not overwritten.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Your data on this device is unchanged. Try again or restart the app.',
      ),
      findsOneWidget,
    );
    await t.tap(find.widgetWithText(FilledButton, 'Try again'));
    await t.pump();
    expect(attempts, 1);
    expect(
      find.text('The storage still could not be opened. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Повторить'), findsNothing);
  });

  testWidgets('Баннер ошибки записи предлагает повторить запись', (t) async {
    await phone(t);
    final dir = Directory.systemTemp.createTempSync('vda_storage_retry_');
    addTearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } on FileSystemException {
        // A leftover temp file is harmless if the OS still holds a handle.
      }
    });
    v.file = File('${dir.path}/journal.v1');
    v.key = randomKey();
    v.rows = {
      'note:1': {'v': 'text', 't': 1, 'u': randomKey(), 'h': <dynamic>[]},
    };
    v.queue = Future<void>.value();
    v.failed = true;
    await t.pumpWidget(const App());
    await t.pump();
    const banner = 'Ошибка записи на диск. Не закрывайте приложение.';
    expect(find.text(banner), findsOneWidget);
    final retry = find.widgetWithText(TextButton, 'Повторить');
    expect(retry, findsOneWidget);
    await t.tap(retry);
    // The queued write mixes fake-async microtasks with real file I/O, so
    // alternate pumping with short real waits until the queue settles.
    for (var i = 0; i < 40 && v.failed; i++) {
      await t.pump();
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
    }
    await t.pump();
    expect(v.failed, isFalse);
    expect(v.file.existsSync(), isTrue);
    expect(find.text(banner), findsNothing);
    expect(find.widgetWithText(TextButton, 'Повторить'), findsNothing);
  });
}
