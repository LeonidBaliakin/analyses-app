# Прогресс Spec Kit

## T048

Проверены локальный отчёт получателя и детали показателя. Показателей в отчёте — 59. Синтетические маркеры были внесены в оба хранилища. В отчёте и деталях маркеров нет. Действия владельца скрыты.

Свидетельство — `apps/health_app/build/releases/html-parity/t048-report.json`.

Поиск по «Глюкоза» дал 1 совпадение. Поиск по приватному маркеру дал 0. PDF получен печатью страницы в Chromium. В PDF 5 страниц, показатель присутствует, синтетических маркеров нет. Меню PDF в режиме получателя скрыто.

Свидетельства — `t048-search-pdf.json` и `t048-recipient.pdf` рядом с журналом отчёта.

Новая сессия загрузила сохранённый результат первой сессии и выполнила только поиск и PDF. Полная запись локальной проверки — `apps/health_app/build/releases/html-parity/scenarios.md`.

T048 пройдена. Адрес из APK проверен на публичном сайте. Отчёт, поиск, детали и PDF прошли проверку на синтетических маркерах. В отчёте 59 показателей, в PDF пять страниц.

## T075

T075 (FR-009, SC-003) выполнена. Правки на диске из прерванной сессии сверены с критериями и не дублировались: в summary_home.dart блок отметки деморежима и кнопки возврата к своим данным (demoTitle + homeOwnData) уже стоит в Column перед _modes (переключателем home-personal/home-classic), что соответствует порядку #demoBar перед #homeModes в index.html (строки 1978–1993); новых строк локализации не добавлено. Тест 'empty Home and example keep separate widgets and modes' в home_dashboard_test.dart усилен: сравнивает dy отметки 'You are viewing demo data.' и кнопки 'Back to my data' с dy переключателя home-personal до и после переключения вида, затем проверяет возврат к собственным данным (пустая Главная, home.local.order не задан, home.example.mode=['personal']). Все проверки пройдены: dart format (0 changed), flutter test home_dashboard_test.dart (4/4 passed, включая исходные 3 теста Главной), flutter analyze (No issues). Ограничение платформы: порядок проверен widget-тестом на эмуляции компактной ширины 390x844, не на устройстве/foldable.

Исполнитель повторил проверки и отметил T075 в `tasks.md`.

## T076

Формат расположен на одной линии с заголовком при 480 dp. При 320 dp и тексте 200% поле переносится вниз. Выбор формата сохранён. Qwen подготовил черновик, Codex исправил условие и приспособил тест к тому, что приложение без записей в тестовом каркасе уже открыто в примере. Проверены все пять тестов Главной, форматирование и Flutter-анализ.

## T077

T077 (повторное ревью, замечание закрыто). Правка по ревью: в apps/health_app/lib/features/settings/src/views/support_draft.dart к существующему Semantics непосредственно над TextFormField добавлен label: l.supportMessage (строка с child сохранена); ExcludeSemantics вокруг видимого Text(l.supportMessage) не тронут, чтобы диктор не читал подпись дважды. Видимый порядок (подпись над полем, кнопка к началу), локализация, статусы, обработчики, режим deleteData и хранилище черновиков не менялись; жёсткие размеры содержимого не задавались. В apps/health_app/test/features/support_draft_test.dart добавлена проверка доступного имени поля: find.bySemanticsLabel('Message') с tester.ensureSemantics() внутри цикла шести изолированных черновиков; SemanticsHandle сохраняется и освобождается в конце теста (первый прогон упал с "A SemanticsHandle was active at the end of the test", исправлено dispose()). Проверки: 1) dart format --set-exit-if-changed — 0 changed, пройдена; 2) flutter test support_draft_test.dart — 1/1 passed; 3) flutter analyze — No issues. Ограничения: доступное имя проверяется widget-тестом в тестовом окружении, не реальным диктором на устройстве; положение подписи/кнопки проверено эмуляцией на фиксированной ширине, поведение при крупном тексте подтверждается только отсутствием жёстких размеров. Отметку в tasks.md ставит исполнитель.

## T078

Три быстрых действия используют исходный ListTile с меньшей высотой и свободно растут при 200% тексте. Codex заменил черновик Qwen, который скрывал подписи от экранного диктора, проверенной версией со стандартным компонентом. Тест проверяет плитки по их стабильным ключам при 480 и 320 dp.

## T079

T079 (FR-012/FR-013/FR-022, SC-003/004): выбор периода в истории перенесён в нижнюю панель для компактного layout. В history_view.dart _period получил параметр tight: тот же единственный PopupMenuButton с Key('history-period'), прежним tooltip и onSelected; при tight child — компактная иконка фильтра (filter_alt_outlined) вместо контейнера с подписью. В шапке период показывается только при !compact; в нижней Row он добавлен при compact сразу после PopupMenuButton легенды и до Spacer. Условие tight: c.maxWidth < 390 или MediaQuery.textScalerOf(context).scale(12) > 16 — при 320 dp и 200% тексте действия помещаются. Меню, модель, контракты экспорта и исходные данные не менялись. В report_sync_widgets_test.dart добавлен тест 'period placement follows compact layout' (ru/en): при 480 dp сверяет порядок по X (легенда → период → экспорт), затем при 320 dp проверяет сохранение введённой ручной даты и отсутствие исключений; исходные тесты периода/экспорта/сгиба проходят без изменений. Проверки: 1) dart format --set-exit-if-changed — 0 changed; 2) flutter test report_sync_widgets_test.dart — 7/7 passed; 3) flutter analyze — No issues. Ограничения: координаты и доступность проверены widget-тестом на эмуляции 480/320 dp, не на устройстве/foldable; поведение при 200% тексте подтверждено только условием tight в коде, отдельный тест масштаба не добавлялся; PDF-печать и ориентация проверены существующими сценариями без новых проверок на устройстве.

## T080

T080 (FR-009, FR-023, SC-003): исправлено замечание ревью о растянутой подписи в _HomeHistoryCard (apps/health_app/lib/features/summary/src/views/summary_page.dart). Row действия «Открыть таблицу» больше не использует Expanded: заменён на Row(mainAxisSize: MainAxisSize.min) с Flexible для текста и коротким интервалом SizedBox(width: 2) перед иконкой chevron_right, поэтому стрелка находится рядом с подписью, как в эталонном .home-history-action (home-widgets.js ~394). Единственной кликабельной поверхностью остался существующий InkWell с Key('open-analysis-history') и onOpen; данные графиков, порядок блоков, отсутствие дублирующей стрелки в шапке и l.openTable в пустом подзаголовке сохранены без изменений. В apps/health_app/test/home_dashboard_test.dart в тест 'history card shows the open-table action after the previews' добавлена проверка: ровно одна иконка chevron_right внутри карточки и горизонтальный зазор от конца текста до стрелки в диапазоне 0–8 px (480x884, en, вход в демо через View example с MemoryRecordsRepository). Проверки: 1) dart format --set-exit-if-changed — 2 файла, 0 changed; 2) flutter test home_dashboard_test.dart — 7/7 passed; 3) flutter analyze — No issues. Ограничения: расположение и зазор проверены widget-тестом на эмуляции 480 dp, не на реальном устройстве/foldable; поведение строки действия при 200% тексте отдельным тестом не проверялось. Отметку в tasks.md ставит исполнитель.
