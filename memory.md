# Project Memory & Autopilot State

## Параметры цикла
- Лимит: 8 часов непрерывной работы.
- Модель: `pplx_asi_deepseek_v4_1_flash_1214` (`effort: high`).
- Прогресс фич: 10 / 10 (фича 1 закоммичена `ab4e4ac`; фича 2 — `4c1504a`; фича 3 — `71c79b6`; фича 4 — `ef2b769`; фича 5 — `e280eed`; фича 6 — `21cfb44`; фича 7 — `1f50923`; фича 8 — `395d028`; фича 9 — `f136502`; фича 10 — `b2ff633`). Цикл 10/10 завершён; дополнительный инкремент «Резервная копия под контролем» — DONE (`319c8cc`). Следующий шаг — решение пользователя о версии/публикации. Инкремент «Стереть все данные» (оценка 7/10) — DONE (`fdb8c22`; тесты на внешний вид, ежедневники, импорт книг и таймер — `614cf8f`). Инкремент «Вход по отпечатку» (оценка 8/10) — DONE (`659beae`; analyze чист, Dart-тесты 306 + 8 skipped, Kotlin-тесты 38, debug-сборка android-arm64 зелёная). Расширение покрытия тестами «Путешествие и шаги» — DONE (`3529855`, `b3b7a33`; analyze чист, Dart-тесты 323 + 8 skipped, покрытие 88,4% (6350/7180), debug-сборка android-arm64 зелёная). Инкремент «Мои собрания» — DONE (`991a644`; доработка «Повторить» для ошибки напоминания — `69e2842`; analyze чист, Dart-тесты 347 + 8 skipped, Kotlin-тесты 56, debug-сборка android-arm64 зелёная). Расширение покрытия тестами (vault, чтение, напоминания, недельный обзор) — DONE (`9b33b62`; +25 тестов: 372 passed + 8 skipped, analyze чист, покрытие 90,8% (6839/7530), debug-сборка android-arm64 зелёная). Инкремент «Шаг дня» (оценка 10/10) — DONE (`b5009e2`; analyze чист, Dart-тесты 383 + 8 skipped, Kotlin-тесты 57, debug-сборка android-arm64 зелёная). Расширение покрытия тестами (план недель, карта частей, экспорт преамбул, восстановление по ключу) — DONE (`1eb4979`; +11 тестов: 396 passed + 8 skipped, analyze чист, debug-сборка android-arm64 зелёная). Следующий шаг — решение пользователя о следующей фиче/публикации.
- Версия в `pubspec.yaml`: `2.1.0+12`; последний тег и GitHub Release — `v2.1.0`. Мажорный релиз `vX.0.0` в этой итерации НЕ достигался (версия не поднималась), поэтому сборка всех платформ, `git push` и `gh release create` не выполнялись.
- Ветка: `ux/reader-redesign` (HEAD `1eb4979`, впереди `origin/ux/reader-redesign` на 27 коммитов; push не делался).
- Намеренно не закоммичено (AGENT.md): `memory.md`, `AGENT.md`, `autopilot.ps1`, `.autopilot-last.ndjson`, `plans/`, `skills/`, `tool/slim-epub.ps1`, `tool/ui.ps1`, `android/build/`. Чужое удаление `tool/icons.cjs` не трогать и не стейджить.

## Очередь задач и журнал
- [x] Фича 1: «Провести собрание» — гид ведущего. Статус: DONE (`ab4e4ac`; debug-сборка android-arm64 зелёная).
- [x] Фича 2: «Итог дня» — вечерняя карточка на главном. Статус: DONE (`4c1504a`; тесты и debug-сборка android-arm64 зелёные).
- [x] Фича 3: «Надёжный прогресс ведущего» — сохранение отметок этапов между запусками. Статус: DONE (`71c79b6`; analyze и тесты зелёные, debug-сборка android-arm64 зелёная).
- [x] Фича 4: «Напоминание „Итог дня“» — третий слот напоминаний и страница сводки. Статус: DONE (`ef2b769`; analyze, Dart- и Kotlin-тесты зелёные, debug-сборка android-arm64 зелёная).
- [x] Фича 5: «Надёжный таймер в фоне» — foreground service отсчёта. Статус: DONE (`e280eed`; analyze, Dart-тесты (170 + 8 skipped) и Kotlin-тесты (34) зелёные, debug-сборка android-arm64 зелёная).
- [x] Фича 6: «Импорт преамбулы без заминок» — фоновый разбор DOCX/ODT и состояния загрузки/ошибки/повтора. Статус: DONE (`21cfb44`; analyze, Dart-тесты (172 + 8 skipped) и debug-сборка android-arm64 зелёные).
- [x] Фича 7: «Шаблоны группы» — именованные шаблоны преамбулы и времени высказываний в режиме ведущего. Статус: DONE (`1f50923`; analyze, Dart-тесты (182 + 8 skipped) и debug-сборка android-arm64 зелёные).
- [x] Фича 8: «Устойчивый запуск хранилища» — повреждённая или пропавшая книга не блокирует приложение. Статус: DONE (`395d028`; analyze, Dart-тесты (193 + 8 skipped) и debug-сборка android-arm64 зелёные).
- [x] Фича 9: «Прошлые итоги» — история «Итога дня» за 14 дней и автопоказ «Итога дня» для набора «Я новичок». Статус: DONE (`f136502`; analyze, Dart-тесты (200 + 8 skipped) и debug-сборка android-arm64 зелёные).
- [x] Фича 10: «Показ „Итога дня“ на главной» — переключатель «Показывать на главной» в настройках «Итог дня» и плитка «Итог дня» в «Данных и доступе». Статус: DONE (`b2ff633`; analyze, Dart-тесты (204 + 8 skipped) и debug-сборка android-arm64 зелёные).
- [x] Инкремент «Резервная копия под контролем» — статус последнего сохранённого файла копии, явное копирование ключа с предупреждением и запасным вариантом при ошибке буфера. Статус: DONE (`319c8cc`; analyze, Dart-тесты (229 + 8 skipped) и debug-сборка android-arm64 зелёные).
- [x] Инкремент «Стереть все данные» (оценка 7/10) — полный локальный сброс: записи, книги, пароль, настройки и ключ шифрования; подтверждение словом «СТЕРЕТЬ». Статус: DONE (`fdb8c22`).
- [x] Инкремент «Вход по отпечатку» (оценка 8/10) — биометрическая разблокировка интерфейса на Android 9+ (системный `BiometricPrompt`, без новых зависимостей); пароль остаётся запасным входом. Статус: DONE (`659beae`; analyze, Dart-тесты (306 + 8 skipped), Kotlin-тесты (38) и debug-сборка android-arm64 зелёные).
- [x] Инкремент «Покрытие тестами: путешествие и шаги» — тесты чтения дня, внешних ссылок, выбора вопросов, малой группы, очереди, кругов, дорожки родителя и упражнений шагов; исправлен `setState`, возвращавший `Future`. Статус: DONE (`3529855`, `b3b7a33`; analyze, Dart-тесты (323 + 8 skipped), покрытие 88,4% и debug-сборка android-arm64 зелёные).
- [x] Инкремент «Мои собрания» (оценка 9/10) — личное расписание групп (день, время, место или ссылка), ближайшее собрание на вкладке «Группы» и напоминания на Android. Статус: DONE (`991a644`; analyze, Dart-тесты (346 + 8 skipped, из них 23 новых), Kotlin-тесты (56, из них 18 новых) и debug-сборка android-arm64 зелёные; доработка «Повторить» для ошибки напоминания — `69e2842`, Dart-тесты 347 + 8 skipped, debug-сборка android-arm64 зелёная).
- [x] Инкремент «Шаг дня» (оценка 10/10) — следующий неотвеченный вопрос текущего шага на главной, ответ в одно касание и напоминание «Шаг дня». Статус: DONE (`b5009e2`).

## Фича 1/10 — «Провести собрание» (гид ведущего)

### Зачем
Ведущему собрания приходится жонглировать пятью экранами: официальная преамбула, тексты
чтений, таймер, блокнот. Все кирпичи уже есть в приложении, но нет одного экрана, который
ведёт по порядку этапов и открывает нужный текст/инструмент в одно касание. Это самый
крупный незакрытый сценарий вкладки «Группы» (дизайн-спайк 014, `docs/design/host-mode.md`).

### Решения (ответы на открытые вопросы из дизайн-дока)
1. Порядок этапов — как в официальном формате (`sample-meeting-format`, пункты 0/4/5/11/15/17/22):
   Открытие → Чтения → Новичкам и правила → Высказывания → Седьмая Традиция → Объявления → Завершение.
2. Этап «Чтения» предлагает и «Проблему», и «14 характерных особенностей» (плюс «Решение», «12 Шагов»).
3. Спикерское собрание: ведущий выбирает преамбулу чипами «Официальная / Спикерская / своя»;
   выбор хранится в `_host_preamble` (pref, не экспортируется).
4. Таймер: пресеты «2 / 3 / 4 / 5 мин» в верхней карточке; применяются через
   `meetingTimer.reset` (как на странице таймера — только когда отсчёт не идёт) и сохраняются
   как `_timer`. Автостарт таймера при открытии этапа 4 — нет (решение ведущего).
5. Название «Провести собрание», первая плитка вкладки «Группы» (и в публичном режиме тоже).

### Архитектура / границы
- `lib/host_mode.dart` (`part of 'main.dart'`): `HostStage`, `hostStages`, выбор преамбулы
  (`hostChoices`, `hostChoice`, `hostChoiceLabel`, `openHostText`), пресеты таймера
  (`hostSharePresets`, `applyHostSharePreset`), `hostMode()`/`HostMode` (StatefulWidget:
  отметки и текущий этап — только в памяти экрана; `public` скрывает свой блокнот и свои преамбулы).
- `lib/main.dart`: `part 'host_mode.dart';`.
- `lib/reading.dart`: плитка «Провести собрание» первой в `resources()`.
- `test/host_mode_test.dart`: индексы этапов, выбор/сброс преамбулы, публичный режим,
  пресет таймера, отметки и финальное сообщение, a11y-гайдлайны.

### Non-goals
- Сохранение прогресса между запусками (вариант 2 из дизайна, pref `_host`) — отложено.
- Шаблоны на группу (вариант 3) — отложено.
- Автозапуск таймера, авто-переключение на спикерскую преамбулу по типу собрания — отложено.

### Верификация
- `flutter analyze`
- `flutter test`
- Далее по AGENT.md: `flutter build apk --release --split-per-abi` (android-arm64) и коммит.
  Внимание: локального `android/key.properties` нет — release-сборка без него падает по
  замыслу плана 003 (см. `docs/android-release-signing.md`); не выдумывать ключ.

### Журнал
- 2026-12-27: план записан, начата реализация ядра.
- 2026-12-27: ядро реализовано.
  - `lib/host_mode.dart` (новый): `HostStage`/`hostStages` (7 этапов, пункты формата 0/4/5/11/15/17/22),
    выбор преамбулы (`hostChoices`/`hostChoice`/`hostChoiceLabel`/`openHostText`, pref `_host_preamble`,
    в public только Официальная/Спикерская), пресеты таймера (`hostSharePresets = [120,180,240,300]`,
    `applyHostSharePreset` не трогает идущий таймер), `hostMode()`/`HostMode` (отметки и текущий этап
    в памяти экрана, прогресс «Пройдено N из 7», «Сбросить отметки», финальная карточка
    «Возвращайтесь! Программа работает!», в public скрыты свои преамбулы и «Личный блокнот»).
  - `lib/main.dart`: `part 'host_mode.dart';`.
  - `lib/reading.dart`: `resources()` — плитка «Провести собрание» первой, затем `Divider`.
  - `test/host_mode_test.dart` (новый, 11 тестов): индексы этапов, отметки/сброс, открытие формата
    с нужного пункта (старт 12 из 26), спикерская/своя преамбула, public-режим, пресет таймера,
    завершающая карточка, гайдлайны доступности (labeledTapTarget/androidTapTarget).
  - Пришлось поправить существующие тесты: `test/groups_test.dart` (tap-хелпер докручивает ленивый
    список: новая плитка сдвинула «12 Шагов» ниже сгиба; после pageBack возвращает список к началу)
    и `test/experience_test.dart` (та же прокрутка к «12 Шагов» в публичном списке).
  - Проверено: `flutter analyze` — No issues found; `flutter test` — 143 passed, 8 skipped (было 132).
  - Изменённые файлы: `lib/host_mode.dart` (new), `lib/main.dart`, `lib/reading.dart`,
    `test/host_mode_test.dart` (new), `test/groups_test.dart`, `test/experience_test.dart`.
  - 2026-12-27 (продолжение): `dart format lib/host_mode.dart test/host_mode_test.dart`; повторно `flutter analyze` — No issues found;
    `flutter test` — 143 passed, 8 skipped; `flutter build apk --debug --target-platform android-arm64` — успешно
    (release недоступен без `android/key.properties`, ключ не выдумывать, см. `docs/android-release-signing.md`).
  - Коммит `ab4e4ac` `feat: guided host mode for meeting stages` (6 файлов: `lib/host_mode.dart`, `lib/main.dart`,
    `lib/reading.dart`, `test/host_mode_test.dart`, `test/groups_test.dart`, `test/experience_test.dart`).
    memory.md, AGENT.md, plans/, skills/, autopilot-служебные файлы не коммичены.
  - Статус фичи 1: DONE. Следующий шаг: фича 2 — «Итог дня» (дизайн `docs/design/evening-summary.md`, прототип `spike/evening-summary`).
  - Опционально позже: сохранение прогресса между запусками (pref `_host`), скриншоты экрана, плитка/подсказка на главной.

## Фича 2/10 — «Итог дня» (вечерняя карточка на главном)

### Зачем
Необязательная мягкая карточка вечером закрывает день словами самого пользователя: что он
отметил сегодня, метки ситуаций и одна цитата из избранного. Без оценок, серий и чувства
вины. Дизайн: `docs/design/evening-summary.md`, прототип `spike/evening-summary` (`c84f9b9`,
не мержился — переписан начисто под текущую кодовую базу).

### Решения
1. Копирайт — вариант A: заголовок «Итог дня», «Вы отметили: …», пустой день
   «Сегодня без записей — это тоже нормально.», запись без чувств — «Вы сегодня нашли время для себя.».
2. Час показа настраивается: `_evening_hour` (по умолчанию 19), пресеты 16:00–23:00 на странице
   «Итог дня» (открывается тапом по строке блока в «Настроить главный экран»); мусор/вне 0..23 → 19.
3. Строго opt-in: блок `evening` есть в `homeBlocks`, но НЕ в `homeDefault`.
4. «Что сегодня помогло?» → `startExercise('thanks')` (существующее упражнение).
5. Цитата дня — только из `favorite:`: id сортируются, выбор по индексу дня (стабильна в течение
   дня); битые/пустые избранные пропускаются.
6. Чувства и метки — только из записей за сегодня, хронологически; чувства дедуплицируются без
   учёта регистра; метки сортируются; пустые и битые записи не считаются и не роняют карточку.

### Архитектура / границы
- `lib/evening.dart` (новый, `part of 'main.dart'`): `eveningHourDefault`, `eveningHours`,
  `eveningHour`, `eveningHourLabel`, `DaySummary`, `daySummary`, `eveningQuote`, `showEvening`,
  `hideEvening`, `eveningSettings()`, `EveningSummary` (StatefulWidget; скрытое состояние —
  `SizedBox.shrink()`, перерисовка по resume и раз в 30 с для появления в нужный час).
- `lib/main.dart`: `part 'evening.dart';`.
- `lib/home_blocks.dart`: блок `evening: 'Итог дня'`, ветка в `home()`, подзаголовок
  «После HH:00 • изменить время» и `onTap → eveningSettings` у строки блока в `homeBuilder`.
- `docs/design/evening-summary.md`: статус implemented, раздел «Decisions (implemented)».
- `test/evening_test.dart` (новый, 15 тестов): сбор за день/дедуп/порядок, пустой день/запись без
  чувств/битые данные, стабильность цитаты, битые избранные и пропуск битых до целой, порядок
  записей без timestamp в id по времени строки, окно показа/скрытие/настройка часа/приватность
  экспорта, 4 состояния карточки, сокращение длинных списков чувств/меток, переход в благодарности
  и обновление карточки, a11y-гайдлайны + крупный шрифт, страница настроек и включение блока.

### UI/UX (skills/ui-ux-excellence)
- Иерархия: один мягкий CTA-текст «Что сегодня помогло?» + вторичное «Скрыть до завтра»; иконка
  луны и `titleMedium` как заголовок (Semantics header).
