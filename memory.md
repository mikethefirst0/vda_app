# memory.md — vda_app ("Моя опора")

Cross-harness session memory (Perplexity CLI / Antigravity / OpenCode). Update on every handoff.

## Project
- Flutter app: personal companion for the ACA/ВДА program (steps, feelings journal, meeting tools, support, EPUB reading).
- Platforms: Android, Windows, Linux, iOS.
- Privacy: all data local and encrypted (`lib/vault.dart`); no cloud, no accounts, no ads. Sharing only over the local network.
- Independent app, not affiliated with ВДА (РКО) / ACA.

## Layout
- `lib/` — feature modules as flat files (`main.dart`, `work.dart`, `weeks.dart`, `emotions.dart`, `calm.dart`, `support.dart`, `reading.dart`, `book.dart`, `meeting_tools.dart`, `home_blocks.dart`, `settings.dart`, `vault.dart`, ...).
- `test/`, `tool/`, `docs/store/` (store screenshots), `assets/`.
- CI: `.github/workflows/check.yml` (checks), `release.yml` (release build on tag: Android universal + per-ABI APK, Windows, Linux, iOS).
- Release notes: `RELEASE.md`.

## Status
- Current version: 2.1.0 (switcher guide, LAN-only sharing, CI checks).
- Last commit: `e727e12` (branch ux/001-002, not pushed; later commits on top). See «Current state - 2026-12-27» at the end.

## Features
- Личный блокнот (meeting notes), in progress, uncommitted:
  - Records are stored as `meeting:<microseconds>` maps: `{'Заметка': text, 'Группа': group, '_topics': [tags]}`.
  - `meeting` is registered in `practiceNames` (`Заметки с группы`), so notes also show up in Практики → Журнал (history) and week review/insights.
  - Favorite thought = `favorite:meeting-<microseconds>` with `{preview, title}`; shown in «Мои цитаты» (source «Заметки с группы», button «Открыть заметку»).
  - Entry points: app bar icon on the Группы tab (index 3), tile in Группы → «Для участников и ведущего», tile on the work.dart `meeting()` page, line in Практики → Поддержка.
  - Tags UI reuses the generic tag block in `edit()` in `main.dart` (kind `meeting`, options `meetingTagOptions`).
  - New files: `lib/notebook.dart`, `test/notebook_test.dart`. Modified: `lib/main.dart`, `lib/practice.dart`, `lib/insights.dart`, `lib/quotes.dart`, `lib/reading.dart`, `lib/work.dart`.
- Преамбулы (group preambles), in progress, uncommitted:
  - Built-in «Преамбула спикерского собрания» template (`_speakerPreamble` in `lib/preambles.dart`), marked as a host helper, not an official text.
  - Custom preambles stored as `preamble:<microseconds>` maps: `{'title', 'text', 'speaker': bool, 'source': 'docx'|'odt'|'clipboard'|'manual'}` (same vault, included in backups).
  - Import: DOCX (`word/document.xml`) and ODT (`content.xml`) parsed locally with `archive` + `xml` (size limits: file 5 MB, zip 4000 entries / 40 MB, entry 8 MB, text 200k chars; paragraphs normalized to one line each); clipboard via `Clipboard.getData`; manual editor.
  - Reader `PreambleReader`: font size controls, selection annotations/favorites; scope `preamble-speaker` (built-in) or `preamble-<uid>`. Quote source label «Преамбулы» + button «Открыть преамбулу». Built-in is readable in public/locked mode without annotations; custom preambles hidden when locked/public.
  - Группы tab: section «Преамбулы» after «Личный блокнот» with built-in speaker preamble, custom speaker list + «Добавить свою спикерскую преамбулу», custom list + «Добавить свою преамбулу».
  - New files: `lib/preambles.dart`, `test/preambles_test.dart`. Modified: `lib/main.dart` (imports `archive`, `xml`, part), `lib/reading.dart`, `lib/quotes.dart`.
- Перелистывание текстов в читалке, in progress, uncommitted:
  - `groupTextSequence` in `lib/group_reader.dart` sets the order of built-in texts matching the Группы menu: aca-serenity-prayer, the_problem, pairs, laundry_list, flip-side-luandry-list, other-list, flip-side-other-list, the_solution, 12steps, 12traditions, promises, sample-meeting-format.
  - `GroupReader` shows «Предыдущий текст» / «Следующий текст» above item controls; switching uses `pushReplacement(groupRoute(...))`, so back still returns to the menu, title and annotation scope update, and font size + «По одному»/«Весь список» mode are preserved (`initialSize`, `initialFocus`).
  - Boundary behavior: «Далее» on the last item opens the next text at item 0; «Назад» on item 0 opens the previous text at its last item. Custom «Мой список» (parts/custom) has no text sequence.
  - Modified: `lib/group_reader.dart`, `test/groups_test.dart` (new widget test for text prev/next and boundaries).
