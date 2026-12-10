// Flutter 3.50 gen_l10n still emits deprecated compatibility delegates.
// Keep this exception limited to SDK-generated localization code.
// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Orange of Health';

  @override
  String get summary => 'Сводка';

  @override
  String get results => 'Анализы';

  @override
  String get documents => 'Документы';

  @override
  String get profile => 'Профиль';

  @override
  String get settings => 'Настройки';

  @override
  String get summaryIntro => 'Результаты и медицинская история в одном месте.';

  @override
  String get summaryEmptyTitle => 'Ваша история начинается здесь';

  @override
  String get summaryEmptyMessage =>
      'Пока нет сохранённых результатов. Здесь появятся изменения показателей и контекст к сдаче анализов.';

  @override
  String get openResults => 'Открыть анализы';

  @override
  String get resultsEmptyTitle => 'Анализов пока нет';

  @override
  String get resultsEmptyMessage =>
      'Здесь будет история результатов и динамика показателей. Добавление и сохранение анализов появятся на следующем этапе.';

  @override
  String get documentsEmptyTitle => 'Документов пока нет';

  @override
  String get documentsEmptyMessage =>
      'Здесь будут оригиналы бланков и выписок. Импорт документов пока недоступен.';

  @override
  String get profileEmptyTitle => 'Профиль ещё не заполнен';

  @override
  String get profileEmptyMessage =>
      'Медицинский профиль объединит анализы, события, препараты и домашние измерения одного человека. Редактирование появится на следующем этапе.';

  @override
  String get appearance => 'Язык и оформление';

  @override
  String get preferencesDescription =>
      'Эти настройки сохраняются на устройстве и работают без сети.';

  @override
  String get language => 'Язык интерфейса';

  @override
  String get systemLanguage => 'Как в системе';

  @override
  String get russian => 'Русский';

  @override
  String get english => 'English';

  @override
  String get theme => 'Тема';

  @override
  String get systemTheme => 'Системная';

  @override
  String get lightTheme => 'Светлая';

  @override
  String get darkTheme => 'Тёмная';

  @override
  String get savingPreferences => 'Сохранение настроек';

  @override
  String get preferencesLoadError =>
      'Не удалось загрузить настройки. Используются системные значения. Попробуйте ещё раз.';

  @override
  String get preferencesSaveError =>
      'Не удалось сохранить выбор. Выберите значение ещё раз.';

  @override
  String get retry => 'Повторить';

  @override
  String get returnToSummary => 'Перейти к сводке';

  @override
  String get demoTitle => 'Вы смотрите демо-данные.';

  @override
  String get demoIntro =>
      'Войдите, чтобы загрузить свои анализы и сохранять изменения.';

  @override
  String get signIn => 'Войти';

  @override
  String get previewOnly => 'Эта возможность пока недоступна.';

  @override
  String get close => 'Закрыть';

  @override
  String get patientOffice => 'Кабинет пациента';

  @override
  String get addAnalysis => 'Добавить анализ';

  @override
  String get labsNav => 'Где сдать';

  @override
  String get doctorsNav => 'Врачи';

  @override
  String get showDoctor => 'Показать врачу';

  @override
  String get latestVisit => 'Последняя сдача';

  @override
  String visitCompare(String date) {
    return 'Сравнить со сдачей $date';
  }

  @override
  String get inRange => 'В норме';

  @override
  String get outOfRange => 'Не в норме';

  @override
  String get notRecently => 'Давно не сдавали';

  @override
  String get allResults => 'Все показатели';

  @override
  String get visitEvents => 'События к сдаче';

  @override
  String eventCount(int count) {
    return '$count событий';
  }

  @override
  String get moreEvents => 'Ещё';

  @override
  String get moreShare => 'Поделиться';

  @override
  String get moreEventEntries => 'События';

  @override
  String get labVisitRussianDateHint => 'ДД.ММ.ГГГГ';

  @override
  String get homeOwnData => 'К своим данным';

  @override
  String homeVisitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сдачи',
      many: '$count сдач',
      few: '$count сдачи',
      one: '$count сдача',
    );
    return '$_temp0';
  }

  @override
  String get addEvent => 'Добавить событие';

  @override
  String get measurementDiary => 'Дневник измерений';

  @override
  String get systemsHeading => 'Показатели по системам';

  @override
  String get systemSearch => 'Найти показатель или систему';

  @override
  String shownSystems(int count, int total) {
    return 'Показаны $count из $total систем';
  }

  @override
  String get chooseSystems => 'Выбрать системы';

  @override
  String get showHints => 'Посмотреть подсказки';

  @override
  String get noMatches =>
      'Ничего не найдено. Проверьте написание или поищите по системе.';

  @override
  String get sectionBlood => 'Кровь';

  @override
  String get sectionMetabolism => 'Обмен веществ';

  @override
  String get sectionOrgans => 'Органы';

  @override
  String get sectionImmunity => 'Иммунитет и инфекции';

  @override
  String get systemCarbs => 'Углеводный обмен';

  @override
  String get systemBlood => 'Клинический анализ крови';

  @override
  String get systemLipids => 'Липидный профиль';

  @override
  String get systemVitamins => 'Витамины';

  @override
  String get systemIron => 'Обмен железа';

  @override
  String get systemElectro => 'Электролиты и минералы';

  @override
  String get systemAllergy => 'Аллергологический профиль';

  @override
  String get systemHormones => 'Гормоны';

  @override
  String get systemLiver => 'Печень и белковый обмен';

  @override
  String get systemKidney => 'Почки и пуриновый обмен';

  @override
  String get systemGut => 'ЖКТ и инфекции';

  @override
  String get systemTumor => 'Онкомаркеры';

  @override
  String get systemCoag => 'Коагулограмма';

  @override
  String get systemInflammation => 'Воспаление';

  @override
  String get systemInfections => 'Инфекции';

  @override
  String get systemUrine => 'Общий анализ мочи';

  @override
  String get subCarbs => 'Глюкоза, гликированный гемоглобин, инсулин';

  @override
  String get subBlood => 'Эритроциты, лейкоциты, тромбоциты';

  @override
  String get subLipids => 'Холестерин и его фракции, триглицериды';

  @override
  String get subVitamins => 'D, B12, фолиевая кислота';

  @override
  String get subIron => 'Сывороточное железо, ферритин';

  @override
  String get subElectro => 'Калий, натрий, хлор, магний';

  @override
  String get subAllergy => 'Общий и специфические IgE, IgG';

  @override
  String get subHormones => 'Щитовидная железа, тестостерон';

  @override
  String get subLiver => 'Ферменты печени, билирубин, белок';

  @override
  String get subKidney => 'Креатинин, мочевина, мочевая кислота';

  @override
  String get subGut => 'Helicobacter pylori';

  @override
  String get subTumor => 'ПСА, РЭА, CA 19-9 и другие';

  @override
  String get subCoag => 'МНО, АЧТВ, фибриноген, D-димер';

  @override
  String get subInflammation => 'С-реактивный белок, СОЭ, ревмопробы';

  @override
  String get subInfections => 'ВИЧ, сифилис, гепатиты B и C';

  @override
  String get subUrine => 'Плотность, белок, лейкоциты';

  @override
  String withData(int count, int total) {
    return '$count из $total с данными';
  }

  @override
  String resultCount(int count) {
    return '$count показ.';
  }

  @override
  String abnormalCount(int count) {
    return '$count не в норме';
  }

  @override
  String get allNormal => 'всё в норме';

  @override
  String get noData => 'нет данных';

  @override
  String get notUploaded => 'ещё не загружено';

  @override
  String get noSystemData => 'В загруженных файлах таких анализов нет.';

  @override
  String get fullHistory => 'Полная история всех показателей';

  @override
  String get historySub => '9 сдач · 59 показателей';

  @override
  String get openTable => 'Открыть таблицу';

  @override
  String get sourceDisclaimer =>
      'Сервис показывает только то, что написано в загруженных бланках: значения, единицы и референсные интервалы лабораторий. Он не ставит диагнозов и не даёт рекомендаций. Выводы делает врач.';

  @override
  String get indicator => 'Показатель';

  @override
  String get latestValue => 'Последнее';

  @override
  String get labReference => 'Норма лаборатории';

  @override
  String get previousValue => 'Предыдущее';

  @override
  String get aboveRange => 'выше нормы';

  @override
  String get belowRange => 'ниже нормы';

  @override
  String get resultHistory => 'История значений';

  @override
  String get dateLabel => 'Дата';

  @override
  String get valueLabel => 'Значение';

  @override
  String get originalName => 'Исходное название из бланка';

  @override
  String get uploadTitle => 'Загрузка анализов';

  @override
  String get uploadIntro =>
      'Добавьте бланк из любой лаборатории. Сервис распознает показатели, а вы проверите их перед сохранением. Оригинал файла хранится вместе с результатами.';

  @override
  String get uploadDrop =>
      'Фото бланка, скриншот из приложения лаборатории или PDF из почты.';

  @override
  String get takePhoto => 'Сфотографировать';

  @override
  String get fromGallery => 'Из галереи';

  @override
  String get filePdf => 'Файл или PDF';

  @override
  String get uploadPermission =>
      'При первой загрузке приложение попросит доступ к камере, галерее или файлам.';

  @override
  String get photoScreenshot => 'Фото или скриншот';

  @override
  String get photoAdvice => 'Снимите весь бланк целиком';

  @override
  String get pdfAdvice =>
      'Файл из приложения или личного кабинета лаборатории.';

  @override
  String get forwardMail => 'Переслать письмо';

  @override
  String get mailAdvice => 'Перешлите письмо лаборатории на адрес';

  @override
  String get demoEmail => 'Демонстрационный адрес';

  @override
  String get labLabel => 'Лаборатория';

  @override
  String get statusLabel => 'Статус';

  @override
  String get fileLabel => 'Файл';

  @override
  String get verified => 'Проверено';

  @override
  String get openReport => 'Открыть бланк';

  @override
  String get testReason => 'Повод сдачи';

  @override
  String get profileIntro =>
      'Данные о вас, которые помогают врачу читать анализы. Препараты, вес и болезни показываются на графиках анализов по тем же датам. Сервис сам ничего по профилю не оценивает.';

  @override
  String get profileComplete => 'Заполнено 100%';

  @override
  String get profileCompleteHint =>
      'Всё заполнено. Обновляйте вес и препараты, когда что-то меняется.';

  @override
  String get profileComplaints => 'Жалобы';

  @override
  String get profileBase => 'Основное';

  @override
  String get profileMedicines => 'Препараты и БАДы';

  @override
  String get profileWeight => 'Вес';

  @override
  String get profileIllness => 'Болезни';

  @override
  String get profileHospital => 'Госпитализации';

  @override
  String get profileAllergies => 'Аллергии';

  @override
  String get profileHistory => 'Анамнез';

  @override
  String get profileLifestyle => 'Образ жизни';

  @override
  String get profileDocuments => 'Документы и исследования';

  @override
  String get profileComplaintsSub => 'Что беспокоит';

  @override
  String get profileBaseSub => 'Пол, возраст, рост';

  @override
  String get profileMedicinesSub => 'Что вы принимаете';

  @override
  String get profileWeightSub => 'Динамика веса';

  @override
  String get profileIllnessSub => 'Чем и когда болели';

  @override
  String get profileHospitalSub => 'Стационар и даты';

  @override
  String get profileAllergiesSub => 'На что и как проявляется';

  @override
  String get profileHistorySub =>
      'Хронические болезни, операции, травмы, наследственность';

  @override
  String get profileLifestyleSub => 'Спорт, сон, питание, алкоголь';

  @override
  String get profileDocumentsSub => 'ЭКГ, УЗИ, флюорография, КТ, МРТ';

  @override
  String get filled => 'заполнено';

  @override
  String get comingSoon => 'скоро';

  @override
  String get addPhotoTitle => 'Сфотографировать бланк';

  @override
  String get addGalleryTitle => 'Из галереи';

  @override
  String get addFilesHint => 'Выберите файл из памяти устройства';

  @override
  String get addGalleryHint => 'Фото или скриншот';

  @override
  String get addMailTitle => 'Переслать письмо лаборатории';

  @override
  String get labsTitle => 'Где сдать анализы';

  @override
  String get locationExample => 'Санкт-Петербург, Невский пр., 28';

  @override
  String get change => 'Изменить';

  @override
  String get labSearch => 'Найти анализ: ферритин, общий анализ крови…';

  @override
  String get basicSet => '+ Базовый набор';

  @override
  String get basicSetHint =>
      'ОАК, биохимия, общий анализ мочи, глюкоза, витамин D: их смотрят почти все врачи';

  @override
  String get testList => 'Мой список на сдачу';

  @override
  String get nearbyLabs => 'Лаборатории рядом';

  @override
  String get nearbyDoctors => 'Врачи рядом';

  @override
  String get selectedSpecialists => 'Выбранные специалисты';

  @override
  String get specialistSearch => 'Найти специалиста: терапевт, эндокринолог…';

  @override
  String get demoDirectory =>
      'Демо: лаборатории, специалисты и цены условные. Реальная запись пока не подключена.';

  @override
  String get bookWebsite => 'Записаться на сайте';

  @override
  String get bestChoice => 'Оптимально';

  @override
  String get lowestPrice => 'Дешевле всего';

  @override
  String get nearest => 'Ближе всего';

  @override
  String get whatTests => 'Какие анализы взять →';

  @override
  String get sharingTitle => 'Поделиться анализами';

  @override
  String get doctorView => 'Открыть вид для врача';

  @override
  String get sharingIntro =>
      'Отправьте ссылку или покажите QR-код специалисту.';

  @override
  String get sharingDemo => 'Демо · ссылка и QR-код для примера.';

  @override
  String get accessDuration => 'Срок доступа';

  @override
  String get durationHour => '1 час';

  @override
  String get durationDay => '24 часа';

  @override
  String get durationWeek => '7 дней';

  @override
  String get analysisPeriod => 'Период анализов';

  @override
  String get allHistory => 'Вся история';

  @override
  String get whatToShow => 'Что показать';

  @override
  String get allSystems => 'Все системы';

  @override
  String get selectedSystems => 'Выбранные системы';

  @override
  String get includeEvents =>
      'Включить события рядом со сдачами и дневники за выбранный период';

  @override
  String get copyLink => 'Скопировать ссылку';

  @override
  String get printPdf => 'PDF для печати';

  @override
  String get shareExample => 'Пример QR-кода';

  @override
  String get account => 'Аккаунт';

  @override
  String get nameLabel => 'Имя';

  @override
  String get phoneLabel => 'Телефон';

  @override
  String get emailLabel => 'Почта';

  @override
  String get accessToMine => 'Кому я открыл доступ';

  @override
  String get sharedWithMe => 'Мне открыли доступ';

  @override
  String get notifications => 'Уведомления';

  @override
  String get appPermissions => 'Разрешения приложения';

  @override
  String get support => 'Поддержка';

  @override
  String get supportHint =>
      'Что-то не работает или есть идея? Напишите нам, ответим на почту.';

  @override
  String get supportSubject => 'Тема';

  @override
  String get supportMessage => 'Сообщение';

  @override
  String get send => 'Отправить';

  @override
  String get appIntroduction => 'Знакомство с приложением';

  @override
  String get restartTour => 'Пройти первые шаги заново';

  @override
  String get signOut => 'Выйти из аккаунта';

  @override
  String get demoAccount =>
      'Демонстрационный профиль. Учётная запись не подключена.';

  @override
  String get noSharedAccess =>
      'В рабочей версии здесь появятся предоставленные доступы.';

  @override
  String get birthDate => 'Дата рождения';

  @override
  String get heightLabel => 'Рост';

  @override
  String get localTitle => 'Мои записи';

  @override
  String get localOnly =>
      'Сохраняется на этом устройстве. Облачная синхронизация ещё не подключена.';

  @override
  String get localExample => 'Посмотреть пример';

  @override
  String get localBack => 'Вернуться к моим записям';

  @override
  String get localEmpty => 'Пока нет записей';

  @override
  String get localStart =>
      'Создайте профиль, затем добавьте анализ, курс препарата или домашнее измерение.';

  @override
  String get localCreateProfile => 'Создать профиль';

  @override
  String get localEditProfile => 'Редактировать профиль';

  @override
  String get localAddResult => 'Добавить вручную';

  @override
  String get localAddMedication => 'Добавить курс';

  @override
  String get localAddMeasurement => 'Добавить измерение';

  @override
  String get localResults => 'Результаты анализов';

  @override
  String get localMedications => 'Курсы препаратов';

  @override
  String get localMeasurements => 'Домашние измерения';

  @override
  String get localSave => 'Сохранить на устройстве';

  @override
  String get localSaved => 'Сохранено на устройстве';

  @override
  String get localCancel => 'Отмена';

  @override
  String get localClose => 'Закрыть';

  @override
  String get localEdit => 'Изменить';

  @override
  String get localDelete => 'Удалить';

  @override
  String get localDeleteQuestion =>
      'Удалить запись? Предыдущие редакции останутся в истории.';

  @override
  String get localDiscard => 'Закрыть без сохранения?';

  @override
  String get localDiscardText => 'Введённые изменения не будут сохранены.';

  @override
  String get localKeepEditing => 'Продолжить ввод';

  @override
  String get localLoadError =>
      'Не удалось открыть локальные записи. Повторите загрузку. В браузере требуется постоянное хранилище с безопасной работой нескольких вкладок.';

  @override
  String get localSaveError =>
      'Не удалось сохранить. Введённые данные остались в форме; можно повторить.';

  @override
  String get localConflict =>
      'Сохранённая запись уже изменилась. Ваш ввод сохранён в этой форме. Сверьте сохранённую версию, затем закройте форму и обновите список перед новой правкой.';

  @override
  String get localInvalid => 'Проверьте заполненные поля.';

  @override
  String get localRequired => 'Заполните поле';

  @override
  String get localDateInvalid =>
      'Укажите существующую дату в формате ГГГГ-ММ-ДД';

  @override
  String get localDateHint => 'ГГГГ-ММ-ДД';

  @override
  String get localOptional => 'Необязательно';

  @override
  String get localOriginalName => 'Исходное название показателя';

  @override
  String get localValue => 'Значение как в источнике';

  @override
  String get localValueKind => 'Вид значения';

  @override
  String get localNumeric => 'Число';

  @override
  String get localComparison => 'Условие: <, ≤, >, ≥';

  @override
  String get localQualitative => 'Текстовый ответ';

  @override
  String get localMissing => 'Нет значения';

  @override
  String get localValueHint =>
      'Сохраняются запятая, точность и знак сравнения.';

  @override
  String get localValueInvalid => 'Проверьте значение и выбранный вид ответа';

  @override
  String get localUnit => 'Единица как в источнике';

  @override
  String get localReference => 'Референс как в источнике';

  @override
  String get localCategory => 'Группа для отображения';

  @override
  String get localMethod => 'Метод';

  @override
  String get localSpecimen => 'Материал';

  @override
  String get localNotes => 'Примечания';

  @override
  String get localDosage => 'Дозировка';

  @override
  String get localSchedule => 'Режим приёма';

  @override
  String get localPrescribedBy => 'Кем назначено';

  @override
  String get localStartDate => 'Дата начала';

  @override
  String get localEndDate => 'Дата окончания';

  @override
  String get localEndInvalid => 'Дата окончания раньше начала';

  @override
  String get localMeasurementName => 'Что измерено';

  @override
  String get localSource => 'Прибор или источник';

  @override
  String get localTime => 'Местное время (ЧЧ:ММ)';

  @override
  String get localOffset => 'Смещение UTC (±ЧЧ:ММ)';

  @override
  String get localTimeHint =>
      'Если время неизвестно, оставьте пустым. Для времени укажите смещение UTC.';

  @override
  String get localTimeInvalid => 'Проверьте время и смещение UTC';

  @override
  String get localManual => 'Введено и подтверждено вручную';

  @override
  String get localNoInterpretation =>
      'Референсы сохранены как текст. Автоматическая оценка и объединение результатов ещё не выполняются.';

  @override
  String get localHistory => 'История изменений';

  @override
  String get localRevision => 'Редакция';

  @override
  String get localDeleted => 'Удалено';

  @override
  String get localActive => 'Принимается на выбранную дату';

  @override
  String get localOnDate => 'На дату';

  @override
  String get localSearch => 'Поиск по названию, значению или лаборатории';

  @override
  String get localRefresh => 'Обновить записи';

  @override
  String get localHistoryError =>
      'Не удалось прочитать историю. Повторите попытку.';

  @override
  String get deviceAccessWelcome => 'Доступ к возможностям устройства';

  @override
  String get deviceAccessIntro =>
      'Выберите, к чему предоставить доступ. Можно продолжить без разрешений и вернуться к ним при добавлении документа или выборе клиники. Камера запрашивается только при съёмке.';

  @override
  String get fileAccessExplanation =>
      'Доступ к файлам и медиатеке предоставляется при выборе документа или фотографии в системном окне. Приложение получает только выбранный файл.';

  @override
  String get chooseAttachment => 'Выбрать файл';

  @override
  String get continueToApp => 'Продолжить';

  @override
  String get accessIntroSaveError =>
      'Не удалось сохранить выбор. Попробуйте продолжить ещё раз.';

  @override
  String get locationAccessExplanation =>
      'Геолокация нужна для выбора ближайших клиник. Можно определить позицию устройства или указать город и адрес вручную.';

  @override
  String get locationNotSelected => 'Местоположение не выбрано';

  @override
  String get useCurrentLocation => 'Определить моё местоположение';

  @override
  String get deviceAccessBusy => 'Ожидание ответа устройства';

  @override
  String get manualLocation => 'Местоположение вручную';

  @override
  String get manualLocationHint => 'Город, улица и дом';

  @override
  String get locationRequired => 'Введите город или адрес';

  @override
  String get useThisLocation => 'Использовать этот адрес';

  @override
  String get chooseLocation => 'Выбор местоположения';

  @override
  String get deviceAccessDenied =>
      'Доступ не разрешён. Можно повторить запрос, изменить разрешение в настройках устройства или выбрать другой способ.';

  @override
  String get deviceAccessPermanentlyDenied =>
      'Запрос заблокирован. Измените разрешение в настройках устройства или браузера. Адрес можно ввести вручную.';

  @override
  String get deviceAccessRestricted =>
      'Доступ ограничен настройками устройства. Выберите другой способ.';

  @override
  String get locationServicesDisabled =>
      'Геолокация выключена или недоступна. Включите её в настройках устройства; в браузере используйте HTTPS. Можно ввести адрес вручную.';

  @override
  String get deviceAccessUnsupported =>
      'Эта возможность недоступна на устройстве. Выберите другой способ; местоположение можно указать вручную.';

  @override
  String get attachmentCancelled => 'Выбор отменён. Файл не добавлен.';

  @override
  String get locationTimedOut =>
      'Не удалось определить позицию за отведённое время. Повторите запрос или введите адрес вручную.';

  @override
  String get deviceAccessFailed =>
      'Не удалось выполнить действие. Попробуйте ещё раз или выберите другой способ.';

  @override
  String get openDeviceSettings => 'Открыть настройки устройства';

  @override
  String get selectedAttachments => 'Выбранные файлы';

  @override
  String get removeAttachment => 'Убрать файл из выбора';

  @override
  String get attachmentSessionOnly =>
      'Файлы выбраны на время текущего запуска. Сохранение в медицинскую историю и обработка пока не подключены; после перезапуска потребуется выбрать их заново.';

  @override
  String get cameraUnavailable =>
      'Съёмка недоступна на этом устройстве. Прикрепите фотографию из медиатеки или файлов.';

  @override
  String get directoryLocationPreview =>
      'Выбранное местоположение пока не изменяет демонстрационные адреса и расстояния.';

  @override
  String introductionStep(int current, int total) {
    return 'Шаг $current из $total';
  }

  @override
  String get introductionProfileTitle => 'Начните с профиля';

  @override
  String get introductionProfileBody =>
      'Укажите дату рождения и рост. Остальные данные можно внести позже.';

  @override
  String get introductionReportsTitle => 'Добавьте анализ';

  @override
  String get introductionReportsBody =>
      'Загрузите фото, скриншот или PDF. Перед сохранением сверьте показатели с бланком.';

  @override
  String get introductionSummaryTitle => 'Сравните результаты';

  @override
  String get introductionSummaryBody =>
      'На сводке видна последняя сдача. В истории можно сравнить анализы по датам.';

  @override
  String get introductionLabsTitle => 'Выберите лабораторию';

  @override
  String get introductionLabsBody =>
      'Соберите список анализов и сравните лаборатории по цене и расстоянию.';

  @override
  String get introductionDoctorsTitle => 'Найдите специалиста';

  @override
  String get introductionDoctorsBody =>
      'Посмотрите, какие анализы взять на приём. Из карточки можно перейти к записи на сайте клиники.';

  @override
  String get introductionAppointmentTitle => 'Поделитесь анализами';

  @override
  String get introductionAppointmentBody =>
      'На приёме покажите QR-код или отправьте ссылку. Срок доступа настраивается здесь же.';

  @override
  String get introductionNotice =>
      'Знакомство показывает разделы и не изменяет ваши записи. Действия, недоступные в этой версии, отмечены в интерфейсе.';

  @override
  String get introductionSkip => 'Пропустить';

  @override
  String get introductionBack => 'Назад';

  @override
  String get introductionNext => 'Дальше';

  @override
  String get introductionDone => 'Готово';

  @override
  String get introductionSaveError =>
      'Не удалось сохранить завершение. Нажмите «Пропустить» или «Готово» ещё раз, чтобы повторить.';

  @override
  String get addManually => 'Внести вручную';

  @override
  String get terminologyTitle => 'Словарь показателей';

  @override
  String get terminologyHint =>
      'Выберите показатель и единицу для этого результата. Исходный текст сохранится. Привязка необязательна.';

  @override
  String get terminologyUnknown =>
      'Точного совпадения нет. Выберите понятие или сохраните без привязки.';

  @override
  String get terminologyAmbiguous =>
      'Найдено несколько понятий. Уточните материал и выберите показатель или оставьте без привязки.';

  @override
  String terminologySuggestion(String name) {
    return 'Возможное соответствие: $name. Для привязки выберите его явно.';
  }

  @override
  String get terminologyChanged =>
      'Исходные сведения изменены. При необходимости выберите понятие заново.';

  @override
  String get terminologyIndicator => 'Показатель из словаря';

  @override
  String get terminologyUnit => 'Единица из словаря';

  @override
  String get terminologyUnlinked => 'Без привязки';

  @override
  String get terminologySelected =>
      'Выбор сохранится вместе с результатом. Значение и референсы останутся в исходном виде.';

  @override
  String get originalsTitle => 'Оригиналы документов';

  @override
  String get originalsConnect => 'Подключить хранилище';

  @override
  String get originalsDisconnect => 'Отключить хранилище';

  @override
  String get originalsConnectionHint =>
      'Введите адрес сервера Documents и токен доступа. Токен хранится только на время работы приложения. Передача начнётся только по вашему действию.';

  @override
  String get originalsEndpoint => 'Адрес сервера';

  @override
  String get originalsToken => 'Токен доступа';

  @override
  String get originalsConnectionError =>
      'Проверьте адрес и токен. Нужен HTTPS, кроме локального сервера разработки.';

  @override
  String get originalsHint =>
      'Сохраните исходный PDF, PNG или JPEG на устройстве (до 20 МиБ). Импорт не создаёт результаты анализов и не отправляет файлы в AI. Загрузка в облако выполняется отдельно.';

  @override
  String get originalsImport => 'Импортировать файл';

  @override
  String get originalsTooLarge => 'Выберите непустой файл размером до 20 МиБ.';

  @override
  String get originalsUnsupported =>
      'Поддерживаются PDF, PNG и JPEG. Тип проверяется по исходным байтам.';

  @override
  String get originalsIntegrityError =>
      'Проверка целостности не пройдена. Оригинал не принят.';

  @override
  String get originalsQuota =>
      'Облачная квота исчерпана. Локальный оригинал сохранён.';

  @override
  String get originalsAccess => 'Облачный доступ для этого профиля недоступен.';

  @override
  String get originalsProfileRequired =>
      'Перед импортом создайте локальный медицинский профиль.';

  @override
  String get originalsFailed =>
      'Операция не выполнена. Сохранённые локальные оригиналы не потеряны; повторите попытку.';

  @override
  String get originalsLocalSaved => 'Оригинал сохранён на устройстве.';

  @override
  String get originalsCloudSaved => 'Проверенный оригинал сохранён в облаке.';

  @override
  String get originalsVerified =>
      'Скачанные байты совпадают с SHA-256 оригинала.';

  @override
  String get originalsEmpty => 'Сохранённых оригиналов пока нет.';

  @override
  String get originalsLocal => 'Только на устройстве';

  @override
  String get originalsPending =>
      'Передача в облако ожидает повтора — повтор безопасен';

  @override
  String get originalsIntegrity => 'Целостность файла';

  @override
  String get originalsExport => 'Сохранить локальную копию';

  @override
  String get originalsUpload => 'Загрузить в облако';

  @override
  String get originalsDownloadVerify => 'Скачать и проверить';

  @override
  String get originalsOtherConnection =>
      'Сохранён через другое подключение. Для текущего хранилища загрузите оригинал заново.';

  @override
  String get processingTitle => 'Черновик документа';

  @override
  String get processingConsent =>
      'Выберите место обработки оригинала. Локальный режим не отправляет документ на сервер. Серверный режим использует ваш сервер; внешний AI API не включён. Медицинские записи создаются только после вашей проверки.';

  @override
  String get processingLocal => 'Обработать локально';

  @override
  String get processingServer => 'Обработать на своём сервере';

  @override
  String get processingCancel => 'Отменить обработку';

  @override
  String get processingBackground =>
      'Экран можно закрыть. Задание сохранено, к нему можно вернуться.';

  @override
  String get processingDateRequired =>
      'Перед подтверждением укажите полную дату результата. Неизвестная дата не заменяется сегодняшней.';

  @override
  String get processingUnavailable =>
      'Обработка в выбранном режиме недоступна на этом устройстве. Можно проверить документ вручную или выбрать другой режим.';

  @override
  String get processingUploadFirst =>
      'Перед серверной обработкой загрузите оригинал в подключённое хранилище Documents.';

  @override
  String get processingAlreadyConfirmed =>
      'Для этого оригинала уже созданы подтверждённые записи. Исправьте их вместо повторного импорта.';

  @override
  String get processingConflict =>
      'Черновик изменён в другом месте. Откройте сохранённую редакцию перед продолжением.';

  @override
  String get processingRuntimeChanged =>
      'Версия обработки изменилась. Для новой версии запустите новый разбор.';

  @override
  String get processingEmpty =>
      'Строки результатов не найдены. Проверьте OCR-текст или добавьте результаты вручную.';

  @override
  String get processingCancelled =>
      'Обработка отменена. Оригинал и сохранённые черновики не удалены.';

  @override
  String get processingFailed =>
      'Обработка или сохранение не выполнены. Оригинал и сохранённый черновик остаются доступны. Повторите действие или проверьте OCR-текст.';

  @override
  String get processingRuns => 'Запуски обработки';

  @override
  String get processingQueued => 'В очереди';

  @override
  String get processingOcr => 'Чтение документа (OCR)';

  @override
  String get processingLlm => 'Извлечение полей (LLM)';

  @override
  String get processingReview => 'Черновик — проверьте и исправьте';

  @override
  String get processingConfirmed => 'Записи подтверждены';

  @override
  String get processingReviewHint =>
      'Сверьте названия, значения, знаки сравнения, единицы, референсы и даты с оригиналом. Соответствия словаря остаются предложениями до вашего выбора. Исключённые строки не подтверждаются.';

  @override
  String get processingOcrText => 'Распознанный исходный текст';

  @override
  String get processingUnknown => 'Неизвестно — проверьте оригинал';

  @override
  String get processingUnbacked =>
      'Поле AI не совпало с исходным текстом или смешивает столбцы. Проверьте OCR и заполните поле вручную.';

  @override
  String processingSourceValue(String value) {
    return 'Исходное извлечение: $value';
  }

  @override
  String get processingSaveDraft => 'Сохранить черновик';

  @override
  String get processingConfirm => 'Подтвердить выбранные результаты';

  @override
  String get processingOpen => 'Распознать и проверить';

  @override
  String get processingImported => 'Подтверждено из документа';

  @override
  String get processingManual => 'Заполнить по тексту вручную';

  @override
  String get processingAddRow => 'Добавить результат';

  @override
  String get reportTitle => 'Отчёт за период';

  @override
  String get reportSummary => 'Сводка за период';

  @override
  String get reportFrom => 'Начало периода';

  @override
  String get reportTo => 'Конец периода';

  @override
  String get reportInvalid => 'Укажите допустимый период: ГГГГ-ММ-ДД';

  @override
  String get reportScope =>
      'Результаты и измерения включены по исходной дате; курсы — при пересечении периода. Профиль приведён целиком. Файлы оригиналов не включены.';

  @override
  String get reportNoInterpretation =>
      'Исходные значения и референсы приведены без преобразований.';

  @override
  String get reportPrevious => 'Предыдущее сопоставимое в периоде';

  @override
  String get reportExport => 'Сохранить HTML для просмотра и печати';

  @override
  String get reportSaved =>
      'Печатная версия сохранена. Откройте её в браузере и выберите «Печать → Сохранить как PDF».';

  @override
  String get reportExportError =>
      'Не удалось сохранить отчёт. Повторите попытку.';

  @override
  String get reportOriginal => 'Исходный фрагмент документа';

  @override
  String get syncTitle => 'Синхронизация записей';

  @override
  String get syncScope =>
      'Синхронизируются подтверждённые записи и удаления. Локальное сохранение работает без сети. Оригиналы и черновики распознавания передаются отдельно. Подключение включает обмен и повторы, пока приложение открыто; токен хранится только в памяти.';

  @override
  String get syncConnect => 'Подключить и синхронизировать';

  @override
  String get syncConnected => 'Подключено к облаку записей';

  @override
  String get syncNow => 'Синхронизировать / повторить';

  @override
  String get syncDisconnect => 'Отключить';

  @override
  String syncPending(int count) {
    return 'Ожидают подтверждения сервера: $count';
  }

  @override
  String syncConflictCount(int count) {
    return 'Конфликтов правок: $count';
  }

  @override
  String syncLast(String date) {
    return 'Последний завершённый обмен: $date';
  }

  @override
  String syncRetryAt(String date) {
    return 'Автоматический повтор после: $date';
  }

  @override
  String get syncUnauthorized =>
      'Токен недействителен. Подключитесь с действующим токеном.';

  @override
  String get syncAccess =>
      'Сервер не разрешил обмен. Локальные записи сохранены.';

  @override
  String get syncAccount =>
      'Этот локальный профиль уже связан с другим облачным хранилищем или владельцем.';

  @override
  String get syncServerChanged =>
      'История сервера изменилась или восстановлена из другой копии. Нужна проверка привязки; локальные данные сохранены.';

  @override
  String get syncConflictChanged =>
      'Версия изменилась во время выбора. Проверьте обновлённые данные и повторите.';

  @override
  String get syncFailed =>
      'Обмен не завершён. Очередь сохранена; можно повторить отправку.';

  @override
  String get syncLocalVersion => 'На этом устройстве';

  @override
  String get syncRemoteVersion => 'На сервере';

  @override
  String get syncDeleted => 'Удалено';

  @override
  String get syncResolveHint =>
      'Обе версии сохранены в истории. Выбор локальной версии после удаления на сервере восстановит запись при отправке.';

  @override
  String get syncKeepLocal => 'Использовать локальную версию';

  @override
  String get syncUseServer => 'Использовать версию сервера';

  @override
  String get reportSaveUnavailable =>
      'Выбор файла для сохранения на этом устройстве недоступен. Можно скопировать отчёт.';

  @override
  String get reportCopy => 'Скопировать отчёт';

  @override
  String get reportCopied => 'Отчёт скопирован';

  @override
  String get reportCopyError => 'Не удалось скопировать отчёт.';

  @override
  String get accountDescription =>
      'Войдите или создайте аккаунт для подключения облака. Локальные записи доступны без входа.';

  @override
  String get accountManage => 'Вход и устройства';

  @override
  String get accountAction => 'Действие';

  @override
  String get accountLogin => 'Войти';

  @override
  String get accountRegister => 'Создать аккаунт';

  @override
  String get accountRecover => 'Восстановить доступ';

  @override
  String get accountSendCode => 'Отправить код на email';

  @override
  String get accountCode => 'Код из письма';

  @override
  String get accountCodeSent =>
      'Если запрос применим к этому адресу, письмо отправлено. Код из 8 цифр действует 15 минут. Проверьте папку «Спам».';

  @override
  String get accountPassword => 'Пароль';

  @override
  String get accountNewPassword => 'Новый пароль';

  @override
  String get accountPasswordHint =>
      'От 15 до 128 символов. Можно использовать пробелы.';

  @override
  String get accountShowPassword => 'Показать пароль';

  @override
  String get accountHidePassword => 'Скрыть пароль';

  @override
  String get accountDeviceName => 'Название устройства';

  @override
  String get accountThisDevice => 'Это устройство';

  @override
  String get accountResetPassword => 'Изменить пароль';

  @override
  String get accountChangeEmail => 'Изменить адрес или запросить новый код';

  @override
  String get accountRecovered =>
      'Пароль изменён, прежние сессии завершены. Войдите с новым паролем.';

  @override
  String get accountSecondDeviceHint =>
      'На втором устройстве войдите с тем же email и паролем, затем подключите синхронизацию.';

  @override
  String get accountConnectHint =>
      'Подключение отправит подтверждённые локальные записи в этот аккаунт и получит облачные. Конфликты потребуют вашего выбора.';

  @override
  String get accountConnect => 'Подключить записи этого устройства';

  @override
  String get accountReconnect => 'Подключить синхронизацию повторно';

  @override
  String get accountDevices => 'Устройства и сессии';

  @override
  String get accountRefreshDevices => 'Обновить список';

  @override
  String get accountThisSession => 'текущая сессия';

  @override
  String get accountRevoke => 'Завершить сессию';

  @override
  String get accountLogout => 'Выйти на этом устройстве';

  @override
  String get accountLogoutAll => 'Завершить все сессии';

  @override
  String get accountEmailError => 'Укажите корректный email.';

  @override
  String get accountCodeError =>
      'Код неверен, истёк или уже использован. Проверьте 8 цифр или запросите новый.';

  @override
  String get accountCredentialsError => 'Email или пароль неверен.';

  @override
  String get accountExists =>
      'Аккаунт уже существует. Войдите или восстановите доступ.';

  @override
  String get accountRateLimited =>
      'Слишком много попыток. Повторите через 15 минут.';

  @override
  String get accountBindingError =>
      'Не удалось подключить синхронизацию. Проверьте её состояние. Если локальные записи уже связаны с другим аккаунтом или сервером, подключение блокируется, чтобы не смешать данные.';

  @override
  String get accountStorageError =>
      'Вход выполнен, но не удалось сохранить сессию в защищённом хранилище. После перезапуска может потребоваться повторный вход.';

  @override
  String get accountSessionExpired =>
      'Сессия завершена или истекла. Войдите снова. Локальные записи сохранены.';

  @override
  String get accountNetworkError =>
      'Не удалось выполнить запрос. Проверьте соединение и повторите. Если операция уже завершилась, попробуйте войти.';

  @override
  String get accountPushTest => 'Отправить пробное уведомление';

  @override
  String get accountPushAccepted =>
      'Firebase принял запрос. Ожидаем уведомление на этом устройстве.';

  @override
  String get accountPushReceived =>
      'Пробное уведомление пришло на это устройство.';

  @override
  String get accountPushPermission =>
      'Разрешите уведомления в настройках Android и попробуйте снова.';

  @override
  String get accountPushUncertain =>
      'Не удалось подтвердить отправку через Firebase. Проверьте уведомления перед повтором.';

  @override
  String get accountPushRetry =>
      'Регистрация для уведомлений устарела. Попробуйте снова через 30 секунд.';

  @override
  String get accountPushRateLimited =>
      'Слишком много запросов. Попробуйте позже.';

  @override
  String get accountPushUnavailable =>
      'Уведомления Android недоступны. Проверьте подключение и попробуйте снова.';

  @override
  String get cloudTitle => 'Облачные возможности и квоты';

  @override
  String get cloudRefresh => 'Обновить права и расход';

  @override
  String get cloudEnabled => 'доступно';

  @override
  String get cloudDisabled => 'недоступно';

  @override
  String get cloudSync => 'Синхронизация';

  @override
  String get cloudStorage => 'Оригиналы в облаке';

  @override
  String get cloudProcessing => 'Серверное распознавание';

  @override
  String get cloudUnavailable =>
      'Не удалось проверить облачные права и квоты. Повторите позже. Локальные данные доступны.';

  @override
  String get cloudLastKnown =>
      'Ниже — последние полученные данные; они могут быть устаревшими.';

  @override
  String get cloudLocalKept =>
      'Отказ облачного доступа или исчерпание квоты сохраняет локальные записи, оригиналы и очередь отправки.';

  @override
  String get cloudSyncDenied =>
      'Отправка записей в облако недоступна. Очередь сохранена; уже загруженные записи можно получать.';

  @override
  String get cloudSyncQuota =>
      'Достигнут лимит облачных записей. Локальная запись и очередь сохранены.';

  @override
  String get cloudProcessingDenied =>
      'Серверное распознавание недоступно для аккаунта. Локальная обработка и ручной ввод остаются доступны.';

  @override
  String get cloudProcessingQuota =>
      'Месячная квота распознавания занята. Дождитесь завершения заданий или следующего месяца. Оригинал сохранён.';

  @override
  String cloudRecordUsage(int used, int limit) {
    return 'Записей: $used из $limit';
  }

  @override
  String cloudByteUsage(String used, String reserved, String limit) {
    return 'Байтов: $used, зарезервировано: $reserved, лимит: $limit';
  }

  @override
  String cloudJobUsage(int used, int reserved, int limit, String period) {
    return 'За $period: $used из $limit, в очереди или работе: $reserved';
  }

  @override
  String cloudUntil(String date) {
    return 'Права действуют до $date';
  }

  @override
  String get confirmCurrentLocation => 'Вы находитесь здесь?';

  @override
  String get confirmLocationYes => 'Да, я здесь';

  @override
  String get enterAnotherLocation => 'Нет, указать другой адрес';

  @override
  String get locationAddressUnavailable =>
      'Не удалось определить адрес по GPS. Проверьте последний адрес или введите новый вручную.';

  @override
  String get locationSaveFailed =>
      'Адрес действует в этом сеансе, но сохранить его на устройстве не удалось. Повторите выбор адреса.';

  @override
  String get searchingAddresses => 'Ищем адреса…';

  @override
  String get addressSuggestionsUnavailable =>
      'Подсказки адресов недоступны. Можно ввести адрес вручную.';

  @override
  String get addressSuggestionsEmpty =>
      'Адреса не найдены. Уточните запрос или используйте введённый адрес.';

  @override
  String get addressSearchProvider =>
      'Подсказки и адрес по GPS: Photon · © OpenStreetMap contributors. Запрос или координаты передаются сервису поиска адресов.';

  @override
  String lastLocationAddress(String address) {
    return 'Последний адрес: $address';
  }

  @override
  String get directoryCity => 'Город';

  @override
  String get directorySpb => 'Санкт-Петербург';

  @override
  String get directoryVoronezh => 'Воронеж';

  @override
  String get directoryNeedPoint =>
      'Координаты этого адреса не определены. Для расчёта расстояния выберите подсказку с номером дома или подтвердите геолокацию.';

  @override
  String get directorySorted => 'Сначала ближайшие · расстояние по прямой';

  @override
  String get directoryDoctorSearch => 'Врач, специальность или клиника';

  @override
  String get demoDoctorSearch => 'Специальность или фамилия';

  @override
  String get directoryLabSearch => 'Анализ, учреждение или адрес';

  @override
  String get directorySpecialty => 'Специальность';

  @override
  String get directoryAllSpecialties => 'Все специальности';

  @override
  String get directoryTestDetails => 'Состав, материал и метод';

  @override
  String get directorySpecimen => 'Материал';

  @override
  String get directoryMethod => 'Метод';

  @override
  String get directoryComponents => 'Состав';

  @override
  String get directoryNotPublished => 'Не уточнён источником';

  @override
  String get directoryChooseTests => 'Выбрать анализы';

  @override
  String get directoryTestSearchNotice =>
      'Выберите тип анализа. Варианты названий лабораторий объединены по словарю; в карточках показаны исходные формулировки.';

  @override
  String get directoryLinkFailed =>
      'Не удалось открыть ссылку. Скопируйте адрес сайта из карточки или позвоните по указанному номеру.';

  @override
  String directoryResults(int count) {
    return 'Найдено: $count';
  }

  @override
  String directorySnapshot(String date) {
    return 'Врачи и исследования: проверенная подборка от $date.';
  }

  @override
  String get directoryOutsideCoverage =>
      'Точка находится за пределами пилотного поиска. Выберите адрес в Санкт-Петербурге или Воронеже.';

  @override
  String get directoryEmpty =>
      'Совпадений в текущей подборке нет. Измените поиск, город, сеть или список анализов.';

  @override
  String get directoryCoverage =>
      'Подборка учреждений Санкт-Петербурга и Воронежа. Запись подтверждается на стороне учреждения.';

  @override
  String get directoryMapAttribution =>
      'Геоданные © OpenStreetMap contributors';

  @override
  String get directoryUnknownDistance => 'Расстояние не определено';

  @override
  String directoryMeters(String value) {
    return '$value м по прямой';
  }

  @override
  String directoryKilometers(String value) {
    return '$value км по прямой';
  }

  @override
  String get directoryAvailabilityUnknown =>
      'Анализы найдены в каталоге сети. Доступность в этом филиале нужно уточнить.';

  @override
  String get directoryAllTests => 'Каталог анализов';

  @override
  String get directorySource => 'Источник';

  @override
  String get directoryContactNotice =>
      'Указан опубликованный контакт учреждения или сети.';

  @override
  String get addressEntrySequence =>
      'Начните с города, затем выберите улицу и дом.';

  @override
  String get addressEnterStreet => 'Город выбран. Теперь введите улицу.';

  @override
  String get addressEnterBuilding =>
      'Улица выбрана. Теперь введите номер дома.';

  @override
  String get addressReady => 'Адрес выбран. Подтвердите его кнопкой ниже.';

  @override
  String get directoryRefresh => 'Обновить каталог';

  @override
  String get directoryRefreshFailed =>
      'Обновление недоступно. Показана последняя сохранённая версия.';

  @override
  String directorySourceChecked(String date) {
    return 'Адрес проверен: $date';
  }

  @override
  String get directoryNetwork => 'Сеть клиник или лабораторий';

  @override
  String get directoryAllNetworks => 'Все сети';

  @override
  String directoryPublished(String date) {
    return 'Каталог обновлён: $date';
  }

  @override
  String get directoryPublicationNotice =>
      'Обновление добавляет адреса филиалов. Новые врачи, услуги и цены появляются после проверки. Наличие и стоимость уточняйте на сайте учреждения.';

  @override
  String directoryDoctorChecked(String date) {
    return 'Данные врача проверены: $date';
  }

  @override
  String get directoryNetworkPhone =>
      'Общий номер сети. Уточните нужный филиал при звонке.';

  @override
  String get directoryPhoneUnavailable =>
      'Телефон не указан. Для связи откройте сайт учреждения.';

  @override
  String get analysisHistory => 'История анализов';

  @override
  String get historyRecent => 'Две последние';

  @override
  String get historyAll => 'Вся история';

  @override
  String get historyCustom => 'Выбрать даты';

  @override
  String get historyPeriod => 'Период сдач';

  @override
  String get historyRotate => 'Повернуть просмотр';

  @override
  String get historyEvents => 'График событий';

  @override
  String get historyIllnesses => 'Болезни';

  @override
  String get historyComplaints => 'Жалобы';

  @override
  String get historyNoEvents => 'За выбранный период событий нет.';

  @override
  String get historyEmpty =>
      'За выбранный период результатов нет. Измените даты или выбор показателей.';

  @override
  String get historySearch => 'Найти и выбрать показатели';

  @override
  String get historyReset => 'Сбросить выбор';

  @override
  String get historyScrollBack => 'Прокрутить к ранним датам';

  @override
  String get historyScrollForward => 'Прокрутить к поздним датам';

  @override
  String get historyTableHint =>
      'Нажмите название показателя для подробностей. Даты прокручиваются по горизонтали.';

  @override
  String get historyPrint => 'Печать / PDF';

  @override
  String get sharingAccess => 'Доступ по ссылке и QR';

  @override
  String get sharingOptions => 'Какие данные открыть';

  @override
  String get profileHelp => 'Как это связано с анализами';

  @override
  String get profileHelpBody =>
      'Препараты, вес и болезни видны на графиках рядом с датами сдач.';

  @override
  String get profileOverview => 'Данные о вас для разговора с врачом.';

  @override
  String get copyAddress => 'Скопировать адрес';

  @override
  String get addressCopied => 'Адрес скопирован';

  @override
  String get copyFailed =>
      'Не удалось скопировать. Выделите и скопируйте адрес вручную.';

  @override
  String get historyExportHint =>
      'Сохраните печатную версию HTML. Откройте её в браузере и выберите «Печать → Сохранить как PDF».';

  @override
  String get tourShareTitle => 'Поделитесь анализами';

  @override
  String get tourShareBody =>
      'Покажите QR-код или отправьте ссылку специалисту. Срок и состав доступа настраиваются отдельно.';

  @override
  String get tourAddAnalysis => 'Добавить анализ';

  @override
  String get historyOpen => 'Открыть историю';

  @override
  String get visitHistory => 'История сдач';

  @override
  String get linkCopied => 'Ссылка скопирована';

  @override
  String get manageSharing => 'Управление доступом в настройках';

  @override
  String get history30Days => 'Последние 30 дней';

  @override
  String get history180Days => 'Последние 180 дней';

  @override
  String get uploadReviewHint =>
      'Перед сохранением можно сверить значения с бланком.';

  @override
  String get supportRecognition => 'Не распознался анализ';

  @override
  String get supportBug => 'Ошибка в приложении';

  @override
  String get supportAccess => 'Вопрос по доступу врачу';

  @override
  String get supportIdea => 'Идея или пожелание';

  @override
  String get supportOther => 'Другое';

  @override
  String get addShort => '+ Добавить';

  @override
  String get clearSelection => 'Снять все';

  @override
  String get verifyHospitalValidity => 'уточнить срок для госпитализации';

  @override
  String get validityFortnight => 'срок 14 дней';

  @override
  String get validityMonth => 'срок 1 месяц';

  @override
  String get historyShort => 'История';

  @override
  String get historyLegend => 'Обозначения в таблице';

  @override
  String get historyPdfActions => 'Действия с PDF';

  @override
  String get historySavePdf => 'Сохранить PDF';

  @override
  String get historySharePdf => 'Передать PDF';

  @override
  String get diaryTileSubtitle => 'Сахар, давление, сон';

  @override
  String get visitReason => 'Повод:';

  @override
  String get reasonDoctor => 'По назначению врача';

  @override
  String get reasonCheckup => 'Чекап';

  @override
  String get reasonRoutine => 'Диспансеризация';

  @override
  String get reasonHospital => 'В больнице';

  @override
  String get reasonSanatorium => 'Санаторий «Белые ночи»';

  @override
  String get reasonAdd => '+ повод';

  @override
  String get myAnalyses => 'Мои анализы';

  @override
  String get allOption => 'Все';

  @override
  String get historyPeriodEvents => 'События за период';

  @override
  String get durationMonth => '30 дней';

  @override
  String get onlyOutsideRange => 'Только вне референса';

  @override
  String get selectedBlocks => 'Выбранные блоки';

  @override
  String get notificationsAndPermissions => 'Уведомления и разрешения';

  @override
  String get selectedSpecialties => 'Выбранные специальности';

  @override
  String get testsToTake => 'Список на сдачу';

  @override
  String get basicTestSet => '+ Базовый набор';

  @override
  String get directoryFilters => 'Фильтры каталога';

  @override
  String get directoryPriceUnknown => 'Цена не опубликована';

  @override
  String get directoryContactsAndSource => 'Контакты и источник';

  @override
  String get profileFieldSex => 'Пол';

  @override
  String get profileFieldHeight => 'Рост, см';

  @override
  String get profileFieldWaist => 'Обхват талии, см';

  @override
  String get profileFieldHips => 'Обхват бёдер, см';

  @override
  String get profileFieldChest => 'Обхват груди, см';

  @override
  String get profileFieldCycle => 'День цикла в дату сдачи';

  @override
  String get profileFieldCity => 'Город';

  @override
  String get profileFieldTravel => 'Поездки за последний год: куда и когда';

  @override
  String get profileFieldActivity => 'Спорт и физическая активность';

  @override
  String get profileFieldSport => 'Вид спорта';

  @override
  String get profileFieldFoodNotes => 'Особенности питания';

  @override
  String get profileFieldStress => 'Был ли сильный стресс за последний месяц';

  @override
  String get profileFieldSleep => 'Сон, в среднем часов в сутки';

  @override
  String get profileFieldDiet => 'Тип питания';

  @override
  String get profileFieldSmoking => 'Курение';

  @override
  String get profileFieldPacksPerDay => 'Пачек в день';

  @override
  String get profileFieldSmokingQuitPrecision => 'Когда бросили курить';

  @override
  String get profileFieldSmokingQuitDate => 'Дата';

  @override
  String get profileFieldSmokingQuitYear => 'Примерный год';

  @override
  String get profileFieldAlcohol => 'Алкоголь, как часто';

  @override
  String get profileFieldAlcoholAmount => 'Алкоголь, сколько за раз';

  @override
  String get profileFieldAlcoholQuitPrecision => 'Когда бросили пить';

  @override
  String get profileFieldAlcoholQuitDate => 'Дата';

  @override
  String get profileFieldAlcoholQuitYear => 'Примерный год';

  @override
  String get profileSexMale => 'Мужской';

  @override
  String get profileSexFemale => 'Женский';

  @override
  String get profileOptionalMeasures => 'Обхваты · необязательно';

  @override
  String get profileAddRecord => '+ Добавить запись';

  @override
  String get profileDescription => 'Описание';

  @override
  String get profileWhen => 'Когда';

  @override
  String get profileUnknownDate => 'Дата неизвестна';

  @override
  String get profileExactDate => 'Точная дата';

  @override
  String get profileApproximateYear => 'Примерный год';

  @override
  String get profileChildhood => 'С детства';

  @override
  String get profileRemoveEntry => 'Удалить запись';

  @override
  String get profileChronic => 'Хронические заболевания';

  @override
  String get profileSurgery => 'Операции и травмы';

  @override
  String get profileFamily => 'Наследственные и генетические заболевания';

  @override
  String get profileOtherHistory => 'Другое, что важно знать врачу';

  @override
  String get profileActivity1 => 'Почти нет: сидячая работа, без спорта';

  @override
  String get profileActivity2 => '1–2 тренировки или прогулки в неделю';

  @override
  String get profileActivity3 => '3–4 тренировки в неделю';

  @override
  String get profileActivity4 => '5 и больше тренировок или физический труд';

  @override
  String get profileNo => 'Нет';

  @override
  String get profileSometimes => 'Да, эпизодически';

  @override
  String get profileOften => 'Да, почти постоянно';

  @override
  String get profileDietNormal => 'Обычное';

  @override
  String get profileDietVegetarian => 'Вегетарианское';

  @override
  String get profileDietVegan => 'Веганское';

  @override
  String get profileDietKeto => 'Низкоуглеводное / кето';

  @override
  String get profileDietFasting => 'Интервальное голодание';

  @override
  String get profileNeverSmoked => 'Не курю';

  @override
  String get profileSmokes => 'Курю';

  @override
  String get profileFormerSmoker => 'Бросил(а)';

  @override
  String get profileNoAlcohol => 'Не пью';

  @override
  String get profileFormerDrinker => 'Раньше пил(а)';

  @override
  String get profileAlcoholRare => 'Реже раза в неделю';

  @override
  String get profileAlcoholWeekly => '1–3 раза в неделю';

  @override
  String get profileAlcoholOften => 'Чаще';

  @override
  String get profilePacksHalf => 'Половина пачки';

  @override
  String get profileNotStated => 'Не указано';

  @override
  String get profileEventName => 'Что произошло';

  @override
  String get profileFrom => 'С';

  @override
  String get profileTo => 'По';

  @override
  String get profileTemperature =>
      'Максимальная температура, °C (необязательно)';

  @override
  String get profileInstitution => 'Где';

  @override
  String get profileOutcomes => 'Итог госпитализации';

  @override
  String get profileReaction => 'Как проявляется';

  @override
  String get profileAdd => 'Добавить';

  @override
  String get profileSave => 'Сохранить';

  @override
  String get medicationExperience => 'Опыт приёма';

  @override
  String get medicationFirstCourse => 'Первый курс';

  @override
  String get medicationRepeatCourse => 'Повторный курс';

  @override
  String get medicationUnknownCourse => 'Не помню';

  @override
  String get medicationReason => 'Причина назначения';

  @override
  String profileFilledPercent(int percent) {
    return 'Заполнено $percent%';
  }

  @override
  String profileEntries(int count) {
    return '$count запис.';
  }

  @override
  String get tourOpenBasics => 'Открыть основные данные';

  @override
  String get tourOpenUpload => 'Открыть способы загрузки';

  @override
  String get otherRecords => 'Другие записи';

  @override
  String get pdfUnit => 'Ед.';

  @override
  String get pdfReference => 'Референс';

  @override
  String get captureWhat => 'Что произошло?';

  @override
  String get captureHint => 'Напишите, что произошло…';

  @override
  String get captureDictate => 'Диктовать';

  @override
  String get captureExample => 'Посмотреть пример';

  @override
  String get captureCheck => 'Проверить записи';

  @override
  String get captureReview => 'Проверьте записи';

  @override
  String get captureSource => 'Исходный рассказ';

  @override
  String get captureConfirm => 'Подтвердить и сохранить';

  @override
  String get captureVoiceHint =>
      'Включите диктовку на клавиатуре устройства или введите текст.';

  @override
  String get captureLocalHint =>
      'Локальный черновик. Проверьте названия, даты и разделы перед сохранением.';

  @override
  String get captureMissingDate =>
      'Уточните дату: год не указан или дата не распознана.';

  @override
  String get captureKind => 'Раздел';

  @override
  String get captureIllness => 'Болезнь';

  @override
  String get captureMedication => 'Препарат';

  @override
  String get captureHospital => 'Госпитализация';

  @override
  String get captureComplaint => 'Жалоба';

  @override
  String get captureWeight => 'Вес';

  @override
  String get captureAllergy => 'Аллергия';

  @override
  String get captureTravel => 'Поездка';

  @override
  String get captureSample =>
      'С 10.11.2026 болел ОРВИ, с 11.11.2026 принимал витамин D. Был в санатории в Кисловодске.';

  @override
  String get medicationMode => 'Режим приёма';

  @override
  String get medicationConstant => 'Постоянно';

  @override
  String get medicationCourse => 'Курс';

  @override
  String get diaryWhat => 'Что измерили';

  @override
  String get diaryGlucose => 'Сахар крови';

  @override
  String get diaryPressure => 'Давление';

  @override
  String get diarySleep => 'Сон';

  @override
  String get diaryGlucoseValue => 'Глюкоза, ммоль/л';

  @override
  String get diarySystolic => 'Верхнее, мм рт. ст.';

  @override
  String get diaryDiastolic => 'Нижнее, мм рт. ст.';

  @override
  String get diarySleepValue => 'Продолжительность, ч';

  @override
  String get diarySave => 'Сохранить измерение';

  @override
  String get diaryEntries => 'Записи';

  @override
  String get diaryEmpty => 'Записей пока нет.';

  @override
  String get selectPrint => 'Выбрать для печати';

  @override
  String get printSelected => 'Печать выбранных';

  @override
  String get medicationActive => 'принимает';

  @override
  String get medicationCompleted => 'закончен';

  @override
  String get guestCaption => 'Гость · данные для примера';

  @override
  String get signInRegister => 'Войти или зарегистрироваться';

  @override
  String get labShort => 'Лаб.';

  @override
  String get reasonDoctorShort => 'Назначил врач';

  @override
  String get captureMedicationName => 'Препарат и дозировка';

  @override
  String get captureIllnessName => 'Чем болели';

  @override
  String get captureComplaintName => 'Что беспокоит';

  @override
  String get captureHospitalName => 'Причина госпитализации';

  @override
  String get captureAllergyName => 'На что аллергия';

  @override
  String get captureStartDate => 'Дата начала';

  @override
  String get captureEndDate => 'Дата окончания';

  @override
  String get chooseDate => 'Выбрать дату';

  @override
  String get chooseTime => 'Выбрать время';

  @override
  String get chartShow => 'Показать на графике';

  @override
  String get chartPreferenceError =>
      'Не удалось сохранить настройки графика. Повторите выбор.';

  @override
  String get chartMedicines => 'Препараты';

  @override
  String get chartIllnesses => 'Болезни и стационар';

  @override
  String get chartLatest => 'Последний результат';

  @override
  String get chartPrevious => 'Предыдущий';

  @override
  String get chartAnalysisDates => 'Даты сдачи анализов';

  @override
  String get chartPriorCourses => 'Уже принимали к первому анализу';

  @override
  String get chartMedicinesOnDates => 'Препараты на даты анализов';

  @override
  String get chartNoMedicines => 'Приём препаратов не указан';

  @override
  String visitChecklistTitle(String specialty) {
    return 'Что обычно смотрит $specialty';
  }

  @override
  String get visitChecklistNotice =>
      'Справочно: какие исследования обычно расшифровывает этот специалист. Список перенесён из прототипа. Это не назначение, точный список скажет врач.';

  @override
  String get visitChecklistRealNotice =>
      'Показываем наличие явно связанных записей без оценки срока действия. Отсутствие связи не означает, что исследование не проводилось.';

  @override
  String get visitChecklistUnavailable =>
      'Для этой специальности справочный список пока не добавлен.';

  @override
  String visitChecklistPresent(int count) {
    return 'Есть записи: $count';
  }

  @override
  String visitChecklistMissing(int count) {
    return 'Нет данных или старые в примере: $count';
  }

  @override
  String get visitChecklistNoData => 'Нет связанных данных';

  @override
  String visitChecklistOld(String date) {
    return 'Старые в примере · $date';
  }

  @override
  String visitChecklistHasData(String date) {
    return 'Есть · $date';
  }

  @override
  String get visitChecklistShare => 'Показать врачу';

  @override
  String get visitChecklistFind => 'Где сдать недостающие';

  @override
  String get visitChecklistButton => 'Какие анализы взять →';

  @override
  String get resultUIExplain0What =>
      'Общее число белых клеток крови. Они участвуют в защите организма от инфекций и воспаления.';

  @override
  String get resultUIExplain0Why =>
      'Повышение бывает при инфекциях и воспалении, в период восстановления после болезни, при физической нагрузке и стрессе, у курящих, на фоне некоторых лекарств, например гормональных. Снижение бывает при ряде вирусных инфекций и на фоне некоторых препаратов.';

  @override
  String get resultUIExplain0Influences =>
      'Недавняя болезнь, нагрузка накануне, еда перед сдачей, курение, приём лекарств.';

  @override
  String get resultUIExplain1What =>
      'Самая многочисленная группа лейкоцитов. Первыми реагируют на бактериальную инфекцию и воспаление.';

  @override
  String get resultUIExplain1Why =>
      'Повышение чаще связано с бактериальными инфекциями, воспалением, стрессом, нагрузкой, приёмом гормональных препаратов. Снижение бывает при некоторых вирусных инфекциях и на фоне ряда лекарств.';

  @override
  String get resultUIExplain1Influences =>
      'Недавняя болезнь, нагрузка, курение, лекарства.';

  @override
  String get resultUIExplain2What =>
      'Лейкоциты, которые «убирают» повреждённые клетки и микробы.';

  @override
  String get resultUIExplain2Why =>
      'Повышение бывает при восстановлении после инфекций, при хронических воспалительных процессах, некоторых других состояниях, которые оценивает врач.';

  @override
  String get resultUIExplain2Influences => 'Недавно перенесённая инфекция.';

  @override
  String get resultUIExplain3What =>
      'Лейкоциты, связанные с аллергическими реакциями и защитой от паразитов.';

  @override
  String get resultUIExplain3Why =>
      'Повышение бывает при аллергии, в том числе сезонной, при бронхиальной астме, паразитарных инвазиях, на фоне некоторых лекарств.';

  @override
  String get resultUIExplain3Influences =>
      'Сезон цветения, контакт с аллергенами, лекарства.';

  @override
  String get resultUIExplain4What =>
      'Лейкоциты, отвечающие за иммунную память и борьбу с вирусами.';

  @override
  String get resultUIExplain4Why =>
      'Повышение бывает при вирусных инфекциях и после них, снижение — при сильном стрессе, некоторых инфекциях и на фоне лекарств.';

  @override
  String get resultUIExplain4Influences => 'Недавняя вирусная инфекция.';

  @override
  String get resultUIExplain5What =>
      'Показатели красной крови: сколько клеток переносят кислород и какую долю объёма крови они занимают.';

  @override
  String get resultUIExplain5Why =>
      'Повышение бывает при обезвоживании, у курящих, при жизни в горах и некоторых других состояниях. Снижение чаще связано с анемией.';

  @override
  String get resultUIExplain5Influences => 'Сколько пили накануне, курение.';

  @override
  String get resultUIExplain6What => 'Уровень сахара в крови на момент сдачи.';

  @override
  String get resultUIExplain6Why =>
      'Повышение бывает, если анализ сдан не натощак, при стрессе, при нарушениях углеводного обмена, на фоне некоторых лекарств, например гормональных.';

  @override
  String get resultUIExplain6Influences =>
      'Еда и сладкие напитки до сдачи, стресс, болезнь, лекарства.';

  @override
  String get resultUIExplain7What =>
      'Гликированный гемоглобин: отражает средний уровень сахара в крови примерно за последние 3 месяца.';

  @override
  String get resultUIExplain7Why =>
      'Повышение связано с более высоким уровнем сахара в течение последних месяцев. На результат могут влиять анемия и некоторые особенности эритроцитов.';

  @override
  String get resultUIExplain7Influences => 'Еда в день сдачи почти не влияет.';

  @override
  String get resultUIExplain8What =>
      'Гормон поджелудочной железы, который помогает клеткам усваивать сахар.';

  @override
  String get resultUIExplain8Why =>
      'Повышение натощак бывает при снижении чувствительности тканей к инсулину (инсулинорезистентности), при лишнем весе, на фоне некоторых лекарств.';

  @override
  String get resultUIExplain8Influences =>
      'Сдают строго натощак; еда накануне сильно меняет результат.';

  @override
  String get resultUIExplain9What =>
      'Расчётный индекс по глюкозе и инсулину натощак. Показывает, насколько ткани чувствительны к инсулину.';

  @override
  String get resultUIExplain9Why =>
      'Повышение говорит о сниженной чувствительности к инсулину. Индекс считают только по анализам натощак.';

  @override
  String get resultUIExplain9Influences =>
      'Сдача не натощак делает индекс недостоверным.';

  @override
  String get resultUIExplain10What =>
      'Холестерин липопротеинов низкой плотности, его часто называют «плохим».';

  @override
  String get resultUIExplain10Why =>
      'Повышение связано с риском атеросклероза. Уровень зависит от питания, наследственности, веса, работы щитовидной железы. Целевое значение у каждого своё, его определяет врач.';

  @override
  String get resultUIExplain10Influences =>
      'Жирная еда накануне влияет мало, но анализ обычно сдают натощак.';

  @override
  String get resultUIExplain11What =>
      'Холестерин липопротеинов высокой плотности, его называют «хорошим»: он помогает выводить холестерин из сосудов.';

  @override
  String get resultUIExplain11Why =>
      'Снижение бывает при малоподвижном образе жизни, курении, лишнем весе, нарушениях углеводного обмена.';

  @override
  String get resultUIExplain11Influences =>
      'Курение, уровень физической активности.';

  @override
  String get resultUIExplain12What =>
      'Общее количество холестерина в крови или его «неполезная» часть.';

  @override
  String get resultUIExplain12Why =>
      'Оценивают вместе с другими показателями липидного профиля. Целевое значение определяет врач.';

  @override
  String get resultUIExplain12Influences => 'Анализ обычно сдают натощак.';

  @override
  String get resultUIExplain13What =>
      'Жиры, которые организм использует как запас энергии.';

  @override
  String get resultUIExplain13Why =>
      'Повышение бывает после еды и алкоголя накануне, при лишнем весе, нарушениях углеводного обмена, на фоне некоторых лекарств.';

  @override
  String get resultUIExplain13Influences =>
      'Сильно зависят от еды и алкоголя за 1–2 дня до сдачи; сдают строго натощак.';

  @override
  String get resultUIExplain14What =>
      'Количество железа в сыворотке крови в момент сдачи.';

  @override
  String get resultUIExplain14Why =>
      'Уровень заметно колеблется в течение дня и от питания, поэтому одно значение мало что говорит. Его оценивают вместе с ферритином и другими показателями обмена железа.';

  @override
  String get resultUIExplain14Influences =>
      'Время суток, еда, препараты железа.';

  @override
  String get resultUIExplain15What =>
      'Белок, в котором хранятся запасы железа.';

  @override
  String get resultUIExplain15Why =>
      'Снижение обычно говорит об уменьшении запасов железа. Повышение бывает не только при избытке железа, но и при воспалении, поэтому высокий ферритин оценивают вместе с другими анализами.';

  @override
  String get resultUIExplain15Influences => 'Недавняя болезнь или воспаление.';

  @override
  String get resultUIExplain16What =>
      'Антитела, связанные с аллергическими реакциями.';

  @override
  String get resultUIExplain16Why =>
      'Результат оценивают вместе с симптомами: повышенное значение без жалоб и нормальное при жалобах — обе ситуации бывают.';

  @override
  String get resultUIExplain16Influences =>
      'Приём противоаллергических препаратов обычно не мешает анализу крови.';

  @override
  String get resultUIExplain17What =>
      'Конечный продукт обмена пуринов, выводится почками.';

  @override
  String get resultUIExplain17Why =>
      'Повышение бывает при питании с большим количеством мяса и алкоголя, при нарушениях работы почек, на фоне некоторых лекарств.';

  @override
  String get resultUIExplain17Influences =>
      'Мясо и алкоголь накануне, обезвоживание.';

  @override
  String get resultUILatest => 'Последнее';

  @override
  String get resultUIPrevious => 'Предыдущее';

  @override
  String get resultUIChange => 'Изм.';

  @override
  String get resultUIValue => 'Значение';

  @override
  String get resultUIDate => 'Дата';

  @override
  String get resultUILaboratory => 'Лаборатория';

  @override
  String get resultUIOpenBlank => 'Открыть бланк';

  @override
  String get resultUIReferenceHelp => 'Что значит «норма»';

  @override
  String get resultUIReferenceBody =>
      'Норма — диапазон, который лаборатория печатает рядом с результатом. Выше или ниже референса — факт о значении, а не диагноз. Нормы могут отличаться по лаборатории, методу, полу и возрасту. Значение результата для вас объясняет врач.';

  @override
  String get resultUIShowReference => 'Норма лаборатории';

  @override
  String get resultUIExplain => 'Объяснить показатель';

  @override
  String get resultUIExplanation => 'Справка по показателю';

  @override
  String get resultUIWhat => 'Что показывает';

  @override
  String get resultUIFacts => 'Ваши данные';

  @override
  String get resultUIWhy => 'С чем в целом бывают связаны отклонения';

  @override
  String get resultUIInfluences => 'Что может повлиять на результат';

  @override
  String get resultUIQuestions => 'Что можно спросить у врача';

  @override
  String get resultUIQuestionRepeat =>
      'Нужно ли пересдать этот анализ и когда?';

  @override
  String get resultUIQuestionContext =>
      'Могут ли мои препараты или недавняя болезнь влиять на результат?';

  @override
  String get resultUIQuestionMore => 'Нужны ли дополнительные анализы?';

  @override
  String get resultUIExplainNotice =>
      'Это справочная информация, а не диагноз и не рекомендация по лечению. Что значит результат именно для вас, скажет врач.';

  @override
  String get resultUIExplainFallback =>
      'Отклонение от референса лаборатории следует обсудить с врачом. Само по себе оно не означает болезнь.';

  @override
  String get resultUIInfluencesFallback =>
      'Подготовка к сдаче, недавняя болезнь, лекарства.';

  @override
  String get resultUINoExplanation =>
      'Подробная справка по этому показателю появится позже.';

  @override
  String get resultUIAddToTests => 'Добавить к сдаче';

  @override
  String get resultUIInTests => 'В списке на сдачу';

  @override
  String get resultUITestsHint => 'Где ближе и дешевле';

  @override
  String get resultUISelectedHint => 'Ещё раз — убрать';

  @override
  String get resultUIInterpretedBy => 'Расшифровывает';

  @override
  String get resultUIInDoctorSearch => 'В поиске врача';

  @override
  String get resultUIFindLabs => 'Где сдать →';

  @override
  String get resultUIFindDoctors => 'Врачи рядом →';

  @override
  String get resultUISpecialists => 'Обычно расшифровывают эти исследования';

  @override
  String get resultUIFindNearby => 'Найти рядом →';

  @override
  String get resultUIChooseResult => 'Показатель';

  @override
  String get resultUIEmptyAdd => 'Добавить анализ';

  @override
  String get resultUINoNumericDelta =>
      'Изменение не вычисляется для условий и качественных ответов.';

  @override
  String get resultUIReferenceDemo => 'Демонстрационные данные';

  @override
  String resultUILatestFact(String value, String unit, String reference) {
    return 'Последний результат: $value $unit. Норма лаборатории: $reference.';
  }

  @override
  String resultUIOutsideCount(int count, int outside) {
    return 'Из $count сдач вне референса: $outside.';
  }

  @override
  String resultUIChangeFact(String change) {
    return 'Изменение относительно предыдущей сдачи: $change.';
  }

  @override
  String resultUIGroupFallback(String group) {
    return 'Показатель из группы «$group».';
  }

  @override
  String get resultUISpecialtyPhysician => 'терапевт';

  @override
  String get resultUISpecialtyEndocrinologist => 'эндокринолог';

  @override
  String get resultUISpecialtyHaematologist => 'гематолог';

  @override
  String get resultUISpecialtyCardiologist => 'кардиолог';

  @override
  String get resultUISpecialtyGastroenterologist => 'гастроэнтеролог';

  @override
  String get resultUISpecialtyGynaecologist => 'гинеколог';

  @override
  String get resultUISpecialtyNephrologist => 'нефролог';

  @override
  String get resultUISpecialtyAllergist => 'аллерголог-иммунолог';

  @override
  String get resultUISpecialtyUrologist => 'уролог';

  @override
  String get resultUISpecialtyInfectious => 'инфекционист';

  @override
  String get resultUISpecialtyRheumatologist => 'ревматолог';

  @override
  String get resultUISpecialtyOncologist => 'онколог';

  @override
  String get summaryPresetAll => 'Все';

  @override
  String get summaryPresetWithData => 'С данными';

  @override
  String get summaryPresetOutside => 'Есть отклонения';

  @override
  String get summaryPresetNone => 'Снять все';

  @override
  String get summarySelectGroup => 'выбрать все';

  @override
  String get summaryClearGroup => 'снять';

  @override
  String get summarySelectionSaveError =>
      'Не удалось сохранить выбор. Повторите сохранение.';

  @override
  String get summarySearchFound => 'Найдено:';

  @override
  String summarySearchMore(int count) {
    return 'И ещё $count';
  }

  @override
  String get accessDemoNotice =>
      'Демонстрация доступа. Изменения ниже не выдают серверных прав и не отправляют уведомления.';

  @override
  String get accessMother => 'Мама';

  @override
  String get accessPatient => 'Пациент';

  @override
  String get accessVisitLink => 'Ссылка для приёма';

  @override
  String get accessPermanent => 'Постоянный';

  @override
  String get accessOneDay => 'Разовая ссылка, 24 ч';

  @override
  String get accessOpen => 'Открыт';

  @override
  String get accessExpired => 'Истёк';

  @override
  String get accessClosed => 'Закрыт';

  @override
  String get accessRequested => 'Запрошен';

  @override
  String accessOpenedDate(String date) {
    return 'Доступ открыт: $date';
  }

  @override
  String accessClosedDate(String date) {
    return 'Доступ закрыт: $date';
  }

  @override
  String accessViewedDate(String date) {
    return 'Последний просмотр: $date';
  }

  @override
  String accessAnalysisDate(String date) {
    return 'Последний анализ: $date';
  }

  @override
  String get accessDataHidden => 'Данные скрыты';

  @override
  String get accessCloseAction => 'Закрыть доступ';

  @override
  String get accessReopenAction => 'Открыть снова';

  @override
  String get accessViewAction => 'Открыть анализы';

  @override
  String get accessRequestAction => 'Запросить доступ снова';

  @override
  String get accessWaiting => 'Ждём ответа';

  @override
  String get accessReadOnlyNotice => 'Только просмотр · синтетический пример';

  @override
  String get accessExitView => 'Выйти из просмотра';

  @override
  String get accessSameDemo =>
      'У всех людей в демонстрации показываются одни и те же синтетические данные.';

  @override
  String accessPreviewCount(int count) {
    return 'Показателей в доступе: $count';
  }

  @override
  String get accessPreviewTitle => 'Как увидит специалист';

  @override
  String get accessHistoryTab => 'Анализы';

  @override
  String get accessHeight => 'Рост, см';

  @override
  String get accessCity => 'Город';

  @override
  String get uploadContextTitle => 'Что было перед этой сдачей?';

  @override
  String get uploadContextIntro =>
      'Контекст хранится отдельно от распознавания бланка. Можно заполнить сейчас или вернуться позже. Даты, которых вы не помните, оставьте пустыми.';

  @override
  String get uploadContextDemo =>
      'Синтетический пример опроса. Его ответы не импортируются в ваши медицинские записи.';

  @override
  String get uploadContextSampleDate => 'Дата сдачи · если известна';

  @override
  String get uploadContextRecentIllness => 'Болели за 3 недели до сдачи?';

  @override
  String get uploadContextIllnessName => 'Чем болели';

  @override
  String get uploadContextAntibiotics => 'Антибиотики · если принимали';

  @override
  String get uploadContextCurrentMedicines => 'Препараты и БАДы сейчас';

  @override
  String get uploadContextMedicineHint =>
      'Снимите галочку, если уже не принимаете. Для завершения курса укажите дату сдачи выше.';

  @override
  String get uploadContextNewMedicine => '+ Начал новый препарат';

  @override
  String get uploadContextWeight => 'Вес сейчас';

  @override
  String get uploadContextWeightValue => 'Вес, кг · необязательно';

  @override
  String get uploadContextFasting => 'Сдавали натощак?';

  @override
  String get uploadContextUnusual => 'Было что-то необычное накануне?';

  @override
  String get uploadContextNote => 'Нагрузки, алкоголь, стресс, недосып';

  @override
  String get uploadContextYes => 'Да';

  @override
  String get uploadContextSaveFailed =>
      'Не удалось сохранить черновик на устройстве. Повторите сохранение перед закрытием.';

  @override
  String get uploadContextConfirmFailed =>
      'Не удалось подтвердить контекст. Черновик сохранён; проверьте данные и повторите.';

  @override
  String get uploadContextConfirmed => 'Контекст подтверждён на устройстве.';

  @override
  String get uploadContextDraftNotice =>
      'Сохранение черновика не создаёт записей в медицинской истории. Подтверждение — отдельное действие.';

  @override
  String get uploadContextSaveDraft => 'Сохранить черновик';

  @override
  String get uploadContextDraftSaved => 'Черновик сохранён на устройстве';

  @override
  String get uploadContextConfirm => 'Подтвердить контекст';

  @override
  String get visitReasonPreHospital => 'Перед госпитализацией или операцией';

  @override
  String get visitReasonOccupational => 'Профосмотр';

  @override
  String get visitReasonSelf => 'Сам решил проверить';

  @override
  String get visitReasonCustom => 'Свой вариант';

  @override
  String get visitReasonCustomHint => 'Например: санаторий «Сосны», март';

  @override
  String get visitReasonRememberHint =>
      'Свой вариант сохранится, и в следующий раз его можно выбрать одним нажатием.';

  @override
  String get visitReasonPreviewOnly =>
      'Поводы в этом примере сохраняются только до закрытия приложения.';

  @override
  String get visitReasonExplanation =>
      'Отметьте, по какому поводу сдавали: так проще найти анализы из санатория, с диспансеризации или из больницы.';

  @override
  String get visitReasonClear => 'Убрать повод';

  @override
  String get uploadContextResume => 'Контекст сдачи';

  @override
  String get uploadContextOpenFailed =>
      'Не удалось открыть контекст. Вложение остаётся выбранным; повторите попытку.';

  @override
  String get resultUIFilterName => 'Фильтр по названию';

  @override
  String get plannedResultsTitle => 'Из списка показателей';

  @override
  String get plannedResultFind => 'Найти';

  @override
  String get plannedResultRemove => 'Убрать из списка';

  @override
  String get resultUIValidityFourteenDays => '14 дней';

  @override
  String get resultUIValidityMonth => '1 месяц';

  @override
  String get resultUIValidityCommon =>
      'обычно 10–14 дней, для амбулаторного приёма иногда до 30';

  @override
  String get resultUIValidityBiochemistry =>
      'биохимия: обычно 10–14 дней, для амбулаторного приёма иногда до 30';

  @override
  String get resultUIValidityInfections =>
      'перед госпитализацией не больше месяца, в остальных случаях иногда до 3 месяцев';

  @override
  String get resultUIValidityDemo => 'Демонстрационная справка';

  @override
  String get resultUIRenewSystem => 'Сдать снова: где ближе и дешевле →';

  @override
  String get resultUIPrimaryCareHelp =>
      'Терапевт поможет понять, в чём проблема, подскажет, к кому обратиться дальше, и поможет составить план обследования.';

  @override
  String get resultUIAlso0 => 'диетолог, кардиолог, невролог, психиатр';

  @override
  String get resultUIAlsoAlmostAll => 'смотрят почти все специалисты';

  @override
  String get resultUIAlso2 => 'диетолог, невролог, флеболог, офтальмолог';

  @override
  String get resultUIAlso3 => 'диетолог, невролог, психиатр, кардиолог';

  @override
  String get resultUIAlso5 => 'невролог, травматолог-ортопед';

  @override
  String get resultUIAlso6 => 'терапевт, дерматолог, пульмонолог';

  @override
  String get resultUIAlso7 => 'кардиолог, невролог, педиатр';

  @override
  String get resultUIAlso8 => 'невролог';

  @override
  String get resultUIAlso9 => 'ревматолог, невролог';

  @override
  String get resultUIAlso10 => 'хирург, онколог, стоматолог';

  @override
  String get resultUIAlso12 => 'лечащий врач перед операцией, хирург';

  @override
  String get resultUIAlso13 => 'невролог, травматолог-ортопед';

  @override
  String get resultUIAlso14 => 'невролог, психиатр, хирург перед операцией';

  @override
  String get resultUIAlso15 => 'хирург';

  @override
  String get resultUIHighShort => 'выше';

  @override
  String get resultUILowShort => 'ниже';

  @override
  String resultUIValidityDescription(String duration, String details) {
    return 'В демонстрационном примере для госпитализации и операции указан срок $duration: $details. Точный срок называет клиника.';
  }

  @override
  String resultUILastSample(String date) {
    return 'Последняя сдача: $date.';
  }

  @override
  String resultUIAlsoSpecialists(String names) {
    return 'Также смотрят: $names.';
  }

  @override
  String get summaryPickerTitle => 'Какие системы показывать';

  @override
  String summaryPickerCount(int count, int total) {
    return 'Выбрано $count из $total. Выбор запомним.';
  }

  @override
  String get summaryPickerDone => 'Готово';

  @override
  String summaryPickerIndicators(int count) {
    return '$count показ.';
  }

  @override
  String get summaryPickerNoData => 'нет данных';

  @override
  String get summaryPickerOutside => 'есть отклонения';

  @override
  String summaryPickerCountCompact(int count, int total) {
    return '$count/$total';
  }

  @override
  String get homeTitle => 'Главная';

  @override
  String get homeClassic => 'Классический';

  @override
  String get homePersonal => 'Мой экран';

  @override
  String get homeWidgets => 'Мои виджеты';

  @override
  String get homeConfigure => 'Настроить';

  @override
  String get homeConfigureTitle => 'Добавить виджеты';

  @override
  String get homeOtherWidgets => 'Другие виджеты';

  @override
  String get homeWidgetsTab => 'Виджеты';

  @override
  String get homeMetricsTab => 'Показатели';

  @override
  String get homeChart => 'График';

  @override
  String get homeTwoVisits => 'Две последние сдачи';

  @override
  String get homeOrder => 'Порядок';

  @override
  String get homeOrderHint =>
      'Перетащите виджет за ручку или переместите стрелками.';

  @override
  String get homeDone => 'Готово';

  @override
  String get homeMoveUp => 'Переместить раньше';

  @override
  String get homeMoveDown => 'Переместить позже';

  @override
  String get homeAddWidgetsHint =>
      'Выберите показатели и системы, которые хотите видеть на Главной.';

  @override
  String get homeSettingsError =>
      'Не удалось сохранить настройки Главной. Повторите попытку.';

  @override
  String get homeFirstAnalysis => 'Добавьте первый анализ';

  @override
  String get homeFirstAnalysisHint =>
      'Фото или PDF, в том числе с прошлой сдачи. После второй сдачи можно увидеть динамику.';

  @override
  String get homeFillProfile => 'Заполнить профиль';

  @override
  String get homeProfileHint => 'Пол, возраст и рост';

  @override
  String get homeEventHint => 'Болезнь, жалоба или приём препарата';

  @override
  String get homeMore => 'Ещё';

  @override
  String get homeProfileMenu => 'Меню профиля';

  @override
  String get homeNoNotifications => 'Уведомлений пока нет';

  @override
  String get homeExpand => 'Развернуть карточку';

  @override
  String get homeCollapse => 'Свернуть карточку';

  @override
  String get homeHelp => 'Как пользоваться «Моим экраном»';

  @override
  String get homeGuideConfigure =>
      'Выберите виджеты и показатели для Главной. Для систем можно включить график или сравнение двух сдач.';

  @override
  String get homeGuideExpand =>
      'Разверните карточку системы, чтобы увидеть больше показателей. Нажмите на название, чтобы открыть подробности.';

  @override
  String get homeGuideOrder =>
      'Откройте «Порядок», чтобы переставить карточки.';

  @override
  String get homeGuideEmpty =>
      'После первой записи на «Моём экране» можно выбрать нужные виджеты.';

  @override
  String get homeEmailImport => 'Отправить по почте';

  @override
  String get homeEmailImportHint => 'Перешлите письмо из лаборатории';

  @override
  String get profilePartiallyFilled => 'Частично';

  @override
  String get profileNotFilled => 'Не заполнено';

  @override
  String get resultQuestion => 'Вопрос к врачу';

  @override
  String get resultQuestionSaved => 'В вопросах к врачу';

  @override
  String get directoryDoctorQuestions => 'Мои вопросы к специалисту';

  @override
  String get uploadNeedsReview => 'Нужна проверка';

  @override
  String get homeConfigureFromSettings => 'Настроить Главную';

  @override
  String get introductionExampleBody =>
      'После второй сдачи можно сравнить результаты. На примере видно, как устроены таблица и графики.';

  @override
  String get introductionDiaryBody =>
      'Записывайте сахар, давление и сон. Повторные измерения видны на графиках в виджете дневника.';

  @override
  String get introductionEventBody =>
      'Добавьте болезнь, жалобу или курс препарата, чтобы видеть, что происходило между сдачами.';

  @override
  String get captureDictationConsent =>
      'Браузер запросит микрофон и может отправить звук своему сервису распознавания. Полученный текст появится в поле, где его можно проверить и исправить.';

  @override
  String get captureDictationActive => 'Идёт диктовка средствами браузера.';

  @override
  String get captureDictationStop => 'Остановить диктовку';

  @override
  String get captureDictationFailed =>
      'Диктовка недоступна. Проверьте разрешение на микрофон или введите текст.';

  @override
  String get directoryOtherDoctors => 'Другие специалисты рядом';

  @override
  String get directoryAllDoctorsNearby => 'Все специалисты рядом';

  @override
  String directoryDoctorResults(int count) {
    return 'Специалисты рядом: $count';
  }

  @override
  String get directoryExampleDoctorNote =>
      'Демо: специалисты и цены условные. Запись проходит на сайте клиники.';

  @override
  String get exampleContactsSignedIn =>
      'Демо-вход выполнен. Данные хранятся на этом устройстве.';

  @override
  String get exampleContactsSaveError =>
      'Не удалось сохранить контакты примера.';

  @override
  String get exampleNotificationsLocal => 'В демо уведомления не отправляются.';

  @override
  String get directoryInitialAppointment => 'первичный приём';

  @override
  String get directoryResearchReference => 'Справка об исследованиях →';

  @override
  String get directoryBalanced => 'Оптимально';

  @override
  String get directoryCheapest => 'Дешевле всего';

  @override
  String get demoLabDefaultAddress => 'Санкт-Петербург, ул. Марата';

  @override
  String get demoLabLocationTitle => 'Где вы находитесь?';

  @override
  String get demoLabLocationNote =>
      'Этот адрес используется в примере. Расстояния и время в пути условные.';

  @override
  String get demoLabAddressField => 'Город, улица';

  @override
  String get demoLabSearch => 'Найти анализ, например ферритин';

  @override
  String get demoLabUseSamplePosition => 'Использовать демо-геопозицию';

  @override
  String get demoLabSamplePosition => 'Санкт-Петербург, демо-геопозиция';

  @override
  String get demoLabApplyAddress => 'Готово';

  @override
  String get demoLabAddressSaveFailed =>
      'Не удалось сохранить адрес примера. Повторите попытку.';

  @override
  String get demoLabAroundClock => 'круглосуточно';

  @override
  String get demoLabSameDay => 'в день сдачи';

  @override
  String get demoLabOneDay => '1 день';

  @override
  String get demoLabOneToTwoDays => '1–2 дня';

  @override
  String get demoLabTwoDays => '2 дня';

  @override
  String demoLabResultTime(String time) {
    return 'результат $time';
  }

  @override
  String demoLabPriceBreakdown(String tests, String draw) {
    return 'анализы $tests ₽ + взятие крови $draw ₽';
  }

  @override
  String demoLabDistance(String distance) {
    return '$distance км';
  }

  @override
  String demoLabTravelTime(int minutes) {
    return '~$minutes мин в пути';
  }

  @override
  String get demoOtherLabs => 'Другие лаборатории рядом';

  @override
  String get demoLabOffersNote =>
      'В примере лаборатории, цены, часы работы и сроки условные. В рабочем каталоге сведения и запись можно уточнить у лаборатории.';

  @override
  String get directorySoonest => 'Быстрее всего';

  @override
  String directoryAppointment(String slot) {
    return 'Ближайшая запись: $slot';
  }

  @override
  String get directoryCheckWebsite => 'уточнить на сайте';

  @override
  String get directoryBookWebsite => 'Записаться на сайте';

  @override
  String directoryDemoBooking(String clinic) {
    return 'В примере показана запись на сайте «$clinic». Клиника, цены и время приёма демонстрационные.';
  }

  @override
  String get homeTwoVisitsShort => '2 сдачи';

  @override
  String get homeOnScreen => 'На экране';

  @override
  String get homeAboveRange => 'Выше референса';

  @override
  String get homeAllWithinReference => 'В пределах референса';

  @override
  String get homeWithinReference => 'в референсе';

  @override
  String homeOutsideReference(int count) {
    return '$count вне референса';
  }

  @override
  String get homeReferenceMissing => 'нет референса';

  @override
  String get homeHasResults => 'Есть результаты';

  @override
  String get homeBelowRange => 'Ниже референса';

  @override
  String get homeGuideSpecialWidget =>
      'Отметьте дневник, события или историю, чтобы добавить их на Главную.';

  @override
  String get homeGuidePickMetric =>
      'Найдите показатель по названию и отметьте его.';

  @override
  String get homeGuideFormat =>
      'Попробуйте включить график или сравнение двух последних сдач.';

  @override
  String get homeGuideVisibility =>
      'Отметка «На экране» добавляет карточку системы на Главную.';

  @override
  String get homeGuideSave =>
      'Нажмите «Готово», чтобы сохранить выбранные виджеты.';

  @override
  String get homeAllSystemIndicators => 'Все показатели системы';

  @override
  String get homeGuideOpenMetrics =>
      'Откройте вкладку «Показатели», чтобы найти нужный анализ.';

  @override
  String get homeGuideMove =>
      'Переместите карточку стрелкой или перетащите её. Порядок сохраняется сразу.';

  @override
  String get homeSystolic => 'Верхнее';

  @override
  String get homeDiastolic => 'Нижнее';

  @override
  String get historyDynamics => 'Динамика анализов';

  @override
  String get historyNoVisits => 'Здесь будут результаты подтверждённых сдач.';

  @override
  String get historyNoVisitsInPeriod =>
      'За выбранный период сдач нет. Выберите другой диапазон.';

  @override
  String get historyShareReport => 'Поделиться анализами';

  @override
  String get historyFilterClose => 'Закрыть фильтры по датам';

  @override
  String get historyFilters => 'Фильтры';

  @override
  String get historyFilterTitle => 'Фильтры истории';

  @override
  String get historyFilterApply => 'Применить';

  @override
  String get historyBetweenVisits => 'События между сдачами';

  @override
  String get supportMeasurement => 'Новый тип измерения';

  @override
  String get supportSuggestMeasurement => 'Предложить тип измерения';

  @override
  String get supportDeleteData => 'Удалить все мои данные';

  @override
  String get supportDeleteBody =>
      'Подготовьте обращение в поддержку и укажите почту для ответа.';

  @override
  String get supportDeleteTemplate =>
      'Прошу удалить все мои данные и сообщить мне о результате.';

  @override
  String get supportLocalDraft =>
      'Форма сохраняет черновик на этом устройстве.';

  @override
  String get supportSaveDraft => 'Сохранить черновик';

  @override
  String get supportDraftSaved => 'Черновик сохранён на этом устройстве.';

  @override
  String get supportDraftError =>
      'Не удалось сохранить черновик. Скопируйте сообщение и попробуйте снова.';

  @override
  String get supportDraftLoadError =>
      'Не удалось открыть сохранённый черновик.';

  @override
  String get supportReplyEmail => 'Почта для ответа';

  @override
  String get supportCheckEmail => 'Проверьте адрес почты.';

  @override
  String get shareSendLink => 'Отправить ссылку';

  @override
  String get shareSend => 'Отправить';

  @override
  String get sharePageTitle => 'Поделиться';

  @override
  String get shareOpenExample => 'Открыть пример отчёта';

  @override
  String get shareOpenFailed => 'Не удалось открыть пример. Скопируйте ссылку.';

  @override
  String get sharePublicSampleNote =>
      'Ссылка открывает отчёт с синтетическими данными.';

  @override
  String get accountLogoutTitle => 'Выйти из аккаунта?';

  @override
  String get accountLogoutBody =>
      'Чтобы снова пользоваться облачными функциями на этом устройстве, войдите в аккаунт.';

  @override
  String get demoLogin => 'Демо-вход';

  @override
  String get demoLoginExplanation =>
      'Укажите тестовый номер или почту. Сообщения не отправляются.';

  @override
  String get demoLoginByPhone => 'По телефону';

  @override
  String get demoLoginByEmail => 'По почте';

  @override
  String get demoLoginGetCode => 'Получить код';

  @override
  String get demoLoginCodeHint => 'Тестовый код — 123456.';

  @override
  String get demoLoginWrongCode => 'Проверьте код и введите его ещё раз.';

  @override
  String get demoLoginBadPhone => 'Проверьте номер телефона.';

  @override
  String get demoLoginEditContact => 'Изменить контакт';

  @override
  String get demoLoginResendCode => 'Получить код снова';

  @override
  String get demoLoginSignedIn => 'Демо-вход выполнен';

  @override
  String get demoLoginSharedPrompt =>
      'Войдите, чтобы посмотреть пример полученного доступа.';

  @override
  String get labVisitSource => 'Лаборатория или клиника';

  @override
  String get labVisitAddIndicator => 'Добавить показатель';

  @override
  String get labVisitRemoveIndicator => 'Убрать показатель';

  @override
  String get labVisitReferenceType => 'Референс из бланка';

  @override
  String get labVisitReferenceBoth => 'От и до';

  @override
  String get labVisitReferenceLower => 'Только от';

  @override
  String get labVisitReferenceUpper => 'Только до';

  @override
  String get labVisitReferenceText => 'Текст или нет данных';

  @override
  String get labVisitLower => 'От';

  @override
  String get labVisitUpper => 'До';

  @override
  String get labVisitReferenceOrder =>
      'Верхняя граница должна быть не ниже нижней.';

  @override
  String get labVisitConfirmTitle => 'Подтвердите данные';

  @override
  String get labVisitConfirmBody =>
      'Перед сохранением сверьте значения, единицы и референсы с бланком.';

  @override
  String get labVisitConfirmSave => 'Подтвердить и сохранить';

  @override
  String get labVisitDeleteTitle => 'Удалить эту сдачу?';

  @override
  String get labVisitDeleteBody =>
      'Все показатели этой сдачи исчезнут из истории и графиков.';

  @override
  String get labVisitSaved => 'Сдача сохранена';

  @override
  String get diaryTrends => 'Динамика измерений';

  @override
  String get homeEmailCopied =>
      'Демонстрационный адрес скопирован. Вставьте его в поле «Кому» при пересылке тестового письма.';

  @override
  String get demoLoginCode => 'Тестовый код';

  @override
  String get originalsPreview => 'Открыть бланк';

  @override
  String get originalsRemoveTitle => 'Удалить этот бланк?';

  @override
  String get originalsRemoveInUse =>
      'У бланка есть история обработки или облачная копия.';

  @override
  String get originalsRemoved => 'Бланк удалён';

  @override
  String get demoLogout => 'Выйти';

  @override
  String get labVisitTime => 'Время (необязательно)';

  @override
  String get labVisitTimeInvalid => 'Введите время в формате ЧЧ:ММ.';

  @override
  String get labVisitEmpty => 'Здесь появятся ваши загруженные бланки.';

  @override
  String get labVisitManage => 'Управление записями';

  @override
  String get labVisitInputMethod => 'Как загружен';

  @override
  String get labVisitFromManual => 'Внесено вручную';

  @override
  String get labVisitFromFile => 'Из бланка';

  @override
  String get labVisitEntryTitle => 'Внести анализ вручную';

  @override
  String get labVisitSourceLabel => 'Источник';

  @override
  String get labVisitDate => 'Дата сдачи';

  @override
  String get labVisitIndicators => 'Показатели';

  @override
  String get labVisitIndicator => 'Показатель';

  @override
  String get labVisitAdvanced => 'Дополнительные сведения';

  @override
  String get labVisitSave => 'Сохранить';

  @override
  String get labVisitFromExample =>
      'Введённые результаты сохранятся на устройстве в вашей истории анализов.';

  @override
  String get labVisitDefaultProfile => 'Мой профиль';

  @override
  String get labVisitManualHint => 'Перепишите значения из бланка';

  @override
  String get labVisitValue => 'Значение';

  @override
  String get labVisitUnit => 'Единица измерения';

  @override
  String get labVisitIndicatorHint => 'Начните вводить название';

  @override
  String get labVisitUnitHint => 'Например, ммоль/л';
}