- Сетка 4/8: карточка `fromLTRB(4, 12, 4, 4)`, контент с отступом 12 (итого 16), зазоры 4/8/12.
- Доступность: кнопки `minimumSize 48×48`, цвета из `colorScheme` (`onSurfaceVariant` для меток,
  контраст AA), `Wrap` кнопок и текста — без переполнений на 320 dp и масштабе шрифта 2×.
- Состояния: скрыто / пустой день / запись без чувств / чувства+метки / цитата есть/нет; данные
  локальные и синхронные, поэтому loading не нужен, а битые записи деградируют безопасно (без
  падения и без ложной ошибки). Скрытие мгновенное (setState + pref).
- Приватность: карточка только на разблокированной главной; `_evening_hour`/`_evening_seen`
  начинаются с `_` → не экспортируются и не синхронизируются.

### Non-goals
- Системное напоминание про «Итог дня» (слот в `lib/reminders.dart`) — отложено.
- Автопоказ для «Я новичок» и сохранение истории итогов — отложено.

### Верификация
- `flutter analyze` — No issues found.
- `flutter test` — 158 passed, 8 skipped (было 155 passed; +3 теста в `test/evening_test.dart`).
- `flutter build apk --debug --target-platform android-arm64` — успешно (22:01),
  `build/app/outputs/flutter-apk/app-debug.apk`. Release-сборка без `android/key.properties`
  недоступна по замыслу плана 003 — ключ не выдумывать.
- Версия: `pubspec.yaml` — `2.1.0+12`, последний тег — `v2.1.0` → мажорный релиз не достигнут,
  push/release не выполнялись.

### Журнал
- 2026-12-27: фича 2 реализована целиком (`lib/evening.dart`, `lib/home_blocks.dart`, `lib/main.dart`,
  `docs/design/evening-summary.md`, `test/evening_test.dart`); `dart format`; analyze чисто;
  полный `flutter test` зелёный; debug APK android-arm64 собран.
- 2026-12-27 (завершение): дописаны 3 теста (`test/evening_test.dart`, теперь 15):
  пропуск битых/пустых избранных при наличии целой цитаты; хронологический порядок записей
  без timestamp в id (fallback на `t` строки); сокращение >6 чувств/меток с многоточием.
  Тест на пропуск битых избранных выявил расхождение с дизайном: `eveningQuote` возвращала
  `null`, если слот дня попадал на битое избранное. Исправлено: перебор избранных по кругу
  от слота дня до первой валидной цитаты (`lib/evening.dart`).
- Проверки: `flutter analyze` — No issues found; `flutter test` — 158 passed, 8 skipped;
  `flutter build apk --debug --target-platform android-arm64` — успешно, `app-debug.apk`.
- Коммит `4c1504a` `feat: add gentle evening summary home card` (5 файлов: `lib/evening.dart` (new),
  `lib/main.dart`, `lib/home_blocks.dart`, `docs/design/evening-summary.md`, `test/evening_test.dart` (new),
  трейлер `Co-authored-by: Perplexity Autopilot <autopilot@local>`). `memory.md` и служебные файлы
  не закоммичены.
- Статус фичи 2: DONE. Открытых блокеров нет.
- Следующий конкретный шаг: фича 3 — изучить `plans/PR-*.md` и `docs/design/`, выбрать следующую
  самую ценную задачу, записать план в `memory.md` и реализовать. Релизных действий (push, тег,
  GitHub Release) не требуется, пока версия не станет `vX.0.0`.

## Фича 3/10 — «Надёжный прогресс ведущего» (сохранение отметок host mode)

### Зачем
Гид ведущего (`lib/host_mode.dart`) хранит отметки этапов и текущий этап только в памяти экрана:
при блокировке телефона, сворачивании или перезапуске приложения посреди собрания прогресс
теряется, и ведущему приходится заново вспоминать, что уже пройдено. Дизайн
(`docs/design/host-mode.md`, «Options for the full build», вариант 2) предлагает хранить прогресс
в приватной записи `_host` и очищать его через 6 часов. Это прямое продолжение фичи 1, самое
дешёвое и полезное в реальном сценарии собрания; альтернативы (напоминание «Итог дня», foreground
service таймера, парсинг DOCX/ODT вне UI-изолята) либо меньше влияют на сценарий, либо слишком
рискованны для ядра одной итерации.

### Решения
1. Запись `_host`: `{ 'ts': ms, 'done': [индексы этапов], 'current': индекс }`; `_`-префикс
   исключает её из экспорта, резервной копии и LAN-синхронизации (vault.dart).
2. TTL — 6 часов от последнего изменения отметок (`ts`): `elapsed > 6h` или `ts` в будущем
   (перевод часов назад) → запись игнорируется, старое собрание не «протекает» в новое.
3. Валидация при загрузке: битые типы → `null`; индексы `done` вне `0..6` и не-int
   отбрасываются, дубликаты схлопываются; `current` зажимается в `0..6`.
4. Публичный (заблокированный) режим не читает и не пишет `_host` — прогресс там по-прежнему
   живёт только до выхода с экрана (приватность: заблокированный экран не показывает, что
   недавно шло приватное собрание).
5. Сохранение — при каждой мутации: отметка/снятие этапа, выбор текущего этапа тапом, сброс
   отметок (`Сбросить отметки` удаляет `_host`). Текст-подсказка на экране разный для режимов.
6. Non-goals: шаблоны на группу (вариант 3 `hostTemplate:<uid>`), автопереход на спикерскую
   преамбулу, синхронизация прогресса между устройствами.

### Архитектура / границы
- `lib/host_mode.dart`: `hostProgressTtl`, `HostProgress` (done/current), `loadHostProgress([now])`,
  `saveHostProgress(done, current, [now])`, `clearHostProgress()`; `_HostModeState.initState`
  восстанавливает прогресс в приватном режиме, `toggleDone`/`selectCurrent`/`resetProgress`
  сохраняют или очищают запись, подсказка под прогрессом зависит от `widget.public`.
- `docs/design/host-mode.md`: статус implemented и раздел «Decisions (implemented)».
- `test/host_mode_test.dart`: unit-тесты TTL/валидации/раундтрипа и виджет-тесты восстановления
  после ухода с экрана, сброса, истечения срока, публичного режима и приватности экспорта.

### Верификация
- `flutter analyze`
- `flutter test`
- `flutter build apk --debug --target-platform android-arm64`
- Коммит `feat:` после зелёных проверок (release без `android/key.properties` недоступен).

### Журнал
- 2026-12-27: план записан, начата реализация ядра.
- 2026-12-27 (завершение): ядро реализовано.
  - `lib/host_mode.dart`: `hostProgressTtl` (6 ч), `HostProgress`, `loadHostProgress([now])`,
    `saveHostProgress(done, current, [now])`, `clearHostProgress()`; `_HostModeState` в
    `initState` восстанавливает `_host` только в приватном режиме, `toggleDone`/`selectCurrent`
    сохраняют запись, `resetProgress` удаляет её; в публичном режиме `_host` не читается и не
    пишется. Подсказка под прогрессом: «Отметки хранятся 6 часов.» / в public —
    «Отметки живут до выхода с экрана.» (обе в одну строку на 360 dp, чтобы первая карточка
    этапа осталась над сгибом).
  - `docs/design/host-mode.md`: статус implemented, раздел «Decisions (implemented)» и
    «Implementation notes».
  - `test/host_mode_test.dart`: +6 тестов (раундтрип/TTL/очистка, битые записи и чистка
    индексов/current, исключение `_host` из экспорта, восстановление после ухода с экрана и
    обновление отметки, истёкший прогресс и сброс, изоляция публичного режима).
  - Проверено: `dart format`; `flutter analyze` — No issues found; `flutter test` — 164 passed,
    8 skipped (было 158); `flutter build apk --debug --target-platform android-arm64` — успешно
    (`build/app/outputs/flutter-apk/app-debug.apk`). Release без `android/key.properties`
    недоступен, ключ не выдумывать.
  - Коммит `71c79b6` `feat: persist host mode checklist progress for six hours` (3 файла:
    `lib/host_mode.dart`, `test/host_mode_test.dart`, `docs/design/host-mode.md`; трейлер
    `Co-authored-by: Perplexity Autopilot <autopilot@local>`). `memory.md` и служебные файлы
    не закоммичены; чужое удаление `tool/icons.cjs` не тронуто.
- Статус фичи 3: DONE. Открытых блокеров нет.
- Следующий конкретный шаг: фича 4 — выбрать следующую самую ценную задачу из списка
  кандидатов (напоминание «Итог дня», foreground service таймера, парсинг DOCX/ODT вне
  UI-изолята, шаблоны host mode на группу), записать план в `memory.md` и реализовать ядро.
  Push/тег/GitHub Release не требуются, пока версия не станет `vX.0.0`.

## Фича 4/10 — «Напоминание „Итог дня“» (третий слот + страница сводки)

### Зачем
Карточка «Итог дня» (фича 2, `lib/evening.dart`) стоит только на главной и только после
`_evening_hour`, а в дизайне (`docs/design/evening-summary.md`) был отложен слот напоминания
в `lib/reminders.dart`. Третий слот «Итог дня» закрывает этот non-goal: мягкое ежедневное
напоминание приводит на отдельную страницу со сводкой дня, не зависящую от часа карточки и
её скрытия. Самый дешёвый кандидат из списка, риск для ядра минимальный.

### Решения
1. «Итог дня» — третий слот (`_slots` индекс 2) после «Чтение дня» и «Вечерняя инвентаризация»;
   по умолчанию выключен, как и остальные.
2. Время по умолчанию при включении — `eveningHour() * 60` (час карточки на момент включения;
   по умолчанию 19:00). Позднейшее изменение `_evening_hour` уже настроенное напоминание не
   двигает — напоминание и карточка независимы.
3. Тап по подсказке «Итог дня» на вкладке «Сегодня» помечает `_seen:2` и открывает
   `eveningPage()` — отдельную страницу «Итог дня» с той же карточкой (`EveningCard`), без
   заголовка и без «Скрыть до завтра», с действием «Что сегодня помогло?» и ссылкой «Когда
   показывать на главной» → `eveningSettings()`. Работает даже днём/при скрытой карточке.
4. `eveningSettings()` получил ссылку «Настроить напоминание» → `reminders()`.
5. Android `DailyReminder`: `SLOT_COUNT = 3` (слоты 0..2), alarm requestCode = slot,
   notification id = 320 + slot (322 для «Итог дня»), текст уведомления прежний нейтральный.
   Слоты вне 0..2 отклоняются/игнорируются.
6. Non-goals: синхронизация времени напоминания с `_evening_hour` после включения,
   отдельный текст системного уведомления, напоминание для «Вечерняя инвентаризация» и др.

### Архитектура / границы
- `lib/evening.dart`: `EveningCard` (StatelessWidget: `summary`, `onHide`, `showHeader`) —
  общая презентация для главной и страницы; `EveningSummary` теперь только управляет
  видимостью/таймером и отдаёт `EveningCard`; `eveningPage()` — destination напоминания;
  в `eveningSettings()` добавлена кнопка «Настроить напоминание».
- `lib/reminders.dart`: `_slots` из трёх подписей; `reminderDefaultMinute(slot)` (540 / 1260 /
  `eveningHour() * 60`); `pickReminder` берёт дефолт оттуда; в `TodayPrompts` ветка `i == 2`
  → `eveningPage()`.
- `android/.../DailyReminder.kt`: `SLOT_COUNT = 3`, `0 until SLOT_COUNT` в `configure`/`restore`/
  `onReceive`.
- `docs/design/evening-summary.md`: пункт в «When it appears», решение 6, раздел
  «Reminder slot (implemented)», обновлённые implementation notes.
- `test/reminders_test.dart` (новый, 6 тестов): слот 2 (дефолт от `eveningHour()`, `isDue`,
  независимость от `_evening_seen`, приватность экспорта); тап по подсказке открывает сводку
  даже при скрытой карточке/часе 23, `_seen:2`, отсутствие «Скрыть до завтра», ссылка на
  настройки часа; пустой вечер; a11y-гайдлайны страницы; включение/выключение третьего слота
  в «Настройки → Напоминания» (диалог времени стартует с 21:00 при `_evening_hour=21`,
  пишет `_reminder:2 = 1260`, выключение → `-1`, слоты 0/1 не тронуты); переход
  «Итог дня» → «Настроить напоминание».
- `android/app/src/test/kotlin/.../DailyReminderTest.kt`: +5 тестов (слот 2 планирует alarm
  requestCode=2 и пишет slot2; restore возвращает слоты 0 и 2; onReceive слота 2 даёт
  уведомление 322 и перепланирует; configure отклоняет слоты 3 и -1; onReceive игнорирует
  неизвестный слот). `setUp` отключает и слот 2.

### Верификация
- `dart format` (lib/evening.dart, lib/reminders.dart, test/reminders_test.dart).
- `flutter analyze` — No issues found.
- `flutter test` — 170 passed, 8 skipped (было 164 passed, 8 skipped; +6 тестов).
- `android\gradlew.bat :app:testDebugUnitTest --console=plain --no-daemon` — BUILD SUCCESSFUL,
  26 нативных тестов (DailyReminderTest — 10, DailyReminderNextTest — 5, Timer* — 11).
  Важно: общий `testDebugUnitTest` из `android/` тянет тесты плагина `android_file_picker`
  и падает на `PickerPathsTest` (ожидания путей Windows), это не наши тесты — запускать
  только `:app:testDebugUnitTest`.
- `flutter build apk --debug --target-platform android-arm64` — успешно,
  `build/app/outputs/flutter-apk/app-debug.apk`. Release недоступен без
  `android/key.properties` (ключ не выдумывать, см. `docs/android-release-signing.md`).
- Версия `2.1.0+12` → мажорный релиз не достигнут; push/тег/GitHub Release не выполнялись.

### Журнал
- 2026-12-27: фича 4 реализована и закоммичена `ef2b769` `feat: add evening summary reminder slot`
  (6 файлов: `lib/evening.dart`, `lib/reminders.dart`, `test/reminders_test.dart` (new),
  `docs/design/evening-summary.md`, `android/.../DailyReminder.kt`,
  `android/.../DailyReminderTest.kt`; трейлер `Co-authored-by: Perplexity Autopilot <autopilot@local>`).
  `memory.md`, `AGENT.md`, `plans/`, `skills/`, `tool/*`, `.autopilot*`, `android/build/` не
  закоммичены; чужое удаление `tool/icons.cjs` не тронуто.
- Статус фичи 4: DONE. Открытых блокеров нет.
- Следующий конкретный шаг: фича 5 — выбрать следующую самую ценную задачу из кандидатов
  (foreground service таймера, парсинг DOCX/ODT вне UI-изолята, шаблоны host mode на группу
  `hostTemplate:<uid>`), записать план в `memory.md` и реализовать ядро. Push/тег/GitHub
  Release не требуются, пока версия не станет `vX.0.0`.

## Фича 5/10 — «Надёжный таймер в фоне» (foreground service отсчёта)

### Зачем
Таймер высказываний (`MeetingTimer`, `lib/timer.dart`) — главный инструмент ведущего на этапе
высказываний. На собрании телефон обычно лежит с заблокированным экраном или открыт другой
экран (текст ведущего, читалка). На Android 11+ фоновый процесс приложения через несколько
секунд становится cached и замораживается: Dart-изолят с `Timer.periodic` и `Stopwatch`
перестаёт тикать, поэтому сигнал «Время вышло» (уведомление и вибрация) не срабатывает вовремя,
а плавающий кружок замирает. Тикающий отсчёт в шторке рисует системный chronometer, а
`timerNotify` и так вызывается только на сменах состояния. Foreground service с тихим
уведомлением и partial wake lock держит процесс активным, пока идёт отсчёт. Кандидат возглавлял
очередь: сильнее влияет на реальный сценарий собрания, чем парсинг DOCX/ODT вне UI-изолята и
шаблоны host mode на группу.

### Решения
1. Новый `TimerForegroundService` (Kotlin) живёт только пока таймер реально идёт (`running`);
   пауза, сброс и окончание его останавливают. Владелец состояния отсчёта по-прежнему Dart.
2. Тип FGS — `specialUse`: права `FOREGROUND_SERVICE` и `FOREGROUND_SERVICE_SPECIAL_USE`,
   `<service android:foregroundServiceType="specialUse">` с
   `<property android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE"
   android:value="meeting_sharing_timer"/>`. На API 34+ `startForeground(id, n,
   FOREGROUND_SERVICE_TYPE_SPECIAL_USE)`, на более старых — 2-аргументный `startForeground`.