- Таймер: плавающий кружок и уведомления, in progress, uncommitted:
  - Shared `MeetingTimer` (`lib/timer.dart`, `part of 'main.dart'`) owns the countdown (`Stopwatch` + 250 ms ticker), speaker, `_timer`/`_timer_bubble`/`_timer_notify` prefs, and stays alive across routes.
  - In-app floating bubble `TimerBubbleLayer` is mounted above the navigator in `MaterialApp.builder`; shown when `bubbleEnabled && active && !_pageVisible && _foreground`. Circle with mm:ss ring and speaker badge; single tap = pause/resume, double tap = next speaker (resets countdown, speaker++ and runs), long press = open timer page, draggable with clamping.
  - `SharingTimer` in `lib/meeting_tools.dart` keeps existing labels/test flows and adds settings cards below «Сбросить»: «Плавающий кружок» switch, gesture instruction card «Управление кружком» (shown only when bubble enabled: single tap pauses/resumes, double tap resets time and switches to next speaker, long press opens timer), Android-only «Разрешить поверх других приложений» and «Уведомления» switch; non-Android shows a note that system notification/overlay are Android-only.
  - UI title is simply «Таймер» everywhere (app bar, Groups tile, tooltip, semantics, native notification titles, `TimerNotifier` channel name). `ensureChannels` renames the existing `timer_status` channel once on upgrades (deletes/recreates if name is not «Таймер»). `TimerBubble` Semantics label is state-aware (pause vs resume wording plus double-tap/long-press hints).
  - Android native: `TimerNotifier.kt` (silent channels `timer_status`/`timer_alerts`, ongoing ID 410 with chronometer countdown, alert ID 411 «Время вышло»), `TimerBubbleView.kt` (self-ticking overlay circle view), `TimerOverlay.kt` (WindowManager overlay), `MainActivity.kt` channel `opora/timer` methods: `overlayAllowed`, `requestOverlay`, `notifyAllowed` (POST_NOTIFICATIONS request code 704), `timerOverlayShow/Update/Hide`, `timerNotify/Finish/Clear`; overlay tap/double-tap invoke Dart `overlayTap`/`overlayDoubleTap`; long press brings `MainActivity` to front. `SYSTEM_ALERT_WINDOW` added to `AndroidManifest.xml`.
  - Notification/bubble behavior from Dart: `_syncNotification`/`_syncOverlay` are called on state changes (`toggle/reset/next/finish/bubble toggle/lifecycle`); native overlay and notification chronometer tick locally. `MeetingTimer.init()` hides leftover overlay and clears stale notifications on launch.
  - New files: `lib/timer.dart`, `test/timer_test.dart`, `android/app/src/main/kotlin/org/vdacompanion/vda_app/TimerNotifier.kt`, `TimerBubbleView.kt`, `TimerOverlay.kt`. Modified: `lib/main.dart` (part, lifecycle, builder Stack), `lib/meeting_tools.dart`, `MainActivity.kt`, `AndroidManifest.xml`.
  - Verified: `flutter analyze` clean; `flutter test` 86 passed, 7 skipped after hint/title update; release split APK built; phone and tablet updated with data preserved. On phone verified app bar «Таймер», gesture card, Android notification/channel labels «Таймер», overlay bubble (home screen), single tap resumes/pauses, double tap resets to 03:00 and speaker 2 (remaining checks: process kill survival, backup restore).
