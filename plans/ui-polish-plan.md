# UI polish plan — "Моя опора" (tactile & premium feel)

Current state (audit): seeded M3 theme in `lib/style.dart` / `lib/reader_ui.dart`,
0 uses of `HapticFeedback`, no `pageTransitionsTheme`, almost no `Hero` / `AnimatedSwitcher`.
The app is "correct" but static: every tap is silent and every screen change is a hard cut.

Goal: every gesture has a physical response (visual + haptic + motion) while staying calm
(the app is a support tool — no flashy effects, no glows, no gradient text).
Non-goals: new features, new navigation structure, heavy packages, Rive/Lottie.

## 1. Design tokens (foundation) — `lib/style.dart`
- Spacing scale 4/8/12/16/24/32/48; replace ad-hoc paddings.
- Radius scale: 8 (chips), 16 (cards), 28 (sheets/FAB) — M3 Expressive shapes.
- Type scale: display/headline with tighter letter-spacing (-0.5), body 16/1.5, max 2 weights per screen.
- Color: keep seed palettes, but use tonal surfaces (`surfaceContainerLow/High`) for depth
  instead of shadows; one accent per screen.
- Motion tokens: `Durations.short4` (200ms) taps, `medium2` (300ms) state changes,
  `long2` (500ms) screen transitions; curves `Easing.emphasizedDecelerate` / `standard`.

## 2. Haptics layer — new `lib/haptics.dart`
Single wrapper `Haptic.tap() / select() / success() / warn() / heavy()` + setting "Тактильный отклик" (default on).
- `selectionClick` — toggles, chips, segmented buttons, slider ticks, picker scroll.
- `lightImpact` — primary button press, card open.
- `mediumImpact` — completing a step/answer, timer start/stop.
- `heavyImpact` — destructive confirm (wipe), long-press menus.
- success pattern (light → 80ms → medium) — "Итог дня" saved, step done.
Rule: never on scroll, never on every keystroke, max one haptic per gesture.

## 3. Press feedback — new `lib/widgets/pressable.dart`
`Pressable` wrapper: scale 1.0 → 0.97 on pointer down (spring back with
`Curves.easeOutBack`, 180ms), tonal overlay, haptic on tap-up. Apply to cards, tiles, home blocks.

## 4. Motion
- `pageTransitionsTheme`: `PredictiveBackPageTransitionsBuilder` (Android 14+) /
  `FadeForwardsPageTransitionsBuilder`; shared-axis for tab switches.
- `Hero` for card → detail (book, step, meeting).
- `AnimatedSwitcher` / `AnimatedSize` for counters, empty→content, loading→result.
- Staggered list entrance (30–40ms offset, first 8 items only).
- Respect `MediaQuery.disableAnimations` (reduce-motion) everywhere.

## 5. "Wow" moments (few, deliberate)
- Step/answer completion: check icon morph + soft scale pulse + success haptic.
- Timer: smooth arc progress (CustomPainter), haptic tick on each minute, stronger at end.
- Pull/drag: swipe-to-complete on list items with resistance and threshold haptic.
- Sheets: draggable bottom sheets with snap points instead of dialogs where possible.

## 6. States & accessibility (from concepts/ui-ux-excellence)
- Every screen: loading skeleton, empty state with illustration/icon + one action, error with "Повторить".
- Touch targets ≥ 48dp; text scale 200% without overflow; contrast ≥ 4.5:1.

## Files
- modify: `lib/style.dart`, `lib/reader_ui.dart`, `lib/main.dart`, `lib/settings.dart`, `lib/home_blocks.dart`, `lib/step_day.dart`, `lib/timer.dart`
- create: `lib/haptics.dart`, `lib/widgets/pressable.dart`, `test/haptics_test.dart`, `test/pressable_test.dart`

## Verification
`flutter analyze`; `flutter test`; golden/widget tests for Pressable and reduce-motion;
debug build android-arm64; manual check on device for haptic strength.

## Order (each = local commit)
1. tokens → 2. haptics + setting → 3. Pressable on home → 4. transitions/Hero →
5. completion & timer moments → 6. states/a11y sweep.
