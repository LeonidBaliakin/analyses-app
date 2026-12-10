---
description: "Задачи реализации и повторной приёмки соответствия HTML и Android"
---

# Tasks: Согласование мобильного приложения с HTML-демо

**Исходные материалы** — [план](plan.md), [спецификация](spec.md), [решения](research.md), [модель данных](data-model.md), [локальные записи и загрузка](contracts/local-records-and-upload.md), [навигация и отчёт](contracts/navigation-and-reports.md), [доступ и каталоги](contracts/access-and-directories.md), [инструкция по приёмке](quickstart.md).

## Format

`- [ ] Tnnn [P] [USn] Действие и путь`. `[P]` отмечает работу, которую можно выполнять параллельно по указанным ниже зависимостям. `[USn]` указывает пользовательский сценарий спецификации. Пути относятся к корню репозитория. Сравнительные снимки и отчёт пишутся в `apps/health_app/build/releases/html-parity/`, рядом с установочным файлом. В задачах со снимками `{html,android}` означает два файла с указанным именем.

## Phase 1: Setup

- [X] T001 [P] Проверить версии SDK из `.flutter-version` и команды ADB, aapt и apksigner. Сверить доступную базовую сборку `apps/health_app/build/releases/Orange-of-Health-0.1.11.apk`, versionCode 12 и сертификат. Зафиксировать доступность базы для проверки обновления в `apps/health_app/build/releases/html-parity/environment.md`.
- [X] T002 [P] Поднять в отдельном браузерном профиле эталон `684b3c8` по `specs/001-align-html-ui/quickstart.md` с `index.html`, `home-widgets.js`, `local-labs.js`, `local-labs.css` и `img/share-report-demo.png`. Проверить загрузку ресурсов, зафиксировать исходные условия и дату для относительных сроков в `apps/health_app/build/releases/html-parity/html-reference.md`.
- [X] T003 Подготовить две временные независимые среды AVD для чистой установки и обновления. Записать модель, API, серийные номера, размеры области приложения и профиль браузера в `apps/health_app/build/releases/html-parity/environment.md`. Задать основной режим 480 dp / 480 CSS px, одинаковую доступную высоту, RU, светлую тему и текст 100%.

## Phase 2: Foundational

- [X] T004 [P] Зафиксировать начальное поведение истории, ручной сдачи, первого события и приёма файла по `apps/health_app/test/records_flow_test.dart`, `apps/health_app/test/originals_flow_test.dart` и `apps/health_app/test/features/capture_widget_test.dart`. Отметить воспроизводимые пробелы и уже проходящие сценарии в `apps/health_app/build/releases/html-parity/baseline.md`.
- [X] T005 [P] Подготовить одинаковый синтетический набор для обеих сред по `specs/001-align-html-ui/quickstart.md`. Включить две сдачи одного дня, старую запись, давление, отдельные контрольные маркеры для публичного отчёта, `infra/server/fixtures/synthetic-lab.png` и синтетический PDF. Записать входные значения и порядок подготовки в `apps/health_app/build/releases/html-parity/fixtures.md`.
- [X] T006 Подготовить `apps/health_app/build/releases/html-parity/acceptance.md` с 13 строками из матрицы `specs/001-align-html-ui/quickstart.md`. Для каждой предусмотреть снимки, пройденные действия, ожидаемый и фактический результат, статус и основание для допустимого различия. В шапке предусмотреть идентификаторы APK, HTML, устройства и набора данных.

## Phase 3: User Story 1 - Первая запись без заполнения анкеты (Priority: P1)

**Цель** — дать прямой вход к событию, дневнику и загрузке бланка с первой записью офлайн. FR-001–FR-003, FR-021.

**Независимая проверка** — по отдельности начать эти сценарии без профиля. Сохранить событие и пару давления, открыть PDF и фото после перезапуска, возобновить проверку и подтвердить показатели. Отмена, ошибка и повтор дают ожидаемое количество записей. Сценарий V1.

### Tests

- [X] T007 [P] [US1] Покрыть создание первого владельца с записью, откат записи/истории/outbox, потерянный ответ и повтор операции, конфликт ревизии профиля и совместимость прежних записей в `packages/local_store/test/records_database_test.dart`.
- [X] T008 [P] [US1] Покрыть первую загрузку без профиля, отказ после проверки файла, конкурентный повтор одного SHA-256, неизменность байтов, старые ссылки и успешный повтор в `packages/local_store/test/originals_database_test.dart`.
- [X] T009 [P] [US1] Проверить прямой вход в событие и дневник, проверку ввода, отмену, отказ разрешения, частично введённое давление и сохранение пары в `apps/health_app/test/features/capture_widget_test.dart` и `apps/health_app/test/features/home_diary_test.dart`.
- [X] T010 [P] [US1] Проверить выбор файла и камеры, возобновление опроса и ручную проверку при недоступном OCR, принадлежность оригинала и идемпотентное подтверждение в `apps/health_app/test/originals_flow_test.dart` и `apps/health_app/test/processing_flow_test.dart`.

### Implementation