- Чувства: лепестки, ручной выбор и крупный сохранённый список, in progress, uncommitted:
  - Круг: нажатие на лепесток (`GestureDetector.onTapUp` с пересчётом направления в индекс сектора; `Semantics.onTap` для доступности) переключает активный сектор; под кругом показывается Card с цветной точкой, заголовком «Сектор: подробнее» и чипами `[сектор, ...feelingFamilies[сектор]]`; после нажатия блок плавно подскролливается в зону видимости (`_detailsKey` + `Scrollable.ensureVisible(alignment: .25)`).
  - Закреплённая панель выбранного видна на всех вкладках «Круг», «Ветви», «Поиск»: при пустом выборе — только компактный ActionChip «Своё чувство» (чтобы на экране 360x780 чипы сектора оставались видны без прокрутки); при непустом — Card «Выбранные чувства» с очисткой (tooltip «Очистить выбранные»), кнопкой «Своё чувство» и крупными InputChip (label fontSize 22, w700, удаление по tooltip «Убрать») в ограниченной по высоте (156) прокручиваемой области.
  - Сохранение: ключ `_chosenFeelings` (list) через `pref` только в обычном личном режиме (`!pick && !public`); в режиме выбора из кризисной/проверочной записи (`pick: true`) и в публичном списке для заблокированного приложения выбор временный и не читает/не меняет личный список. `initState` восстанавливает сохранённый список; выбор живёт при переключении вкладок внутри одного экрана.
  - «Своё чувство»: диалог `ask('Своё чувство')`, нормализация пробелов, пустое значение и дубли (без учёта регистра) игнорируются; добавленное слово сохраняется и показывается крупным чипом.
  - Вкладки — компактные ChoiceChip; содержимое вкладки обёрнуто в `KeyedSubtree(key: ValueKey(mode))`, чтобы при смене вкладки сбрасывалась прокрутка списка (поле поиска снова доступно). Под вкладками: на «Круге» — «Нажмите на лепесток: откроются его чувства.»; на «Ветви» и «Поиск» — `_feelingsSelectHint` «Отмечайте чувства — они появятся крупными буквами сверху и сохранятся.». В обычном режиме при непустом выборе внизу остаётся «Подобрать потребность и просьбу», в режиме pick — «Добавить в запись • N».
  - Modified: `lib/emotions.dart`; new: `test/feelings_test.dart` (4 widget-теста: раскрытие лепестка/крупный чип/удаление, ручной выбор на всех вкладках + сохранение после повторного открытия + очистка, пустое значение и дубли, изоляция pick/public от личного списка). Старые `experience_test.dart` проходят без изменений.
  - Verified: `flutter analyze` clean; `flutter test` 79 passed, 7 skipped.
- Перенос книг: инструкция, свои EPUB и пакетный импорт, in progress, uncommitted:
  - Вкладка «Книги»: верхняя карточка «Перенос книг» открывает страницу с инструкцией (купить в официальном магазине, скачать EPUB без DRM до 12 МБ, выбрать один или несколько файлов), кнопками «Импортировать EPUB» / «Импортировать несколько EPUB» и ссылками «ЛитРес • каталог» (`https://www.litres.ru/`) и «ЛитРес • поиск книг ВДА» (поиск «Взрослые дети алкоголиков»).
  - `FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['epub'])` выбирает пачку; каждый файл читается и разбирается `parseBook` последовательно в `compute`. `matchBookSlot` узнаёт 4 штатные книги по имени файла (включая `БКК`, `ЖТ`), названию из метаданных или содержанию (даты → Ежедневник, шаги+задания → Жёлтая тетрадь); остальные файлы становятся своими книгами в свободных слотах `book:4+` с `name` из имени файла. Дубли по `id` и конфликт двух файлов на один штатный слот пропускаются с пояснением.
  - Замена уже загруженных штатных книг подтверждается одним диалогом со списком замен; заметки/цитаты остаются привязаны к прежнему `id`. Частичные ошибки показываются итоговым диалогом «Загрузено / Не загружено», при полном успехе — snackbar; одиночный успешный импорт сразу открывает книгу. `bookImporting` блокирует повторный запуск.
  - Свои книги видны в библиотеке под заголовком «Другие книги», открываются читалкой, подписываются в цитатах (`volumeSlot`/`quoteSource` теперь сканируют все `book:<n>`), для них доступны «Заменить EPUB» и «Удалить книгу» (заметки сохраняются); штатные слоты и их меню не менялись.
  - New: `lib/book_transfer.dart` (part of `main.dart`), `test/book_transfer_test.dart` (5 тестов: распознавание, план с заменой/дублями, сохранение своей книги и поиск в цитатах, UI переноса с инструкцией и ЛитРес, открытие своей книги). Modified: `lib/main.dart`, `lib/reading.dart`, `lib/quotes.dart`, `memory.md`.
  - Verified: `flutter analyze` clean; `flutter test` 84 passed, 7 skipped. Сам системный выбор файлов не автоматизирован в тестах; проверить на реальном Android.
  - Legal: пиратская кнопка/скачивание готовых книг с GitHub отклонены; реализован только легальный перенос собственных EPUB с ссылками на ЛитРес.