3. Уведомление FGS — то же тихое статусное уведомление id 410 (`TimerNotifier.status(...)`,
   канал «Таймер», `IMPORTANCE_LOW`, chronometer). `status` строит уведомление независимо от
   разрешения POST_NOTIFICATIONS (нужно для `startForeground`), `show(...)` по-прежнему
   проверяет `allowed()`.
4. Пока сервис в foreground, уведомлением 410 владеет сервис: Dart не дублирует `timerNotify`,
   а обновляет уведомление при смене состояния через `timerForegroundUpdate` →
   `TimerNotifier.show` (новый выступающий, новая длительность).
5. Partial wake lock (`WAKE_LOCK`, тег `opora:timer`) берётся в `onStartCommand` и снимается
   в `onDestroy`: без него CPU засыпает при выключенном экране (light doze) и Dart-таймеры
   снова встают, даже если процесс не заморожен. Держится только во время отсчёта (максимум
   30 минут).
6. Dart `MeetingTimer`: `_foregroundActive` + `_syncForeground()` из `_syncNotification`
   (start → update → stop); при неактивном таймере в `init()` — `timerForegroundStop`.
   В `MainActivity.onDestroy` при `isFinishing` — остановка сервиса вместе с уведомлениями.
7. Если Android запретил старт FGS из фона (`ForegroundServiceStartNotAllowedException` и
   т.п.), нативный код глушит исключение: таймер продолжает работать как раньше, без падения.
8. FGS обязан показывать уведомление, даже если переключатель «Уведомления» выключен. Это
   тихое статусное уведомление «Таймер» без звука и вибрации; если уведомления приложению
   запрещены в системе, сервис всё равно работает, уведомление просто не показывается.
   На странице таймера (Android) — поясняющая карточка «Отсчёт не останавливается в фоне».

### Архитектура / границы
- `android/.../TimerNotifier.kt`: `status(...)` (сборка уведомления без проверки разрешения),
  `ONGOING_ID` доступен сервису (internal), `show(...)` использует `status(...)`.
- `android/.../TimerForegroundService.kt` (новый): `start/update/stop`, `onStartCommand`
  (startForeground + wake lock), `onDestroy` (release + `STOP_FOREGROUND_REMOVE`), флаг
  `running` для `update`.
- `android/.../MainActivity.kt`: методы канала `opora/timer` `timerForegroundStart`,
  `timerForegroundUpdate`, `timerForegroundStop`; остановка сервиса в `onDestroy`.
- `android/app/src/main/AndroidManifest.xml`: `FOREGROUND_SERVICE`,
  `FOREGROUND_SERVICE_SPECIAL_USE`, `WAKE_LOCK`, `<service>` с типом `specialUse`.
- `lib/timer.dart`: `_foregroundActive`, `_syncForeground()`, ветка в `_syncNotification`.
- `lib/meeting_tools.dart`: карточка-пояснение на странице таймера (Android).
- `android/.../TimerForegroundServiceTest.kt` (новый, Robolectric): старт кладёт intent
  сервиса, `startForeground` с id 410 и статусным уведомлением, stop останавливает сервис,
  wake lock берётся и снимается, `update` без запущенного сервиса не показывает уведомление,
  `TimerNotifier.status` строится без разрешения на уведомления.
- `docs/design/timer-foreground.md` (новый): проблема, решения, проверка.

### UI/UX (skills/ui-ux-excellence)
- Новых действий нет: сервис — деталь реализации; единственный видимый эффект — тихое
  статусное уведомление, пока идёт отсчёт (то же, что уже было у включённых «Уведомлений»).
- Карточка-пояснение: `ListTile` с иконкой и заголовком, текст из темы (контраст AA), без
  новых кнопок и тач-зон.
- Состояния: отсчёт идёт (FGS + уведомление), пауза (FGS остановлен, прежнее поведение),
  завершение (FGS остановлен, сигнал «Время вышло» как раньше), отказ ОС (деградация без
  ошибки в интерфейсе).

### Non-goals
- Нативный отсчёт и сигнал после смерти процесса (AlarmManager/`setExactAndAllowWhileIdle`).
- Отдельный переключатель FGS и отдельный канал уведомлений.
- Изменение частоты Dart-тикера в фоне.

### Верификация
- `flutter analyze`
- `flutter test`
- `android\gradlew.bat :app:testDebugUnitTest --console=plain --no-daemon`
- `flutter build apk --debug --target-platform android-arm64`
- Коммит `feat:` после зелёных проверок (release без `android/key.properties` недоступен).

### Журнал
- 2026-12-27: план записан, начата реализация ядра.
- 2026-12-27: ядро реализовано: `TimerNotifier.status(...)` + `TimerForegroundService.kt`
  (`specialUse`, права `FOREGROUND_SERVICE`/`FOREGROUND_SERVICE_SPECIAL_USE`/`WAKE_LOCK`,
  wake lock `opora:timer`), методы канала `timerForegroundStart/Update/Stop`, в
  `MainActivity.onDestroy` (при `isFinishing`) — остановка сервиса,
  `MeetingTimer._foregroundActive` и `_syncForeground()`, карточка-пояснение на странице
  таймера (Android), `docs/design/timer-foreground.md`.
- 2026-12-27: устранена гонка паузы: `stop()` при живом сервисе синхронно (на главном потоке)
  вызывает `stopForeground(STOP_FOREGROUND_REMOVE)` + `stopSelf()` — иначе поздний
  `onDestroy` сносил уведомление «Пауза», которое Dart постит сразу после
  `timerForegroundStop`; если сервис ещё не создан — `stopService`. Проверка тега wake lock
  из теста убрана (`WakeLock.getTag()` не входит в публичный SDK).
- 2026-12-27: проверки: `flutter analyze` — No issues found; `flutter test` — 170 passed,
  8 skipped; `:app:testDebugUnitTest` — 34 tests, 0 failed (новый `TimerForegroundServiceTest`
  — 8 тестов); `flutter build apk --debug --target-platform android-arm64` — успешно
  (`build/app/outputs/flutter-apk/app-debug.apk`).
- 2026-12-27: коммит `e280eed` (`feat: keep sharing timer running in background via foreground
  service`), 8 файлов: `lib/timer.dart`, `lib/meeting_tools.dart`,
  `android/app/src/main/AndroidManifest.xml`, `TimerNotifier.kt`, `TimerForegroundService.kt`,
  `MainActivity.kt`, `TimerForegroundServiceTest.kt`, `docs/design/timer-foreground.md`.
  Статус: DONE. Открытых блокеров нет. На устройстве вручную проверить: заблокированный экран →
  сигнал «Время вышло» вовремя; пауза → сервис остановлен, уведомление «Пауза» на месте.
  Следующий шаг: фича 6 — выбрать из кандидатов (парсинг DOCX/ODT вне UI-изолята, шаблоны
  host mode на группу `hostTemplate:<uid>`).

## Фича 6/10 — «Импорт преамбулы без заминок» (фоновая обработка DOCX/ODT + состояния импорта)

### Зачем
Импорт преамбулы из DOCX/ODT (`lib/preambles.dart`, `pickPreambleFile` →
`parsePreambleDocument`) выполнялся синхронно в UI-изоляте: распаковка ZIP и разбор XML
блокировали кадры при выборе файла, а на большом документе интерфейс «замирал» без
визуального отклика. Кроме того, экран выбора источника не показывал состояние обработки
и ошибку с возможностью повтора: при сбое пользователь не понимал, что произошло, и
должен был заново открывать страницу. Кандидат выбран как ограниченный по объёму и прямо
закрывающий находку #6 и требования UI/UX к состояниям загрузки/ошибки.

### Решения
1. Разбор документа вынесен в фоновый изолят через `compute`: `parsePreambleDocumentInBackground`
   вызывает `_parsePreambleDocumentTask([ext, bytes])`, которая возвращает `[error, lines]`.
   `FormatException` передаётся как текст сообщения и восстанавливается на UI-стороне с тем же
   текстом, что и раньше; синхронная `parsePreambleDocument` не изменилась (её используют тесты и
   возможные другие вызовы).
2. Для тестируемости добавлена точка подмены: `@visibleForTesting PreambleDocumentParser
   preambleDocumentParser = parsePreambleDocumentInBackground;` (typedef
   `Future<List<String>> Function(String ext, Uint8List bytes)`), `pickPreambleFile` вызывает её.
3. Экран источника текста (`_PreambleSourcePage`) получил состояния:
   - загрузка: `LinearProgressIndicator` с подписью (`Semantics(liveRegion: true)`), текст
     «Подготавливаю текст…» / «Читаю документ…» / «Читаю буфер обмена…» / «Готовлю текст…»,
     плитки источников заблокированы (`tile(..., enabled: !_busy)`), повторные тапы игнорируются;
   - ошибка: карточка `errorContainer` с текстом ошибки и кнопкой «Повторить» (иконка refresh,
     `minimumSize: Size(48, 48)`, цвет `onErrorContainer`), повтор перезапускает последнее действие;
   - успех: после разблокировки хранилища страница закрывается (`pop`) и открывается редактор
     (`editPreamble(..., focusFirst: false)`), как раньше.
4. Тексты ошибок: `FileTooLargeException`, `FormatException` (сообщение парсера), прочие —
   «Не удалось прочитать документ». Отмена выбора файла/пустой результат просто снимает состояние
   загрузки, без ошибки.

### Архитектура / границы
- `lib/preambles.dart`: `PreambleDocumentParser`, `preambleDocumentParser`,
  `parsePreambleDocumentInBackground`, `_parsePreambleDocumentTask`, `typedef _PreambleDraft`,
  переработанная `_PreambleSourcePage` (`_start`, `_retry`, `_busy`, `_busyLabel`, `_error`,
  `_lastPrepare`, `_lastLabel`).
- `lib/main.dart`: вспомогательная `tile()` получила необязательный флаг `enabled` (`onTap: null`
  и `enabled: enabled` у `ListTile`) — используется для блокировки плиток во время обработки.
- `test/preambles_test.dart`: юнит-тест фонового разбора DOCX (успех + сообщение `FormatException`),
  виджет-тест сценария импорта DOCX (загрузка, отмена, ошибка, повтор, редактор), с фиктивным
  `FilePickerPlatform` и подменой `preambleDocumentParser`.
- `test/lock_gate_test.dart`: ожидание результата фонового изолята через `runAsync`-опрос вместо
  мгновенной проверки.
- `docs/design/preamble-import.md`: проблема, решение, UI-состояния, верификация.

### UI/UX (skills/ui-ux-excellence)
- Иерархия: одно основное действие на экране не добавлялось; ошибка показывается на месте,
  кнопка «Повторить» — единственное действие в карточке ошибки.
- Сетка/тач-зоны: кнопка «Повторить» — минимум 48×48dp (`minimumSize: Size(48, 48)`); плитки
  остаются полноширинными `ListTile` (высота ≥ 56dp). Проверено `guidelinesLabeledTapTargetGuideline`
  и `androidTapTargetGuideline` в состояниях загрузки и ошибки.
- Доступность: ошибка — `errorContainer`/`onErrorContainer` (AA-контраст темы); прогресс
  объявляется через `Semantics(liveRegion: true)` с текстовой подписью; подписи читаемы скринридером.
- Состояния: загрузка (прогресс + текст + заблокированные плитки), ошибка (текст + повтор),
  успех (переход в редактор), отмена (тихий возврат к плиткам). Ранее этих состояний не было.
- Качество: разбор вне UI-изолята, мгновенный отклик на тап, без заглушек/TODO в интерфейсе.

### Non-goals
- Шаблоны host mode на группу (`hostTemplate:<uid>`) — отложено: в приложении нет хранилища групп,
  это отдельная крупная задача.
- Изменение форматов и сообщений парсера, фоновый импорт EPUB/иных документов, прогресс в процентах.
- Отмена уже запущенного фонового разбора (кнопки отмены нет; операция ограничена 5 МБ).

### Верификация
- `flutter analyze` — No issues found.
- `flutter test` — 172 passed, 8 skipped (было 170 passed, 8 skipped; +2 теста).
- `flutter build apk --debug --target-platform android-arm64` — успешно
  (`build/app/outputs/flutter-apk/app-debug.apk`). Release-сборка недоступна локально: нет
  `android/key.properties` (подпись не настроена намеренно).
- Коммит `feat:` после зелёных проверок; push/PR/релиз не выполнялись.

### Журнал
- 2026-12-27: выбран кандидат «парсинг DOCX/ODT вне UI-изолята» (шаблоны host mode на группу
  отложены как крупная задача без хранилища групп).
- 2026-12-27: реализовано: `parsePreambleDocumentInBackground` через `compute` и
  `preambleDocumentParser`, состояния загрузки/ошибки/повтора в `_PreambleSourcePage`,
  `enabled` у `tile()` в `lib/main.dart`, тесты в `test/preambles_test.dart` и
  `test/lock_gate_test.dart`, дизайн-док `docs/design/preamble-import.md`.
- 2026-12-27: проверки: `flutter analyze` — No issues found; `flutter test` — 172 passed,
  8 skipped (предсуществующее предупреждение о тач-цели в `test/experience_test.dart:317`
  не влияет на результат); `flutter build apk --debug --target-platform android-arm64` —
  успешно (`build/app/outputs/flutter-apk/app-debug.apk`, 91,2 с).
- 2026-12-27: коммит `21cfb44` (`feat: parse DOCX/ODT preambles off the UI isolate`), 5 файлов:
  `lib/main.dart`, `lib/preambles.dart`, `test/preambles_test.dart`, `test/lock_gate_test.dart`,
  `docs/design/preamble-import.md`. Статус: DONE. Открытых блокеров нет.
  Следующий конкретный шаг: фича 7 — изучить `plans/PR-ux-006-015.md` и `docs/design/`, выбрать
  следующую самую ценную задачу из оставшихся кандидатов (в т.ч. шаблоны host mode на группу
  `hostTemplate:<uid>` или иные пункты плана UX).

## Фича 7/10 — «Шаблоны группы» (режим ведущего)

### Зачем
Ведущий одной и той же группы каждую неделю выбирает одну и ту же преамбулу (официальную,
спикерскую или свою) и одно и то же время высказываний. Вариант 3 из `docs/design/host-mode.md`
(«Per-group templates», хранение `hostTemplate:<uid>`) закрывает эту повторяющуюся настройку
одним касанием, без отдельного хранилища групп: шаблон — это имя + преамбула + пресет таймера.

### Решения
1. Шаблон = `{name, preamble, share}`; `name` обязателен (trim, пустое имя → `ArgumentError`),
   `preamble` нормализуется через допустимые `hostChoices(public)`, `share` — из
   `hostSharePresets`, иначе `hostShareFallback = 180`.
2. Хранение — в зашифрованном хранилище под `hostTemplate:<randomKey()>`, поэтому шаблоны
   попадают в экспорт/резервную копию как свои преамбулы (в отличие от `_`-pref). Случайный id
   вместо `uid()` исключает коллизию двух шаблонов в одном тике часов.
3. Последний применённый шаблон запоминается в device-only `_host_template` (не экспортируется)
   ради подписи кнопки входа; удаление выбранного шаблона очищает pref.
4. Применение подставляет преамбулу (и пишет `_host_preamble`) и вызывает
   `applyHostSharePreset(t.share)`. Идущий таймер не сбрасывается: преамбула меняется,
   снизу сообщение «преамбула выбрана, таймер уже идёт».
5. Публичный (закрытый) режим скрывает вход в шаблоны, игнорирует `_host_template` и не пишет
   приватные prefs; преамбула всё равно ограничена `hostChoices(public)`.
6. Вход — иконка `Icons.groups_outlined` в строке заголовка «Преамбула собрания» (а не широкая
   кнопка), чтобы первая карточка этапа оставалась над сгибом на 360×780.
7. Редактор — отдельный `_HostTemplateEditor` (имя, чипы преамбулы и времени, подсказка),
   экран списка `hostTemplatesPage()` с пустым состоянием, применением, изменением и удалением
   через подтверждение.

### Архитектура / файлы
- `lib/host_mode.dart`: `hostTemplatePrefix`, `hostShareFallback`, `HostTemplate`,
  `hostTemplates()`, `saveHostTemplate(...)`, `deleteHostTemplate(id)`, `selectedHostTemplate()`,
  `hostTemplatesPage()`, `editHostTemplate()`, `_HostTemplateEditor`; в `_HostModeState` —
  поле `template`, `openTemplates()`, `applyTemplate(t)`, иконка входа в шапке.
