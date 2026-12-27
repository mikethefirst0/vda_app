import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  const channel = MethodChannel('opora/privacy');
  final calls = <Object?>[];
  var fail = false;

  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    unlockGate = null;
    calls.clear();
    fail = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call.arguments);
          if (fail) {
            throw PlatformException(code: 'fail');
          }
          return null;
        });
  });

  tearDown(() {
    stopPreview();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  final android = TargetPlatformVariant.only(TargetPlatform.android);

  test('Скрытие следует за паролем, явный выбор важнее', () {
    expect(hidePreview, isFalse);
    v.put('_lock', {'salt': 's', 'hash': 'h'}, history: false);
    expect(hidePreview, isTrue);
    v.put('_hide_preview', false, history: false);
    expect(hidePreview, isFalse);
    v.put('_lock', null, history: false);
    v.put('_hide_preview', true, history: false);
    expect(hidePreview, isTrue);
  });

  testWidgets('Платформа получает только изменения', (t) async {
    listenPreview();
    await t.pump();
    expect(calls, [false]);
    v.put('note:1', 'text');
    await t.pump();
    expect(calls, [false]);
    v.put('_lock', {'salt': 's', 'hash': 'h'}, history: false);
    await t.pump();
    expect(calls, [false, true]);
  }, variant: android);

  testWidgets('После ошибки выбор отправляется снова', (t) async {
    fail = true;
    listenPreview();
    await t.pump();
    fail = false;
    v.put('note:1', 'text');
    await t.pump();
    expect(calls, [false, false]);
  }, variant: android);

  testWidgets('iOS получает выбор и не обещает запрет снимков', (t) async {
    v.put('_lock', {'salt': 's', 'hash': 'h'}, history: false);
    listenPreview();
    await t.pump();
    expect(calls, [true]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('На компьютере платформа не вызывается', (t) async {
    listenPreview();
    await t.pump();
    expect(calls, isEmpty);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets(
    'Переключатель в настройках',
    (t) async {
      t.view.physicalSize = const Size(360, 820);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(const App());
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Настройки'));
      await t.pumpAndSettle();
      final row = find.widgetWithText(
        SwitchListTile,
        'Скрывать экран в недавних',
      );
      await t.scrollUntilVisible(
        row,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await t.ensureVisible(row);
      await t.pumpAndSettle();
      await t.tap(row);
      await t.pumpAndSettle();
      expect(v.get('_hide_preview'), isTrue);
      expect(calls.last, true);
      expect(
        find.textContaining('снимки экрана'),
        defaultTargetPlatform == TargetPlatform.android
            ? findsOneWidget
            : findsNothing,
      );
      expect(t.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}