## Decisions
- Local-only storage and LAN-only sync; cloud sync rejected (privacy).
- Meeting notes are separate short records (one thought/note per record), not paragraphs inside one long entry; favorite quotes are stored as a snapshot under `favorite:` keys (quote stays if the note is later edited/deleted).
- Preambles are separate vault records (`preamble:` prefix) rather than entries in `readings`/`groupTitles`, so the `groups_test` invariant (`readings.keys == groupTitles.keys`) holds and built-in texts stay untouched. Speaker vs regular is a `speaker` flag; import flow opens the editor pre-filled and saves on «Сохранить» or on back.
- Sequential reader navigation keeps the menu as the single back destination: each text switch replaces the reader route instead of stacking routes, while passing current font size and focus/list mode to the new reader.
- Timer uses one shared `MeetingTimer` outside the page (not a page-local timer), so the countdown survives route changes and can drive both in-app bubble and Android overlay/notification. System overlay uses a custom WindowManager view (no notification/overlay plugin); no foreground service is used, so background countdown/overlay/notification depend on the app process staying alive (accepted limitation; stale notifications are cleared on next launch). Single tap delay on the floating bubble is intentional because of double-tap detection. `Notification.Builder.setSilent` does not exist in the framework API (compile error); silence comes from notification channels (`setSound(null, null)`, `enableVibration(false)`). Android 13+ notification permission uses request code 704 separate from reminders code 703.
- Selected feelings are stored as a vault pref `_chosenFeelings` (excluded from export because of the leading underscore) only for the regular personal picker. Persistence was rejected for `pick: true` (it is a transient chooser that appends words to a journal record; keeping old picks would duplicate them on next use) and for `public: true` (the list can open while the vault is locked, and personal selections must not leak or be written then). Circle petal taps auto-scroll the details block into view, while the pinned selected panel stays compact when empty so the initial sector chips remain reachable on small screens.
- Book transfer stays legal and local: no GitHub downloads or bundled copyrighted books. Batch import uses the same `parseBook`/`book:<n>` vault records and fixed slot semantics; unknown EPUBs are stored in extra slots (`book:4+`) instead of forcing them into one of the 4 named workbooks, and duplicate content is skipped by SHA-256 `id`. Smart matching is heuristic (filename/metadata first, content fallback).
- Import destination dialog (`chooseEpubDestinations` in `lib/book_transfer.dart`): when any selected EPUB matches a known slot, the user picks one of the 4 fixed slots or «Другие книги» (`extraBookChoice = -1`) for each eligible file. Multiple matches for one fixed slot default the extras to «Другие книги»; assigning a fixed slot already held by another row swaps that row to the sender's old destination via `assignEpubDestination`. Unknown-only batches skip the dialog and still open the reader directly for a single file. Replacement confirmation stays after assignment. Rejected alternative: silently forcing conflicting daily readers into extras, because it gave no control over which book becomes the primary «Ежедневник».

## Build & check commands
- Flutter version pinned in CI: 3.50.3.
- Local checks (same as `.github/workflows/check.yml`, runs on push to main and PRs):
  - `flutter pub get`
  - `flutter analyze`
  - `flutter test`
- Release builds (`.github/workflows/release.yml`, triggered on tag; run on matching OS):
  - Android universal: `flutter build apk --release`
  - Android per-ABI: `flutter build apk --release --split-per-abi`
  - Linux: `flutter build linux --release` (needs `ninja-build libgtk-3-dev libsecret-1-dev libjsoncpp-dev`)
  - Windows: `flutter build windows --release`
  - iOS: `flutter build ios --release --no-codesign`
- Release notes for the release body: `awk 'NR>1 && /^---$/{exit} {print}' RELEASE.md` (text before the first `---` after the heading).

## Next step
- Current: see «Current state - 2026-12-27» at the end (older items below).
- Review and commit the «Личный блокнот», «Преамбулы», reader text-sequence, quiet timer, feelings-circle/manual-pick and book-transfer features; bump `appVersion` and `RELEASE.md` if they ship in a release.
- Book transfer remains checked on phone (single/batch import, DOCX/ODT preambles, destination dialog, deletion); remaining optional checks are opening the two LitRes links and confirming replacement with a real second EPUB file.
- Quiet timer on phone: notification and overlay permissions verified; remaining checks are starting/stopping a timer with notification and floating bubble, drag/tap/double-tap/long-press on the system bubble, and returning from background after process kill.
- Known timer limitation: without a foreground service the background overlay/notification countdown stops if Android kills the process; consider adding a foreground service only if real-device behavior requires it.
- Maybe allow updating a favorite quote when its note text changes (currently a snapshot).
- Maybe verify DOCX/ODT import on real devices with `FileType.custom` extension filters (Android/iOS), and run `dart format` on modified legacy files only if desired (reading.dart has pre-existing style).