- [X] T011 [US1] В `apps/health_app/lib/features/records/src/records_view_model.dart` и `packages/local_store/lib/src/records_database.dart` дать форме временного владельца и переиспользовать атомарный пакет записи, истории и outbox для первого подтверждения. Соблюсти поля [`MedicalProfile.id`, `MedicalProfile.name`, `MedicalProfile.birthDate`, `MedicalProfile.details`, `ProfileDetails.fields`, `ProfileDetails.history`, `ProfileDetails.events`, `RecordMutation.operationId`, `RecordMutation.record`, `RecordMutation.expectedRevision`, `RecordMutation.delete`, `RecordEntry.revision` и `RecordEntry.deleted`](data-model.md#локальные-записи).
- [X] T012 [US1] Подключить событие и дневник из действующих точек входа к общему сохранению через `apps/health_app/lib/features/records/src/local_capture.dart`, `apps/health_app/lib/features/capture/src/diary_view_model.dart` и `apps/health_app/lib/features/capture/capture.dart`. Дать добавить, исправить и убрать строки черновика события. Сохранить ввод при конфликте, открыть историю сахара, давления и сна с датой и необязательным временем, записать давление одной парой. Соблюсти поля [`EventCaptureRow.source`, `EventCaptureRow.kind`, `EventCaptureRow.fields`, `ProfileEvent.kind`, `ProfileEvent.start`, `ProfileEvent.end`, `ProfileEvent.fields`, `MedicationCourse.profileId`, `MedicationCourse.start`, `MedicationCourse.end`, `HomeMeasurement.profileId`, `HomeMeasurement.id`, `HomeMeasurement.name`, `HomeMeasurement.date`, `HomeMeasurement.value`, `HomeMeasurement.unit`, `HomeMeasurement.source`, `HomeMeasurement.minuteOfDay` и `HomeMeasurement.utcOffsetMinutes`](data-model.md#локальные-записи).
- [X] T013 [US1] В `packages/local_store/lib/src/records_database.dart` и `apps/health_app/lib/features/documents/src/originals_view_model.dart` принимать проверенный файл и при необходимости владельца одной транзакцией, возвращать прежний ID при повторном выборе и сохранять открытие оригиналов старых версий. Соблюсти поля [`OriginalDocument.documentId`, `OriginalDocument.originalId`, `OriginalDocument.profileId`, `OriginalDocument.fileName`, `OriginalDocument.mime`, `OriginalDocument.size`, `OriginalDocument.sha256`, `OriginalDocument.importedAt`, `OriginalDocument.importSource` и `OriginalDocument.cloudState`](data-model.md#оригинал-и-две-независимые-проверки). Проверить байты при чтении через действующий контракт оригиналов.
- [X] T014 [US1] В `apps/health_app/lib/app/health_app.dart`, `apps/health_app/lib/features/records/src/upload_context_list.dart` и `apps/health_app/lib/features/documents/src/originals_page.dart` привязать камеру, галерею и PDF к собственной записи, открыть сохранённый оригинал и восстановить опрос по устойчивому `selectionId`. Поддержать пропуск, возврат, отмену и ошибку выбора. Соблюсти поля [`UploadContextDraft.id`, `UploadContextDraft.profileId`, `UploadContextDraft.selectionId`, `UploadContextDraft.values`, `UploadContextDraft.originalMedicationIds`, `UploadContextDraft.selectedMedicationIds`, `UploadContextDraft.revision`, `UploadContextDraft.confirmationOperationId` и `UploadContextDraft.confirmed`](data-model.md#оригинал-и-две-независимые-проверки).
- [X] T015 [US1] В `apps/health_app/lib/features/processing/src/processing_view_model.dart`, `apps/health_app/lib/features/processing/src/processing_page.dart` и `apps/health_app/lib/features/records/src/records_page.dart` связать видимый режим обработки, ручной путь `manual-review-v1`, повтор и отдельное подтверждение с тем же оригиналом. Показать ожидающий проверки бланк до подтверждения значений. Соблюсти поля [`ProcessingJob.id`, `ProcessingJob.original`, `ProcessingJob.mode`, `ProcessingJob.runtimeId`, `ProcessingJob.status`, `ProcessingDraft.jobId`, `ProcessingDraft.originalId`, `ProcessingDraft.documentId`, `ProcessingDraft.profileId`, `ProcessingDraft.originalSha256`, `ProcessingDraft.mode`, `ProcessingDraft.rows`, `ProcessingDraft.revision`, `ProcessingDraft.confirmed`, `DraftRow.source`, `DraftRow.review` и `DraftRow.included`](data-model.md#оригинал-и-две-независимые-проверки).
- [X] T016 [US1] Запустить целевые SQLite и Flutter-проверки T007–T010, затем пройти V1 из `specs/001-align-html-ui/quickstart.md` на свежих данных. Записать результат по каждой точке входа, отмене, отказу, перезапуску и повтору в `apps/health_app/build/releases/html-parity/scenarios.md`.

## Phase 4: User Story 2 - История сдач и ручной ввод (Priority: P1)

**Цель** — довести историю и форму до эталона, сохраняя идентичность сдачи, исходные значения и прежние записи. FR-004–FR-008, FR-021.

**Независимая проверка** — из Главной, истории и примера открыть ручную форму, подтвердить две сдачи за один день, перезапустить офлайн, проверить даты, время, исходные поля, повод, оригинал и отмену удаления. Сценарий V2.

### Tests

- [X] T017 [P] [US2] Дополнить `apps/health_app/test/records_flow_test.dart` проверками порядка способов, подготовки и подтверждения ручной сдачи, возврата без потери полей, дат RU/EN, двух сдач одного дня, записи без времени, старой строки, повода и удаления.

### Implementation

- [X] T018 [US2] В `apps/health_app/lib/features/capture/capture.dart` и `apps/health_app/lib/features/records/src/records_page.dart` расположить камеру, галерею, файл/PDF, ручной ввод и пересылку по почте в порядке эталона. Открывать форму напрямую из трёх точек входа, из примера объяснять назначение записи. Отмена возвращает прежний режим, для недоступного способа виден доступный путь.
- [X] T019 [US2] В `apps/health_app/lib/features/records/src/lab_visit_editor.dart`, `apps/health_app/lib/presentation/calendar_input.dart` и ARB `apps/health_app/lib/l10n/app_ru.arb`, `apps/health_app/lib/l10n/app_en.arb` согласовать порядок полей, общие поля сдачи, необязательное время, добавление и удаление показателя, варианты границ и раскрытие параметров. Соблюсти поля [`CalendarDate.year`, `CalendarDate.month`, `CalendarDate.day`, `LabResult.name`, `LabResult.value`, `LabResult.unit`, `LabResult.reference`, `LabResult.laboratory`, `LabResult.date`, `LabResult.visitMinuteOfDay`, `LabResult.method`, `LabResult.specimen`, `LabResult.coding`, `SourceValue.raw` и `SourceValue.kind`](data-model.md#локальные-записи).
- [X] T020 [US2] В `apps/health_app/lib/features/records/src/lab_visit_editor.dart` и `apps/health_app/lib/features/records/src/records_view_model.dart` привести к эталону экран подтверждения, сохранение черновика при возврате и переход в собственную историю после подтверждения. Использовать атомарный путь T011, сохраняя поля [`LabResult.id`, `LabResult.profileId`, `LabResult.visitId`, `RecordMutation.operationId` и `RecordMutation.expectedRevision`](data-model.md#локальные-записи).
- [X] T021 [US2] Согласовать верхние действия, пустое состояние, компактные даты и колонки истории, сортировку по времени, поиск, фильтр по поводу и показ синхронизации и оригиналов в `apps/health_app/lib/features/records/src/records_page.dart` и `apps/health_app/lib/features/records/src/lab_visit_reasons.dart`. Использовать поля [`LabResult.visitId`, `LabResult.visitMinuteOfDay`, `LabResult.date`, `LabResult.laboratory` и `DocumentRecordSource.originalId`](data-model.md#локальные-записи).
- [X] T022 [US2] В `apps/health_app/lib/features/records/src/records_page.dart`, `apps/health_app/lib/features/records/src/records_view_model.dart` и `apps/health_app/lib/features/documents/src/view_models/visit_list_view_model.dart` показать подробности сдачи, оригинал и область подтверждаемого удаления. Проверить отображение прежних строк и сохранение истории ревизий. Соблюсти поля [`LabResult.documentSource`, `LabResult.value`, `LabResult.unit`, `LabResult.reference`, `RecordMutation.delete` и `RecordEntry.deleted`](data-model.md#локальные-записи).
- [X] T023 [US2] Запустить `apps/health_app/test/records_flow_test.dart` и независимо пройти V2 из `specs/001-align-html-ui/quickstart.md`. Зафиксировать результат перезапуска, сортировки, сохранения полей и повтора в `apps/health_app/build/releases/html-parity/scenarios.md`.

## Phase 5: User Story 3 - Главная, показатели и «Мой экран» (Priority: P1)

**Цель** — согласовать два вида Главной, графики, настройки и обзор. FR-009–FR-011.

**Независимая проверка** — открыть пустую Главную и оба вида примера, сверить значения и границы, изменить виджеты и фильтры, открыть показатель и восстановить настройку после перезапуска.

### Tests

- [X] T024 [P] [US3] Добавить проверку пустой и демонстрационной Главной, сопоставимых границ, исходных подписей, пустого результата и перехода по поиску в `apps/health_app/test/home_dashboard_test.dart`.
- [X] T025 [P] [US3] Проверить четыре стартовых виджета, порядок, формат, раскрытие, раздельные настройки и десять шагов с доступной целевой командой в `apps/health_app/test/features/summary_choices_widget_test.dart`.

### Implementation

- [X] T026 [US3] В `apps/health_app/lib/features/summary/src/view_models/home_dashboard_data.dart` и `apps/health_app/lib/features/summary/src/views/home_previews.dart` привести подписи точек, единицы, даты, статусы, референсы и карточки к эталону. Соблюсти поля [`HomePoint.date`, `HomePoint.raw`, `HomePoint.value`, `HomePoint.status`, `HomeWidgetData.unit`, `HomeWidgetData.low` и `HomeWidgetData.high`](data-model.md#состояние-представления-и-отчёта).
- [X] T027 [US3] В `apps/health_app/lib/features/summary/src/views/summary_home.dart` и `apps/health_app/lib/features/summary/src/views/summary_page.dart` воспроизвести порядок действий пустой Главной, компактное обозначение примера, дату и число сдач, классические карточки, поиск и выбор систем. Использовать действующее хранение [`AppPreferences.uiSelections`](data-model.md#состояние-представления-и-отчёта).
- [X] T028 [US3] В `apps/health_app/lib/features/summary/src/views/home_grid.dart` и `apps/health_app/lib/features/summary/src/views/home_widget_config.dart` согласовать стартовый состав, настройку виджета и показателя, раскрытие, сравнение и переход к показателю. Дать изменить порядок перетаскиванием и доступным действием с клавиатуры или кнопками. Сохранять выбор, формат и порядок для каждого режима через [`AppPreferences.uiSelections`](data-model.md#состояние-представления-и-отчёта).
- [X] T029 [US3] В `apps/health_app/lib/features/summary/src/views/home_guide.dart` и `packages/design_system/lib/src/spotlight_anchor.dart` сверить порядок десяти шагов, возможность использовать подсвеченное действие, закрыть и повторно открыть обзор. Хранить текущий шаг в области обзора «Моего экрана» по [модели Главной](data-model.md#состояние-представления-и-отчёта).
- [X] T030 [US3] Выполнить T024–T025 и пройти часть V3 для Главной по `specs/001-align-html-ui/quickstart.md`. Зафиксировать проверку обоих режимов, фильтра, настройки, открытия показателя, перезапуска и целевого действия обзора в `apps/health_app/build/releases/html-parity/scenarios.md`.

## Phase 6: User Story 4 - Динамика и отчёт за период (Priority: P2)

**Цель** — согласовать мобильную таблицу, фильтры, события и состав выбранного отчёта. FR-012–FR-013.

**Независимая проверка** — открыть динамику с Главной и из «Ещё», применить свой период, найти показатель, открыть события, повернуть экран и сравнить состав полученного отчёта с выбранными сдачами.

### Tests

- [X] T031 [P] [US4] Покрыть закрепление, исходную позицию, длинные заголовки, поиск, пустой период, две сдачи дня и сохранение фильтров и видимой области при повороте в `apps/health_app/test/features/history_widget_test.dart` и `apps/health_app/test/features/history_view_model_test.dart`.
- [X] T032 [P] [US4] Проверить, что локальный предпросмотр и PDF получают согласованный снимок, а дальнейшие изменения фильтров и данных его не меняют, в `apps/health_app/test/features/result_transfer_test.dart`.

### Implementation

- [X] T033 [US4] В `apps/health_app/lib/features/history/src/history_view.dart` и `apps/health_app/lib/features/history/src/history_models.dart` согласовать закрепление, последнюю сдачу, прокрутку, подписи, единицы, пропуски и отметки. Соблюсти поля [`HistoryVisit.id`, `HistoryVisit.date`, `HistoryVisit.source`, `HistoryVisit.minuteOfDay`, `HistoryRow.id`, `HistoryRow.name`, `HistoryRow.group`, `HistoryPoint.value`, `HistoryPoint.unit`, `HistoryPoint.reference`, `HistoryPoint.source`, `HistoryPoint.status`, `HistoryPoint.date`, `HistoryPoint.visitId` и `HistoryPoint.visitMinuteOfDay`](data-model.md#состояние-представления-и-отчёта).
- [X] T034 [US4] В `apps/health_app/lib/features/history/src/history_view.dart` и `apps/health_app/lib/features/history/src/history_view_model.dart` согласовать события, легенду, фильтры, отправку, поиск и поворот. Сохранить отдельно ввод диапазона и применённый период, выбранные показатели и позицию. Использовать поля [`HistoryEvent.id`, `HistoryEvent.kind`, `HistoryEvent.start` и `HistoryEvent.end`](data-model.md#состояние-представления-и-отчёта).
- [X] T035 [US4] В `apps/health_app/lib/features/reports/src/local_history.dart`, `apps/health_app/lib/features/history/src/history_document.dart` и `apps/health_app/lib/data/reports/history_pdf.dart` передать в просмотр, локальный предпросмотр и PDF один зафиксированный состав. Показать доступный способ при ограничении платформы. Соблюсти поля [`HistoryPrintSnapshot.rows`, `HistoryPrintSnapshot.dates`, `HistoryPrintSnapshot.visits`, `HistoryPrintSnapshot.events`, `HistoryPrintSnapshot.period`, `HistoryPrintSnapshot.isDemo` и `HistoryPrintSnapshot.profile`](data-model.md#состояние-представления-и-отчёта).
- [X] T036 [US4] Выполнить T031–T032 и часть V3 для динамики из `specs/001-align-html-ui/quickstart.md`. Сопоставить таблицу, график, повёрнутый вид, предпросмотр и PDF, записать результат в `apps/health_app/build/releases/html-parity/scenarios.md`.

## Phase 7: User Story 5 - Первый запуск, навигация, профиль и поддержка (Priority: P2)

**Цель** — открыть Главную сразу, согласовать оболочку, возвращаемый обзор, вход и поддержку. FR-014–FR-016.

**Независимая проверка** — на чистом запуске открыть все пункты «Ещё», пройти и повторить девять шагов, проверить гостя и демо-вход, сохранить раздельные черновики и восстановить их после перезапуска.

### Tests

- [X] T037 [P] [US5] Проверить доступную Главную, контекстные разрешения, девять шагов, пропуск и повтор, порядок и фокус меню, навигацию в компактном и широком окнах в `apps/health_app/test/app_introduction_test.dart` и `apps/health_app/test/app_test.dart`.
- [X] T038 [P] [US5] Проверить раздельные сессии, формат телефона и подтверждение выхода в `apps/health_app/test/account_flow_test.dart`. Добавить `apps/health_app/test/features/support_draft_test.dart` для восстановления трёх видов черновика из двух режимов и повторного сохранения после ошибки.

### Implementation

- [X] T039 [US5] В `apps/health_app/lib/app/navigation/app_router.dart`, `apps/health_app/lib/features/device_access/src/device_access_views.dart` и `apps/health_app/lib/features/introduction/src/introduction_view_model.dart` открыть Главную сразу, вызывать разрешения из действия и согласовать девять первых шагов, возврат, пропуск и повтор. Соблюсти область [`AppPreferences.introductionCompleted`](data-model.md#состояния-оболочки-поддержки-и-каталогов).
- [X] T040 [US5] В `apps/health_app/lib/app/shell/app_shell.dart` и `apps/health_app/lib/app/navigation/app_router.dart` согласовать восемь пунктов «Ещё», отметку и вход в пример, шапку, закрытие и возврат фокуса, уведомления и активный раздел. Сохранить доступ к основным разделам снизу на телефоне и сбоку в широком окне.
- [X] T041 [US5] В `apps/health_app/lib/features/profile/src/views/profile_page.dart`, `apps/health_app/lib/features/settings/src/views/settings_page.dart` и `apps/health_app/lib/app/navigation/app_router.dart` согласовать разделы, вход в дневник, язык и тему, демонстрационные телефон и почту, подтверждение выхода и ссылки на рабочий вход и устройства. Использовать разделение сессий и поля [`AppPreferences.language` и `AppPreferences.themeMode`](data-model.md#состояния-оболочки-поддержки-и-каталогов).
- [X] T042 [US5] В `apps/health_app/lib/features/settings/src/views/support_draft.dart` согласовать тему, сообщение, действия и видимый статус. Проверить раздельное хранение по типу и режиму через `apps/health_app/lib/data/preferences/shared_preferences_repository.dart`, восстановление и повтор сохранения с тем же текстом. Обозначить фактический статус отправки по [модели поддержки](data-model.md#состояния-оболочки-поддержки-и-каталогов).
- [X] T043 [US5] Выполнить T037–T038 и пройти часть V3 для оболочки, профиля и поддержки по `specs/001-align-html-ui/quickstart.md`. Записать результат для чистого запуска, демо и возврата в `apps/health_app/build/releases/html-parity/scenarios.md`.

## Phase 8: User Story 6 - Поделиться анализами и открыть отчёт специалиста (Priority: P2)

**Цель** — согласовать отправку и экран получателя, сохранить границы фиксированной публичной ссылки и локального предпросмотра. FR-017–FR-018.

**Независимая проверка** — открыть отправку из динамики и меню, декодировать QR, сравнить отправленный и скопированный адрес и открыть публичный отчёт. Изменить период локального предпросмотра и проверить отсутствие контрольных маркеров в публичном просмотре, поиске, деталях и PDF.

### Tests

- [X] T044 [P] [US6] Проверить единый адрес QR, отправки и копирования, видимый срок и состав, фильтрацию локального снимка, права рабочей сессии и набор действий получателя в `apps/health_app/test/features/sharing_transfer_test.dart`. По V3 из `specs/001-align-html-ui/quickstart.md` установить, какие области текущего публичного HTML читают изменяемые синтетические маркеры.

### Implementation

- [X] T045 [P] [US6] В `apps/health_app/lib/features/sharing/sharing.dart`, `apps/health_app/lib/features/sharing/src/sharing_view_model.dart` и `apps/health_app/lib/features/sharing/src/qr_view.dart` поставить рядом с QR прямое открытие примера, отправку и копирование одного адреса. Показать три варианта срока, состав, назначение публичной ссылки и локальный предпросмотр. Использовать [`HistoryPrintSnapshot.isDemo`, `HistoryPrintSnapshot.period`, `HistoryPrintSnapshot.rows` и `HistoryPrintSnapshot.visits`](data-model.md#состояние-представления-и-отчёта).
- [X] T046 [P] [US6] Проверить все источники `?demo=1&report=1` в `index.html` и `local-labs.js` по результату T044. Переключить оставшиеся изменяемые источники для таблицы, событий, дневника, поиска, карточек и PDF на один фиксированный синтетический набор по [модели публичного примера](data-model.md#состояние-представления-и-отчёта).
- [X] T047 [US6] В `apps/health_app/lib/features/sharing/src/shared_preview.dart`, `apps/health_app/lib/features/sharing/src/access_list.dart` и `apps/health_app/lib/app/navigation/app_router.dart` согласовать вход получателя и владельца, фильтры, доступный экспорт и управление доступами. Зафиксировать выбранное локальное содержимое через [`HistoryPrintSnapshot.rows`, `HistoryPrintSnapshot.events`, `HistoryPrintSnapshot.visits` и `HistoryPrintSnapshot.isDemo`](data-model.md#состояние-представления-и-отчёта). Сохранить проверку реальных разрешений действующим механизмом.
- [X] T048 [US6] Выполнить T044 и часть V3 для отправки из `specs/001-align-html-ui/quickstart.md`, включая публичный режим текущего HTML на loopback, поиск, детали и PDF с контрольными маркерами. Записать отдельно результат локального HTML и фактически доступного адреса из APK в `apps/health_app/build/releases/html-parity/scenarios.md`.

## Phase 9: User Story 7 - Найти лабораторию или врача (Priority: P3)

**Цель** — воспроизвести порядок действий двух каталогов и показывать фактические либо явно демонстрационные сведения. FR-019–FR-020.

**Независимая проверка** — открыть оба каталога до и после подтверждения адреса, проверить поиск, выбранные исследования и специальности, фильтры и переход к клинике. Сверить карточки на общей синтетической выборке и состояния неизвестных сведений в рабочих каталогах.

### Tests

- [X] T049 [P] [US7] Проверить порядок блоков и команды двух каталогов, выбранные исследования, базовый набор, специальности, выдачу и равные сравнимые значения в `apps/health_app/test/features/directory_widget_test.dart`.
- [X] T050 [P] [US7] Проверить закрытие адресного запроса, выбор подтверждённого адреса, неизвестное расстояние/цену/время, отказ геолокации и источник рабочего предложения в `apps/health_app/test/features/directory_live_catalog_widget_test.dart`.

### Implementation

- [X] T051 [US7] В `apps/health_app/lib/features/directory/src/directory_view_model.dart`, `apps/health_app/lib/features/device_access/src/device_access_view_model.dart` и `apps/health_app/lib/data/preferences/location_repository.dart` сохранить обзор при закрытом запросе, установить происхождение подтверждённой позиции и доступного предложения, выводить метки по сопоставимым данным. Соблюсти поля [`ProviderBranch.point`, `ProviderBranch.coordinateSource`, `ProviderBranch.website`, `ProviderBranch.source`, `ProviderDoctor.branchIds`, `ProviderDoctor.sourceSpecialties`, `ProviderDoctor.source`, `ProviderTest.branchIds`, `ProviderTest.source`, `DirectoryHit.distanceMeters` и `DirectoryHit.needsConfirmation`](data-model.md#состояния-оболочки-поддержки-и-каталогов).
- [X] T052 [US7] В `apps/health_app/lib/features/directory/directory.dart` и `apps/health_app/lib/features/directory/src/demo_appointments.dart` согласовать поиск, список на сдачу, базовый набор, фильтры, специальности, справку и запись, применить детерминированную демонстрационную проекцию с явной меткой. Отобразить доступность стоимости, времени и перехода к клинике по [модели каталога](data-model.md#состояния-оболочки-поддержки-и-каталогов).
- [X] T053 [US7] Выполнить T049–T050 и часть V3 для обоих каталогов по `specs/001-align-html-ui/quickstart.md`. Зафиксировать результаты до и после подтверждения адреса, на общей демо-выборке и при неизвестных сведениях в `apps/health_app/build/releases/html-parity/scenarios.md`.

## Phase 10: Polish & Cross-Cutting Concerns

### Сборка и подготовка финального прохода

- [X] T054 Согласовать RU/EN ключи `apps/health_app/lib/l10n/app_ru.arb` и `apps/health_app/lib/l10n/app_en.arb`, обновить генерацию локализаций, проверить основные компоненты `packages/design_system/lib/src/spotlight_anchor.dart` и изменённые формы на тему, масштаб, фокус и адаптивное окно по FR-022–FR-023.
- [X] T055 По `specs/001-align-html-ui/quickstart.md` проверить форматирование изменённых Dart-файлов, анализ, целевые тесты пакетов и полный Flutter-набор, затем собрать web для контроля совместимости. Записать команды и результаты в `apps/health_app/build/releases/html-parity/checks.md`.
- [X] T056 Повысить версию и versionCode в `apps/health_app/pubspec.yaml` и из каталога приложения выполнить `flutter build apk --release`. Скопировать `apps/health_app/build/app/outputs/flutter-apk/app-release.apk` в `apps/health_app/build/releases/` под именем выпуска. Проверить имя пакета, новую версию, versionCode больше 12 и совместимость сертификата с 0.1.11. Сохранить соседний файл SHA-256 и внести реквизиты в `apps/health_app/build/releases/html-parity/acceptance.md`.
- [X] T057 Установить APK T056 на чистый AVD, подготовить эталон T002 и одинаковые условия T003/T005. Зафиксировать реальный хеш установленного файла, ревизию HTML, вариант набора, время и параметры отображения по `specs/001-align-html-ui/quickstart.md` в `apps/health_app/build/releases/html-parity/acceptance.md`.

### Повторная сверка всех 13 состояний на Android-эмуляторе

В T058–T070 выполнить действия в приложении и в эталоне, дождаться завершения перехода и положить пару снимков рядом. Внести в `apps/health_app/build/releases/html-parity/acceptance.md` фактический результат по раскладке, подписям, порядку, первому экрану и видимому поведению при действии. При наличии нескольких обязательных подвидов сохранить дополнительные подписанные пары. Условия и допустимые различия перечислены в [матрице](quickstart.md#матрица-повторного-сравнения) и [спецификации](spec.md#assumptions).

- [X] T058 Сверить состояние 01 «Первый запуск» на чистых данных. Проверить доступность Главной, момент экскурсии и разрешения, пропуск и возврат к шагу из примера. Сохранить `apps/health_app/build/releases/html-parity/01-first-launch-{html,android}.png`.
- [X] T059 Сверить состояние 02 «Пустая Главная». Проверить переключатель, вход в пример, положение главного действия, три быстрых действия и возврат. Сохранить `apps/health_app/build/releases/html-parity/02-empty-home-{html,android}.png`.
- [X] T060 Сверить состояние 03 «Ещё». Проверить восемь пунктов, порядок, подписи, карточку примера, активное состояние и возврат фокуса после закрытия. Сохранить `apps/health_app/build/releases/html-parity/03-more-{html,android}.png`.
- [X] T061 Сверить состояние 04 «История анализов» в пустом и заполненном виде. Проверить дату и время, повод, лабораторию, статус, детали, поиск, открытие оригинала и две сдачи одного дня. Сохранить `apps/health_app/build/releases/html-parity/04-lab-history-{html,android}.png` и пары подвидов.
- [X] T062 Сверить состояние 05 «Демо-Главная». Проверить отметку демо, число сдач и период, подписи точек, единицы, известные границы, поиск, отбор систем и карточки. Сохранить `apps/health_app/build/releases/html-parity/05-demo-home-{html,android}.png`.
- [X] T063 Сверить состояние 06 «Динамика анализов». Проверить закрепление, последние столбцы, график событий, легенду, фильтры, поиск, PDF и поворот с сохранением выбора. Сохранить `apps/health_app/build/releases/html-parity/06-history-dynamics-{html,android}.png`.
- [X] T064 Сверить состояние 07 «Мой экран». Проверить четыре стартовых виджета, настройки, перенос, раскрытие, переход к показателю и работу выделенного действия обзора. Сохранить `apps/health_app/build/releases/html-parity/07-my-screen-{html,android}.png`.
- [X] T065 Сверить состояние 08 «Меню добавления». Проверить пять способов, их порядок и подписи, видимый отказ и доступный запасной путь. Сохранить `apps/health_app/build/releases/html-parity/08-add-menu-{html,android}.png`.
- [X] T066 Сверить состояние 09 «Ручная форма». Проверить порядок полей, дату, необязательное время, референс, экран подтверждения, возврат без потери ввода и сохранение в собственную историю из примера. Сохранить `apps/health_app/build/releases/html-parity/09-manual-entry-{html,android}.png`.
- [X] T067 Сверить состояние 10 «Доступ по ссылке и QR». Проверить прямой переход, отправку и копирование одного адреса, фильтры и срок, локальный снимок и отчёт получателя. Проверить адрес из APK, поиск, детали и PDF с контрольными маркерами, URL текущего локального HTML фиксировать отдельно. Сохранить `apps/health_app/build/releases/html-parity/10-share-access-{html,android}.png`.
- [X] T068 Сверить состояние 11 «Поддержка». Проверить порядок темы и сообщения, статус сохранения и восстановление соответствующего черновика после перезапуска, включая два соседних сценария. Сохранить `apps/health_app/build/releases/html-parity/11-support-{html,android}.png`.
- [X] T069 Сверить состояние 12 «Где сдать». Проверить поиск, список на сдачу, базовый набор, фильтры и карточки на сопоставимых данных. Пройти закрытие запроса, подтверждение адреса и рабочую выдачу с неизвестными сведениями. Сохранить `apps/health_app/build/releases/html-parity/12-lab-directory-{html,android}.png`.
- [X] T070 Сверить состояние 13 «Врачи». Проверить поиск, выбранные специальности, метки, справку и переход к записи. Сверить условные слоты на общей демо-выборке и переход к поставщику в рабочем режиме. Сохранить `apps/health_app/build/releases/html-parity/13-doctors-{html,android}.png`.

### Регрессии, исправления и приёмка

- [X] T071 На чистом AVD пройти V1–V2 офлайн с отменой, отказом, повторным импортом и холодным перезапуском. На втором AVD установить `apps/health_app/build/releases/Orange-of-Health-0.1.11.apk`, внести синтетические записи и настройки, затем обновить приложение тем же APK T056. Проверить прежнюю сдачу, исходные поля, измерения, настройки и фильтр, записать новую сдачу и перезапустить. Зафиксировать доказательства SC-001, SC-002 и SC-007 в `apps/health_app/build/releases/html-parity/acceptance.md`.
- [X] T072 Выполнить дополнительный проход по `specs/001-align-html-ui/quickstart.md` при 320/480 dp, в широком и альбомном окне и при эмуляции сгиба. Проверить удержание ввода и фильтров, крупный текст 200%, RU/EN, светлую, тёмную и системную темы. Записать условия и результаты в `apps/health_app/build/releases/html-parity/acceptance.md`.
- [X] T073 В `apps/health_app/build/releases/html-parity/acceptance.md` сверить расхождения с разрешёнными исключениями `specs/001-align-html-ui/spec.md`. Исправить воспроизводимые расхождения в файлах соответствующих задач, повторить затронутые тесты. Если изменился APK, повторить T056–T072 для финального хеша, включая все 13 состояний. Если изменился публичный HTML, повторить проверку отчёта и записать фактически проверенную ревизию и адрес.
- [X] T074 Проверить полноту приёмки по SC-001–SC-007 из `specs/001-align-html-ui/spec.md`. В `apps/health_app/build/releases/html-parity/acceptance.md` связать итоговый APK и SHA-256 с 13 парами, сценариями, проверкой обновления и допустимыми различиями. Отметить ошибки или блокировки с доказательствами и отдавать полную приёмку только при 13 подтверждённых результатах и выполненных обязательных проверках.

## Dependencies & Execution Order

- **Подготовка.** T001 и T002 можно выполнять одновременно. T003 следует за T001–T002. T004 и T005 выполняются после подготовки, T006 следует за T004–T005. T006 открывает работу по пользовательским сценариям.
- **US1 → US2.** Тесты T007–T010 и T017 можно готовить независимо. T011 опирается на T007. T012 следует за T009 и T011, T013 за T008 и T011, T014 за T012–T013. T015 следует за T010 и T014, T016 за T012–T015. Общая запись и экран истории из US1 переходят в T018–T022, которые выполняются по порядку. T023 проверяет обе точки входа и историю.
- **US3.** T024–T025 можно готовить после основы. T026–T029 идут по порядку, T030 завершает самостоятельный проход. Зависимость от US1 относится к проверке собственных быстрых действий, от US2 к маршруту добавления и показу сдач.
- **US4.** T031–T032 можно готовить после основы. T033–T035 идут по порядку, T036 следует за ними. При интеграции используются собственные сдачи из US2 и вход с Главной из US3.
- **US5.** T037–T038 можно готовить после основы. T039–T042 идут по порядку. T043 проходит после них и проверяет входы в готовые сценарии US1–US4.
- **US6.** T044 предшествует T045 и T046. Эти две правки независимы по файлам, T045 использует согласованный снимок T035. T047 следует за T045–T046 и T040–T041, T048 завершает проход.
- **US7.** T049–T050 можно готовить после основы. T051–T052 идут по порядку, T053 следует за ними и T039–T040 для проверки реального входа и контекстного разрешения.
- **Выпуск.** После T016, T023, T030, T036, T043, T048 и T053 выполнить T054–T057 по порядку. T058–T070 относятся к одному установленному APK и одному эталону. Для чистых и заполненных подвидов использовать подготовленные состояния временного AVD. T071–T073 завершают проверки перед T074. Общие ARB, навигацию, записи и отчёт приёмки изменять последовательно, если задачи обращаются к одному файлу.

## Parallel Example

`[P]` применяется к подготовке изменений в разных файлах. Генерация Flutter, сборка и проверка на общем эмуляторе выполняются последовательно.

| Сценарий | Независимая работа после указанных выше предпосылок |
| --- | --- |
| US1 | T007 тест записей, T008 тест оригиналов и T009 тест форм. |
| US2 | T017 контракт истории и ручного ввода одновременно с T007 по записи. |
| US3 | T024 тест Главной одновременно с T025 тестом настройки виджетов. |
| US4 | T031 тесты таблицы и фильтров одновременно с T032 тестом передачи снимка. |
| US5 | T037 тест оболочки и знакомства одновременно с T038 тестом аккаунта и поддержки. |
| US6 | T045 правка экрана отправки одновременно с T046 изоляцией публичного HTML. |
| US7 | T049 тест интерфейса одновременно с T050 проверкой данных реального каталога. |

## Implementation Strategy

**Первый проверяемый результат** — T001–T016 дают первый офлайн-ввод и загрузку без анкеты. Затем T017–T023 закрывают историю и ручной ввод, а T024–T030 доводят Главную. Каждый дальнейший этап имеет отдельную проверку.

**Приёмка сборки** — T054–T074 дают общий Android-релиз, повторную сверку всех 13 состояний и проверку обновления. В отчёте указываются допустимые различия и фактические ограничения проверки с объяснением. Для результатов на публичном адресе используется именно содержимое, которое открывается у получателя.

## Notes

Контрольные данные синтетические. Изменения остаются в пределах существующих границ Flutter, Dart, SQLite и сервисов из [плана](plan.md). Для работы с этим списком отмечайте задачу после проверки её результата.

## Phase 11: Convergence

- [X] T075 [US3] На демонстрационной Главной расположить отметку деморежима и кнопку возврата к своим данным над переключателем «Классический / Мой экран», как в HTML-эталоне. Править только `apps/health_app/lib/features/summary/src/views/summary_home.dart` и `apps/health_app/test/home_dashboard_test.dart`. Сохранить локализацию, видимость отметки в обоих видах и отдельную настройку вида у собственных записей. Виджет-тест проверяет вертикальный порядок, переключение вида и возврат к собственным данным в существующем сценарии на компактной ширине. Имеющиеся тесты Главной должны пройти. Источник — FR-009, SC-003, состояние 05 из T062. Это самостоятельная правка состояния 05 в рамках T073.
- [X] T076 [US3] В состоянии 05 (FR-010, FR-022, FR-023, SC-003/004) расположить выбор формата справа от заголовка «Показатели по системам» на одной строке при ширине 480 dp и обычном тексте, как в HTML. При нехватке места (320 dp или текст 200%) элементы должны оставаться читаемыми и доступными. Сохранить оба формата и действующий обработчик. Править `apps/health_app/lib/features/summary/src/views/summary_page.dart` и тест `apps/health_app/test/home_dashboard_test.dart`.
- [X] T077 [US5] В состоянии 11 (FR-016, FR-022, FR-023, SC-003) показать подпись «Сообщение» над пустым многострочным полем поддержки и выровнять кнопку сохранения к началу формы, как в HTML. Сохранить доступное имя поля, работу клавиатуры, разделение типов и режимов, статус и восстановление черновика. Править `apps/health_app/lib/features/settings/src/views/support_draft.dart` и `apps/health_app/test/features/support_draft_test.dart`.
- [X] T078 [US3] В состоянии 02 (FR-009, FR-022, FR-023, SC-003) уплотнить три быстрых действия пустой Главной по эталону: «Заполнить профиль», «Дневник измерений», «Добавить событие». При ширине 480 dp и обычном тексте сохранить ориентир 60–66 dp для плиток с двумя строками. При крупном тексте плитки растут, подписи читаются и действия остаются доступны. Править `apps/health_app/lib/features/summary/src/views/summary_home.dart` и `apps/health_app/test/home_dashboard_test.dart`.
- [X] T079 [US4] В состоянии 06 (FR-012, FR-013, FR-022, SC-003/004) разместить выбор периода в мобильной нижней панели между легендой и передачей отчёта, как фильтры в HTML. Сохранить выбор на широком экране, настройки периода, ручные даты, сохранение фильтра при смене окна и доступное имя команды при нехватке места. Править `apps/health_app/lib/features/history/src/history_view.dart` и `apps/health_app/test/report_sync_widgets_test.dart`.
- [X] T080 [US3] Вернуть видимое действие «Открыть таблицу» после мини-графиков на демо-Главной по состоянию 05. Использовать существующую локализацию и переход всей карточки в динамику. Проверить видимость, порядок и открытие по подписи в `apps/health_app/test/home_dashboard_test.dart`. FR-009, FR-023 и SC-003.
- [X] T081 [US5] На экранах истории анализов, доступа, поиска лабораторий и врачей вернуть прямой выход из деморежима под шапкой. Использовать действующий переключатель, сохранить рабочие страницы и вход через профиль. Проверить переходы на доступных маршрутах и возврат к собственным данным. FR-009, FR-015, FR-022 и SC-003.
- [X] T082 [US3] Вернуть цветовые заголовки системных карточек «Моего экрана» из состояния 07. Сохранить доступность текста, открытие показателя, раскрытие и порядок. Использовать существующие цвета категорий и проверить виджетом на компактной ширине. FR-011, FR-022, FR-023 и SC-003.
- [X] T083 [US4] Устранить зависание «Сохранить PDF» на Android API 37. После подтверждения места сохранения записывать байты сформированного отчёта через системный выбор файла. Проверить отмену, готовый PDF и сохранение исходного периода. Доказательства воспроизведения в `apps/health_app/build/releases/html-parity/cycle/final-474c8a2/fresh-pdf.log`. FR-012, FR-013, FR-021 и SC-004.
- [X] T084 [US7] Согласовать основное действие записи и приоритет цены и расстояния на демо-карточках лабораторий и врачей. Сохранить переходы к справке и демонстрационной записи, содержимое и сортировку. FR-019, FR-020, FR-022, FR-023 и SC-003.

## Phase 12: Расхождения по итогам сверки 0.1.13

Эталон — текущие HTML, CSS и JavaScript на `ea6c70d`. Изменения выполняются во Flutter. T085 и T086 идут первыми. Итоговая сверка остаётся в T073 и T074.

- [X] T085 [P] [US4] В `apps/health_app/lib/features/history/src/history_view.dart` показывать крайние значения целиком при открытии, прокрутке и изменении ширины. Сохранить закрепление названий, начальный показ последних сдач и доступ к прежним сдачам. Проверить частично видимые колонки на 480 dp и узкую раскладку с крупным текстом в `apps/health_app/test/features/history_widget_test.dart`. FR-012, FR-022.
- [X] T086 [P] [US1] В `apps/health_app/lib/data/device_access/plugin_device_access.dart`, `apps/health_app/lib/features/device_access/src/device_access_view_model.dart` и `apps/health_app/lib/features/capture/capture.dart` принимать несколько файлов из «Файл или PDF» за один выбор. Сохранять каждый бланк отдельно, показывать ошибку файла и давать повтор, проверять частичный сбой, отмену и повторный выбор. Соблюсти `OriginalDocument.profileId`, `OriginalDocument.sha256` и `UploadContextDraft.selectionId` из [модели данных](data-model.md#оригинал-и-две-независимые-проверки). FR-003, FR-021.
- [X] T087 [US4] В `apps/health_app/lib/features/history/src/history_view.dart` убрать повтор единиц и согласовать плотность строк, положение свёрнутых событий, поворота и фильтров. Сверить экран с HTML на 480 dp. FR-012, FR-023.
- [X] T088 [US7] В `apps/health_app/lib/features/directory/directory.dart` и `apps/health_app/lib/features/directory/src/demo_lab_offers.dart` согласовать адрес и действие его смены, метки, часы работы, срок готовности, стоимость взятия и время в пути. Сверить демо с одинаковым набором исследований. FR-019, FR-020, FR-023.
- [X] T089 [US7] В `apps/health_app/lib/features/directory/src/demo_appointment_view.dart` и `apps/health_app/lib/features/directory/src/demo_appointments.dart` согласовать порядок предложений, различимые метки, включая «Ближе всего», и расположение справки. Сверить выдачу при одинаковой специальности и времени. FR-019, FR-020, FR-023.
- [X] T090 [US5] В `apps/health_app/lib/features/settings/src/views/settings_page.dart` согласовать редактирование контактов в демо-аккаунте и выбор пяти демонстрационных каналов уведомлений. Проверить восстановление локального выбора. Сохранить штатный вход и фактическую доступность рабочих каналов. FR-016, FR-021.
- [X] T091 [US3] В `apps/health_app/lib/features/summary/src/views/summary_page.dart`, `apps/health_app/lib/features/summary/src/views/home_previews.dart` и `apps/health_app/lib/features/summary/src/views/summary_home.dart` согласовать масштаб и оформление мини-графиков, компактность карточек, обозначение референса и русский формат чисел. Сверить глюкозу, лейкоциты и HbA1c на тех же синтетических данных. FR-010, FR-011, FR-023.
- [X] T092 [US2] В `apps/health_app/lib/features/documents/src/views/documents_page.dart` и `apps/health_app/lib/features/records/src/lab_visit_editor.dart` согласовать точку открытия бланка, плотность списка и размещение вида референса. Сохранить доступ к управлению записями и расширенным сведениям. FR-004, FR-006, FR-023.
- [X] T093 [US6] В `apps/health_app/lib/features/sharing/sharing.dart` согласовать заголовок, подпись отправки и оформление ссылки на пример. В `specs/001-align-html-ui/acceptance.md` зафиксировать различие между локальным предпросмотром с фильтрами и PDF и публичным отчётом получателя, повторив проверку доступных действий. FR-017, FR-018, FR-023.
- [X] T094 [US5] В `apps/health_app/lib/app/shell/shell_menus.dart`, `apps/health_app/lib/features/summary/src/views/summary_home.dart`, `apps/health_app/lib/features/capture/capture.dart` и `apps/health_app/lib/features/settings/src/views/support_draft.dart` сверить плотность панелей, иконки и подписи первого запуска, «Ещё», добавления и поддержки. Проверить, что основные действия видны при 480 dp и остаются доступны при 320 dp и крупном тексте. FR-009, FR-014–FR-016, FR-022, FR-023.

## Phase 13: Расхождения повторной приёмки T073

Доказательства и область повторных проверок приведены в [отчёте](acceptance.md#повторный-проход-t073). Эталон HTML используется для сверки. Правки выполняются во Flutter.

- [X] T095 [US2] Согласовать демо-историю с состоянием 04. Выровнять демо-отметку, сократить отступ перед действиями, оформить ссылки на лаборатории и нейтральное действие «+ повод» по HTML. Сохранить открытие сдачи, изменение повода и различимость статусов. FR-004, FR-023, SC-003.
- [X] T096 [US3] Согласовать раскладку четырёх стартовых виджетов «Моего экрана» с состоянием 07. Расположить подписи текущего и предыдущего значения у соответствующих точек, отделить единицу от значения и согласовать шапки систем с границами карточек. Проверить читаемость на узкой ширине и сохранность порядка, настройки и раскрытия. FR-011, FR-022, FR-023, SC-003.
- [X] T097 [US7] Согласовать внешний заголовок «Врачи рядом», оформление поиска и селектора специальностей и расположение иконки специальности с состоянием 13. Сохранить поиск по имени, специальности и клинике, порядок карточек, действия и ссылки. FR-019, FR-020, FR-023, SC-003.