- `test/host_mode_test.dart`: группа `Шаблоны группы` — 10 тестов (unit + widget).
- `docs/design/host-mode.md`: раздел «Templates (implemented, option 3)».
- `memory.md` не коммитится (правило AGENT.md).

### Non-goals
- Отдельное хранилище групп/участников и синхронизация шаблонов между устройствами.
- Автоподстановка шаблона по расписанию или выбор шаблона при старте собрания.
- Автосброс идущего таймера при применении шаблона.

### Верификация
- `flutter analyze` — No issues found.
- `flutter test test/host_mode_test.dart` — 27 passed.
- `flutter test` — 182 passed, 8 skipped (было 172 passed, 8 skipped; +10 тестов;
  предсуществующее предупреждение о тач-цели в `test/experience_test.dart:317` не влияет).
- `flutter build apk --debug --target-platform android-arm64` — успешно
  (`build/app/outputs/flutter-apk/app-debug.apk`, 62,9 с). Release-сборка недоступна локально:
  нет `android/key.properties` (см. `docs/android-release-signing.md`). Kotlin-тесты не
  запускались: Android-код не менялся.
- Версия `2.1.0+12` не поднималась, мажорный релиз `vX.0.0` не достигнут: все платформы не
  собирались, push/tag/GitHub Release не выполнялись.

### Журнал
- 2026-12-27: выбран кандидат «шаблоны host mode на группу» (вариант 3 дизайн-дока).
- 2026-12-27: реализованы слой данных, экран списка, редактор, вход в шапке и применение в
  `_HostModeState`; тесты и дизайн-док обновлены.
- 2026-12-27: первый прогон выявил 4 упавших теста: два — кнопка входа сдвигала первый этап за
  пределы 360×780 (перенесена в шапку как `IconButton`), один — коллизия id из `uid()` (заменено
  на `randomKey()`), один — незавершённый таймер в тесте идущего таймера (останавливается в теле
  теста).
- 2026-12-27: коммит `1f50923` (`feat: add per-group meeting templates to host mode`), 3 файла:
  `lib/host_mode.dart`, `test/host_mode_test.dart`, `docs/design/host-mode.md`. Статус: DONE.
  Открытых блокеров нет.
  Следующий конкретный шаг: фича 8 — изучить `plans/PR-ux-006-015.md` и `docs/design/`, выбрать
  следующую самую ценную задачу из оставшихся кандидатов (например, иные пункты плана UX или
  мелкие улучшения доступности/состояний).

## Фича 8/10 — «Устойчивый запуск хранилища» (повреждённая книга не блокирует приложение)