## Device installation - 2026-12-26
- Built release 2.1.0+12 (`org.vdacompanion.vda_app`): universal `build/app/outputs/flutter-apk/app-release.apk` (versionCode 12) and split `app-arm64-v8a-release.apk` (versionCode 2012). Local release signing uses the Android debug keystore (cert SHA-256 `7ead3bd5343e5a1b4b77a741ee8ad04536ad133abea7732d740f6e861f321ca1`).
- Tablet `HA228AJF`: installed universal `app-release.apk` (versionCode 12, versionName 2.1.0) and launched. Later rebuilt split APK (versionCode 2012) was installed with `adb install -r` preserving data; app package confirms 2.1.0+2012.
- Phone `EQUS8HAMWCINX8CM`: old app had versionCode 2012 signed with a different debug certificate (`778e4ce4...`), so in-place update failed with `INSTALL_FAILED_UPDATE_INCOMPATIBLE`. No `.vda` backup was found on `/sdcard`; after the user replied «дальше», old package was uninstalled and split `app-arm64-v8a-release.apk` installed (versionCode 2012, versionName 2.1.0) and launched (top resumed activity confirmed). Local phone app data was erased by uninstall.
- After the EPUB destination feature, `flutter build apk --release --split-per-abi` rebuilt split APKs; the new `app-arm64-v8a-release.apk` (same versionCode 2012, same signing cert) was installed over the phone with `adb install -r` at 23:38, preserving data.
- After the timer rename/hints update, split APKs were rebuilt and `app-arm64-v8a-release.apk` was installed with `adb install -r` on both phone (23:52) and tablet (version 2012), preserving data.
- Next concrete step: user restores phone data from the backup file if it was saved outside phone storage (gear → «Резервная копия» → «Восстановить по фразе» / «Восстановить по ключу»); otherwise phone starts with clean local storage.

## Real-device verification - 2026-12-26
- Phone `EQUS8HAMWCINX8CM` (fresh install 2.1.0): app launches; Books tab shows «Перенос книг» tile; transfer page opens with both import buttons, instructions and LitRes links; «Импортировать EPUB» opens the Android DocumentsUI single-file picker; Groups tab shows «Личный блокнот» and «Преамбулы» tiles. A foreign floating overlay on the phone covers the top-right app-bar button, so notebook navigation was observed via the Groups tile only.
- Tablet `HA228AJF` (updated 2.1.0, data preserved): app launches; Groups page contains «Таймер» (ранее «Тихий таймер»), «Личный блокнот», «Преамбулы»; floating timer bubble was observed on screen with countdown and speaker badge while an existing timer was active.
- EPUB single import verified on phone: minimal 2-chapter test EPUB (`vda-import-check.epub`, no copyrighted material) was selected via DocumentsUI, opened in the reader, chapter 1 → chapter 2 navigation worked, appeared under «Другие книги» with «Продолжить • раздел 2 из 2», and was removed via «Действия с книгой» → «Удалить книгу» → confirm. Test file removed from Download.
- EPUB batch import verified on phone: `vda-batch-one.epub` and `vda-batch-two.epub` selected together in multi-select picker («Выбрано 2 объекта» → «Выбрать»), both appeared under «Другие книги», both deleted via the same menu/confirm flow; test files removed from Download.
- EPUB destination selection verified on phone: four personal daily-reader EPUBs were copied to `/sdcard/Download/vda_books`, indexed for DocumentsUI via `content call --uri content://media --method scan_file --arg '<path>'`, and imported together through the multi-file picker. «Куда добавить книги?» listed all four; switching «Ежедневники ВДА (сборник).epub» to «Ежедневник» automatically moved «Ежедневник ВДА.epub» to «Другие книги». After «Загрузить» the snackbar showed «Загружено книг: 4»; library shows «Ежедневник» (366 sections) and «Другие книги» with «Ежедневник ВДА» (366), «Мелоди Битти» (366), «Утверждения Рокель Лернер» (365); opening «Ежедневник» shows «1 января» and the Today reading for 26 декабря displays text from it.
- DOCX/ODT preamble import verified on phone: minimal `vda-preamble-test.docx` and `.odt` created, selected through DocumentsUI, parsed into editor paragraphs, saved as custom speaker preambles («Своя спикерская • из DOCX/ODT»), opened in reader and deleted via «Удалить» → «Удалить преамбулу?» → «Да». Test files removed from Download.
- Timer permissions verified on phone: «Уведомления» granted via system dialog («Разрешить»), switch shows checked=true and `appops POST_NOTIFICATION` default allow; «Разрешить поверх других приложений» granted via Settings OverlaySettingsActivity, switch shows checked=true and `appops SYSTEM_ALERT_WINDOW: allow`; returning to the app shows both timer switches checked=true.
- Timer rename and hints verified on phone: Groups tile and app bar show «Таймер»; floating switch enabled shows card «Управление кружком» with pause/resume, double-tap reset/next speaker and long-press instructions; feelings tabs show selection hints; Android notification title and `timer_status` channel name show «Таймер»; overlay bubble appeared after going home; one tap paused (notification «Таймер • пауза»), next tap resumed, double tap reset to 03:00 and switched to speaker 2. Timer was stopped with force-stop after check.
- Remaining device checks: timer background survival after process kill and restoring a backup file on the phone.