### Зачем
Аудит (Finding #5, `plans/README.md`) оставил без плана хрупкость восстановления томов книг при
запуске. `Vault.readJournal()` читает каждый `book:*` из отдельного `.volume`-файла и при первом
же сбое (файл пропал, обрезан, не расшифровался, `u` не совпал) бросает исключение. `main()` ловит
его и показывает «Хранилище не открыто…» — одна повреждённая книга закрывает доступ ко всему
журналу: чувствам, шагам, планам, настройкам. Самая дорогая по последствиям и при этом локальная
задача из оставшихся кандидатов (остальные — документация, скриншоты, мелкие улучшения).

### Решения
1. Сбой чтения одного тома (`FormatException`, ошибка расшифровки, `FileSystemException`,
   неожиданный тип записи) не прерывает `readJournal()`: запись `book:*` убирается из загруженного
   корня, ключ добавляется в `Vault.unreadableBooks` (список только для чтения), остальные записи
   (включая другие книги) открываются как обычно.
2. Пометка живёт только в памяти сеанса: после первого успешного сохранения корень перезаписывается
   без сломанной книги, а `_dropOrphans` удаляет её осиротевший `.volume`. Если сохранений не
   было — при следующем запуске книга снова проверяется.
3. `unreadableBooks` только накапливается в `readJournal()` (без дублей): повторное чтение из
   `importPersonalBooks()` не стирает пометку; `init()` очищает её перед первым чтением.
4. `Vault.dismissUnreadableBooks()` и `Vault.put('book:X', ...)` снимают пометку (пользователь
   закрыл плашку или добавил книгу заново в тот же слот).
5. UI: янтарная плашка в общем `builder` (рядом с плашкой `v.failed`): «Одна книга не открылась и
   скрыта из библиотеки…» / «Не открылось книг: N…» с кнопкой «Понятно», чёрный текст на янтарном
   (WCAG AA в обеих темах).

### Архитектура / файлы
- `lib/vault.dart`: `_unreadable`, геттер `unreadableBooks`, `dismissUnreadableBooks()`,
  try/catch по томам в `readJournal()`, очистка в `init()` и `put()`.
- `lib/main.dart`: `booksNotOpened(int n)` и плашка в `builder`.
- `test/vault_recovery_test.dart` (новый): unit-тесты чтения (целый том, пропавший, повреждённый,
  чужой `u`, повторное чтение, `dismiss`, `put` возвращает книгу, сохранение убирает том с диска)
  и widget-тест плашки.

### Non-goals
- Восстановление содержимого самого повреждённого тома (резервных копий книг нет; книгу можно
  импортировать заново).
- Откат на `journal.v1.old` при повреждённом корневом файле.
- Изменение формата `.volume` и шифрования.

### Верификация
- `flutter analyze`
- `flutter test test/vault_recovery_test.dart`
- `flutter test`
- `flutter build apk --debug --target-platform android-arm64`

### Журнал
- 2026-12-27: выбран кандидат «устойчивый запуск хранилища» (Finding #5 из аудита,
  `plans/README.md`): одна пропавшая/повреждённая книга закрывала доступ ко всему журналу.
- 2026-12-27: план записан, реализовано ядро.
  - `lib/vault.dart`: поле `_unreadable`, геттер `unreadableBooks` (только для чтения),
    `dismissUnreadableBooks()`; `readJournal()` читает каждый `book:*` в try/catch (сбой чтения,
    расшифровки, чужой `u`, неожиданный тип) — сломанная запись убирается из корня и добавляется
    в `_unreadable` без дублей, остальные записи и книги открываются; `init()` очищает пометку
    перед чтением; `put()` снимает пометку для возвращённой книги.
  - `lib/main.dart`: `booksNotOpened(int n)` (одна книга / «Не открылось книг: N») и янтарная
    плашка с кнопкой «Понятно» в общем `builder` рядом с плашкой `v.failed`; текст `black87`
    на янтарном (контраст WCAG AA в обеих темах).
  - `test/vault_recovery_test.dart` (новый, 11 тестов): целый том, пропавший том, повреждённый
    том, чужой `u`, две книги (сломанная + целая), повторное чтение без дублей и без стирания
    пометки, `put` возвращает книгу, сохранение убирает сломанный том с диска, `dismiss` с одним
    уведомлением, текст плашки, widget-тест плашки на 360×780 (показ и закрытие).
  - Проверено: `flutter analyze` — No issues found; `flutter test test/vault_recovery_test.dart` —
    11 passed; `flutter test` — 193 passed, 8 skipped (было 182 passed, 8 skipped);
    `flutter build apk --debug --target-platform android-arm64` — успешно
    (`build/app/outputs/flutter-apk/app-debug.apk`, 108,2 с).
  - Коммит `395d028` `feat: keep the journal opening when a book volume is unreadable`
    (3 файла: `lib/vault.dart`, `lib/main.dart`, `test/vault_recovery_test.dart`; трейлер
    `Co-authored-by: Perplexity Autopilot <autopilot@local>`). `memory.md` и служебные файлы
    не закоммичены; чужое удаление `tool/icons.cjs` не трогалось. Push не выполнялся.
  - Статус фичи 8: DONE. Открытых блокеров нет.
  - Следующий конкретный шаг: фича 9 — изучить оставшихся кандидатов (Finding #8 «stale README
    documentation» и `RELEASE.md`; non-goals дизайнов: автопоказ «Итог дня» для «Я новичок»,
    история итогов; автопереключение преамбулы/автостарт таймера в host mode; Known limitations
    `plans/PR-ux-006-015.md`), выбрать самую ценную задачу, записать план в `memory.md` и
    реализовать ядро.

## Фича 9/10 — «Прошлые итоги» (история «Итога дня» и показ для «Я новичок»)

### Зачем
Два отложенных non-goals фичи 2: (1) «Итог дня» жил только до полуночи — вчерашние записи
исчезали из вечерней карточки навсегда, хотя `daySummary(day)` уже умеет собирать сводку за
любой день; (2) набор «Я новичок» не показывал «Итог дня» на главной, хотя вечерняя карточка
— самый мягкий вход в рефлексию. Обе задачи локальные, без новых экранов-дублей и без новых
данных на диске.

### Решения
1. История строится без нового хранилища: `eveningHistory(today, {days})` возвращает прошлые
   календарные дни в окне `eveningHistoryDays = 14` дней до `today` (сегодня и будущее
   исключены), у которых `daySummary(day)` не пуст (есть чувства, запись без чувств или метки;
   пустые и битые записи пропускаются, повторы дней дедуплицируются), новые сверху. Снимки
   итогов и цитат не сохраняются — всё пересобирается из зашифрованного журнала офлайн.
2. Заголовок дня — `dateLabel(day)`; функция `eveningDayLabel(day, today)` добавляет год, если
   день не в году `today` (переносы через Новый год).
3. Копирайт: страница «Прошлые итоги», вступление «Итоги собираются из ваших записей за день.
   Их можно перечитать в любой момент.», пустое состояние «Пока пусто» / «Здесь появятся итоги
   прошлых дней, когда в них будут записи.».
4. `EveningCard(past: true)` для прошлых дней: текст «В этот день вы нашли время для себя.»,
   скрыта кнопка «Что сегодня помогло?» (благодарность — про сегодня) и нет «Скрыть до завтра»;
   для будущего дня остаётся только `onHide`, если передан.
5. Точки входа: ссылка «Прошлые итоги» (`_eveningLink`, `TextButton` с `minimumSize` 48×48) в
   `eveningSettings()` и на странице `eveningPage()`, рядом с существующими ссылками.
6. `newcomerHome = ['day', 'crisis', 'quiet', 'calm', 'evening']`, `homeDefault` не изменён;
   описание набора «Я новичок» в `lib/welcome.dart` дополнено «…и вечерний „Итог дня“».
7. Дизайн-документ `docs/design/evening-summary.md`: решение 3 обновлено (автопоказ для
   «Я новичок»), добавлен раздел `## History (Прошлые итоги, implemented)`.

### Архитектура / файлы
- `lib/evening.dart`: `eveningHistoryDays`, `_dayIndex`, `eveningHistory()`,
  `eveningDayLabel()`, `_eveningLink()`, `eveningHistoryPage()`, параметр `past` у `EveningCard`,
  ссылки в `eveningSettings()` и `eveningPage()`, `eveningQuote` использует `_dayIndex`.
- `lib/welcome.dart`: `newcomerHome` и описание набора для новичка.
- `docs/design/evening-summary.md`: решение 3 и раздел истории.
- `test/evening_test.dart`: +7 тестов (выборка прошлых дней без хранения; окно 14 дней,
  границы, будущее и смена года; «Я новичок» включает `evening`, обычный набор — нет; пустое
  состояние; карточки прошлых дней без «сегодня»; переход из настроек; доступность и крупный
  шрифт).
- `test/welcome_test.dart`: проверки `homeOrder()` и текста после выбора «Я новичок» /
  «Я в программе».

### Non-goals
- Хранение снимков итогов или избранных цитат по дням.
- История глубже 14 дней, поиск и фильтры по истории, настройка окна.
- Автопоказ «Итога дня» для набора «Я в программе» (там по-прежнему opt-in через настройку).

### Верификация
- `flutter analyze` — No issues found.
- `flutter test test/evening_test.dart test/welcome_test.dart test/reminders_test.dart` — 33 passed.
- `flutter test` — 200 passed, 8 skipped (было 193 passed, 8 skipped).
- `flutter build apk --debug --target-platform android-arm64` — успешно
  (`build/app/outputs/flutter-apk/app-debug.apk`, 308,2 с).

### Журнал
- 2026-12-27: выбран кандидат «Прошлые итоги» + автопоказ «Итога дня» для «Я новичок»
  (non-goals фичи 2 и дизайн-документа).
- 2026-12-27: реализовано ядро и тесты; `dart format`; `flutter analyze` — сначала 3 ошибки
  (`dateLabel` без импорта `lib/book.dart` в `test/evening_test.dart`), после импорта — чисто.
- Коммит `f136502` `feat: add past evening summaries and show them for newcomers`
  (5 файлов: `docs/design/evening-summary.md`, `lib/evening.dart`, `lib/welcome.dart`,
  `test/evening_test.dart`, `test/welcome_test.dart`; трейлер
  `Co-authored-by: Perplexity Autopilot <autopilot@local>`). `memory.md` и служебные файлы
  не закоммичены; чужое удаление `tool/icons.cjs` не трогалось. Push не выполнялся.
  Версия `2.1.0+12` → мажорный релиз `vX.0.0` не достигнут: остальные платформы не собирались,
  тег, push и `gh release create` не выполнялись.
- Статус фичи 9: DONE. Открытых блокеров нет.
- Следующий конкретный шаг: фича 10 (последняя) — изучить оставшихся кандидатов: Finding #8
  (устаревшие README / `RELEASE.md`), автопереключение преамбулы/автостарт таймера в host mode,
  автопоказ «Итога дня» для «Я в программе», Known limitations `plans/PR-ux-006-015.md`; выбрать
  самую ценную задачу, записать план в `memory.md` и реализовать ядро. После неё — проверить,
  не пора ли поднять версию до мажорной (решение пользователя; без подтверждения не пушить).

## Фича 10/10 — «Показ „Итога дня“ на главной» (переключатель в настройках «Итог дня»)

### Зачем
Карточка «Итог дня» для набора «Я в программе» остаётся opt-in: блок `evening` не входит в
`homeDefault`, и включить его можно было только скрытым переключателем в «Настроить главный
экран». При этом страница настроек «Итог дня» (куда ведёт ссылка «Когда показывать на главной» из
напоминания и строка блока) предлагала выбрать час и утверждала «Карточка появляется на главной
после выбранного часа», хотя при выключенном блоке карточка не появлялась вовсе, а из «Данных и
доступа» в настройки «Итог дня» входа не было. Самый дешёвый кандидат, который закрывает автопоказ
для «Я в программе» без нарушения решения «строго opt-in»: явный переключатель показа на главной
в настройках «Итог дня» и вход в них из «Данных и доступа».

### Решения
1. `eveningOnHome()` (`lib/evening.dart`) — `homeOrder().contains('evening')`; единственный источник
   правды о показе блока, учитывает `_home` и наборы (`homeDefault`/`newcomerHome`).
2. `eveningSettings()` открывается с `SwitchListTile` «Показывать на главной»
   (`ValueKey('evening-home')`), значение — `eveningOnHome()`, переключение — `setHomeBlock('evening', on)`
   (тот же путь, что и в конструкторе главной: блок добавляется в конец `_home` или убирается).
3. Копирайт под переключателем зависит от состояния: включено — «Карточка появляется на главной
   после выбранного часа, пока вы её не скроете. Днём её не видно.»; выключено — «Сейчас карточка
   на главной выключена. Включите переключатель выше — и она будет появляться после выбранного
   часа.». Чипы часа и ссылки остаются доступными в обоих состояниях.
4. «Данные и доступ» (`lib/settings.dart`): плитка «Итог дня» (`Icons.nights_stay_outlined`) после
   «Напоминания» ведёт в `eveningSettings()`; подпись показывает состояние: «На главной после 19:00»
   или «На главной выключен».
5. Поведение существующих пользователей не меняется: `homeDefault` не тронут, автопоказа нет,
   `EveningSummary` и `_evening_hour`/`_evening_seen` прежние.

### Архитектура / файлы
- `lib/evening.dart`: `eveningOnHome()`; в `eveningSettings()` — `SwitchListTile` и копирайт по состоянию.
- `lib/settings.dart`: плитка «Итог дня» → `eveningSettings()`.
- `docs/design/evening-summary.md`: решение 3 и раздел «Home visibility (implemented)».
- `test/evening_test.dart`: юнит на `eveningOnHome()` (по умолчанию выкл, `newcomerHome` вкл,
  `setHomeBlock` вкл/выкл), widget-тест переключателя в `eveningSettings()` (выкл → вкл → выкл,
  `_home`, копирайт состояний), вход из «Данные и доступ» и подпись плитки, доступность и крупный
  шрифт страницы настроек.

### Non-goals
- Автопоказ «Итога дня» для «Я в программе» без действия пользователя (`homeDefault` не меняется).
- Перестановка блока `evening` в конструкторе главной (порядок по-прежнему настраивается там).
- Синхронизация часа карточки с напоминанием.

### Верификация
- `flutter analyze`
- `flutter test test/evening_test.dart test/reminders_test.dart test/home_test.dart`
- `flutter test`
- `flutter build apk --debug --target-platform android-arm64`

### Журнал
- 2026-12-27: выбран кандидат «показ „Итога дня“ на главной»: явный переключатель в настройках
  «Итог дня» + вход из «Данные и доступ» (кандидат «автопоказ для „Я в программе“» без решения
  пользователя не делаем — сохраняем opt-in; автопереключение преамбулы и автостарт таймера в host
  mode отклонены — решения «выбирает ведущий» и «без автостарта»).
- 2026-12-27: реализовано ядро (4 файла: `lib/evening.dart`, `lib/settings.dart`,
  `docs/design/evening-summary.md`, `test/evening_test.dart`); `dart format` (1 файл
  переформатирован); `flutter analyze` — No issues found; целевые тесты
  `flutter test test/evening_test.dart test/reminders_test.dart test/home_test.dart` — 37 passed;
  полный `flutter test` — 204 passed, 8 skipped; `flutter build apk --debug --target-platform
  android-arm64` — зелёная (~160 с).
- Коммит `b2ff633` `feat: control evening summary visibility from its settings` (4 файла,
  +163/−9; трейлер `Co-authored-by: Perplexity Autopilot <autopilot@local>`). `memory.md` и
  служебные файлы не закоммичены; чужое удаление `tool/icons.cjs` не трогалось. Push, тег и
  релиз не выполнялись. Версия `2.1.0+12` → мажорный релиз `vX.0.0` не достигнут: остальные
  платформы не собирались.
- Статус фичи 10: DONE. Открытых блокеров нет. Цикл 10/10 завершён.
- 2026-12-27, завершающая проверка (23:50): код фичи 10 уже в HEAD (`b2ff633`), изменений не
  потребовалось — дерево кода чистое. Соответствие `skills/ui-ux-excellence`: один главный
  контроль на странице (переключатель «Показывать на главной»), отступы 8dp, тач-зоны ≥48dp
  подтверждены `labeledTapTargetGuideline`/`androidTapTargetGuideline`, у обоих состояний
  переключателя есть поясняющий текст, отклик мгновенный (`ListenableBuilder` на `v`), заглушек
  и TODO нет; страница настроек синхронная (локальные prefs), поэтому loading/error-состояния
  не применимы. Повторно прогнано: `dart format --output=none --set-exit-if-changed` по
  `lib/evening.dart`, `lib/settings.dart`, `test/evening_test.dart` — 0 изменений;
  `flutter analyze` — No issues found; `flutter test` — 204 passed, 8 skipped; `flutter build apk
  --debug --target-platform android-arm64` — успешно (Gradle `assembleDebug` 101,3 с), APK
  `build/app/outputs/flutter-apk/app-debug.apk` 171 446 713 байт, в `kernel_blob.bin` есть строки
  «Показывать на главной», «Сейчас карточка на главной выключена» и «На главной после»; в APK
  `libflutter.so` только под `arm64-v8a`. Коммит не требовался. Push, тег и релиз не выполнялись.
- Следующий конкретный шаг (вне цикла, по решению пользователя): подтвердить push ветки
  `ux/reader-redesign` в `origin`; при желании — обновить README/`RELEASE.md` (Finding #8:
  имена ассетов релиза и список возможностей) и решить вопрос мажорной версии `vX.0.0`
  (полная многоплатформенная сборка, тег, `gh release create` — только с явного подтверждения).
- 2026-12-28, дополнение тестами после цикла 10/10: по `flutter test --coverage` (итог до
  правок 78,2%, 5431/6945) самыми слабыми были `lib/traits.dart` (0/12), `lib/journey.dart`
  (28/164), `lib/forms.dart` (85/247), `lib/settings.dart` (35/89), `lib/support.dart` (42/90),
  `lib/step_tools.dart` (51/97). Добавлено 20 тестов (+407 строк, изменён только `test/`):
  - `test/daily_test.dart` (8): `dayUrl` (схема, хост, путь, `q=дата`); `parseDaily` —
    `<br/>`/`<br />` → `\n`, дата публикации из `<time>`, ссылка `https://t.me/<post>`,
    пропуск чужих каналов, постов без текста и короче 100 знаков, совпадение дня и месяца
    («25» ≠ «5», «15», другой месяц), ведущий ноль «05 декабря», оба ежедневника и победа
    последнего подходящего поста, регистр и «ё», дата глубже 135 знаков заголовка.
  - `test/traits_test.dart` (2): путь «Группы → 14 характерных особенностей → Авторские
    подсказки»; страница «14 черт» — дисклеймер, раскрытие пункта 1 («Другой список: …» и
    «Оборотная сторона: …») и сворачивание обратно; все 14 пунктов пронумерованы и имеют
    подписи из `traitRows`.
  - `test/vault_sync_test.dart` (3): `Vault.start` отклоняет ключ не 32 байта, не-base64 и
    публичные/некорректные адреса (`8.8.8.8`, `172.32.0.1`, `192.168.1`, `10.0.0.256`,
    `example.com`) через `FormatException`; `stop()` сбрасывает `pairing`, `status`
    («Выключено»), `server`, `timer`; после ошибки запуска `stop()` убирает сохранённый ключ.
  - `test/work_test.dart` (4): `addQuestion` без дублей по ключу в `pool:first:1`;
    `step/roundId/roundName/scope` для шага, круга и дорожки (`first:lp:1`); `preview` —
    приоритет «Заметки», первый непустой текст, пропуск не-строк, «Без названия».
  - `test/book_transfer_test.dart` (+3): `litresSearchUrl`/`litresUrl`; `cleanEpubName`
    (подчёркивания, регистр `.EPUB`, пустое имя → название книги, `EPUB` → «Книга»);
    `bookTitle` (штатные слоты, своё имя, title, «Книга N», «Книга» для слота < 0);
    `savedBookSlots`/`extraBookSlots` (мусорные ключи `book:7`, `book:-1`, `book:abc`,
    `note:4` игнорируются).
  Верификация: `dart format` — 0 изменений; `flutter analyze` — No issues found; целевые
  тесты — 27 passed; полный `flutter test` — 224 passed, 8 skipped (было 204 + 8);
  `flutter build apk --debug --target-platform android-arm64` — успешно (Gradle
  `assembleDebug` 58,5 с, APK `build/app/outputs/flutter-apk/app-debug.apk` 171 446 713 байт;
  lib-код не менялся, поэтому артефакт совпадает с проверенным в 23:44). Коммит `f93f8c5`
  `test: cover channel reading, traits, transfer helpers and vault sync` (5 файлов, +407;
  трейлер `Co-authored-by: Perplexity Autopilot <autopilot@local>`). `memory.md` и служебные
  файлы не закоммичены; чужое удаление `tool/icons.cjs` не трогалось. Версия `2.1.0+12` —
  мажорный релиз `vX.0.0` не достигнут: остальные платформы не собирались, push, тег и
  `gh release create` не выполнялись.
- Замечено, но не исправлялось (вне объёма задачи с тестами): `preview()` в `lib/work.dart`
  при «Заметке» из одних пробелов возвращает эти пробелы, потому что запасной перебор строк
  проверяет `isNotEmpty` без `trim`. Кандидат на мелкий `fix:` в следующей итерации.

## Инкремент (оценка 6/10) — «Резервная копия под контролем» (статус последнего файла + копирование ключа) — DONE (`319c8cc`)

### Зачем
Резервная копия — единственная защита от потери локальных записей и книг при смене устройства
или сбое. После сохранения файла приложение не напоминает, когда копия создавалась в последний раз,
а длинный резервный ключ можно только выделить вручную. Человек может считать, что копия свежая,
или потерять ключ при переносе текста. Небольшой и честный инкремент закрывает оба пробела без
облака, напоминаний и новых разрешений; оценка ценности по запросу — 6/10.

### Решения
1. `_backup_at` — device-only pref в зашифрованном журнале (префикс `_`, поэтому не попадает в
   экспорт, резервную копию и LAN-сеть). Хранит микросекунды последнего сохранённого файла копии.
2. Отметка ставится только после того, как системный диалог сохранения вернул непустой путь;
   отмена выбора файла и ошибка создания копии статус не меняют.
3. `lastBackupAt([now])` валидирует запись: принимает только положительное целое, не из будущего;
   битые значения считаются отсутствием копии. `backupSavedLabel()` показывает «сегодня»,
   «вчера», дату без года в текущем году и дату с годом в другом, время — `ЧЧ:ММ`.
4. `backupStatusLabel()` — «Копия ещё не создавалась» или «Последняя копия: …». Подпись плиты
   «Создать защищённый файл» в «Данные и доступ» обновляется сразу через `ListenableBuilder`.
5. Экран ключа получает явную кнопку «Скопировать ключ» (тач-зона ≥48dp). Копирование происходит
   только по нажатию; snackbar предупреждает, что буфер обмена виден другим приложениям.
   Ключ остаётся доступным для выделения и ручного копирования.
6. Статус говорит именно о сохранённом файле, а не гарантирует, что фраза или ключ сохранены
   отдельно; копирайт экрана ключа напоминает сохранить их вне устройства.

### Архитектура / файлы
- `lib/settings.dart`: `backupSavedKey`, `markBackupSaved()`, `lastBackupAt()`, `backupSavedLabel()`,
  `backupStatusLabel()`, `backupKeyPage()`; отметка в обработчике сохранения и подпись плиты.
- `docs/design/backup-confidence.md`: проблема, решения, приватность, non-goals, проверка.
- `test/backup_test.dart`: границы дат/битые записи/исключение из экспорта, обновление подписи
  настроек, копирование ключа, доступность и крупный шрифт.
- `memory.md`: план и журнал.

### Non-goals
- Автоматическая или облачная копия, напоминания о копии, проверка файла на диске.
- Хранение резервного ключа или фразы в приложении и автобуфер обмена.
- Изменение формата `.vda`, шифрования, восстановления и LAN-обмена.

### Верификация
- `dart format` по изменённым Dart-файлам.
- `flutter analyze`.
- `flutter test test/backup_test.dart` и полный `flutter test`.
- `flutter build apk --debug --target-platform android-arm64`.


### Журнал
- 2026-12-28: выбран инкремент «Резервная копия под контролем» (оценка 6/10). Отклонены на этот
  шаг: защита от скриншотов (нужен новый нативный канал и больше платформенного риска), Finding #8
  (документация, не пользовательская функция), автопереключение преамбулы/автостарт таймера
  (ранее отклонены решениями ведущего), `preview()` с пробелами (мелкий `fix:`).
- 2026-12-28: инкремент «Резервная копия под контролем» реализован. В `lib/settings.dart` добавлены
  `backupSavedKey` (`_backup_at`, device-only и исключён из экспорта/копии/LAN), `lastBackupAt()`
  (положительное целое, не из будущего, защита от выхода за диапазон `DateTime`),
  `markBackupSaved()`, `backupSavedLabel()` («сегодня»/«вчера»/дата с годом при смене года и
  `ЧЧ:ММ`), `backupStatusLabel()` и `backupKeyPage()`. Отметка ставится только после непустого
  пути от `FilePicker.saveFile`; плитка «Создать защищённый файл» показывает подпись статуса и
  обновляется сразу. На экране ключа — `SelectableText` с `minLines: 3` (зона ≥48dp по
  `androidTapTargetGuideline`) и кнопка «Скопировать ключ» 48dp: копирование только по нажатию,
  snackbar предупреждает о буфере обмена, при ошибке предлагает выделить ключ вручную.
  Файлы: `lib/settings.dart`, `docs/design/backup-confidence.md`, `test/backup_test.dart`
  (+182 строки, 5 тестов: даты/битые и будущие значения/экспорт, живая подпись настроек,
  копирование и предупреждение, ошибка буфера, доступность и крупный шрифт 320×640 при 200%).
  Верификация: `dart format` — чисто; `flutter analyze` — No issues found; целевые тесты —
  5 passed; полный `flutter test` — 229 passed, 8 skipped (было 224 + 8);
  `flutter build apk --debug --target-platform android-arm64` — успешно (Gradle `assembleDebug`
  138,3 с, APK `build/app/outputs/flutter-apk/app-debug.apk` 171 446 713 байт). Коммит
  `319c8cc` `feat: show last backup time and copy recovery key` (3 файла, +326/-10; трейлер
  `Co-authored-by: Perplexity Autopilot <autopilot@local>`). `memory.md` и служебные файлы не
  закоммичены; чужое удаление `tool/icons.cjs` не трогалось. Версия `2.1.0+12` не менялась:
  остальные платформы не собирались, push, тег и `gh release create` не выполнялись.
  Открытых блокеров нет. На устройстве вручную проверить: сохранить копию через системный
  диалог → увидеть «Последняя копия: сегодня, ЧЧ:ММ» и скопировать ключ; отменить диалог →
  статус не меняется.
- 2026-12-28 (завершение UI/UX-состояний инкремента «Резервная копия под контролем»): плитка
  «Создать защищённый файл» в `lib/settings.dart` теперь на время сохранения отключена, показывает
  подпись «Сохраняю копию…» и иконку песочных часов; повторный тап во время сохранения игнорируется
  (`savingBackup` + проверка `c.mounted` перед `set`). При ошибке snackbar «Копия не сохранена»
  получает действие «Повторить», перезапускающее сценарий с диалогов фразы; отмена диалогов
  возвращает плитку в исходное состояние и не меняет статус последней копии. Успешное сохранение
  по-прежнему открывает экран ключа с кнопкой копирования.
  Обновлены `docs/design/backup-confidence.md` (решение 8, список тестов) и `test/backup_test.dart`
  (+1 тест: «Сохранение копии показывает занятость и предлагает повтор»; подменяет FilePicker
  через `FilePickerPlatform.instance` и проверяет занятость, один вызов сохранения, snackbar с
  «Повторить» и перезапуск диалога).
  Верификация: `dart format` — чисто; `flutter analyze` — No issues found; `flutter test` —
  230 passed, 8 skipped (было 229 + 8); `flutter build apk --debug --target-platform android-arm64` —
  успешно (114,7 с, APK `build/app/outputs/flutter-apk/app-debug.apk` 171 446 713 байт, в
  `kernel_blob.bin` есть «Сохраняю копию…» и «Повторить», `libflutter.so` только под arm64-v8a).
  Первая попытка сборки упала из-за неожиданного исчезновения Gradle-демона при 8 ГБ heap и
  ~0,9 ГБ свободной RAM; помогла временная правка `android/gradle.properties` на `-Xmx3G`
  (файл сразу восстановлен, `git diff` по нему пуст). Никакие чужие процессы не завершались.
  Коммит `5b6274f` `feat: show backup save progress and offer retry` (3 файла:
  `lib/settings.dart`, `test/backup_test.dart`, `docs/design/backup-confidence.md`; трейлер
  `Co-authored-by: Perplexity Autopilot <autopilot@local>`).
  Версия `2.1.0+12` не менялась; push, тег и релиз не выполнялись.
- 2026-12-28 (тесты и мелкий `fix:` по `preview()`): добавлены 5 новых тестовых файлов
  (+1419 строк, 41 тест): `test/support_test.dart` (8: сборка просьбы, нормализация номеров,
  ошибки звонка/приложения связи, карточки попутчиков, редактор контакта, черновик SMS,
  экран поддержки с пустым и сохранённым планом), `test/journey_test.dart` (8: этапы пути
  родителя, пустое состояние/главы путеводителя/фильтр глав, тетрадь шага 4, чтение дня из
  кэша канала, ошибка загрузки и «Мой EPUB»), `test/step_tools_test.dart` (11: инварианты
  17 практик по шагам 1–12, `sourceSections`, `hasInventory`, `allKits`, `stepKit(12)`,
  `stepKit(4/10)` с Жёлтой тетрадью, `fullInventory` без книги, шаг 9, шаги 1/6/11, «Молитвы
  и медитации»), `test/forms_test.dart` (9: painter `FamilyLinks`, семейное дерево и форма
  человека, поколения/фильтр/карточки/связи, связь двух людей с отменой на шагах, дерево черт
  и переключение листьев, инвентаризация обид списком/таблицей и свои колонки, быстрая
  запись, ущерб и возмещение со списком/выбором имени, быстрое возмещение),
  `test/settings_test.dart` (5: отмена/короткий/несовпавший пароль в `setupLock`, выключение
  пароля с отменой, экран «Данные и доступ» с переключателями `_public`/`_quick`, формой LAN
  и ошибкой «Проверьте IP, ключ и порт 47631»).
- 2026-12-28: исправлен отмеченный ранее баг `preview()` в `lib/work.dart`: фолбэк теперь
  пропускает строки из одних пробелов (`.where((x) => x.trim().isNotEmpty)`), значение
  `Заметка` с видимым текстом по-прежнему возвращается без изменений; в `test/work_test.dart`
  добавлен тест на заметку из пробелов и пробельный текст. Покрытие после прогона:
  `flutter test --coverage` — 83,9% (5865/6987), было 79,1% (5530/6987); `forms.dart` 98,0%,
  `support.dart` 96,7%, `step_tools.dart` 94,8%, `settings.dart` 78,6%, `journey.dart` 63,4%;
  самые слабые файлы теперь `journey.dart` 63,4%, `style.dart` 65,5%, `work.dart` 65,8%.
- 2026-12-28: верификация — `dart format` по изменённым файлам, `flutter analyze` — No issues
  found; целевые тесты — 8+8+11+9+5+5 passed; полный `flutter test` — 272 passed, 8 skipped
  (было 230 + 8; +42 теста). `flutter build apk --debug --target-platform android-arm64` —
  успешно (`assembleDebug` 125,4 с, `build/app/outputs/flutter-apk/app-debug.apk`); правка
  `android/gradle.properties` не понадобилась, чужие процессы не завершались. Коммиты:
  `79478e3` `fix: ignore whitespace-only note previews` (2 файла) и `9da0986` `test: cover
  support, journey, step tools, forms and settings` (5 файлов), оба с трейлером
  `Co-authored-by: Perplexity Autopilot <autopilot@local>`. `memory.md`, служебные файлы и
  чужое удаление `tool/icons.cjs` не закоммичены, рабочее дерево по отслеживаемым файлам чистое
  кроме `memory.md`/`tool/icons.cjs`. Версия `2.1.0+12` не менялась, мажорный релиз не достигнут:
  остальные платформы не собирались, push, тег и `gh release create` не выполнялись. Открытых
  блокеров нет. Следующий шаг: согласовать с пользователем push, Finding #8 в README/RELEASE.md
  и решение о мажорной версии; при желании — тесты на `style.dart` (65,5%), `work.dart` (65,8%),
  `book_transfer.dart` (66,3%).

## Инкремент (оценка 7/10) — «Стереть все данные» (полный локальный сброс) — DONE (`fdb8c22`)

### Зачем
Приложение хранит самый чувствительный материал пользователя: записи шагов, дневник чувств,
кризисные заметки и книги. Внутри приложения нет способа удалить всё сразу: приходится удалять
записи по одной или удалять приложение, а на компьютере данные в папке поддержки могут остаться.
Перед передачей устройства, ремонтом или на общем устройстве нужен управляемый полный сброс.
Это закрывает пробел приватности на всех платформах, не требует новых разрешений и нативных
каналов; оценка ценности — 7/10.

### Решения
1. Вход: раздел «Приватность» в «Данные и доступ» → плитка «Стереть все данные» с подписью
   «Удалить записи, книги, пароль и настройки на этом устройстве». Во время работы плитка
   отключена и показывает «Стираю данные…».
2. Подтверждение в два шага: сначала диалог со списком последствий и кнопкой «Продолжить»,
   затем ввод слова `СТЕРЕТЬ` (регистр и пробелы по краям не важны). Кнопка «Стереть навсегда»
   неактивна, пока слово не совпало. Отмена на любом шаге ничего не меняет.
3. `Vault.wipe()`: останавливает LAN-обмен, ждёт очередь сохранения, генерирует новый локальный
   ключ и записывает его в защищённое хранилище, атомарно заменяет журнал пустым зашифрованным
   файлом, очищает `rows` и пометку нечитаемых книг, удаляет `.old`, `.tmp`, все тома книг и их
   временные копии. При ошибке до замены журнала старый ключ возвращается в хранилище, старые
   журнал и `rows` остаются на месте, ошибка пробрасывается наверх.
4. Вне хранилища — по возможности: активный таймер собрания сбрасывается (оверлей, уведомление и
   foreground service останавливаются, предпочтение стирается), три слота напоминаний Android
   отменяются через канал `opora/reminders`. На остальных платформах напоминания только внутри
   приложения и исчезают вместе с предпочтениями.
5. После успеха: возврат на первый маршрут, переход на вкладку «Сегодня» (колбэк `onWiped`),
   snackbar «Все данные на этом устройстве стёрты». Пароль, тема, настройка главной, кэш чтений
   и LAN-ключ стираются вместе с `_`-предпочтениями; следующий холодный запуск считается свежей
   установкой и снова предлагает приветствие.
6. Честность текста: предупреждаем, что сохранённые пользователем файлы резервных копий остаются
   и восстановить данные после стирания нельзя; физическая перезапись флеш-памяти не обещается —
   стирание криптографическое (удаление файлов + смена ключа).

### Архитектура / файлы
- `lib/vault.dart`: `secure` доступен для подмены в тестах; `Future<void> wipe()`.
- `lib/wipe.dart` (новая часть `main.dart`): `wipeConfirmWord`, `wipeConfirmMatches()`, диалоги
  подтверждения, `wipeAllData()` (таймер, `Vault.wipe()`, отмена напоминаний).
- `lib/main.dart`: `part 'wipe.dart';`, передача `onWiped` из `App` в `settings()`.
- `lib/settings.dart`: необязательный `onWiped`, плитка стирания и состояние занятости.
- `docs/design/wipe-data.md`: проблема, решения, приватность, non-goals, проверка.
- `test/wipe_test.dart`: сброс и поворот ключа, удаление томов/временных файлов, откат при ошибке,
  отмена диалогов, ввод слова, занятость плитки, доступность и крупный шрифт 320×640 при 200%.
- `memory.md`: план и журнал.

### UI/UX (skills/ui-ux-excellence)
- Опасное действие выделено цветом ошибки и иконкой, но не является главным CTA экрана.
- Тач-зоны плитки и кнопок ≥48dp, диалоги прокручиваются при крупном шрифте, есть состояния
  ожидания, успеха и ошибки с понятным текстом.

### Non-goals
- Отдельное стирание одной записи или выборочных разделов.
- Физическая перезапись носителя, TRIM, удаление внешних резервных копий и файлов, выбранных
  пользователем.
- Изменение формата `.vda`, шифрования, восстановления и LAN-протокола.
- Новый нативный код и новые разрешения.

### Верификация
- `dart format` по изменённым Dart-файлам.
- `flutter analyze`.
- `flutter test test/wipe_test.dart` и полный `flutter test`.
- `flutter build apk --debug --target-platform android-arm64`.


### Журнал
- 2026-12-28: выбран инкремент «Стереть все данные» (оценка 7/10). Отклонены на этот шаг:
  защита от снимков экрана (`FLAG_SECURE` — только Android, новый нативный канал и платформенный
  риск), экспорт записей в открытый текст (риск утечки и сложный маппинг всех форм), напоминание
  о резервной копии (меньше ценность и снова нативный планировщик), биометрический вход (крупнее
  и рискованнее для ядра).
- 2026-12-28: инкремент реализован и закоммичен локально `fdb8c22` (`feat: wipe all local data from
  settings`). Файлы: `lib/vault.dart` (`wipe()` + подменяемое `secure`), `lib/wipe.dart`,
  `lib/main.dart`, `lib/settings.dart`, `docs/design/wipe-data.md`, `test/wipe_test.dart`.
  Верификация: `dart format`; `flutter analyze` — без замечаний; `flutter test test/wipe_test.dart`
  — 6/6; полный `flutter test` — 278 passed, 8 skipped (было 272 + 8); `flutter build apk --debug
  --target-platform android-arm64` — успешно (`build/app/outputs/flutter-apk/app-debug.apk`).
  Версия не менялась (`2.1.0+12`); push/PR/релиз не выполнялись. Блокеров нет. Следующий шаг:
  выбрать следующую ценную задачу или согласовать публикацию ветки/версию.
- 2026-12-28 (завершение UI/UX-состояний инкремента «Стереть все данные»): ошибка стирания теперь
  показывает snackbar «Не удалось стереть данные. Записи не изменены.» с действием «Повторить»
  (`SnackBarAction` → `startWipe`, повтор снова проводит через оба подтверждения; плитка
  возвращается в исходное состояние, данные и ключ не меняются). Подпись «Стираю данные…»
  обёрнута в `Semantics(liveRegion: true)` с ключом `wipe-busy` и объявляется скринридером.
  Обновлены `docs/design/wipe-data.md` (решение 7 и проверка) и `test/wipe_test.dart` (+1 тест
  «ошибка стирания предлагает повтор и не теряет данные»: ошибка через блокирующий каталог
  `journal.v1.tmp`, сохранность данных/ключа, «Повторить», повторные подтверждения, успешный
  сброс; в тесте занятости проверен `liveRegion`). Верификация: `dart format` — чисто;
  `flutter analyze` — No issues found; `flutter test test/wipe_test.dart` — 7 passed;
  полный `flutter test` — 279 passed, 8 skipped (было 278 + 8);
  `flutter build apk --debug --target-platform android-arm64` — успешно (Gradle `assembleDebug`
  99,9 с, APK `build/app/outputs/flutter-apk/app-debug.apk` 171 446 713 байт, `libflutter.so`
  только под arm64-v8a). Коммит `6134985` `feat: offer retry when wiping local data fails`
  (4 файла, +105/−6; трейлер `Co-authored-by: Perplexity Autopilot <autopilot@local>`).
  `memory.md` и служебные файлы не закоммичены; чужое удаление `tool/icons.cjs` не тронуто.
  Версия `2.1.0+12` не менялась; push, тег и релиз не выполнялись.
- 2026-12-28 (дописывание тестов): добавлены тесты на непокрытые экраны и ветки —
  `test/appearance_test.dart` (новый: `options()`, экран «Внешний вид» с темой/палитрой/фоном/
  переходами/шрифтом/ползунками, «Мои ежедневники» с порядком, скрытием, перетаскиванием и
  автозагрузкой, защита `refreshFeed` без автозагрузки и повторно за сегодня, `excerpt()` с
  пустым текстом, темой из первой строки и обрезкой длинной цитаты); `test/book_transfer_test.dart`
  (+7: пропуск дубля слота в пакетном импорте и в выборе разделов, `chooseEpubDestinations` без
  контекста, диалог «Куда добавить книги?» с обменом разделов и отменой, подтверждение замены
  книг с отменой/фоном/согласием, удаление книги с отменой и подтверждением, отчёт импорта EPUB
  о неподходящих файлах и блокировка повторного запуска); `test/timer_test.dart` (+1: перетаскивание
  плавающего кружка с ограничением по краям и `next()` с паузы). Верификация: `dart format` —
  чисто; `flutter analyze` — No issues found (15,5 с); `flutter test` — 292 passed, 8 skipped
  (было 279 + 8; +13); `flutter build apk --debug --target-platform android-arm64` — успешно
  (`assembleDebug` 35,4 с, `build/app/outputs/flutter-apk/app-debug.apk`). Коммит `614cf8f`
  `test: cover appearance, feed settings and book import dialogs` (3 файла, +586; трейлер
  `Co-authored-by: Perplexity Autopilot <autopilot@local>`). Версия осталась `2.1.0+12` —
  мажорный релиз `vX.0.0` не достигнут, поэтому все платформы не собирались, `git push`,
  тег и `gh release create` не выполнялись. `memory.md` не закоммичен; временные логи удалены.

## Инкремент (оценка 8/10) — «Вход по отпечатку» (биометрическая разблокировка интерфейса) — DONE (`659beae`)

### Зачем
С паролем приложение блокируется при каждом сворачивании и возврате (`AppLifecycleState.paused`
→ `lock()`), поэтому пароль приходится вводить по многу раз в день: после каждого переключения
в мессенджер, звонка или блокировки экрана. Это главный оставшийся источник трения в ежедневном
сценарии и одновременно причина, по которой люди отключают пароль совсем. Вход по отпечатку
снимает трение, не ослабляя защиту: биометрия только открывает интерфейс (как и пароль), ключ
хранилища по-прежнему лежит в защищённом хранилище системы и шифрование не меняется. Пароль
остаётся запасным входом. Оценка ценности — 8/10. Отклонены на этот шаг: защита от снимков
экрана (`FLAG_SECURE` — уже Android-only и меньше ежедневной пользы), автоблокировка по
бездействию (редкий сценарий: экран гаснет → `paused` → замок), напоминание о резервной копии
(6–7/10), обновление README (документация).

### Решения
1. Настройка `_biometric` — device-only pref в журнале (префикс `_` → не попадает в экспорт,
   резервную копию и LAN; стирается вместе с остальными `_`-настройками при «Стереть все данные»).
   Включена только при наличии пароля: `biometricEnabled() = _biometric == true && _lock != null`.
   При выключении пароля в настройках `_biometric` очищается.
2. Доступность определяет платформа: `opora/biometrics` → `available`. Показываем переключатель
   «Вход по отпечатку» в разделе «Приватность» только когда пароль задан и сенсор доступен
   (Android 9+, есть защищённая блокировка экрана и записанный отпечаток/лицо). Если отпечаток
   стал недоступен (удалён в системе), переключатель остаётся видимым включённым с пояснением
   и его можно выключить. На Windows/iOS/Linux канала нет → `MissingPluginException` → доступность
   `false`, переключатель скрыт, поведение прежнее.
3. Включение — с подтверждением: при первом включении показываем системный запрос отпечатка;
   успех → `_biometric = true` и snackbar «Вход по отпечатку включён»; отмена → не включаем,
   «Вход по отпечатку не включён»; ошибка → «Отпечаток не подтверждён. Вход по паролю работает
   как раньше.». Выключение — мгновенное, без запроса.
4. Экран блокировки: под основной кнопкой «Открыть» (пароль) появляется вторичная
   `OutlinedButton.icon` «Открыть по отпечатку» (48dp, иконка отпечатка) только при
   `biometricEnabled()`. Если системный запрос уже открыт — подпись «Подтвердите отпечаток…»
   и кнопка отключена. Ошибка по тапу → snackbar «Не удалось подтвердить. Введите пароль.».
5. Автозапрос: один раз на каждую блокировку, когда экран реально виден (после первого кадра
   при холодном запуске и при `resumed`), без snackbar при отмене/ошибке. Отмена или ошибка
   оставляют экран блокировки с кнопкой отпечатка и паролем. Повторный автозапрос не крутится
   по кругу: флаг `bioTried` сбрасывается в `lock()` и в `unlock()`. На `paused` запрос не
   показываем (приложение не на экране).
6. Успешный вход по отпечатку идёт тем же путём, что и пароль: `unlock()` снимает замок,
   переводит вкладку на «Сегодня», запускает `refreshFeed()` и завершает `unlockGate`
   (ожидающие после системных диалогов продолжают работу).
7. Безопасность: биометрия — только UI-замок, эквивалентный паролю (ключ хранилища не выводится
   из пароля и не меняется). Системный запрос — `android.hardware.biometrics.BiometricPrompt`
   (API 28+), негативная кнопка «Ввести пароль», без `androidx.biometric` и новых зависимостей.
   Коды ошибок 5/10/13 (отмена/назад/негативная кнопка) → `cancelled`, остальные → `error`;
   `onAuthenticationFailed` оставляет запрос открытым для повтора. Повторный вызов при уже
   открытом запросе → `error`.
8. Продукт: настройка только для Android; Windows Hello и Face ID — не в этом шаге.

### Архитектура / файлы
- `lib/biometrics.dart` (новая часть `main.dart`): `biometricKey`, `biometricChannel`,
  `biometricEnabled()`, `BiometricOutcome`, `biometricAvailable()`, `biometricUnlock()`,
  `BiometricTile` (переключатель в настройках).
- `lib/main.dart`: `part 'biometrics.dart';`, `MissingPluginException` в `show` импорта services;
  `_AppState` — `bioBusy`/`bioTried`, `maybeBiometric()`, `runBiometric()`, `unlock()`,
  `unlockWithPassword()`, автозапрос в `initState` (post-frame) и на `resumed`, кнопка
  «Открыть по отпечатку» на экране блокировки.
- `lib/settings.dart`: `BiometricTile` в разделе «Приватность» и очистка `_biometric` при
  выключении пароля.
- `android/.../BiometricAuth.kt` (новый): `available()`, `authenticate()`, `outcomeForError()`.
- `android/.../MainActivity.kt`: канал `opora/biometrics` (`available`, `authenticate`),
  один ожидающий `Result` за раз.
- `android/app/src/test/kotlin/.../BiometricAuthTest.kt` (новый): коды ошибок, недоступность
  без отпечатка, `authenticate` при недоступности → `error`.
- `docs/design/biometric-unlock.md`: зачем, решения, приватность, non-goals, проверка.
- `test/biometric_test.dart` (новый): гейтинг настройки и экспорт, маппинг канала и ошибок,
  автозапрос/отмена/ошибка/повтор по кнопке/пароль как запасной вход, повтор после фоновой
  блокировки, переключатель в настройках (вкл/откл/отмена/недоступен/снятие пароля),
  доступность и крупный шрифт 320×640 при 200%.
- `memory.md`: план и журнал.

### UI/UX (skills/ui-ux-excellence)
- Один главный CTA на экране блокировки остаётся «Открыть» (пароль); отпечаток — вторичная
  кнопка с иконкой и тач-зоной ≥48dp, подписи состояний («Подтвердите отпечаток…»).
- Отклик мгновенный, без блокировки UI: системный запрос асинхронен, состояние занятости
  отражается в подписи кнопки; ошибки — понятным текстом, пароль всегда доступен.
- Контраст из `colorScheme` (`OutlinedButton`), `Wrap`/перенос подписей — без переполнений
  на 320dp и масштабе шрифта 2×; `labeledTapTargetGuideline`/`androidTapTargetGuideline`.
- Состояния: выключено, включено, проверка доступности (скрыто до ответа), запрос открыт,
  отмена, ошибка, отпечаток стал недоступен. Данные локальные, loading-заглушек и TODO нет.

### Non-goals
- Windows Hello, iOS Face ID/Touch ID, Linux.
- Биометрическое шифрование ключа (Keystore-bound key), замена пароля биометрией.
- Защита от снимков экрана (`FLAG_SECURE`), автоблокировка по бездействию.
- Новые зависимости, разрешения и изменение формата `.vda`.

### Верификация
- `dart format` по изменённым Dart-файлам.
- `flutter analyze`.
- `flutter test test/biometric_test.dart` и полный `flutter test`.
- `android\gradlew.bat :app:testDebugUnitTest --console=plain --no-daemon` (только `:app`).
- `flutter build apk --debug --target-platform android-arm64`.

- Коммит `feat:` после зелёных проверок (release без `android/key.properties` недоступен).

### Журнал
- 2026-12-28: выбран инкремент «Вход по отпечатку» (оценка 8/10); план записан, начата
  реализация ядра.
- 2026-12-28: инкремент завершён. Добавлены `lib/biometrics.dart`, `BiometricTile` в
  «Приватность», кнопка «Открыть по отпечатку» и автозапрос на экране блокировки, канал
  `opora/biometrics` и `BiometricAuth.kt` (платформенный `BiometricPrompt`: используется
  `setNegativeButton`, т. к. `setNegativeButtonText` в платформенном API нет; повторный
  колбэк защищён `AtomicBoolean`), `test/biometric_test.dart` (14 тестов),
  `BiometricAuthTest.kt` (4 теста), `docs/design/biometric-unlock.md`.
  Найдено и исправлено при тестах: `const BiometricTile()` пропускался при перестройке
  списка после изменения `v`, поэтому тайл подписан на `v` (`_onVault`); при `paused`
  тестовый биндинг не рисует кадры — замок проверяется после `resumed`; `compute` в
  `password()` требует ожидания через `runAsync` в widget-тестах.
  Проверки: `flutter analyze` — чисто; `flutter test` — 306 passed, 8 skipped (14 новых);
  `:app:testDebugUnitTest` — 38 passed (4 новых); `flutter build apk --debug
  --target-platform android-arm64` — зелёная. Коммит `659beae`; push, теги и релиз не
  выполнялись. Следующий шаг — на устройстве вручную проверить сценарий из раздела
  «Проверка» в `docs/design/biometric-unlock.md`.
- 2026-12-28: контрольный прогон завершения фичи: `flutter analyze` — чисто; `flutter test` —
  306 passed, 8 skipped; `:app:testDebugUnitTest` — BUILD SUCCESSFUL (задачи up-to-date,
  Kotlin-тесты 38); `flutter build apk --debug --target-platform android-arm64` — зелёная
  (`assembleDebug` 74,2 с, `app-debug.apk` 171 446 713 байт). Исходники не менялись, новых
  коммитов нет; на устройстве сценарий ещё не проверялся вручную.

## Покрытие тестами: путешествие и шаги

### Зачем
Покрытие было 86,1% (6178/7178); слабее всего — `journey.dart` (63,4%) и `work.dart` (65,8%).
Нужны тесты ключевых сценариев «Чтения дня», «Пути любящего родителя», выбора вопросов,
малой группы, очереди, кругов и упражнений шагов.

### Решения
1. Расширять существующие `test/journey_test.dart` и добавить `test/work_flow_test.dart`
   с оболочкой `MaterialApp(navigatorKey: nav, scaffoldMessengerKey: msg, theme: appTheme)`.
2. Для внешних ссылок в `journey_test.dart` подменять канал
   `plugins.flutter.io/url_launcher`, возвращая `false` — иначе в тестах Future
   `launchUrl` не завершается; для ссылок ожидать снекбар
   «Не удалось открыть ссылку».
3. Найден баг в `lib/journey.dart`: `tile('Обновить с t.me', () => set(() => result = getDay(day)))`
   возвращал `Future` из колбэка `setState` (assert в debug) и мог дать необработанную
   асинхронную ошибку до подписки `FutureBuilder`. Исправлено: колбэк-блок и
   `getDay(day)..ignore()` в обоих местах (`dayReading` и обновление).
4. Новые файлы: `test/work_flow_test.dart` (12 widget-тестов: выбор вопросов из Жёлтой
   тетради и путеводителя, малая группа, ручной вопрос, очередь, своя тема, круги,
   пустой шаг/черновик, переключение шага, шаг 4/8/10 и материалы, дорожка родителя,
   переход недели и «Ответ по схеме»). В `test/journey_test.dart` добавлены 5 тестов
   (путь родителя, мысли дня, EPUB на дате, ошибка канала, импорт вне Android).
5. Верификация: `dart format` затронутых файлов, `flutter analyze` (чисто), полный
   `flutter test --coverage` — 323 passed, 8 skipped; `flutter build apk --debug
   --target-platform android-arm64` — зелёная.

### Журнал
- 2026-12-28: покрытие поднято с 86,1% до 88,4% (6350/7180): `work.dart` — 99,8%
  (408/409), `journey.dart` — 75,3% (125/166), `style.dart` — 90,6%, `weeks.dart` — 87,9%,
  `main.dart` — 85,7%. Добавлены `test/work_flow_test.dart` и 5 тестов в
  `test/journey_test.dart`; исправлен `lib/journey.dart` (`setState`/`ignore`).
  Коммиты: `3529855` (fix), `b3b7a33` (test). Версия остаётся `2.1.0+12`, мажорный релиз
  `vX.0.0` не достигнут: все платформы не собирались, push/тег/`gh release create` не
  выполнялись. Следующий шаг — по решению пользователя: проверить биометрию вручную на
  устройстве или продолжить закрывать оставшиеся непокрытые ветки (`shortcuts.dart` —
  Android-only).

## Инкремент (оценка 9/10) — «Мои собрания» (расписание групп и напоминания) — DONE (`991a644`)

### Зачем
Собрание — главный инструмент программы, и приложение уже умеет помогать его вести
(«Провести собрание», таймер, преамбулы, блокнот) и искать группы (ссылки РКО), но не помнит
расписание самого человека: когда его группа, по какой ссылке или адресу она проходит и когда
пора выходить. Люди держат это в заметках и мессенджерах, пропускают собрания и тратят время на
поиск ссылки. Личное расписание закрывает связку «Найти группу → Мои собрания → Провести
собрание»: ближайшее собрание видно сразу, ссылка открывается одним касанием, а Android
напоминает о начале заранее. Всё хранится только в зашифрованном журнале, без облака и новых
разрешений; оценка ценности — 9/10. Отклонены на этот шаг: защита от снимков экрана (`FLAG_SECURE`
— только Android, меньше ежедневной пользы и уже отклонялась), экспорт записей в открытый текст
(риск утечки и сложный маппинг форм, отклонён ранее), виджет главного экрана (крупный нативный
объём без возможности проверить на устройстве), напоминание о резервной копии (6–7/10),
повторная смена пароля без стирания (обходной путь уже есть).

### Решения
1. Запись — `meetingplan:<µs>` в зашифрованном журнале: `title`, `day` (1=Пн … 7=Вс, как
   `DateTime.weekday`), `minute` (0..1439), `place` (адрес или ссылка), `note`, `lead`
   (-1 — без напоминания, иначе 15/30/60 минут до начала). Префикс не входит в `practiceNames`,
   поэтому расписание не попадает в журнал практик, поиск и «Недавно убранные»; в резервную
   копию и экспорт попадает как обычная запись (не `_`-настройка).
2. Чтение устойчиво к мусору: `MeetingPlan.fromRecord` принимает только непустое название,
   `day` 1..7, `minute` 0..1439; строки `place`/`note` обрезаются, битые записи пропускаются.
   `lead` вне 15/30/60 читается как -1 (выключено).
3. Ближайшее собрание — `nextMeetingAt(plan, now)`: ближайшее наступление дня и времени,
   строго позже `now`; если собрание началось не более 90 минут назад, оно считается текущим
   («сейчас идёт») и не переносится на неделю. `nextMeeting(now)` выбирает самое раннее среди
   всех планов, `meetingWhenLabel` даёт «сейчас идёт» / «сегодня в 19:00» / «завтра в 19:00» /
   «в среду в 19:00» / «30.12 в 19:00».
4. Вкладка «Группы»: плитка «Мои собрания» сразу после «Провести собрание» с подписью
   `meetingPlanSummary()` («Ближайшее: сегодня в 19:00 • Вечерняя группа» / «Добавьте день, время
   и ссылку своей группы»). В публичном режиме (`resources(public: true)`) плитка скрыта, как
   личный блокнот.
5. Экран «Мои собрания»: ближайшее собрание выделено карточкой с главной кнопкой «Открыть
   ссылку» (если место похоже на URL), ниже — все собрания по дням и времени, внизу —
   «Добавить собрание»; пустое состояние объясняет, что добавить. Нажатие на собрание открывает
   редактор.
6. Редактор: название (обязательно, иначе snackbar «Укажите название собрания»), день недели
   чипами Пн–Вс, время через 24-часовой `showTimePicker` (по умолчанию 19:00), место или ссылка,
   заметка, напоминание (переключатель + чипы «за 15 / 30 / 60 минут», по умолчанию выключено).
   «Сохранить собрание» (48dp) и для существующего — «Удалить собрание» с подтверждением.
7. Напоминания — только Android, канал `opora/meetings` (`available`, `allow`, `set`, `cancel`,
   `cancelAll`). Доступность определяется каналом (нет канала → `MissingPluginException` → false,
   как у биометрии); на других платформах блок напоминаний скрыт. Если уведомления запрещены,
   собрание сохраняется с выключенным напоминанием и snackbar объясняет причину; при ошибке
   канала — «Собрание сохранено, но напоминание не включилось. Попробуйте ещё раз.».
8. Нативный `MeetingReminder` (по образцу `DailyReminder`): еженедельный alarm на
   `(день, время − lead)` через `setAndAllowWhileIdle`, хранение в `opora_meetings` (JSON по id
   записи), восстановление после перезагрузки/обновления/смены времени и часового пояса,
   уведомление с каналом «Собрания» и `VISIBILITY_PRIVATE`, повторное планирование после
   срабатывания. `cancel` и `cancelAll` снимают alarm и уведомления; Wi-Fi/интернет не нужны,
   новых разрешений нет (используются существующие `POST_NOTIFICATIONS` и `RECEIVE_BOOT_COMPLETED`).
9. «Стереть все данные» дополнительно вызывает `cancelAll` канала `opora/meetings`.

### Архитектура / файлы
- `lib/meeting_schedule.dart` (новая часть `main.dart`): `MeetingPlan`, `meetingDaysShort`,
  `meetingLeadOptions`, `meetingPlans()`, `nextMeetingAt`, `nextMeeting`, `meetingWhenLabel`,
  `meetingPlanSummary`, `meetingReminderChannel`, `meetingRemindersAvailable`,
  `syncMeetingReminder`, `saveMeetingPlan`, `removeMeetingPlan`, `meetingPlanPage`,
  `meetingPlanEdit`, `MeetingPlanEditor`.
- `lib/main.dart`: `part 'meeting_schedule.dart';`.
- `lib/reading.dart`: плитка «Мои собрания» в `resources()` (только не в public).
- `lib/wipe.dart`: `cancelAll` напоминаний о собраниях.
- `android/.../MeetingReminder.kt` (новый) + `nextMeetingReminderMillis` для тестов;
  `MainActivity.kt` — канал `opora/meetings`, разрешение уведомлений (код 705);
  `AndroidManifest.xml` — receiver с BOOT_COMPLETED/MY_PACKAGE_REPLACED/TIME_SET/TIMEZONE_CHANGED.
- `test/meeting_schedule_test.dart` (новый): модель/валидация/сортировка, расчёт ближайшего
  собрания (сегодня, через неделю, граница, идущее сейчас, перенос напоминания через полночь),
  подписи, канал (доступность, разрешение, set/cancel, ошибки), сценарии редактора и списка,
  скрытие в public, доступность и крупный шрифт 320×640 при 200%.
- `android/app/src/test/kotlin/.../MeetingReminderTest.kt` (новый): чистые расчёты времени и
  Robolectric-проверки configure/cancel/cancelAll/onReceive/restore.
- `docs/design/meeting-schedule.md`: зачем, решения, приватность, non-goals, проверка.

### UI/UX (skills/ui-ux-excellence)
- Один главный CTA на экране списка — «Открыть ссылку» у ближайшего собрания (или «Добавить
  собрание» в пустом состоянии); добавление — вторичная кнопка. Отступы по шкале 4/8dp, радиусы
  карточек как у остальных экранов.
- Тач-зоны ≥48dp (плитки, чипы дней, кнопки), контраст из `colorScheme`, переносы текста без
  переполнений на 320dp и масштабе шрифта 2×; `labeledTapTargetGuideline`/`androidTapTargetGuideline`.
- Состояния: пусто (объяснение + кнопка), список, сохранение (кнопка занята), ошибка сохранения
  напоминания (snackbar), удаление с подтверждением, успех (обновление списка и подписи плитки).
  Заглушек и TODO нет.

### Non-goals
- Онлайн-каталог групп, синхронизация расписания между устройствами, общий доступ по LAN.
- Виджет главного экрана, напоминания на Windows/iOS/Linux, геолокация и карты.
- Учёт посещаемости, серии и статистика; вложения и фото.
- Изменение формата `.vda`, шифрования, резервной копии и LAN-протокола.

### Верификация
- `dart format` по изменённым Dart-файлам.
- `flutter analyze`.
- `flutter test test/meeting_schedule_test.dart` и полный `flutter test`.
- `android\gradlew.bat :app:testDebugUnitTest --console=plain --no-daemon`.
- `flutter build apk --debug --target-platform android-arm64`.

- Коммит `feat:` после зелёных проверок (release без `android/key.properties` недоступен).

### Журнал
- 2026-12-28: выбран инкремент «Мои собрания» (оценка 9/10); план записан, начата реализация ядра.
- 2026-12-28: ядро реализовано и закоммичено (`991a644`). Решения по ходу:
  `MeetingPlanList` создаётся не-`const` в `meetingPlanPage`, иначе `ListenableBuilder`
  не перестраивал список после сохранения/удаления (одинаковый экземпляр в дереве);
  в виджет-тестах канал `opora/meetings` всегда замокан, иначе ответ на
  незарегистрированный канал не приходит в fake-async и `save()` остаётся в
  состоянии «Сохраняю…»; крупный шрифт 200% проверяется отдельным тестом на
  свежем дереве (`320×640`), а ленивый `ListView` прокручивается до карточки.
  Попутно исправлено предупреждение Kotlin-теста (`getString(id, null)` → `assertNotNull`).
  Проверки: `flutter analyze` — чисто; `flutter test` — 346 passed + 8 skipped;
  Kotlin :app:testDebugUnitTest — 56 тестов приложения (0 падений; 2 падения в
  собственном наборе плагина filepicker были и раньше, BUILD SUCCESSFUL);
  `flutter build apk --debug --target-platform android-arm64` — APK собран.
  Открытых блокеров нет. Коммит локальный, без push. Release без `android/key.properties`
  по-прежнему недоступен (by design).
- 2026-12-28 (завершение по запросу пользователя): аудит фичи по `skills/ui-ux-excellence/SKILL.md`.
  Единственный пробел — ошибка напоминания показывала snackbar без кнопки повтора (стандарт 4:
  «error с кнопкой повтора»); в приложении уже есть паттерн `SnackBarAction('Повторить')`.
  Добавлено: `meetingReminderNotice` / `retryMeetingReminder` (кнопка «Повторить» в snackbar
  ошибки напоминания; повтор поднимает alarm для той же записи, при успехе — «Напоминание включено»,
  при повторной ошибке snackbar возвращается), id записи фиксируется в редакторе до первого
  сохранения (иначе повтор создавал бы дубль собрания); отступ карточки ближайшего собрания
  выровнен по шкале 4dp (14 → 16). Тест `Ошибка напоминания: «Повторить» включает его без дубля
  собрания` (два повтора: ошибка → успех). Обновлён `docs/design/meeting-schedule.md`.
  Проверки: `flutter analyze` — чисто; `flutter test test/meeting_schedule_test.dart` — 24 passed;
  полный `flutter test` — 347 passed + 8 skipped; `gradlew :app:testDebugUnitTest` — BUILD SUCCESSFUL
  (задача UP-TO-DATE, Kotlin-код не менялся; 56 тестов приложения из прошлого прогона);
  `flutter build apk --debug --target-platform android-arm64` — `build/app/outputs/flutter-apk/app-debug.apk`
  собран (Flutter-движок в APK только `arm64-v8a`). Коммит `69e2842`
  `fix: offer retry when a meeting reminder fails to arm` (3 файла: `lib/meeting_schedule.dart`,
  `test/meeting_schedule_test.dart`, `docs/design/meeting-schedule.md`), локальный, без push.
  Статус «Мои собрания»: DONE. Следующий шаг — решение пользователя о следующей фиче или версии/публикации.

### Расширение покрытия тестами (2026-12-28)
- Коммит `9b33b62` `test: cover vault sync failures, reader tools, reminders and week review`
  (5 файлов, +737 строк; локальный, без push). Трейлер `Co-authored-by: Perplexity Autopilot <autopilot@local>`.
- Изменённые/новые файлы: `test/vault_sync_test.dart` (+4: UTF-8 склейка из двух
  байтовых записей, ошибка записи поднимает `failed` и сбрасывается `save()`, серверный
  `start` слушает порт и отвечает 400 на POST, клиентский `stop()` отменяет таймер);
  `test/week_review_test.dart` (новый, 2: `WeekStats` с `a:`/`weeknote:` и виджет обзора),
  `test/reminders_test.dart` (+8: не-Android `setReminder`, скрытие до завтра, клики слотов
  0/1/2, кэш дня, смена времени, таймер 30 с); `test/reading_flow_test.dart` (новый, 5:
  ежедневник, ошибка ссылки, импорт EPUB с валидациями, битый EPUB, отмена замены);
  `test/reader_extra_test.dart` (новый, 6: оглавление, поиск, свайпы раздел/страница,
  иллюстрация, полноэкранный режим). Попутно удалены временные `tool/_cov.cjs`,
  `tool/_covmiss.cjs`.
- Проверки: `flutter analyze` — No issues found; `flutter test --coverage` — 372 passed +
  8 skipped (было 347 + 8; +25 тестов), покрытие 90,8% (6839/7530), было 88,9% (6696/7530):
  vault 73,3→85,4%, reading 79,8→96,0%, reminders 83,0→93,6%, week_review 83,2→99,0%;
  `flutter build apk --debug --target-platform android-arm64` —
  `build/app/outputs/flutter-apk/app-debug.apk` собран (Flutter-движок только `arm64-v8a`).
- Версия `2.1.0+12` не мажорная: сборка всех платформ, push, тег и `gh release create` не
  выполнялись. Release-сборка локально недоступна без `android/key.properties` (by design).
  Открытых блокеров нет. Следующий шаг — решение пользователя о следующей фиче или
  версии/публикации.

## Инкремент (оценка 10/10) — «Шаг дня» (вопрос по текущему шагу)

### Зачем
Главный ежедневный сценарий приложения — работа по 12 шагам — сейчас спрятан за вкладкой «Шаги»:
на главной видна только строка прогресса «Текущая работа по шагу». Участник, открыв приложение
днём, не получает конкретного следующего действия и должен сам вспомнить, где он остановился.
«Шаг дня» выводит на главную следующий неотвеченный вопрос текущего шага (с учётом выбранной
недели и дорожки «Любящий родитель»), позволяет ответить в одно касание в существующем редакторе
ответа и обновляется сразу после сохранения. Дополнительный слот напоминания «Шаг дня» делает
ежедневную практику регулярной. Ценность 10/10: это ядро продукта, офлайн, без новых зависимостей,
разрешений и сетевых запросов.

Отклонённые альтернативы: виджет Android (большой нативный объём, отдельный проект),
экспорт/печать дневника (приватность и формат), FLAG_SECURE (уже отклоняли дважды),
напоминание о резервной копии (6–7/10), дыхательная практика в «Тихой паузе» (полезно, но
вторично относительно шагов), быстрый чек-ин чувств (уже есть «Как я?» в быстрых действиях).

### Решения
1. Ядро — новый модуль `lib/step_day.dart` (`part of 'main.dart'`): чистая функция `stepFocus()`
   возвращает запись `StepFocus` о следующем неотвеченном вопросе; поиск идёт от текущей недели
   вперёд, затем по кругу назад, чтобы не потерять пропущенные вопросы; если вопросов нет,
   возвращается авторская подсказка `prompt()`; если всё отвечено — состояние `finished`.
2. Блок главной `step` превращается из строки списка в отдельную карточку «Шаг дня» с заголовком
   «Текущая работа по шагу», прогрессом, текстом вопроса и главным CTA «Ответить». Нажатие на
   заголовок/«Открыть шаг» ведёт на вкладку «Шаги» (сохраняет привычный путь).
3. Ответ открывается существующим `edit('a:<weekId>:<j>', 'Шаг N • вопрос M', ['Ответ', ...crisis],
   intro: question, answer: true, focusFirst: true)`; неделя при необходимости материализуется
   через `materialize(scope(), weekIndex)`. После сохранения `v` уведомляет `ListenableBuilder`,
   и карточка показывает следующий вопрос. Пустая неделя не создаётся до нажатия «Ответить».
4. Напоминания: в `_slots` добавляется четвёртый слот «Шаг дня» (по умолчанию 10:00), в Android
   `DailyReminder.SLOT_COUNT` становится 4; нажатие на карточку due-напоминания отмечает день и
   открывает редактор следующего вопроса (`openStepFocus()`). Напоминание остаётся выключенным,
   пока пользователь сам его не включит.
5. Настройка главного экрана: id `step` и его положение в `_home` сохраняются, меняется только
   подпись на «Шаг дня»; для новичков набор `newcomerHome` не расширяется.

### Архитектура / файлы
- `lib/step_day.dart` (новый): `StepFocus`, `stepFocus()`, `openStepFocus()`, `StepTodayCard`.
- `lib/home_blocks.dart`: подпись `homeBlocks['step']`, рендер карточки в `home()`.
- `lib/reminders.dart`: слот 3, `reminderDefaultMinute`, обработка нажатия `TodayPrompts`.
- `lib/main.dart`: подключение `part 'step_day.dart';`.
- `android/app/src/main/kotlin/org/vdacompanion/vda_app/DailyReminder.kt`: `SLOT_COUNT = 4`.
- `android/app/src/test/kotlin/org/vdacompanion/vda_app/DailyReminderTest.kt`: граница слота 4.
- `docs/design/step-day.md` (новый): назначение, состояния, данные, напоминание.
- Тесты: `test/step_day_test.dart` (логика и виджет: вопрос, ответ, завершение, пустой источник,
  дорожка родителя, крупный шрифт 200% на 320×640), обновление существующих тестов главной,
  `test/reminders_test.dart` (слот 3), `test/core_test.dart`, `test/experience_test.dart`.

### UI/UX (skills/ui-ux-excellence)
- Один главный CTA на карточке — «Ответить» (заполненная кнопка), остальные действия — текстовая
  ссылка «Открыть шаг». Заголовок, контекст «Шаг N • неделя M», вопрос и прогресс без шума.
- Отступы и радиусы по шкале 4/8dp, как у соседних карточек; тач-зоны не меньше 48×48dp.
- Контраст — штатные цвета темы Material 3 (WCAG AA), крупный шрифт до 200%: текст переносится,
  карточка не переполняется на 320×640, главная прокручивается.
- Состояния: загрузка не нужна (локальные данные читаются синхронно); пусто — авторская подсказка
  с кнопкой «Записать размышление»; завершено — «Все вопросы шага отвечены» и «Открыть шаг»;
  ошибок сети нет; успех — сохранённый ответ сразу виден в прогрессе и следующем вопросе.
- Без блокировки UI-потока и без TODO/заглушек.

### Non-goals
- Не менять алгоритм недель, выбор вопросов, порядок плана и хранение ответов.
- Не добавлять новые экраны навигации, виджеты и фоновые задачи, кроме слота напоминания.
- Не включать напоминание по умолчанию и не менять существующие пользовательские настройки
  без необходимости.

### Верификация
- `dart format` изменённых Dart-файлов; `flutter analyze`.
- `flutter test test/step_day_test.dart`, `test/home_test.dart`, `test/reminders_test.dart`,
  `test/core_test.dart`, `test/experience_test.dart`; затем полный `flutter test`.
- `android\gradlew.bat :app:testDebugUnitTest --console=plain --no-daemon`.
- `flutter build apk --debug --target-platform android-arm64`.
- Результат 2026-12-28: `dart format` — 9 файлов без изменений; `flutter analyze` — No issues found;
  `flutter test` — 383 passed + 8 skipped; `:app:testDebugUnitTest` — 57 тестов приложения без
  ошибок (BUILD SUCCESSFUL); `app-debug.apk` собран (171 446 713 байт).

- Локальный коммит с трейлером `Co-authored-by: Perplexity Autopilot <autopilot@local>`;
  push/tag/release не выполнять (версия `2.1.0+12` не мажорная, нужно подтверждение).

### Журнал
- 2026-12-28: выбран инкремент «Шаг дня» (оценка 10/10); план записан, начата реализация ядра.
- 2026-12-28: реализация завершена и закоммичена локально (`b5009e2`, 12 файлов). Карточка «Шаг дня»
  на главной показывает следующий неотвеченный вопрос по неделям (с переходом вперёд и возвратом
  к пропущенным), отвечает в существующем редакторе в одно касание, поддерживает размышление при
  пустом источнике и состояние «Все вопросы шага отвечены». Добавлен 4-й слот напоминания
  «Шаг дня» (10:00 по умолчанию, Android `SLOT_COUNT = 4`). Исправлены тесты главной, у которых
  плитки уходили под нижнюю панель из-за выросшей карточки. Проверки: analyze чист, 383 passed +
  8 skipped, Kotlin 57/57, debug APK android-arm64 собран. Блокеров нет; push/tag/release не
  выполнялись.
### Завершение по запросу пользователя (2026-12-28): аудит UI/UX карточки «Шаг дня»
- Аудит по `skills/ui-ux-excellence/SKILL.md`. Пробелы были только в `StepTodayCard`: дублирующая
  кнопка-шеврон (два независимых тап-таргета на «открыть шаг»: заголовок и `IconButton` с tooltip)
  и значения вне шкалы 4/8 dp (`SizedBox(height: 6)`, `vertical: 10`, радиус прогресса 6).
- Исправлено (`lib/step_day.dart`): заголовок и шеврон объединены в одну тапаемую строку `InkWell`
  с `minHeight: 48`, шеврон декоративный (`onSurfaceVariant`, без отдельного Semantics-узла);
  отступы 8/8, радиус прогресса 8, убраны `left: 0` и лишний `Padding`.
- Тесты (`test/step_day_test.dart`, +2): «Заголовок карточки открывает вкладку „Шаги“» и
  «Карточка „Шаг дня“ проходит гайдлайны доступности» (`labeledTapTargetGuideline`,
  `androidTapTargetGuideline`). Обновлён `docs/design/step-day.md`.
- Проверки: `dart format` — без изменений; `flutter analyze` — No issues found;
  `flutter test` — 385 passed + 8 skipped (было 383); `flutter build apk --debug --target-platform android-arm64` —
  `build/app/outputs/flutter-apk/app-debug.apk` (171 446 713 байт; `libflutter.so` только `arm64-v8a`,
  `libdartjni.so` плагина — под 3 ABI). Kotlin-код не менялся, Kotlin-тесты не перезапускались.
- Коммит `7464def` `fix: make step of the day card a single open-the-step target` (3 файла: `lib/step_day.dart`,
  `test/step_day_test.dart`, `docs/design/step-day.md`), локальный, без push. Версия `2.1.0+12` не менялась.
  Открытых блокеров нет.

### Дополнение тестов по запросу пользователя (2026-12-28): план недель, части, преамбулы, восстановление копии
- Добавлены 11 тестов в 4 файлах (только `test/`, +690 строк):
  - `test/weeks_test.dart` (+5): «План: пустой план, свой вопрос и отмена»; «План: перемешать, порядок, правка, стрелки, перенос и убрать»; «План: отвеченный вопрос убирается с подтверждением»; «План: „Открыть“ переключает текущую неделю»; «Мои ответы: „Без ответа“ и копирование в буфер».
  - `test/parts_test.dart` (+2): «Части: любящий родитель, прошлые диалоги и запись по вопросам»; «Карта частей: повтор названия и удаление своей части».
  - `test/preambles_test.dart` (+3): «Экспорт преамбулы: выбор из нескольких, сохранение и отмена»; «Экспорт одной преамбулы, ошибка записи и пустая преамбула»; «Редактор преамбулы: пустой текст, название по умолчанию и удаление» (включая сохранение при возврате через PopScope).
  - `test/backup_test.dart` (+1): «Восстановление по ключу: отмена, ошибка и успех».
- Проверки: `dart format` изменённых тестов; `flutter analyze` — No issues found; `flutter test` — 396 passed + 8 skipped (было 385); `flutter build apk --debug --target-platform android-arm64` — `build/app/outputs/flutter-apk/app-debug.apk` (171 446 713 байт). Kotlin-код не менялся, Kotlin-тесты не перезапускались. Покрытие `flutter test --coverage` не пересчитывалось.
- Коммит `1eb4979` `test: cover plan editing, preambles export and backup restore` с трейлером `Co-authored-by: Perplexity Autopilot <autopilot@local>`, локальный, без push.
- Версия в `pubspec.yaml` — `2.1.0+12`, последний тег — `v2.1.0`: мажорный `vX.0.0` не достигнут, поэтому полная сборка всех платформ, тег, push и GitHub Release не выполнялись. Открытых блокеров нет.
## Release v3.0.0 (2026-12-28; replaced v2.2.0, which was deleted with its tag)
- Published https://github.com/mikethefirst0/vda_app/releases/tag/v3.0.0 (tag on 4c88c89, PR #11), version 3.0.0+2018, treated as a major release (all platforms). Same code as 2.2.0.
- History of the deleted 2.2.0 entry:
- Published https://github.com/mikethefirst0/vda_app/releases/tag/v2.2.0 (tag on 4fdcfc5, PR #10). Version 2.2.0+2017. All 4 Android APKs release-signed, iOS unsigned, Linux, Windows.
- Release keystore created 2026-12-28: C:\keys\opora-release.jks (alias opora, PKCS12, SHA-256 22:41:0E:D0:...:FE:B8), passwords in C:\keys\opora-release.properties; copy in D:\keys-backup. GitHub secrets ANDROID_KEYSTORE_BASE64/PASSWORD/KEY_ALIAS/KEY_PASSWORD set. Never commit; losing it blocks all future updates.
- Test devices still run debug-signed 2017: one-time migration (backup > uninstall > install signed APK > restore).