## Blockers
- None known.

## Daily readers (ACA, Russian) - 2026-12-26
- Turn 1 (PC search): no Russian ACA daily reader found locally or on sale.
- Turn 2 (user: "в интернете не пк"): collected public Telegram previews (`t.me/s/<ch>`) into `D:\Documents\vda_daily` with `tg-collect.js` (crawl + build) and built EPUBs with `make-epub.js`.
- Result: `text\Ежедневник ВДА.txt` 366 days (SMR), `text\Утверждения Рокель Лернер.txt` 365 days (no 29 февраля), `text\Мелоди Битти.txt` 366 days, bonus `text\Эрни Ларсен.txt` 188 days (incomplete, not in EPUB bundle); `out\*.epub` (3 separate + `out\Ежедневники ВДА (сборник).epub`); verified with `parseBook` via a temp Flutter test (deleted): chapters == dates 366/365/366/366.
- Decision: primary channel per reader (`PRIMARY` in `tg-collect.js`): smr = VDAOXOTNIRYAD (cleanest: vda_vesna SMR has copy glitches 15/16 марта and 19/21 марта), lerner = vda_vesna, beattie = VDAOXOTNIRYAD; latest non-glitch post within the primary channel wins; other channels are fallback only. `CH_PRIORITY`, glitch detection (same text on two dates; date with more yearly reposts is real) and mixed Latin/Cyrillic lookalike cleanup are in `tg-collect.js`.
- Note: vda_vesna (used by `journey.dart` "ВДА" tab) is a different translation redaction than VDAOXOTNIRYAD, so the same day can be worded differently in the "ВДА" tab and in the EPUB; switch `PRIMARY.smr` to `vda_vesna` to match the feed.
- Rights: texts are unofficial group reposts; not for repo commit or redistribution, personal use only; permission draft in `D:\Documents\vda_daily\SOURCES.md` (RKO / translations@acawso.org).
- On 2026-12-26 user copied the four resulting EPUBs into git-ignored `tool/` (`Утверждения Рокель Лернер.epub`, `Мелоди Битти.epub`, `Ежедневник ВДА.epub`, `Ежедневники ВДА (сборник).epub`); `tool/` also has `ACA_12_shagov_Zheltaya_tetrad.epub`, `Aca_W._Vzroslyie_Deti_Iz_Alkogol.epub`, `icons.cjs`. Do not commit `tool/`.
- Import constraint resolved: all four match fixed slot 2 (`matchBookSlot`: `ежедневн`/`дневник` or >=10 dates); the new destination dialog now lets the user place extras in «Другие книги» and swap which daily reader occupies «Ежедневник». Phone now has «Ежедневники ВДА (сборник).epub» in slot 2 and the other three daily readers in extra slots; copies remain in `/sdcard/Download/vda_books`. Older `tool/` EPUBs (`ACA_12_shagov_Zheltaya_tetrad.epub`, `Aca_W._Vzroslyie_Deti_Iz_Alkogol.epub`) were not imported yet.
- Next step: optionally import the same four on the tablet if needed; re-crawl later with `node tg-collect.js crawl <ch>` then `build` and `make-epub.js` (commands in `SOURCES.md`); optionally ask RKO for a licensed text.

## Guide EPUB (Путеводитель) - 2026-12-27
- Source: user-provided `tool/Putevoditel.epub` (Google Docs export, 15.9 MB, 1647 images) exceeds the 12 MB `parseBook` limit. `tool/slim-epub.ps1` (git-ignored) re-encodes images >=2 KB to JPEG (max width 640, q60, same filenames, text untouched) -> `tool/Путеводитель ВДА.epub` 10.36 MB; `parseBook`: 538 chapters, 2259 illustrations.
- Not bundled into the APK (copyright decision); imported via the existing fixed slot 3 «Путеводитель по любящему родителю» (EPUB button) on phone EQUS8HAMWCINX8CM and tablet HA228AJF; reader opened 1/538 on both. Copies in `/sdcard/Download/vda_books`. No code changes.
- `tool/ui.ps1` = adb uiautomator helper (dump/tap by text). During automation stray taps selected feelings on the phone; cleared back to empty.
- Branch `feature/companion-tools-2026-12` pushed to origin (commit 27fae2d); PR body in `plans/PR-companion-tools.md` (uncommitted); PR not yet opened.

## Groups tab tweaks - 2026-12-27
- reading.dart resources(): section renamed «Раздел для участников» (Таймер, Список чувств, Личный блокнот); `sample-meeting-format` moved to «Преамбулы» and retitled «Официальная преамбула» (groupTitles); 14 черт tile now Card+ListTile with «Открыть на сайте РКО» link (laundry_list) instead of compare_arrows icon.
- preambles.dart: `exportPreamble`/`chooseAndExportPreamble` save custom preamble as UTF-8 TXT via `FilePicker.saveFile`; «Экспортировать» button in custom preamble reader; tile «Экспортировать свою преамбулу» shown only when custom preambles exist. Test added in preambles_test.
- Verified: analyze clean, 87 tests passed; split APK installed on phone and tablet (data preserved).

## UX plans - 2026-12-27
- Wrote plans/006-015 (UX batch, against 765e246) + updated plans/README.md index. Not committed. Found bug: `Vault.put` drops latest version from history when a record is removed within 2 min of last save (vault.dart:164-171) -> plan 006.
- Next step: pick plans to execute (suggested order 006, 007, 008, then 010, 011, 009, 012, 013; 014/015 are design spikes).
- 2026-12-27: plans 006-008 DONE on branch ux/006-008 (from feature/companion-tools-2026-12): vault removal keeps last version + «Недавно убранные» (Практики → Журнал, shown only when removed records exist); removeWithUndo for highlights; emergencyCall() «Позвонить 112» on calm deck and support page. analyze clean, 96 tests passed. Not pushed, not installed on devices.
- 2026-12-27: plan 009 DONE (branch ux/006-008): static Android shortcuts crisis/timer/quiet (res/xml/shortcuts.xml, values/strings.xml, ic_shortcut_*.xml, manifest meta-data), MainActivity channel `opora/shortcuts` (`take` + `action` via onNewIntent), `lib/shortcuts.dart` runShortcut: while locked only crisis with `_quick` opens early, others wait for unlock (creates `unlockGate` because cold locked start leaves it null — relevant to plan 002). 101 tests pass; split APK installed on phone+tablet; cold `timer` and warm `quiet` verified via am start on phone.
- 2026-12-27: plan 010 DONE: opt-in `_timer_vibrate` («Вибрация в конце» switch in timer settings), 3x HapticFeedback.heavyImpact in `_finish`; header text switches accordingly; `finishNow()` @visibleForTesting. Notification channels still silent. 104 tests pass; installed on both devices.
- 2026-12-27: plan 011 DONE: `lib/search.dart` (searchAll over journalIds, favorite/note/mark/bookmark, preamble:, book:<n> chapters with bookLimit 30; ё/е-insensitive; snippets), app bar «Поиск» button (unlocked only). Perf on 538-chapter guide: 53 ms worst case on PC. 110 tests pass; installed on both devices; phone: query ACA -> book hit opens guide at 7/538.
- 2026-12-27: plan 012 DONE: tooltips «Заблокировать»/«Настройки»; removed compact density from Books «EPUB» buttons (reading.dart) and Steps SegmentedButton (work.dart) to meet 48dp; `test/a11y_test.dart` checks labeledTapTarget + androidTapTarget on all 5 tabs. Weeks planner up/down buttons (36x44, labeled) intentionally left dense. 116 tests pass; installed on both devices.
- 2026-12-27: plan 013 DONE (separate full-screen route, per user): `lib/welcome.dart` 3 pages (privacy / password via extracted `setupLock()` in settings.dart / home preset «Я новичок» = day,crisis,quiet,calm or «Я в программе» = default), «Пропустить» everywhere, `_welcomed` pref. Shown only when unlocked and vault has no non-underscore data; existing users marked silently. Tests disable it globally via `test/flutter_test_config.dart` (`welcomeEnabled = false`); welcome_test re-enables. 121 tests pass; installed on both devices (they have data, so no welcome there).
- 2026-12-27: ux/006-008 pushed to origin. Plan 014 spike DONE except screenshots (both devices behind system keyguard): design doc `docs/design/host-mode.md` (7 stages mapped to sample-meeting-format item indices 0/4/5/11/15/17/22, reuse map, options, 5 open questions); prototype on local branch `spike/host-mode` (`a117cdf`, lib/host_mode.dart + Groups tile «Провести собрание» + test) not pushed, not for merge. Spike build is currently installed on phone and tablet (data preserved).
- 2026-12-27: plan 015 spike DONE: `docs/design/evening-summary.md` (data sources, opt-in home block, 6 tone rules, copy variants A/B/C, 5 open questions); prototype on local branch `spike/evening-summary` (`c84f9b9`, lib/evening.dart, block `evening` not in homeDefault, prefs `_evening_hour`/`_evening_seen`, 4 tests; 125 tests pass) not pushed, not for merge. Devices still run the host-mode spike build.
- 2026-12-27: ACA wording variant B applied (branch copy/aca-wording): welcome «Независимое приложение, не официальный материал ВДА (ACA).», settings about line and README aligned. Other welcome lines unchanged.
- 2026-12-27: PR #3 (copy/aca-wording) also has welcome Wi‑Fi line («Перенести данные на другое устройство можно через вашу сеть Wi‑Fi, без интернета.», without «только» because backup files exist) and short password line («Пароль будет спрашиваться при запуске и при возвращении в приложение. Его можно задать или выключить в настройках.»). No password reset exists in the app; warning variant was offered but user chose the short one.
- 2026-12-27: welcome password line now includes warning «Запомните его: восстановить пароль нельзя.» (PR #3).

- 2026-12-27: plan 002 DONE (branch ux/001-002): afterUnlock() after pickers in preambles.dart, book_transfer.dart importEpubFiles, reading.dart load, settings.dart restore; main.dart initState creates unlockGate on cold locked start. test/lock_gate_test.dart (fake FilePickerPlatform, 2 tests). 123 tests pass. Next: plan 004 (bounded reads), then 003 (needs user keystore), 005.

## Current state - 2026-12-27
- main includes PR #1 (companion tools), PR #2 `1e2308c` (UX 006-013 + design docs), PR #3 `b24d9a5` (ACA wording, welcome texts, README password line).
- PR #4 OPEN: https://github.com/mikethefirst0/vda_app/pull/4 (branch docs/host-mode-preamble: host-mode doc `07f511d` + plans 006-015 `72b8133`).
- Branch ux/001-002 (local, not pushed): plan 001 `ea95a4b`, plan 002 `e727e12`. 123 tests pass, analyze clean.
- Local-only spikes: spike/host-mode (`a117cdf`, `893cae7`: host mode under «Преамбулы» with preamble choice speaker/regular/custom), spike/evening-summary (`c84f9b9`). `stash@{0}` = memory note for spike branch.
- Devices: phone EQUS8HAMWCINX8CM and tablet HA228AJF run the spike/host-mode build; system keyguard locked, do not unlock.
- Uncommitted on purpose: deletion of tool/icons.cjs, plans/PR-*.md, tool/slim-epub.ps1, tool/ui.ps1 (tool/ is never committed).
- Plans: 001, 002, 004, 006-013, 015 DONE; 014 DONE except screenshots; 003, 005 TODO.
- Plan 004 DONE: lib/file_limits.dart readPickedFile (lengthSync early reject + streamed cap), constants maxEpubBytes/maxPreambleDocumentBytes/maxBackupBytes (128 MiB), callers catch FileTooLargeException; test/file_limits_test.dart (6). 129 tests pass.
- Next concrete step: plan 003 (release signing — ask user for keystore, do not invent); then 005 (Android JVM unit tests, depends on 003). Push ux/001-002 and open PR when the user asks.
- Test tip: unlock in widget tests needs runAsync polling because `password()` runs via `compute`.