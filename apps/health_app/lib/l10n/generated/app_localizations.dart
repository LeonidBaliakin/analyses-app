// Flutter 3.50 gen_l10n still emits deprecated compatibility delegates.
// Keep this exception limited to SDK-generated localization code.
// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Orange of Health'**
  String get appTitle;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @summaryIntro.
  ///
  /// In en, this message translates to:
  /// **'Your results and health history in one place.'**
  String get summaryIntro;

  /// No description provided for @summaryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your health history starts here'**
  String get summaryEmptyTitle;

  /// No description provided for @summaryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No results have been saved yet. Changes in your results and the context of each test will appear here.'**
  String get summaryEmptyMessage;

  /// No description provided for @openResults.
  ///
  /// In en, this message translates to:
  /// **'View results'**
  String get openResults;

  /// No description provided for @resultsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No results yet'**
  String get resultsEmptyTitle;

  /// No description provided for @resultsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your results and trends will appear here. Adding and saving results will be available in a future update.'**
  String get resultsEmptyMessage;

  /// No description provided for @documentsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get documentsEmptyTitle;

  /// No description provided for @documentsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Original lab reports and discharge summaries will appear here. Document import is not available yet.'**
  String get documentsEmptyMessage;

  /// No description provided for @profileEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile is empty'**
  String get profileEmptyTitle;

  /// No description provided for @profileEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'A health profile will bring together one person’s results, events, medications and home measurements. Editing will be available in a future update.'**
  String get profileEmptyMessage;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Language and appearance'**
  String get appearance;

  /// No description provided for @preferencesDescription.
  ///
  /// In en, this message translates to:
  /// **'These preferences are saved on this device and work offline.'**
  String get preferencesDescription;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Interface language'**
  String get language;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get systemLanguage;

  /// No description provided for @russian.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get russian;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemTheme;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;

  /// No description provided for @savingPreferences.
  ///
  /// In en, this message translates to:
  /// **'Saving preferences'**
  String get savingPreferences;

  /// No description provided for @preferencesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load preferences. Device defaults are in use. Please try again.'**
  String get preferencesLoadError;

  /// No description provided for @preferencesSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save your choice. Please select the value again.'**
  String get preferencesSaveError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @returnToSummary.
  ///
  /// In en, this message translates to:
  /// **'Go to summary'**
  String get returnToSummary;

  /// No description provided for @demoTitle.
  ///
  /// In en, this message translates to:
  /// **'You are viewing demo data.'**
  String get demoTitle;

  /// No description provided for @demoIntro.
  ///
  /// In en, this message translates to:
  /// **'Sign in to upload your results and save changes.'**
  String get demoIntro;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @previewOnly.
  ///
  /// In en, this message translates to:
  /// **'This feature is not available yet.'**
  String get previewOnly;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @patientOffice.
  ///
  /// In en, this message translates to:
  /// **'Patient account'**
  String get patientOffice;

  /// No description provided for @addAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Add results'**
  String get addAnalysis;

  /// No description provided for @labsNav.
  ///
  /// In en, this message translates to:
  /// **'Find a lab'**
  String get labsNav;

  /// No description provided for @doctorsNav.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get doctorsNav;

  /// No description provided for @showDoctor.
  ///
  /// In en, this message translates to:
  /// **'Show a doctor'**
  String get showDoctor;

  /// No description provided for @latestVisit.
  ///
  /// In en, this message translates to:
  /// **'Latest tests'**
  String get latestVisit;

  /// No description provided for @visitCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare with {date}'**
  String visitCompare(String date);

  /// No description provided for @inRange.
  ///
  /// In en, this message translates to:
  /// **'In range'**
  String get inRange;

  /// No description provided for @outOfRange.
  ///
  /// In en, this message translates to:
  /// **'Out of range'**
  String get outOfRange;

  /// No description provided for @notRecently.
  ///
  /// In en, this message translates to:
  /// **'Not tested recently'**
  String get notRecently;

  /// No description provided for @allResults.
  ///
  /// In en, this message translates to:
  /// **'All results'**
  String get allResults;

  /// No description provided for @visitEvents.
  ///
  /// In en, this message translates to:
  /// **'Events around testing'**
  String get visitEvents;

  /// No description provided for @eventCount.
  ///
  /// In en, this message translates to:
  /// **'{count} events'**
  String eventCount(int count);

  /// No description provided for @moreEvents.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreEvents;

  /// No description provided for @moreShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get moreShare;

  /// No description provided for @moreEventEntries.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get moreEventEntries;

  /// No description provided for @labVisitRussianDateHint.
  ///
  /// In en, this message translates to:
  /// **'DD.MM.YYYY'**
  String get labVisitRussianDateHint;

  /// No description provided for @homeOwnData.
  ///
  /// In en, this message translates to:
  /// **'Back to my data'**
  String get homeOwnData;

  /// No description provided for @homeVisitCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} visit} other{{count} visits}}'**
  String homeVisitCount(int count);

  /// No description provided for @addEvent.
  ///
  /// In en, this message translates to:
  /// **'Add an event'**
  String get addEvent;

  /// No description provided for @measurementDiary.
  ///
  /// In en, this message translates to:
  /// **'Measurement diary'**
  String get measurementDiary;

  /// No description provided for @systemsHeading.
  ///
  /// In en, this message translates to:
  /// **'Results by body system'**
  String get systemsHeading;

  /// No description provided for @systemSearch.
  ///
  /// In en, this message translates to:
  /// **'Find a result or body system'**
  String get systemSearch;

  /// No description provided for @shownSystems.
  ///
  /// In en, this message translates to:
  /// **'Showing {count} of {total} systems'**
  String shownSystems(int count, int total);

  /// No description provided for @chooseSystems.
  ///
  /// In en, this message translates to:
  /// **'Choose systems'**
  String get chooseSystems;

  /// No description provided for @showHints.
  ///
  /// In en, this message translates to:
  /// **'View tips'**
  String get showHints;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No results found. Check the spelling or search by body system.'**
  String get noMatches;

  /// No description provided for @sectionBlood.
  ///
  /// In en, this message translates to:
  /// **'Blood'**
  String get sectionBlood;

  /// No description provided for @sectionMetabolism.
  ///
  /// In en, this message translates to:
  /// **'Metabolism'**
  String get sectionMetabolism;

  /// No description provided for @sectionOrgans.
  ///
  /// In en, this message translates to:
  /// **'Organs'**
  String get sectionOrgans;

  /// No description provided for @sectionImmunity.
  ///
  /// In en, this message translates to:
  /// **'Immunity and infections'**
  String get sectionImmunity;

  /// No description provided for @systemCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbohydrate metabolism'**
  String get systemCarbs;

  /// No description provided for @systemBlood.
  ///
  /// In en, this message translates to:
  /// **'Complete blood count'**
  String get systemBlood;

  /// No description provided for @systemLipids.
  ///
  /// In en, this message translates to:
  /// **'Lipid profile'**
  String get systemLipids;

  /// No description provided for @systemVitamins.
  ///
  /// In en, this message translates to:
  /// **'Vitamins'**
  String get systemVitamins;

  /// No description provided for @systemIron.
  ///
  /// In en, this message translates to:
  /// **'Iron metabolism'**
  String get systemIron;

  /// No description provided for @systemElectro.
  ///
  /// In en, this message translates to:
  /// **'Electrolytes and minerals'**
  String get systemElectro;

  /// No description provided for @systemAllergy.
  ///
  /// In en, this message translates to:
  /// **'Allergy profile'**
  String get systemAllergy;

  /// No description provided for @systemHormones.
  ///
  /// In en, this message translates to:
  /// **'Hormones'**
  String get systemHormones;

  /// No description provided for @systemLiver.
  ///
  /// In en, this message translates to:
  /// **'Liver and protein metabolism'**
  String get systemLiver;

  /// No description provided for @systemKidney.
  ///
  /// In en, this message translates to:
  /// **'Kidneys and purine metabolism'**
  String get systemKidney;

  /// No description provided for @systemGut.
  ///
  /// In en, this message translates to:
  /// **'Digestive system and infections'**
  String get systemGut;

  /// No description provided for @systemTumor.
  ///
  /// In en, this message translates to:
  /// **'Tumor markers'**
  String get systemTumor;

  /// No description provided for @systemCoag.
  ///
  /// In en, this message translates to:
  /// **'Coagulation tests'**
  String get systemCoag;

  /// No description provided for @systemInflammation.
  ///
  /// In en, this message translates to:
  /// **'Inflammation'**
  String get systemInflammation;

  /// No description provided for @systemInfections.
  ///
  /// In en, this message translates to:
  /// **'Infections'**
  String get systemInfections;

  /// No description provided for @systemUrine.
  ///
  /// In en, this message translates to:
  /// **'Urinalysis'**
  String get systemUrine;

  /// No description provided for @subCarbs.
  ///
  /// In en, this message translates to:
  /// **'Glucose, HbA1c, insulin'**
  String get subCarbs;

  /// No description provided for @subBlood.
  ///
  /// In en, this message translates to:
  /// **'Red cells, white cells, platelets'**
  String get subBlood;

  /// No description provided for @subLipids.
  ///
  /// In en, this message translates to:
  /// **'Cholesterol fractions, triglycerides'**
  String get subLipids;

  /// No description provided for @subVitamins.
  ///
  /// In en, this message translates to:
  /// **'D, B12, folic acid'**
  String get subVitamins;

  /// No description provided for @subIron.
  ///
  /// In en, this message translates to:
  /// **'Serum iron, ferritin'**
  String get subIron;

  /// No description provided for @subElectro.
  ///
  /// In en, this message translates to:
  /// **'Potassium, sodium, chloride, magnesium'**
  String get subElectro;

  /// No description provided for @subAllergy.
  ///
  /// In en, this message translates to:
  /// **'Total and specific IgE, IgG'**
  String get subAllergy;

  /// No description provided for @subHormones.
  ///
  /// In en, this message translates to:
  /// **'Thyroid hormones, testosterone'**
  String get subHormones;

  /// No description provided for @subLiver.
  ///
  /// In en, this message translates to:
  /// **'Liver enzymes, bilirubin, protein'**
  String get subLiver;

  /// No description provided for @subKidney.
  ///
  /// In en, this message translates to:
  /// **'Creatinine, urea, uric acid'**
  String get subKidney;

  /// No description provided for @subGut.
  ///
  /// In en, this message translates to:
  /// **'Helicobacter pylori'**
  String get subGut;

  /// No description provided for @subTumor.
  ///
  /// In en, this message translates to:
  /// **'PSA, CEA, CA 19-9 and others'**
  String get subTumor;

  /// No description provided for @subCoag.
  ///
  /// In en, this message translates to:
  /// **'INR, aPTT, fibrinogen, D-dimer'**
  String get subCoag;

  /// No description provided for @subInflammation.
  ///
  /// In en, this message translates to:
  /// **'CRP, ESR, rheumatology tests'**
  String get subInflammation;

  /// No description provided for @subInfections.
  ///
  /// In en, this message translates to:
  /// **'HIV, syphilis, hepatitis B and C'**
  String get subInfections;

  /// No description provided for @subUrine.
  ///
  /// In en, this message translates to:
  /// **'Specific gravity, protein, white cells'**
  String get subUrine;

  /// No description provided for @withData.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} with data'**
  String withData(int count, int total);

  /// No description provided for @resultCount.
  ///
  /// In en, this message translates to:
  /// **'{count} results'**
  String resultCount(int count);

  /// No description provided for @abnormalCount.
  ///
  /// In en, this message translates to:
  /// **'{count} out of range'**
  String abnormalCount(int count);

  /// No description provided for @allNormal.
  ///
  /// In en, this message translates to:
  /// **'all in range'**
  String get allNormal;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'no data'**
  String get noData;

  /// No description provided for @notUploaded.
  ///
  /// In en, this message translates to:
  /// **'not uploaded yet'**
  String get notUploaded;

  /// No description provided for @noSystemData.
  ///
  /// In en, this message translates to:
  /// **'The uploaded reports contain no results for this system.'**
  String get noSystemData;

  /// No description provided for @fullHistory.
  ///
  /// In en, this message translates to:
  /// **'Complete result history'**
  String get fullHistory;

  /// No description provided for @historySub.
  ///
  /// In en, this message translates to:
  /// **'9 visits · 59 results'**
  String get historySub;

  /// No description provided for @openTable.
  ///
  /// In en, this message translates to:
  /// **'Open table'**
  String get openTable;

  /// No description provided for @sourceDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'The service displays values, units and laboratory reference ranges from reports. It does not diagnose or recommend treatment. Your doctor interprets the results.'**
  String get sourceDisclaimer;

  /// No description provided for @indicator.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get indicator;

  /// No description provided for @latestValue.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get latestValue;

  /// No description provided for @labReference.
  ///
  /// In en, this message translates to:
  /// **'Lab reference'**
  String get labReference;

  /// No description provided for @previousValue.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousValue;

  /// No description provided for @aboveRange.
  ///
  /// In en, this message translates to:
  /// **'above range'**
  String get aboveRange;

  /// No description provided for @belowRange.
  ///
  /// In en, this message translates to:
  /// **'below range'**
  String get belowRange;

  /// No description provided for @resultHistory.
  ///
  /// In en, this message translates to:
  /// **'Result history'**
  String get resultHistory;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @valueLabel.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get valueLabel;

  /// No description provided for @originalName.
  ///
  /// In en, this message translates to:
  /// **'Original report name'**
  String get originalName;

  /// No description provided for @uploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload test reports'**
  String get uploadTitle;

  /// No description provided for @uploadIntro.
  ///
  /// In en, this message translates to:
  /// **'Add a report from any laboratory. Review extracted results before saving. The original document stays with the results.'**
  String get uploadIntro;

  /// No description provided for @uploadDrop.
  ///
  /// In en, this message translates to:
  /// **'A photo, a screenshot from your lab app, or a PDF from email.'**
  String get uploadDrop;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @fromGallery.
  ///
  /// In en, this message translates to:
  /// **'From gallery'**
  String get fromGallery;

  /// No description provided for @filePdf.
  ///
  /// In en, this message translates to:
  /// **'File or PDF'**
  String get filePdf;

  /// No description provided for @uploadPermission.
  ///
  /// In en, this message translates to:
  /// **'The app will ask for access to your camera, gallery or files when import is available.'**
  String get uploadPermission;

  /// No description provided for @photoScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Photo or screenshot'**
  String get photoScreenshot;

  /// No description provided for @photoAdvice.
  ///
  /// In en, this message translates to:
  /// **'Capture the full report, including its date and reference ranges.'**
  String get photoAdvice;

  /// No description provided for @pdfAdvice.
  ///
  /// In en, this message translates to:
  /// **'A file from your laboratory app or account.'**
  String get pdfAdvice;

  /// No description provided for @forwardMail.
  ///
  /// In en, this message translates to:
  /// **'Forward an email'**
  String get forwardMail;

  /// No description provided for @mailAdvice.
  ///
  /// In en, this message translates to:
  /// **'Forward a laboratory email to'**
  String get mailAdvice;

  /// No description provided for @demoEmail.
  ///
  /// In en, this message translates to:
  /// **'Example address'**
  String get demoEmail;

  /// No description provided for @labLabel.
  ///
  /// In en, this message translates to:
  /// **'Laboratory'**
  String get labLabel;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @fileLabel.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get fileLabel;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get verified;

  /// No description provided for @openReport.
  ///
  /// In en, this message translates to:
  /// **'Open report'**
  String get openReport;

  /// No description provided for @testReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for testing'**
  String get testReason;

  /// No description provided for @profileIntro.
  ///
  /// In en, this message translates to:
  /// **'Information that helps your doctor interpret tests. Medications, weight and illnesses appear alongside results by date. The service does not assess your profile.'**
  String get profileIntro;

  /// No description provided for @profileComplete.
  ///
  /// In en, this message translates to:
  /// **'100% complete'**
  String get profileComplete;

  /// No description provided for @profileCompleteHint.
  ///
  /// In en, this message translates to:
  /// **'All filled in. Update your weight and medications when something changes.'**
  String get profileCompleteHint;

  /// No description provided for @profileComplaints.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get profileComplaints;

  /// No description provided for @profileBase.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get profileBase;

  /// No description provided for @profileMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medications and supplements'**
  String get profileMedicines;

  /// No description provided for @profileWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get profileWeight;

  /// No description provided for @profileIllness.
  ///
  /// In en, this message translates to:
  /// **'Illnesses'**
  String get profileIllness;

  /// No description provided for @profileHospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital stays'**
  String get profileHospital;

  /// No description provided for @profileAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get profileAllergies;

  /// No description provided for @profileHistory.
  ///
  /// In en, this message translates to:
  /// **'Medical history'**
  String get profileHistory;

  /// No description provided for @profileLifestyle.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle'**
  String get profileLifestyle;

  /// No description provided for @profileDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents and imaging'**
  String get profileDocuments;

  /// No description provided for @profileComplaintsSub.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get profileComplaintsSub;

  /// No description provided for @profileBaseSub.
  ///
  /// In en, this message translates to:
  /// **'Sex, age, height'**
  String get profileBaseSub;

  /// No description provided for @profileMedicinesSub.
  ///
  /// In en, this message translates to:
  /// **'What you take'**
  String get profileMedicinesSub;

  /// No description provided for @profileWeightSub.
  ///
  /// In en, this message translates to:
  /// **'Weight history'**
  String get profileWeightSub;

  /// No description provided for @profileIllnessSub.
  ///
  /// In en, this message translates to:
  /// **'Illnesses and dates'**
  String get profileIllnessSub;

  /// No description provided for @profileHospitalSub.
  ///
  /// In en, this message translates to:
  /// **'Hospital and dates'**
  String get profileHospitalSub;

  /// No description provided for @profileAllergiesSub.
  ///
  /// In en, this message translates to:
  /// **'Triggers and reactions'**
  String get profileAllergiesSub;

  /// No description provided for @profileHistorySub.
  ///
  /// In en, this message translates to:
  /// **'Conditions, operations, injuries, family history'**
  String get profileHistorySub;

  /// No description provided for @profileLifestyleSub.
  ///
  /// In en, this message translates to:
  /// **'Activity, sleep, diet, alcohol'**
  String get profileLifestyleSub;

  /// No description provided for @profileDocumentsSub.
  ///
  /// In en, this message translates to:
  /// **'ECG, ultrasound, X-rays, CT, MRI'**
  String get profileDocumentsSub;

  /// No description provided for @filled.
  ///
  /// In en, this message translates to:
  /// **'filled in'**
  String get filled;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'coming soon'**
  String get comingSoon;

  /// No description provided for @addPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Photograph a report'**
  String get addPhotoTitle;

  /// No description provided for @addGalleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo or screenshot from gallery'**
  String get addGalleryTitle;

  /// No description provided for @addFilesHint.
  ///
  /// In en, this message translates to:
  /// **'From email or your laboratory account'**
  String get addFilesHint;

  /// No description provided for @addGalleryHint.
  ///
  /// In en, this message translates to:
  /// **'For example, a screenshot from your lab app'**
  String get addGalleryHint;

  /// No description provided for @addMailTitle.
  ///
  /// In en, this message translates to:
  /// **'Forward a laboratory email'**
  String get addMailTitle;

  /// No description provided for @labsTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a laboratory'**
  String get labsTitle;

  /// No description provided for @locationExample.
  ///
  /// In en, this message translates to:
  /// **'Saint Petersburg, Nevsky Prospekt 28'**
  String get locationExample;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @labSearch.
  ///
  /// In en, this message translates to:
  /// **'Find a test: ferritin, complete blood count…'**
  String get labSearch;

  /// No description provided for @basicSet.
  ///
  /// In en, this message translates to:
  /// **'+ Basic set'**
  String get basicSet;

  /// No description provided for @basicSetHint.
  ///
  /// In en, this message translates to:
  /// **'Blood count, chemistry, urinalysis, glucose, vitamin D'**
  String get basicSetHint;

  /// No description provided for @testList.
  ///
  /// In en, this message translates to:
  /// **'My test list'**
  String get testList;

  /// No description provided for @nearbyLabs.
  ///
  /// In en, this message translates to:
  /// **'Nearby laboratories'**
  String get nearbyLabs;

  /// No description provided for @nearbyDoctors.
  ///
  /// In en, this message translates to:
  /// **'Nearby doctors'**
  String get nearbyDoctors;

  /// No description provided for @selectedSpecialists.
  ///
  /// In en, this message translates to:
  /// **'Selected specialties'**
  String get selectedSpecialists;

  /// No description provided for @specialistSearch.
  ///
  /// In en, this message translates to:
  /// **'Find a specialty: primary care, endocrinology…'**
  String get specialistSearch;

  /// No description provided for @demoDirectory.
  ///
  /// In en, this message translates to:
  /// **'Demo: laboratories, doctors and prices are illustrative. Booking is not connected.'**
  String get demoDirectory;

  /// No description provided for @bookWebsite.
  ///
  /// In en, this message translates to:
  /// **'Book on website'**
  String get bookWebsite;

  /// No description provided for @bestChoice.
  ///
  /// In en, this message translates to:
  /// **'Best option'**
  String get bestChoice;

  /// No description provided for @lowestPrice.
  ///
  /// In en, this message translates to:
  /// **'Lowest price'**
  String get lowestPrice;

  /// No description provided for @nearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get nearest;

  /// No description provided for @whatTests.
  ///
  /// In en, this message translates to:
  /// **'Which results to bring →'**
  String get whatTests;

  /// No description provided for @sharingTitle.
  ///
  /// In en, this message translates to:
  /// **'Share results'**
  String get sharingTitle;

  /// No description provided for @doctorView.
  ///
  /// In en, this message translates to:
  /// **'Open doctor view'**
  String get doctorView;

  /// No description provided for @sharingIntro.
  ///
  /// In en, this message translates to:
  /// **'Send a link or show the QR code to your clinician.'**
  String get sharingIntro;

  /// No description provided for @sharingDemo.
  ///
  /// In en, this message translates to:
  /// **'Demo · example link and QR code.'**
  String get sharingDemo;

  /// No description provided for @accessDuration.
  ///
  /// In en, this message translates to:
  /// **'Access duration'**
  String get accessDuration;

  /// No description provided for @durationHour.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get durationHour;

  /// No description provided for @durationDay.
  ///
  /// In en, this message translates to:
  /// **'24 hours'**
  String get durationDay;

  /// No description provided for @durationWeek.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get durationWeek;

  /// No description provided for @analysisPeriod.
  ///
  /// In en, this message translates to:
  /// **'Result period'**
  String get analysisPeriod;

  /// No description provided for @allHistory.
  ///
  /// In en, this message translates to:
  /// **'All history'**
  String get allHistory;

  /// No description provided for @whatToShow.
  ///
  /// In en, this message translates to:
  /// **'What to show'**
  String get whatToShow;

  /// No description provided for @allSystems.
  ///
  /// In en, this message translates to:
  /// **'All systems'**
  String get allSystems;

  /// No description provided for @selectedSystems.
  ///
  /// In en, this message translates to:
  /// **'Selected systems'**
  String get selectedSystems;

  /// No description provided for @includeEvents.
  ///
  /// In en, this message translates to:
  /// **'Include events and measurements for the selected period'**
  String get includeEvents;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @printPdf.
  ///
  /// In en, this message translates to:
  /// **'Printable PDF'**
  String get printPdf;

  /// No description provided for @shareExample.
  ///
  /// In en, this message translates to:
  /// **'Example QR code'**
  String get shareExample;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @accessToMine.
  ///
  /// In en, this message translates to:
  /// **'People I shared with'**
  String get accessToMine;

  /// No description provided for @sharedWithMe.
  ///
  /// In en, this message translates to:
  /// **'Shared with me'**
  String get sharedWithMe;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @appPermissions.
  ///
  /// In en, this message translates to:
  /// **'App permissions'**
  String get appPermissions;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @supportHint.
  ///
  /// In en, this message translates to:
  /// **'Something not working, or have an idea? Let us know.'**
  String get supportHint;

  /// No description provided for @supportSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get supportSubject;

  /// No description provided for @supportMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get supportMessage;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @appIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get appIntroduction;

  /// No description provided for @restartTour.
  ///
  /// In en, this message translates to:
  /// **'Start the introduction again'**
  String get restartTour;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @demoAccount.
  ///
  /// In en, this message translates to:
  /// **'Example profile. No account is connected.'**
  String get demoAccount;

  /// No description provided for @noSharedAccess.
  ///
  /// In en, this message translates to:
  /// **'Shared access will appear here when accounts are available.'**
  String get noSharedAccess;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get birthDate;

  /// No description provided for @heightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get heightLabel;

  /// No description provided for @localTitle.
  ///
  /// In en, this message translates to:
  /// **'My records'**
  String get localTitle;

  /// No description provided for @localOnly.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device. Cloud sync is not connected yet.'**
  String get localOnly;

  /// No description provided for @localExample.
  ///
  /// In en, this message translates to:
  /// **'View example'**
  String get localExample;

  /// No description provided for @localBack.
  ///
  /// In en, this message translates to:
  /// **'Back to my records'**
  String get localBack;

  /// No description provided for @localEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get localEmpty;

  /// No description provided for @localStart.
  ///
  /// In en, this message translates to:
  /// **'Create a profile, then add a lab result, medication course or home measurement.'**
  String get localStart;

  /// No description provided for @localCreateProfile.
  ///
  /// In en, this message translates to:
  /// **'Create profile'**
  String get localCreateProfile;

  /// No description provided for @localEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get localEditProfile;

  /// No description provided for @localAddResult.
  ///
  /// In en, this message translates to:
  /// **'Add manually'**
  String get localAddResult;

  /// No description provided for @localAddMedication.
  ///
  /// In en, this message translates to:
  /// **'Add course'**
  String get localAddMedication;

  /// No description provided for @localAddMeasurement.
  ///
  /// In en, this message translates to:
  /// **'Add measurement'**
  String get localAddMeasurement;

  /// No description provided for @localResults.
  ///
  /// In en, this message translates to:
  /// **'Lab results'**
  String get localResults;

  /// No description provided for @localMedications.
  ///
  /// In en, this message translates to:
  /// **'Medication courses'**
  String get localMedications;

  /// No description provided for @localMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Home measurements'**
  String get localMeasurements;

  /// No description provided for @localSave.
  ///
  /// In en, this message translates to:
  /// **'Save on device'**
  String get localSave;

  /// No description provided for @localSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved on device'**
  String get localSaved;

  /// No description provided for @localCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get localCancel;

  /// No description provided for @localClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get localClose;

  /// No description provided for @localEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get localEdit;

  /// No description provided for @localDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get localDelete;

  /// No description provided for @localDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this record? Previous revisions will remain in history.'**
  String get localDeleteQuestion;

  /// No description provided for @localDiscard.
  ///
  /// In en, this message translates to:
  /// **'Close without saving?'**
  String get localDiscard;

  /// No description provided for @localDiscardText.
  ///
  /// In en, this message translates to:
  /// **'Your entered changes will not be saved.'**
  String get localDiscardText;

  /// No description provided for @localKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get localKeepEditing;

  /// No description provided for @localLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not open local records. Retry loading. The browser needs persistent storage that safely supports multiple tabs.'**
  String get localLoadError;

  /// No description provided for @localSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Your input is still in the form; you can retry.'**
  String get localSaveError;

  /// No description provided for @localConflict.
  ///
  /// In en, this message translates to:
  /// **'The saved record has changed. Your input remains in this form. Review the saved version, then close this form and refresh the list before editing again.'**
  String get localConflict;

  /// No description provided for @localInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the entered fields.'**
  String get localInvalid;

  /// No description provided for @localRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get localRequired;

  /// No description provided for @localDateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid date as YYYY-MM-DD'**
  String get localDateInvalid;

  /// No description provided for @localDateHint.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get localDateHint;

  /// No description provided for @localOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get localOptional;

  /// No description provided for @localOriginalName.
  ///
  /// In en, this message translates to:
  /// **'Original test name'**
  String get localOriginalName;

  /// No description provided for @localValue.
  ///
  /// In en, this message translates to:
  /// **'Value as recorded'**
  String get localValue;

  /// No description provided for @localValueKind.
  ///
  /// In en, this message translates to:
  /// **'Value type'**
  String get localValueKind;

  /// No description provided for @localNumeric.
  ///
  /// In en, this message translates to:
  /// **'Numeric'**
  String get localNumeric;

  /// No description provided for @localComparison.
  ///
  /// In en, this message translates to:
  /// **'Comparison: <, ≤, >, ≥'**
  String get localComparison;

  /// No description provided for @localQualitative.
  ///
  /// In en, this message translates to:
  /// **'Qualitative answer'**
  String get localQualitative;

  /// No description provided for @localMissing.
  ///
  /// In en, this message translates to:
  /// **'No value'**
  String get localMissing;

  /// No description provided for @localValueHint.
  ///
  /// In en, this message translates to:
  /// **'Decimal separator, precision and comparison operator are preserved.'**
  String get localValueHint;

  /// No description provided for @localValueInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the value and selected value type'**
  String get localValueInvalid;

  /// No description provided for @localUnit.
  ///
  /// In en, this message translates to:
  /// **'Original unit'**
  String get localUnit;

  /// No description provided for @localReference.
  ///
  /// In en, this message translates to:
  /// **'Original reference'**
  String get localReference;

  /// No description provided for @localCategory.
  ///
  /// In en, this message translates to:
  /// **'Display group'**
  String get localCategory;

  /// No description provided for @localMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get localMethod;

  /// No description provided for @localSpecimen.
  ///
  /// In en, this message translates to:
  /// **'Specimen'**
  String get localSpecimen;

  /// No description provided for @localNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get localNotes;

  /// No description provided for @localDosage.
  ///
  /// In en, this message translates to:
  /// **'Dosage'**
  String get localDosage;

  /// No description provided for @localSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get localSchedule;

  /// No description provided for @localPrescribedBy.
  ///
  /// In en, this message translates to:
  /// **'Prescribed by'**
  String get localPrescribedBy;

  /// No description provided for @localStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get localStartDate;

  /// No description provided for @localEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get localEndDate;

  /// No description provided for @localEndInvalid.
  ///
  /// In en, this message translates to:
  /// **'End date is before start date'**
  String get localEndInvalid;

  /// No description provided for @localMeasurementName.
  ///
  /// In en, this message translates to:
  /// **'Measurement name'**
  String get localMeasurementName;

  /// No description provided for @localSource.
  ///
  /// In en, this message translates to:
  /// **'Device or source'**
  String get localSource;

  /// No description provided for @localTime.
  ///
  /// In en, this message translates to:
  /// **'Local time (HH:MM)'**
  String get localTime;

  /// No description provided for @localOffset.
  ///
  /// In en, this message translates to:
  /// **'UTC offset (±HH:MM)'**
  String get localOffset;

  /// No description provided for @localTimeHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank if time is unknown. If entering a time, specify its UTC offset.'**
  String get localTimeHint;

  /// No description provided for @localTimeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check time and UTC offset'**
  String get localTimeInvalid;

  /// No description provided for @localManual.
  ///
  /// In en, this message translates to:
  /// **'Manually entered and confirmed'**
  String get localManual;

  /// No description provided for @localNoInterpretation.
  ///
  /// In en, this message translates to:
  /// **'References are stored as text. Results are not automatically assessed or merged yet.'**
  String get localNoInterpretation;

  /// No description provided for @localHistory.
  ///
  /// In en, this message translates to:
  /// **'Revision history'**
  String get localHistory;

  /// No description provided for @localRevision.
  ///
  /// In en, this message translates to:
  /// **'Revision'**
  String get localRevision;

  /// No description provided for @localDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get localDeleted;

  /// No description provided for @localActive.
  ///
  /// In en, this message translates to:
  /// **'Active on the selected date'**
  String get localActive;

  /// No description provided for @localOnDate.
  ///
  /// In en, this message translates to:
  /// **'On date'**
  String get localOnDate;

  /// No description provided for @localSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name, value or laboratory'**
  String get localSearch;

  /// No description provided for @localRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh records'**
  String get localRefresh;

  /// No description provided for @localHistoryError.
  ///
  /// In en, this message translates to:
  /// **'Could not read history. Try again.'**
  String get localHistoryError;

  /// No description provided for @deviceAccessWelcome.
  ///
  /// In en, this message translates to:
  /// **'Device access'**
  String get deviceAccessWelcome;

  /// No description provided for @deviceAccessIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose what to allow. You can continue without permissions and return when adding a document or choosing a clinic. Camera access is requested when taking a photo.'**
  String get deviceAccessIntro;

  /// No description provided for @fileAccessExplanation.
  ///
  /// In en, this message translates to:
  /// **'Files and photos are accessed through the system picker when you choose a document or photo. The app receives only the selected file.'**
  String get fileAccessExplanation;

  /// No description provided for @chooseAttachment.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get chooseAttachment;

  /// No description provided for @continueToApp.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueToApp;

  /// No description provided for @accessIntroSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save your choice. Try continuing again.'**
  String get accessIntroSaveError;

  /// No description provided for @locationAccessExplanation.
  ///
  /// In en, this message translates to:
  /// **'Location is used to choose nearby clinics. Use your device location or enter a city and address manually.'**
  String get locationAccessExplanation;

  /// No description provided for @locationNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Location not selected'**
  String get locationNotSelected;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useCurrentLocation;

  /// No description provided for @deviceAccessBusy.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your device'**
  String get deviceAccessBusy;

  /// No description provided for @manualLocation.
  ///
  /// In en, this message translates to:
  /// **'Enter location manually'**
  String get manualLocation;

  /// No description provided for @manualLocationHint.
  ///
  /// In en, this message translates to:
  /// **'City, street and building'**
  String get manualLocationHint;

  /// No description provided for @locationRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a city or address'**
  String get locationRequired;

  /// No description provided for @useThisLocation.
  ///
  /// In en, this message translates to:
  /// **'Use this address'**
  String get useThisLocation;

  /// No description provided for @chooseLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose location'**
  String get chooseLocation;

  /// No description provided for @deviceAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'Access was denied. Try again, change the permission in your device settings or choose another method.'**
  String get deviceAccessDenied;

  /// No description provided for @deviceAccessPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission requests are blocked. Change the permission in your device or browser settings. You can enter an address manually.'**
  String get deviceAccessPermanentlyDenied;

  /// No description provided for @deviceAccessRestricted.
  ///
  /// In en, this message translates to:
  /// **'Access is restricted by your device settings. Choose another method.'**
  String get deviceAccessRestricted;

  /// No description provided for @locationServicesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are off or unavailable. Enable them in device settings; use HTTPS in a browser. You can also enter an address manually.'**
  String get locationServicesDisabled;

  /// No description provided for @deviceAccessUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This feature is unavailable on this device. Choose another method; you can enter a location manually.'**
  String get deviceAccessUnsupported;

  /// No description provided for @attachmentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Selection cancelled. No file was added.'**
  String get attachmentCancelled;

  /// No description provided for @locationTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Finding your location timed out. Try again or enter an address manually.'**
  String get locationTimedOut;

  /// No description provided for @deviceAccessFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the action. Try again or choose another method.'**
  String get deviceAccessFailed;

  /// No description provided for @openDeviceSettings.
  ///
  /// In en, this message translates to:
  /// **'Open device settings'**
  String get openDeviceSettings;

  /// No description provided for @selectedAttachments.
  ///
  /// In en, this message translates to:
  /// **'Selected files'**
  String get selectedAttachments;

  /// No description provided for @removeAttachment.
  ///
  /// In en, this message translates to:
  /// **'Remove selected file'**
  String get removeAttachment;

  /// No description provided for @attachmentSessionOnly.
  ///
  /// In en, this message translates to:
  /// **'Files are selected for this app session. Saving to medical history and processing are not connected yet; select the files again after restarting.'**
  String get attachmentSessionOnly;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Taking photos is unavailable on this device. Choose a photo from your library or files.'**
  String get cameraUnavailable;

  /// No description provided for @directoryLocationPreview.
  ///
  /// In en, this message translates to:
  /// **'Your selected location does not yet change the demo addresses and distances.'**
  String get directoryLocationPreview;

  /// No description provided for @introductionStep.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String introductionStep(int current, int total);

  /// No description provided for @introductionProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with your profile'**
  String get introductionProfileTitle;

  /// No description provided for @introductionProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your date of birth and height. You can add other details later.'**
  String get introductionProfileBody;

  /// No description provided for @introductionReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a test'**
  String get introductionReportsTitle;

  /// No description provided for @introductionReportsBody.
  ///
  /// In en, this message translates to:
  /// **'Upload a photo, screenshot or PDF. Check the values against the report before saving.'**
  String get introductionReportsBody;

  /// No description provided for @introductionSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare results'**
  String get introductionSummaryTitle;

  /// No description provided for @introductionSummaryBody.
  ///
  /// In en, this message translates to:
  /// **'The summary shows your latest visit. Open history to compare tests by date.'**
  String get introductionSummaryBody;

  /// No description provided for @introductionLabsTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a laboratory'**
  String get introductionLabsTitle;

  /// No description provided for @introductionLabsBody.
  ///
  /// In en, this message translates to:
  /// **'Build a test list and compare laboratories by price and distance.'**
  String get introductionLabsBody;

  /// No description provided for @introductionDoctorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a specialist'**
  String get introductionDoctorsTitle;

  /// No description provided for @introductionDoctorsBody.
  ///
  /// In en, this message translates to:
  /// **'See which tests to bring to your appointment. Open the clinic website from the card to book.'**
  String get introductionDoctorsBody;

  /// No description provided for @introductionAppointmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Share your results'**
  String get introductionAppointmentTitle;

  /// No description provided for @introductionAppointmentBody.
  ///
  /// In en, this message translates to:
  /// **'Show the QR code or send a link at your appointment. Set the access duration here.'**
  String get introductionAppointmentBody;

  /// No description provided for @introductionNotice.
  ///
  /// In en, this message translates to:
  /// **'This introduction shows sections without changing your records. Actions unavailable in this version are labelled in the interface.'**
  String get introductionNotice;

  /// No description provided for @introductionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get introductionSkip;

  /// No description provided for @introductionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get introductionBack;

  /// No description provided for @introductionNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get introductionNext;

  /// No description provided for @introductionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get introductionDone;

  /// No description provided for @introductionSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save completion. Tap Skip or Done again to retry.'**
  String get introductionSaveError;

  /// No description provided for @addManually.
  ///
  /// In en, this message translates to:
  /// **'Add manually'**
  String get addManually;

  /// No description provided for @terminologyTitle.
  ///
  /// In en, this message translates to:
  /// **'Indicator dictionary'**
  String get terminologyTitle;

  /// No description provided for @terminologyHint.
  ///
  /// In en, this message translates to:
  /// **'Link this result to an indicator and unit. Your original text is kept. Linking is optional.'**
  String get terminologyHint;

  /// No description provided for @terminologyUnknown.
  ///
  /// In en, this message translates to:
  /// **'No exact match. Choose a concept or save without linking.'**
  String get terminologyUnknown;

  /// No description provided for @terminologyAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'Several concepts match. Check the specimen and choose, or leave unlinked.'**
  String get terminologyAmbiguous;

  /// No description provided for @terminologySuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggested: {name}. Select explicitly to link.'**
  String terminologySuggestion(String name);

  /// No description provided for @terminologyChanged.
  ///
  /// In en, this message translates to:
  /// **'Source details changed. Choose the concept again if needed.'**
  String get terminologyChanged;

  /// No description provided for @terminologyIndicator.
  ///
  /// In en, this message translates to:
  /// **'Dictionary indicator'**
  String get terminologyIndicator;

  /// No description provided for @terminologyUnit.
  ///
  /// In en, this message translates to:
  /// **'Dictionary unit'**
  String get terminologyUnit;

  /// No description provided for @terminologyUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Leave unlinked'**
  String get terminologyUnlinked;

  /// No description provided for @terminologySelected.
  ///
  /// In en, this message translates to:
  /// **'Your selection will be saved with this result. Values and reference ranges are kept as entered.'**
  String get terminologySelected;

  /// No description provided for @originalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Original documents'**
  String get originalsTitle;

  /// No description provided for @originalsConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect storage'**
  String get originalsConnect;

  /// No description provided for @originalsDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect storage'**
  String get originalsDisconnect;

  /// No description provided for @originalsConnectionHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the Documents server address and access token. The token is kept only for this app session. Uploads start only when you choose them.'**
  String get originalsConnectionHint;

  /// No description provided for @originalsEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get originalsEndpoint;

  /// No description provided for @originalsToken.
  ///
  /// In en, this message translates to:
  /// **'Access token'**
  String get originalsToken;

  /// No description provided for @originalsConnectionError.
  ///
  /// In en, this message translates to:
  /// **'Check the address and token. HTTPS is required except for a local development server.'**
  String get originalsConnectionError;

  /// No description provided for @originalsHint.
  ///
  /// In en, this message translates to:
  /// **'Keep the original PDF, PNG or JPEG on this device (up to 20 MiB). Importing does not create medical results or send files to AI. Cloud upload is a separate action.'**
  String get originalsHint;

  /// No description provided for @originalsImport.
  ///
  /// In en, this message translates to:
  /// **'Import file'**
  String get originalsImport;

  /// No description provided for @originalsTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Choose a non-empty file up to 20 MiB.'**
  String get originalsTooLarge;

  /// No description provided for @originalsUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Supported originals: PDF, PNG and JPEG. The file type is checked from its bytes.'**
  String get originalsUnsupported;

  /// No description provided for @originalsIntegrityError.
  ///
  /// In en, this message translates to:
  /// **'Integrity check failed. The original has not been accepted.'**
  String get originalsIntegrityError;

  /// No description provided for @originalsQuota.
  ///
  /// In en, this message translates to:
  /// **'The cloud storage quota is full. The local original is kept.'**
  String get originalsQuota;

  /// No description provided for @originalsAccess.
  ///
  /// In en, this message translates to:
  /// **'Cloud access is unavailable for this profile.'**
  String get originalsAccess;

  /// No description provided for @originalsProfileRequired.
  ///
  /// In en, this message translates to:
  /// **'Create a local medical profile before importing.'**
  String get originalsProfileRequired;

  /// No description provided for @originalsFailed.
  ///
  /// In en, this message translates to:
  /// **'The operation failed. Your saved local originals are kept; try again.'**
  String get originalsFailed;

  /// No description provided for @originalsLocalSaved.
  ///
  /// In en, this message translates to:
  /// **'Original saved on this device.'**
  String get originalsLocalSaved;

  /// No description provided for @originalsCloudSaved.
  ///
  /// In en, this message translates to:
  /// **'Verified original saved in the cloud.'**
  String get originalsCloudSaved;

  /// No description provided for @originalsVerified.
  ///
  /// In en, this message translates to:
  /// **'Downloaded bytes match the original SHA-256.'**
  String get originalsVerified;

  /// No description provided for @originalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No originals saved yet.'**
  String get originalsEmpty;

  /// No description provided for @originalsLocal.
  ///
  /// In en, this message translates to:
  /// **'On this device only'**
  String get originalsLocal;

  /// No description provided for @originalsPending.
  ///
  /// In en, this message translates to:
  /// **'Cloud transfer pending — retry is safe'**
  String get originalsPending;

  /// No description provided for @originalsIntegrity.
  ///
  /// In en, this message translates to:
  /// **'File integrity'**
  String get originalsIntegrity;

  /// No description provided for @originalsExport.
  ///
  /// In en, this message translates to:
  /// **'Save a local copy'**
  String get originalsExport;

  /// No description provided for @originalsUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload to cloud'**
  String get originalsUpload;

  /// No description provided for @originalsDownloadVerify.
  ///
  /// In en, this message translates to:
  /// **'Download and verify'**
  String get originalsDownloadVerify;

  /// No description provided for @originalsOtherConnection.
  ///
  /// In en, this message translates to:
  /// **'Saved through a different connection. Upload again to confirm this storage destination.'**
  String get originalsOtherConnection;

  /// No description provided for @processingTitle.
  ///
  /// In en, this message translates to:
  /// **'Document draft'**
  String get processingTitle;

  /// No description provided for @processingConsent.
  ///
  /// In en, this message translates to:
  /// **'Choose where to process this original. Local mode sends nothing to the server. Server mode uses your own server; no external AI API is enabled. All fields require review before medical records are created.'**
  String get processingConsent;

  /// No description provided for @processingLocal.
  ///
  /// In en, this message translates to:
  /// **'Process locally'**
  String get processingLocal;

  /// No description provided for @processingServer.
  ///
  /// In en, this message translates to:
  /// **'Process on my server'**
  String get processingServer;

  /// No description provided for @processingCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel processing'**
  String get processingCancel;

  /// No description provided for @processingBackground.
  ///
  /// In en, this message translates to:
  /// **'You can leave this screen. The job is kept and can be resumed.'**
  String get processingBackground;

  /// No description provided for @processingDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a complete result date before confirming. An unknown date is never replaced with today.'**
  String get processingDateRequired;

  /// No description provided for @processingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Processing in this mode is unavailable on this device. Review the document manually or choose another mode.'**
  String get processingUnavailable;

  /// No description provided for @processingUploadFirst.
  ///
  /// In en, this message translates to:
  /// **'Upload this original to the connected Documents storage before server processing.'**
  String get processingUploadFirst;

  /// No description provided for @processingAlreadyConfirmed.
  ///
  /// In en, this message translates to:
  /// **'This original already has confirmed records. Edit those records instead of importing it again.'**
  String get processingAlreadyConfirmed;

  /// No description provided for @processingConflict.
  ///
  /// In en, this message translates to:
  /// **'The draft changed elsewhere. Reopen the saved draft before continuing.'**
  String get processingConflict;

  /// No description provided for @processingRuntimeChanged.
  ///
  /// In en, this message translates to:
  /// **'The processing runtime changed. Start a new run to use the new version.'**
  String get processingRuntimeChanged;

  /// No description provided for @processingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No result rows were extracted. Review the OCR text or enter results manually.'**
  String get processingEmpty;

  /// No description provided for @processingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Processing cancelled. Saved originals and drafts are kept.'**
  String get processingCancelled;

  /// No description provided for @processingFailed.
  ///
  /// In en, this message translates to:
  /// **'Processing or saving failed. The original and saved draft are kept. You can retry or review the OCR text.'**
  String get processingFailed;

  /// No description provided for @processingRuns.
  ///
  /// In en, this message translates to:
  /// **'Processing runs'**
  String get processingRuns;

  /// No description provided for @processingQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get processingQueued;

  /// No description provided for @processingOcr.
  ///
  /// In en, this message translates to:
  /// **'Reading document (OCR)'**
  String get processingOcr;

  /// No description provided for @processingLlm.
  ///
  /// In en, this message translates to:
  /// **'Extracting fields (LLM)'**
  String get processingLlm;

  /// No description provided for @processingReview.
  ///
  /// In en, this message translates to:
  /// **'Draft — review and correct'**
  String get processingReview;

  /// No description provided for @processingConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Records confirmed'**
  String get processingConfirmed;

  /// No description provided for @processingReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Check names, values, comparison signs, units, references and dates against the original. Dictionary matches are suggestions until you select them. Excluded rows are not confirmed.'**
  String get processingReviewHint;

  /// No description provided for @processingOcrText.
  ///
  /// In en, this message translates to:
  /// **'Recognized source text'**
  String get processingOcrText;

  /// No description provided for @processingUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown — check the original'**
  String get processingUnknown;

  /// No description provided for @processingUnbacked.
  ///
  /// In en, this message translates to:
  /// **'The AI field differs from the source or combines columns. Check the OCR and fill it in manually.'**
  String get processingUnbacked;

  /// No description provided for @processingSourceValue.
  ///
  /// In en, this message translates to:
  /// **'Extracted source: {value}'**
  String processingSourceValue(String value);

  /// No description provided for @processingSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get processingSaveDraft;

  /// No description provided for @processingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm selected results'**
  String get processingConfirm;

  /// No description provided for @processingOpen.
  ///
  /// In en, this message translates to:
  /// **'Recognize and review'**
  String get processingOpen;

  /// No description provided for @processingImported.
  ///
  /// In en, this message translates to:
  /// **'Confirmed from a document'**
  String get processingImported;

  /// No description provided for @processingManual.
  ///
  /// In en, this message translates to:
  /// **'Review OCR manually'**
  String get processingManual;

  /// No description provided for @processingAddRow.
  ///
  /// In en, this message translates to:
  /// **'Add result'**
  String get processingAddRow;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Period report'**
  String get reportTitle;

  /// No description provided for @reportSummary.
  ///
  /// In en, this message translates to:
  /// **'Period summary'**
  String get reportSummary;

  /// No description provided for @reportFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get reportFrom;

  /// No description provided for @reportTo.
  ///
  /// In en, this message translates to:
  /// **'Through'**
  String get reportTo;

  /// No description provided for @reportInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid period: YYYY-MM-DD'**
  String get reportInvalid;

  /// No description provided for @reportScope.
  ///
  /// In en, this message translates to:
  /// **'Results and measurements use their source dates; courses are included when they overlap the period. The full profile is included. Original files are not included.'**
  String get reportScope;

  /// No description provided for @reportNoInterpretation.
  ///
  /// In en, this message translates to:
  /// **'Original values and references are preserved without conversion.'**
  String get reportNoInterpretation;

  /// No description provided for @reportPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous compatible result in period'**
  String get reportPrevious;

  /// No description provided for @reportExport.
  ///
  /// In en, this message translates to:
  /// **'Save HTML for viewing and printing'**
  String get reportExport;

  /// No description provided for @reportSaved.
  ///
  /// In en, this message translates to:
  /// **'Printable version saved. Open it in a browser and choose Print → Save as PDF.'**
  String get reportSaved;

  /// No description provided for @reportExportError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the report. Try again.'**
  String get reportExportError;

  /// No description provided for @reportOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original document fragment'**
  String get reportOriginal;

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Record synchronization'**
  String get syncTitle;

  /// No description provided for @syncScope.
  ///
  /// In en, this message translates to:
  /// **'Confirmed records and deletions are synchronized. Local saving works offline. Originals and recognition drafts are separate. Connecting enables exchange and retries while the app is open; the token stays in memory.'**
  String get syncScope;

  /// No description provided for @syncConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect and synchronize'**
  String get syncConnect;

  /// No description provided for @syncConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected to record storage'**
  String get syncConnected;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Synchronize / retry'**
  String get syncNow;

  /// No description provided for @syncDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get syncDisconnect;

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting server acknowledgement: {count}'**
  String syncPending(int count);

  /// No description provided for @syncConflictCount.
  ///
  /// In en, this message translates to:
  /// **'Edit conflicts: {count}'**
  String syncConflictCount(int count);

  /// No description provided for @syncLast.
  ///
  /// In en, this message translates to:
  /// **'Last completed exchange: {date}'**
  String syncLast(String date);

  /// No description provided for @syncRetryAt.
  ///
  /// In en, this message translates to:
  /// **'Automatic retry after: {date}'**
  String syncRetryAt(String date);

  /// No description provided for @syncUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'The token is invalid. Reconnect with a valid token.'**
  String get syncUnauthorized;

  /// No description provided for @syncAccess.
  ///
  /// In en, this message translates to:
  /// **'The server denied exchange. Local records are preserved.'**
  String get syncAccess;

  /// No description provided for @syncAccount.
  ///
  /// In en, this message translates to:
  /// **'This local profile is already bound to another record storage or owner.'**
  String get syncAccount;

  /// No description provided for @syncServerChanged.
  ///
  /// In en, this message translates to:
  /// **'The server history changed or was restored from a different copy. The binding needs review; local data is preserved.'**
  String get syncServerChanged;

  /// No description provided for @syncConflictChanged.
  ///
  /// In en, this message translates to:
  /// **'A version changed during selection. Review the refreshed data and try again.'**
  String get syncConflictChanged;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Exchange did not finish. The queue is preserved; you can retry.'**
  String get syncFailed;

  /// No description provided for @syncLocalVersion.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get syncLocalVersion;

  /// No description provided for @syncRemoteVersion.
  ///
  /// In en, this message translates to:
  /// **'On the server'**
  String get syncRemoteVersion;

  /// No description provided for @syncDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get syncDeleted;

  /// No description provided for @syncResolveHint.
  ///
  /// In en, this message translates to:
  /// **'Both versions remain in history. Choosing the local version after a server deletion restores the record when sent.'**
  String get syncResolveHint;

  /// No description provided for @syncKeepLocal.
  ///
  /// In en, this message translates to:
  /// **'Use local version'**
  String get syncKeepLocal;

  /// No description provided for @syncUseServer.
  ///
  /// In en, this message translates to:
  /// **'Use server version'**
  String get syncUseServer;

  /// No description provided for @reportSaveUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Saving a file is unavailable on this device. You can copy the report.'**
  String get reportSaveUnavailable;

  /// No description provided for @reportCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy report'**
  String get reportCopy;

  /// No description provided for @reportCopied.
  ///
  /// In en, this message translates to:
  /// **'Report copied'**
  String get reportCopied;

  /// No description provided for @reportCopyError.
  ///
  /// In en, this message translates to:
  /// **'Could not copy the report.'**
  String get reportCopyError;

  /// No description provided for @accountDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create an account to connect to the cloud. Local records are available without signing in.'**
  String get accountDescription;

  /// No description provided for @accountManage.
  ///
  /// In en, this message translates to:
  /// **'Sign-in and devices'**
  String get accountManage;

  /// No description provided for @accountAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get accountAction;

  /// No description provided for @accountLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountLogin;

  /// No description provided for @accountRegister.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get accountRegister;

  /// No description provided for @accountRecover.
  ///
  /// In en, this message translates to:
  /// **'Recover access'**
  String get accountRecover;

  /// No description provided for @accountSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send email code'**
  String get accountSendCode;

  /// No description provided for @accountCode.
  ///
  /// In en, this message translates to:
  /// **'Email code'**
  String get accountCode;

  /// No description provided for @accountCodeSent.
  ///
  /// In en, this message translates to:
  /// **'If this request applies to this address, an email has been sent. The 8-digit code expires in 15 minutes. Check your spam folder.'**
  String get accountCodeSent;

  /// No description provided for @accountPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get accountPassword;

  /// No description provided for @accountNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get accountNewPassword;

  /// No description provided for @accountPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'15–128 characters. Spaces are allowed.'**
  String get accountPasswordHint;

  /// No description provided for @accountShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get accountShowPassword;

  /// No description provided for @accountHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get accountHidePassword;

  /// No description provided for @accountDeviceName.
  ///
  /// In en, this message translates to:
  /// **'Device name'**
  String get accountDeviceName;

  /// No description provided for @accountThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get accountThisDevice;

  /// No description provided for @accountResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get accountResetPassword;

  /// No description provided for @accountChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change address or request a new code'**
  String get accountChangeEmail;

  /// No description provided for @accountRecovered.
  ///
  /// In en, this message translates to:
  /// **'Password reset. Previous sessions have ended. Sign in with your new password.'**
  String get accountRecovered;

  /// No description provided for @accountSecondDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'On your second device, sign in with the same email and password, then connect synchronization.'**
  String get accountSecondDeviceHint;

  /// No description provided for @accountConnectHint.
  ///
  /// In en, this message translates to:
  /// **'Connecting sends confirmed local records to this account and downloads cloud records. Conflicts require your choice.'**
  String get accountConnectHint;

  /// No description provided for @accountConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect records on this device'**
  String get accountConnect;

  /// No description provided for @accountReconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect synchronization'**
  String get accountReconnect;

  /// No description provided for @accountDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices and sessions'**
  String get accountDevices;

  /// No description provided for @accountRefreshDevices.
  ///
  /// In en, this message translates to:
  /// **'Refresh list'**
  String get accountRefreshDevices;

  /// No description provided for @accountThisSession.
  ///
  /// In en, this message translates to:
  /// **'current session'**
  String get accountThisSession;

  /// No description provided for @accountRevoke.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get accountRevoke;

  /// No description provided for @accountLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign out on this device'**
  String get accountLogout;

  /// No description provided for @accountLogoutAll.
  ///
  /// In en, this message translates to:
  /// **'End all sessions'**
  String get accountLogoutAll;

  /// No description provided for @accountEmailError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get accountEmailError;

  /// No description provided for @accountCodeError.
  ///
  /// In en, this message translates to:
  /// **'The code is invalid, expired or already used. Check all 8 digits or request a new code.'**
  String get accountCodeError;

  /// No description provided for @accountCredentialsError.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get accountCredentialsError;

  /// No description provided for @accountExists.
  ///
  /// In en, this message translates to:
  /// **'This account already exists. Sign in or recover access.'**
  String get accountExists;

  /// No description provided for @accountRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in 15 minutes.'**
  String get accountRateLimited;

  /// No description provided for @accountBindingError.
  ///
  /// In en, this message translates to:
  /// **'Could not connect synchronization. Check its status. If local records are already bound to another account or server, connection is blocked to prevent mixing data.'**
  String get accountBindingError;

  /// No description provided for @accountStorageError.
  ///
  /// In en, this message translates to:
  /// **'Signed in, but the session could not be saved to secure storage. You may need to sign in after restarting.'**
  String get accountStorageError;

  /// No description provided for @accountSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session ended or expired. Sign in again. Local records are preserved.'**
  String get accountSessionExpired;

  /// No description provided for @accountNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Request failed. Check your connection and retry. If the operation already completed, try signing in.'**
  String get accountNetworkError;

  /// No description provided for @accountPushTest.
  ///
  /// In en, this message translates to:
  /// **'Send a test notification'**
  String get accountPushTest;

  /// No description provided for @accountPushAccepted.
  ///
  /// In en, this message translates to:
  /// **'Firebase accepted the test. Waiting for it to reach this device.'**
  String get accountPushAccepted;

  /// No description provided for @accountPushReceived.
  ///
  /// In en, this message translates to:
  /// **'This device received the test notification.'**
  String get accountPushReceived;

  /// No description provided for @accountPushPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications in Android settings and try again.'**
  String get accountPushPermission;

  /// No description provided for @accountPushUncertain.
  ///
  /// In en, this message translates to:
  /// **'Firebase delivery could not be confirmed. Check your notifications before trying again.'**
  String get accountPushUncertain;

  /// No description provided for @accountPushRetry.
  ///
  /// In en, this message translates to:
  /// **'The notification registration expired. Try again in 30 seconds.'**
  String get accountPushRetry;

  /// No description provided for @accountPushRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many test requests. Try again later.'**
  String get accountPushRateLimited;

  /// No description provided for @accountPushUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Android push notifications are unavailable. Check your connection and try again.'**
  String get accountPushUnavailable;

  /// No description provided for @cloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud access and quotas'**
  String get cloudTitle;

  /// No description provided for @cloudRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh access and usage'**
  String get cloudRefresh;

  /// No description provided for @cloudEnabled.
  ///
  /// In en, this message translates to:
  /// **'enabled'**
  String get cloudEnabled;

  /// No description provided for @cloudDisabled.
  ///
  /// In en, this message translates to:
  /// **'disabled'**
  String get cloudDisabled;

  /// No description provided for @cloudSync.
  ///
  /// In en, this message translates to:
  /// **'Synchronization'**
  String get cloudSync;

  /// No description provided for @cloudStorage.
  ///
  /// In en, this message translates to:
  /// **'Cloud originals'**
  String get cloudStorage;

  /// No description provided for @cloudProcessing.
  ///
  /// In en, this message translates to:
  /// **'Server recognition'**
  String get cloudProcessing;

  /// No description provided for @cloudUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not check cloud access and quotas. Try again later. Local data remains available.'**
  String get cloudUnavailable;

  /// No description provided for @cloudLastKnown.
  ///
  /// In en, this message translates to:
  /// **'The last received values below may be out of date.'**
  String get cloudLastKnown;

  /// No description provided for @cloudLocalKept.
  ///
  /// In en, this message translates to:
  /// **'Disabled cloud access or a full quota preserves local records, originals and pending uploads.'**
  String get cloudLocalKept;

  /// No description provided for @cloudSyncDenied.
  ///
  /// In en, this message translates to:
  /// **'Cloud record writes are disabled. Pending changes are kept; existing cloud records can still be downloaded.'**
  String get cloudSyncDenied;

  /// No description provided for @cloudSyncQuota.
  ///
  /// In en, this message translates to:
  /// **'Cloud record limit reached. The local record and pending change are kept.'**
  String get cloudSyncQuota;

  /// No description provided for @cloudProcessingDenied.
  ///
  /// In en, this message translates to:
  /// **'Server recognition is disabled for this account. Available local processing and manual entry remain accessible.'**
  String get cloudProcessingDenied;

  /// No description provided for @cloudProcessingQuota.
  ///
  /// In en, this message translates to:
  /// **'The monthly recognition quota is full. Wait for pending jobs or the next month. The original is kept.'**
  String get cloudProcessingQuota;

  /// No description provided for @cloudRecordUsage.
  ///
  /// In en, this message translates to:
  /// **'Records: {used} of {limit}'**
  String cloudRecordUsage(int used, int limit);

  /// No description provided for @cloudByteUsage.
  ///
  /// In en, this message translates to:
  /// **'Bytes: {used}; reserved: {reserved}; limit: {limit}'**
  String cloudByteUsage(String used, String reserved, String limit);

  /// No description provided for @cloudJobUsage.
  ///
  /// In en, this message translates to:
  /// **'For {period}: {used} of {limit}; queued or running: {reserved}'**
  String cloudJobUsage(int used, int reserved, int limit, String period);

  /// No description provided for @cloudUntil.
  ///
  /// In en, this message translates to:
  /// **'Access valid until {date}'**
  String cloudUntil(String date);

  /// No description provided for @confirmCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Are you here?'**
  String get confirmCurrentLocation;

  /// No description provided for @confirmLocationYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, I am here'**
  String get confirmLocationYes;

  /// No description provided for @enterAnotherLocation.
  ///
  /// In en, this message translates to:
  /// **'No, enter another address'**
  String get enterAnotherLocation;

  /// No description provided for @locationAddressUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not find an address for your GPS location. Check the last address or enter a new one manually.'**
  String get locationAddressUnavailable;

  /// No description provided for @locationSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'This address is available for this session, but could not be saved on this device. Try selecting it again.'**
  String get locationSaveFailed;

  /// No description provided for @searchingAddresses.
  ///
  /// In en, this message translates to:
  /// **'Searching for addresses…'**
  String get searchingAddresses;

  /// No description provided for @addressSuggestionsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Address suggestions are unavailable. You can enter an address manually.'**
  String get addressSuggestionsUnavailable;

  /// No description provided for @addressSuggestionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No addresses found. Refine your search or use the address you entered.'**
  String get addressSuggestionsEmpty;

  /// No description provided for @addressSearchProvider.
  ///
  /// In en, this message translates to:
  /// **'Address lookup: Photon · © OpenStreetMap contributors. Your query or coordinates are sent to the address search service.'**
  String get addressSearchProvider;

  /// No description provided for @lastLocationAddress.
  ///
  /// In en, this message translates to:
  /// **'Last address: {address}'**
  String lastLocationAddress(String address);

  /// No description provided for @directoryCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get directoryCity;

  /// No description provided for @directorySpb.
  ///
  /// In en, this message translates to:
  /// **'Saint Petersburg'**
  String get directorySpb;

  /// No description provided for @directoryVoronezh.
  ///
  /// In en, this message translates to:
  /// **'Voronezh'**
  String get directoryVoronezh;

  /// No description provided for @directoryNeedPoint.
  ///
  /// In en, this message translates to:
  /// **'Could not determine coordinates for this address. Select an address suggestion with a house number or confirm your device location to calculate distances.'**
  String get directoryNeedPoint;

  /// No description provided for @directorySorted.
  ///
  /// In en, this message translates to:
  /// **'Nearest first · straight-line distance'**
  String get directorySorted;

  /// No description provided for @directoryDoctorSearch.
  ///
  /// In en, this message translates to:
  /// **'Doctor, specialty or clinic'**
  String get directoryDoctorSearch;

  /// No description provided for @demoDoctorSearch.
  ///
  /// In en, this message translates to:
  /// **'Specialty or surname'**
  String get demoDoctorSearch;

  /// No description provided for @directoryLabSearch.
  ///
  /// In en, this message translates to:
  /// **'Test, provider or address'**
  String get directoryLabSearch;

  /// No description provided for @directorySpecialty.
  ///
  /// In en, this message translates to:
  /// **'Specialty'**
  String get directorySpecialty;

  /// No description provided for @directoryAllSpecialties.
  ///
  /// In en, this message translates to:
  /// **'All specialties'**
  String get directoryAllSpecialties;

  /// No description provided for @directoryTestDetails.
  ///
  /// In en, this message translates to:
  /// **'Panel, specimen and method'**
  String get directoryTestDetails;

  /// No description provided for @directorySpecimen.
  ///
  /// In en, this message translates to:
  /// **'Specimen'**
  String get directorySpecimen;

  /// No description provided for @directoryMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get directoryMethod;

  /// No description provided for @directoryComponents.
  ///
  /// In en, this message translates to:
  /// **'Panel components'**
  String get directoryComponents;

  /// No description provided for @directoryNotPublished.
  ///
  /// In en, this message translates to:
  /// **'Not specified by the source'**
  String get directoryNotPublished;

  /// No description provided for @directoryChooseTests.
  ///
  /// In en, this message translates to:
  /// **'Choose tests'**
  String get directoryChooseTests;

  /// No description provided for @directoryTestSearchNotice.
  ///
  /// In en, this message translates to:
  /// **'Choose a test type. The dictionary groups provider name variants; cards show the original formulations.'**
  String get directoryTestSearchNotice;

  /// No description provided for @directoryLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link. Copy the website address from the card or use its phone number.'**
  String get directoryLinkFailed;

  /// No description provided for @directoryResults.
  ///
  /// In en, this message translates to:
  /// **'Results: {count}'**
  String directoryResults(int count);

  /// No description provided for @directorySnapshot.
  ///
  /// In en, this message translates to:
  /// **'Doctors and tests: reviewed selection from {date}.'**
  String directorySnapshot(String date);

  /// No description provided for @directoryOutsideCoverage.
  ///
  /// In en, this message translates to:
  /// **'This location is outside the pilot search area. Choose an address in Saint Petersburg or Voronezh.'**
  String get directoryOutsideCoverage;

  /// No description provided for @directoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matches in this directory selection. Change your search, city, network or selected tests.'**
  String get directoryEmpty;

  /// No description provided for @directoryCoverage.
  ///
  /// In en, this message translates to:
  /// **'A selection of providers in Saint Petersburg and Voronezh. The provider confirms your booking.'**
  String get directoryCoverage;

  /// No description provided for @directoryMapAttribution.
  ///
  /// In en, this message translates to:
  /// **'Geodata © OpenStreetMap contributors'**
  String get directoryMapAttribution;

  /// No description provided for @directoryUnknownDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance unavailable'**
  String get directoryUnknownDistance;

  /// No description provided for @directoryMeters.
  ///
  /// In en, this message translates to:
  /// **'{value} m straight-line distance'**
  String directoryMeters(String value);

  /// No description provided for @directoryKilometers.
  ///
  /// In en, this message translates to:
  /// **'{value} km straight-line distance'**
  String directoryKilometers(String value);

  /// No description provided for @directoryAvailabilityUnknown.
  ///
  /// In en, this message translates to:
  /// **'Tests appear in the network catalogue. Confirm availability at this branch.'**
  String get directoryAvailabilityUnknown;

  /// No description provided for @directoryAllTests.
  ///
  /// In en, this message translates to:
  /// **'Test catalogue'**
  String get directoryAllTests;

  /// No description provided for @directorySource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get directorySource;

  /// No description provided for @directoryContactNotice.
  ///
  /// In en, this message translates to:
  /// **'Published provider or network contact.'**
  String get directoryContactNotice;

  /// No description provided for @addressEntrySequence.
  ///
  /// In en, this message translates to:
  /// **'Start with a city, then choose a street and building.'**
  String get addressEntrySequence;

  /// No description provided for @addressEnterStreet.
  ///
  /// In en, this message translates to:
  /// **'City selected. Now enter a street.'**
  String get addressEnterStreet;

  /// No description provided for @addressEnterBuilding.
  ///
  /// In en, this message translates to:
  /// **'Street selected. Now enter a building number.'**
  String get addressEnterBuilding;

  /// No description provided for @addressReady.
  ///
  /// In en, this message translates to:
  /// **'Address selected. Confirm it using the button below.'**
  String get addressReady;

  /// No description provided for @directoryRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh directory'**
  String get directoryRefresh;

  /// No description provided for @directoryRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to refresh. Showing the last saved version.'**
  String get directoryRefreshFailed;

  /// No description provided for @directorySourceChecked.
  ///
  /// In en, this message translates to:
  /// **'Address checked: {date}'**
  String directorySourceChecked(String date);

  /// No description provided for @directoryNetwork.
  ///
  /// In en, this message translates to:
  /// **'Clinic or laboratory network'**
  String get directoryNetwork;

  /// No description provided for @directoryAllNetworks.
  ///
  /// In en, this message translates to:
  /// **'All networks'**
  String get directoryAllNetworks;

  /// No description provided for @directoryPublished.
  ///
  /// In en, this message translates to:
  /// **'Directory updated: {date}'**
  String directoryPublished(String date);

  /// No description provided for @directoryPublicationNotice.
  ///
  /// In en, this message translates to:
  /// **'Updates add branch addresses. New doctors, services and prices appear after review. Check availability and prices on the provider’s website.'**
  String get directoryPublicationNotice;

  /// No description provided for @directoryDoctorChecked.
  ///
  /// In en, this message translates to:
  /// **'Doctor details checked: {date}'**
  String directoryDoctorChecked(String date);

  /// No description provided for @directoryNetworkPhone.
  ///
  /// In en, this message translates to:
  /// **'Network contact number. Specify the branch when calling.'**
  String get directoryNetworkPhone;

  /// No description provided for @directoryPhoneUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No phone number listed. Open the provider’s website to contact them.'**
  String get directoryPhoneUnavailable;

  /// No description provided for @analysisHistory.
  ///
  /// In en, this message translates to:
  /// **'Analysis history'**
  String get analysisHistory;

  /// No description provided for @historyRecent.
  ///
  /// In en, this message translates to:
  /// **'Latest two visits'**
  String get historyRecent;

  /// No description provided for @historyAll.
  ///
  /// In en, this message translates to:
  /// **'All history'**
  String get historyAll;

  /// No description provided for @historyCustom.
  ///
  /// In en, this message translates to:
  /// **'Choose dates'**
  String get historyCustom;

  /// No description provided for @historyPeriod.
  ///
  /// In en, this message translates to:
  /// **'Visit period'**
  String get historyPeriod;

  /// No description provided for @historyRotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate view'**
  String get historyRotate;

  /// No description provided for @historyEvents.
  ///
  /// In en, this message translates to:
  /// **'Event timeline'**
  String get historyEvents;

  /// No description provided for @historyIllnesses.
  ///
  /// In en, this message translates to:
  /// **'Illnesses'**
  String get historyIllnesses;

  /// No description provided for @historyComplaints.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get historyComplaints;

  /// No description provided for @historyNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No events in this period.'**
  String get historyNoEvents;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No results in this period. Change the dates or selected indicators.'**
  String get historyEmpty;

  /// No description provided for @historySearch.
  ///
  /// In en, this message translates to:
  /// **'Find and select indicators'**
  String get historySearch;

  /// No description provided for @historyReset.
  ///
  /// In en, this message translates to:
  /// **'Reset selection'**
  String get historyReset;

  /// No description provided for @historyScrollBack.
  ///
  /// In en, this message translates to:
  /// **'Scroll to earlier dates'**
  String get historyScrollBack;

  /// No description provided for @historyScrollForward.
  ///
  /// In en, this message translates to:
  /// **'Scroll to later dates'**
  String get historyScrollForward;

  /// No description provided for @historyTableHint.
  ///
  /// In en, this message translates to:
  /// **'Select an indicator for details. Scroll dates horizontally.'**
  String get historyTableHint;

  /// No description provided for @historyPrint.
  ///
  /// In en, this message translates to:
  /// **'Print / PDF'**
  String get historyPrint;

  /// No description provided for @sharingAccess.
  ///
  /// In en, this message translates to:
  /// **'Link and QR access'**
  String get sharingAccess;

  /// No description provided for @sharingOptions.
  ///
  /// In en, this message translates to:
  /// **'Choose what to share'**
  String get sharingOptions;

  /// No description provided for @profileHelp.
  ///
  /// In en, this message translates to:
  /// **'How this relates to your tests'**
  String get profileHelp;

  /// No description provided for @profileHelpBody.
  ///
  /// In en, this message translates to:
  /// **'Medications, weight and illnesses appear on timelines beside test dates.'**
  String get profileHelpBody;

  /// No description provided for @profileOverview.
  ///
  /// In en, this message translates to:
  /// **'Information about you for your conversation with a doctor.'**
  String get profileOverview;

  /// No description provided for @copyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get copyAddress;

  /// No description provided for @addressCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied'**
  String get addressCopied;

  /// No description provided for @copyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not copy. Select and copy the address manually.'**
  String get copyFailed;

  /// No description provided for @historyExportHint.
  ///
  /// In en, this message translates to:
  /// **'Save the printable HTML version. Open it in a browser and choose Print → Save as PDF.'**
  String get historyExportHint;

  /// No description provided for @tourShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share your tests'**
  String get tourShareTitle;

  /// No description provided for @tourShareBody.
  ///
  /// In en, this message translates to:
  /// **'Show a QR code or send a link to a specialist. Access duration and shared data are set separately.'**
  String get tourShareBody;

  /// No description provided for @tourAddAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Add a test'**
  String get tourAddAnalysis;

  /// No description provided for @historyOpen.
  ///
  /// In en, this message translates to:
  /// **'Open history'**
  String get historyOpen;

  /// No description provided for @visitHistory.
  ///
  /// In en, this message translates to:
  /// **'Test visits'**
  String get visitHistory;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @manageSharing.
  ///
  /// In en, this message translates to:
  /// **'Manage access in settings'**
  String get manageSharing;

  /// No description provided for @history30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get history30Days;

  /// No description provided for @history180Days.
  ///
  /// In en, this message translates to:
  /// **'Last 180 days'**
  String get history180Days;

  /// No description provided for @uploadReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Check values against the original report before saving.'**
  String get uploadReviewHint;

  /// No description provided for @supportRecognition.
  ///
  /// In en, this message translates to:
  /// **'Report recognition'**
  String get supportRecognition;

  /// No description provided for @supportBug.
  ///
  /// In en, this message translates to:
  /// **'Application error'**
  String get supportBug;

  /// No description provided for @supportAccess.
  ///
  /// In en, this message translates to:
  /// **'Doctor access'**
  String get supportAccess;

  /// No description provided for @supportIdea.
  ///
  /// In en, this message translates to:
  /// **'Idea or suggestion'**
  String get supportIdea;

  /// No description provided for @supportOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get supportOther;

  /// No description provided for @addShort.
  ///
  /// In en, this message translates to:
  /// **'+ Add'**
  String get addShort;

  /// No description provided for @clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearSelection;

  /// No description provided for @verifyHospitalValidity.
  ///
  /// In en, this message translates to:
  /// **'confirm validity for admission'**
  String get verifyHospitalValidity;

  /// No description provided for @validityFortnight.
  ///
  /// In en, this message translates to:
  /// **'valid for 14 days'**
  String get validityFortnight;

  /// No description provided for @validityMonth.
  ///
  /// In en, this message translates to:
  /// **'valid for 1 month'**
  String get validityMonth;

  /// No description provided for @historyShort.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyShort;

  /// No description provided for @historyLegend.
  ///
  /// In en, this message translates to:
  /// **'Table legend'**
  String get historyLegend;

  /// No description provided for @historyPdfActions.
  ///
  /// In en, this message translates to:
  /// **'PDF actions'**
  String get historyPdfActions;

  /// No description provided for @historySavePdf.
  ///
  /// In en, this message translates to:
  /// **'Save PDF'**
  String get historySavePdf;

  /// No description provided for @historySharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get historySharePdf;

  /// No description provided for @diaryTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Glucose, blood pressure, sleep'**
  String get diaryTileSubtitle;

  /// No description provided for @visitReason.
  ///
  /// In en, this message translates to:
  /// **'Reason:'**
  String get visitReason;

  /// No description provided for @reasonDoctor.
  ///
  /// In en, this message translates to:
  /// **'Prescribed by doctor'**
  String get reasonDoctor;

  /// No description provided for @reasonCheckup.
  ///
  /// In en, this message translates to:
  /// **'Checkup'**
  String get reasonCheckup;

  /// No description provided for @reasonRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine screening'**
  String get reasonRoutine;

  /// No description provided for @reasonHospital.
  ///
  /// In en, this message translates to:
  /// **'In hospital'**
  String get reasonHospital;

  /// No description provided for @reasonSanatorium.
  ///
  /// In en, this message translates to:
  /// **'White Nights sanatorium'**
  String get reasonSanatorium;

  /// No description provided for @reasonAdd.
  ///
  /// In en, this message translates to:
  /// **'+ reason'**
  String get reasonAdd;

  /// No description provided for @myAnalyses.
  ///
  /// In en, this message translates to:
  /// **'My tests'**
  String get myAnalyses;

  /// No description provided for @allOption.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allOption;

  /// No description provided for @historyPeriodEvents.
  ///
  /// In en, this message translates to:
  /// **'Events in period'**
  String get historyPeriodEvents;

  /// No description provided for @durationMonth.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get durationMonth;

  /// No description provided for @onlyOutsideRange.
  ///
  /// In en, this message translates to:
  /// **'Outside reference only'**
  String get onlyOutsideRange;

  /// No description provided for @selectedBlocks.
  ///
  /// In en, this message translates to:
  /// **'Selected sections'**
  String get selectedBlocks;

  /// No description provided for @notificationsAndPermissions.
  ///
  /// In en, this message translates to:
  /// **'Notifications and permissions'**
  String get notificationsAndPermissions;

  /// No description provided for @selectedSpecialties.
  ///
  /// In en, this message translates to:
  /// **'Selected specialties'**
  String get selectedSpecialties;

  /// No description provided for @testsToTake.
  ///
  /// In en, this message translates to:
  /// **'Tests to take'**
  String get testsToTake;

  /// No description provided for @basicTestSet.
  ///
  /// In en, this message translates to:
  /// **'+ Basic set'**
  String get basicTestSet;

  /// No description provided for @directoryFilters.
  ///
  /// In en, this message translates to:
  /// **'Directory filters'**
  String get directoryFilters;

  /// No description provided for @directoryPriceUnknown.
  ///
  /// In en, this message translates to:
  /// **'Price not published'**
  String get directoryPriceUnknown;

  /// No description provided for @directoryContactsAndSource.
  ///
  /// In en, this message translates to:
  /// **'Contacts and source'**
  String get directoryContactsAndSource;

  /// No description provided for @profileFieldSex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get profileFieldSex;

  /// No description provided for @profileFieldHeight.
  ///
  /// In en, this message translates to:
  /// **'Height, cm'**
  String get profileFieldHeight;

  /// No description provided for @profileFieldWaist.
  ///
  /// In en, this message translates to:
  /// **'Waist, cm'**
  String get profileFieldWaist;

  /// No description provided for @profileFieldHips.
  ///
  /// In en, this message translates to:
  /// **'Hips, cm'**
  String get profileFieldHips;

  /// No description provided for @profileFieldChest.
  ///
  /// In en, this message translates to:
  /// **'Chest, cm'**
  String get profileFieldChest;

  /// No description provided for @profileFieldCycle.
  ///
  /// In en, this message translates to:
  /// **'Cycle day at visit'**
  String get profileFieldCycle;

  /// No description provided for @profileFieldCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get profileFieldCity;

  /// No description provided for @profileFieldTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel in the last year: where and when'**
  String get profileFieldTravel;

  /// No description provided for @profileFieldActivity.
  ///
  /// In en, this message translates to:
  /// **'Sport and physical activity'**
  String get profileFieldActivity;

  /// No description provided for @profileFieldSport.
  ///
  /// In en, this message translates to:
  /// **'Type of sport'**
  String get profileFieldSport;

  /// No description provided for @profileFieldFoodNotes.
  ///
  /// In en, this message translates to:
  /// **'Diet details'**
  String get profileFieldFoodNotes;

  /// No description provided for @profileFieldStress.
  ///
  /// In en, this message translates to:
  /// **'Stress in the last month'**
  String get profileFieldStress;

  /// No description provided for @profileFieldSleep.
  ///
  /// In en, this message translates to:
  /// **'Average sleep, hours per night'**
  String get profileFieldSleep;

  /// No description provided for @profileFieldDiet.
  ///
  /// In en, this message translates to:
  /// **'Diet'**
  String get profileFieldDiet;

  /// No description provided for @profileFieldSmoking.
  ///
  /// In en, this message translates to:
  /// **'Smoking'**
  String get profileFieldSmoking;

  /// No description provided for @profileFieldPacksPerDay.
  ///
  /// In en, this message translates to:
  /// **'Packs per day'**
  String get profileFieldPacksPerDay;

  /// No description provided for @profileFieldSmokingQuitPrecision.
  ///
  /// In en, this message translates to:
  /// **'When you stopped smoking'**
  String get profileFieldSmokingQuitPrecision;

  /// No description provided for @profileFieldSmokingQuitDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get profileFieldSmokingQuitDate;

  /// No description provided for @profileFieldSmokingQuitYear.
  ///
  /// In en, this message translates to:
  /// **'Approximate year'**
  String get profileFieldSmokingQuitYear;

  /// No description provided for @profileFieldAlcohol.
  ///
  /// In en, this message translates to:
  /// **'Alcohol, how often'**
  String get profileFieldAlcohol;

  /// No description provided for @profileFieldAlcoholAmount.
  ///
  /// In en, this message translates to:
  /// **'Alcohol per occasion'**
  String get profileFieldAlcoholAmount;

  /// No description provided for @profileFieldAlcoholQuitPrecision.
  ///
  /// In en, this message translates to:
  /// **'When you stopped drinking'**
  String get profileFieldAlcoholQuitPrecision;

  /// No description provided for @profileFieldAlcoholQuitDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get profileFieldAlcoholQuitDate;

  /// No description provided for @profileFieldAlcoholQuitYear.
  ///
  /// In en, this message translates to:
  /// **'Approximate year'**
  String get profileFieldAlcoholQuitYear;

  /// No description provided for @profileSexMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get profileSexMale;

  /// No description provided for @profileSexFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get profileSexFemale;

  /// No description provided for @profileOptionalMeasures.
  ///
  /// In en, this message translates to:
  /// **'Circumferences · optional'**
  String get profileOptionalMeasures;

  /// No description provided for @profileAddRecord.
  ///
  /// In en, this message translates to:
  /// **'+ Add entry'**
  String get profileAddRecord;

  /// No description provided for @profileDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get profileDescription;

  /// No description provided for @profileWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get profileWhen;

  /// No description provided for @profileUnknownDate.
  ///
  /// In en, this message translates to:
  /// **'Date unknown'**
  String get profileUnknownDate;

  /// No description provided for @profileExactDate.
  ///
  /// In en, this message translates to:
  /// **'Exact date'**
  String get profileExactDate;

  /// No description provided for @profileApproximateYear.
  ///
  /// In en, this message translates to:
  /// **'Approximate year'**
  String get profileApproximateYear;

  /// No description provided for @profileChildhood.
  ///
  /// In en, this message translates to:
  /// **'Since childhood'**
  String get profileChildhood;

  /// No description provided for @profileRemoveEntry.
  ///
  /// In en, this message translates to:
  /// **'Remove entry'**
  String get profileRemoveEntry;

  /// No description provided for @profileChronic.
  ///
  /// In en, this message translates to:
  /// **'Chronic conditions'**
  String get profileChronic;

  /// No description provided for @profileSurgery.
  ///
  /// In en, this message translates to:
  /// **'Surgery and injuries'**
  String get profileSurgery;

  /// No description provided for @profileFamily.
  ///
  /// In en, this message translates to:
  /// **'Hereditary and genetic conditions'**
  String get profileFamily;

  /// No description provided for @profileOtherHistory.
  ///
  /// In en, this message translates to:
  /// **'Other information for your doctor'**
  String get profileOtherHistory;

  /// No description provided for @profileActivity1.
  ///
  /// In en, this message translates to:
  /// **'Little activity, sedentary work'**
  String get profileActivity1;

  /// No description provided for @profileActivity2.
  ///
  /// In en, this message translates to:
  /// **'1–2 workouts or walks a week'**
  String get profileActivity2;

  /// No description provided for @profileActivity3.
  ///
  /// In en, this message translates to:
  /// **'3–4 workouts a week'**
  String get profileActivity3;

  /// No description provided for @profileActivity4.
  ///
  /// In en, this message translates to:
  /// **'5+ workouts or physical work'**
  String get profileActivity4;

  /// No description provided for @profileNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get profileNo;

  /// No description provided for @profileSometimes.
  ///
  /// In en, this message translates to:
  /// **'Yes, sometimes'**
  String get profileSometimes;

  /// No description provided for @profileOften.
  ///
  /// In en, this message translates to:
  /// **'Yes, almost constantly'**
  String get profileOften;

  /// No description provided for @profileDietNormal.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get profileDietNormal;

  /// No description provided for @profileDietVegetarian.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian'**
  String get profileDietVegetarian;

  /// No description provided for @profileDietVegan.
  ///
  /// In en, this message translates to:
  /// **'Vegan'**
  String get profileDietVegan;

  /// No description provided for @profileDietKeto.
  ///
  /// In en, this message translates to:
  /// **'Low carbohydrate / keto'**
  String get profileDietKeto;

  /// No description provided for @profileDietFasting.
  ///
  /// In en, this message translates to:
  /// **'Intermittent fasting'**
  String get profileDietFasting;

  /// No description provided for @profileNeverSmoked.
  ///
  /// In en, this message translates to:
  /// **'Do not smoke'**
  String get profileNeverSmoked;

  /// No description provided for @profileSmokes.
  ///
  /// In en, this message translates to:
  /// **'Smoke'**
  String get profileSmokes;

  /// No description provided for @profileFormerSmoker.
  ///
  /// In en, this message translates to:
  /// **'Stopped smoking'**
  String get profileFormerSmoker;

  /// No description provided for @profileNoAlcohol.
  ///
  /// In en, this message translates to:
  /// **'Do not drink'**
  String get profileNoAlcohol;

  /// No description provided for @profileFormerDrinker.
  ///
  /// In en, this message translates to:
  /// **'Previously drank'**
  String get profileFormerDrinker;

  /// No description provided for @profileAlcoholRare.
  ///
  /// In en, this message translates to:
  /// **'Less than weekly'**
  String get profileAlcoholRare;

  /// No description provided for @profileAlcoholWeekly.
  ///
  /// In en, this message translates to:
  /// **'1–3 times a week'**
  String get profileAlcoholWeekly;

  /// No description provided for @profileAlcoholOften.
  ///
  /// In en, this message translates to:
  /// **'More often'**
  String get profileAlcoholOften;

  /// No description provided for @profilePacksHalf.
  ///
  /// In en, this message translates to:
  /// **'Half a pack'**
  String get profilePacksHalf;

  /// No description provided for @profileNotStated.
  ///
  /// In en, this message translates to:
  /// **'Not stated'**
  String get profileNotStated;

  /// No description provided for @profileEventName.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get profileEventName;

  /// No description provided for @profileFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get profileFrom;

  /// No description provided for @profileTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get profileTo;

  /// No description provided for @profileTemperature.
  ///
  /// In en, this message translates to:
  /// **'Maximum temperature, °C (optional)'**
  String get profileTemperature;

  /// No description provided for @profileInstitution.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get profileInstitution;

  /// No description provided for @profileOutcomes.
  ///
  /// In en, this message translates to:
  /// **'Hospitalization outcome'**
  String get profileOutcomes;

  /// No description provided for @profileReaction.
  ///
  /// In en, this message translates to:
  /// **'Reaction'**
  String get profileReaction;

  /// No description provided for @profileAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get profileAdd;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileSave;

  /// No description provided for @medicationExperience.
  ///
  /// In en, this message translates to:
  /// **'Course experience'**
  String get medicationExperience;

  /// No description provided for @medicationFirstCourse.
  ///
  /// In en, this message translates to:
  /// **'First course'**
  String get medicationFirstCourse;

  /// No description provided for @medicationRepeatCourse.
  ///
  /// In en, this message translates to:
  /// **'Repeat course'**
  String get medicationRepeatCourse;

  /// No description provided for @medicationUnknownCourse.
  ///
  /// In en, this message translates to:
  /// **'Do not remember'**
  String get medicationUnknownCourse;

  /// No description provided for @medicationReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for prescription'**
  String get medicationReason;

  /// No description provided for @profileFilledPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String profileFilledPercent(int percent);

  /// No description provided for @profileEntries.
  ///
  /// In en, this message translates to:
  /// **'{count} entries'**
  String profileEntries(int count);

  /// No description provided for @tourOpenBasics.
  ///
  /// In en, this message translates to:
  /// **'Open basic details'**
  String get tourOpenBasics;

  /// No description provided for @tourOpenUpload.
  ///
  /// In en, this message translates to:
  /// **'Open upload options'**
  String get tourOpenUpload;

  /// No description provided for @otherRecords.
  ///
  /// In en, this message translates to:
  /// **'Other records'**
  String get otherRecords;

  /// No description provided for @pdfUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get pdfUnit;

  /// No description provided for @pdfReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get pdfReference;

  /// No description provided for @captureWhat.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get captureWhat;

  /// No description provided for @captureHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what happened…'**
  String get captureHint;

  /// No description provided for @captureDictate.
  ///
  /// In en, this message translates to:
  /// **'Dictate'**
  String get captureDictate;

  /// No description provided for @captureExample.
  ///
  /// In en, this message translates to:
  /// **'View example'**
  String get captureExample;

  /// No description provided for @captureCheck.
  ///
  /// In en, this message translates to:
  /// **'Review entries'**
  String get captureCheck;

  /// No description provided for @captureReview.
  ///
  /// In en, this message translates to:
  /// **'Review entries'**
  String get captureReview;

  /// No description provided for @captureSource.
  ///
  /// In en, this message translates to:
  /// **'Original story'**
  String get captureSource;

  /// No description provided for @captureConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm and save'**
  String get captureConfirm;

  /// No description provided for @captureVoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Use your device keyboard dictation or type your story.'**
  String get captureVoiceHint;

  /// No description provided for @captureLocalHint.
  ///
  /// In en, this message translates to:
  /// **'Local draft. Check names, dates and sections before saving.'**
  String get captureLocalHint;

  /// No description provided for @captureMissingDate.
  ///
  /// In en, this message translates to:
  /// **'Specify the date: the year is missing or the date was not recognized.'**
  String get captureMissingDate;

  /// No description provided for @captureKind.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get captureKind;

  /// No description provided for @captureIllness.
  ///
  /// In en, this message translates to:
  /// **'Illness'**
  String get captureIllness;

  /// No description provided for @captureMedication.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get captureMedication;

  /// No description provided for @captureHospital.
  ///
  /// In en, this message translates to:
  /// **'Hospitalization'**
  String get captureHospital;

  /// No description provided for @captureComplaint.
  ///
  /// In en, this message translates to:
  /// **'Symptom'**
  String get captureComplaint;

  /// No description provided for @captureWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get captureWeight;

  /// No description provided for @captureAllergy.
  ///
  /// In en, this message translates to:
  /// **'Allergy'**
  String get captureAllergy;

  /// No description provided for @captureTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get captureTravel;

  /// No description provided for @captureSample.
  ///
  /// In en, this message translates to:
  /// **'I was ill with flu on 10.11.2026; taking vitamin D from 11.11.2026. A trip to a health resort.'**
  String get captureSample;

  /// No description provided for @medicationMode.
  ///
  /// In en, this message translates to:
  /// **'Course mode'**
  String get medicationMode;

  /// No description provided for @medicationConstant.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get medicationConstant;

  /// No description provided for @medicationCourse.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get medicationCourse;

  /// No description provided for @diaryWhat.
  ///
  /// In en, this message translates to:
  /// **'What did you measure?'**
  String get diaryWhat;

  /// No description provided for @diaryGlucose.
  ///
  /// In en, this message translates to:
  /// **'Blood glucose'**
  String get diaryGlucose;

  /// No description provided for @diaryPressure.
  ///
  /// In en, this message translates to:
  /// **'Blood pressure'**
  String get diaryPressure;

  /// No description provided for @diarySleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get diarySleep;

  /// No description provided for @diaryGlucoseValue.
  ///
  /// In en, this message translates to:
  /// **'Glucose, mmol/L'**
  String get diaryGlucoseValue;

  /// No description provided for @diarySystolic.
  ///
  /// In en, this message translates to:
  /// **'Systolic, mmHg'**
  String get diarySystolic;

  /// No description provided for @diaryDiastolic.
  ///
  /// In en, this message translates to:
  /// **'Diastolic, mmHg'**
  String get diaryDiastolic;

  /// No description provided for @diarySleepValue.
  ///
  /// In en, this message translates to:
  /// **'Duration, h'**
  String get diarySleepValue;

  /// No description provided for @diarySave.
  ///
  /// In en, this message translates to:
  /// **'Save measurement'**
  String get diarySave;

  /// No description provided for @diaryEntries.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get diaryEntries;

  /// No description provided for @diaryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries yet.'**
  String get diaryEmpty;

  /// No description provided for @selectPrint.
  ///
  /// In en, this message translates to:
  /// **'Select for printing'**
  String get selectPrint;

  /// No description provided for @printSelected.
  ///
  /// In en, this message translates to:
  /// **'Print selected'**
  String get printSelected;

  /// No description provided for @medicationActive.
  ///
  /// In en, this message translates to:
  /// **'taking'**
  String get medicationActive;

  /// No description provided for @medicationCompleted.
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get medicationCompleted;

  /// No description provided for @guestCaption.
  ///
  /// In en, this message translates to:
  /// **'Guest · example data'**
  String get guestCaption;

  /// No description provided for @signInRegister.
  ///
  /// In en, this message translates to:
  /// **'Sign in or register'**
  String get signInRegister;

  /// No description provided for @labShort.
  ///
  /// In en, this message translates to:
  /// **'Lab'**
  String get labShort;

  /// No description provided for @reasonDoctorShort.
  ///
  /// In en, this message translates to:
  /// **'Doctor prescribed'**
  String get reasonDoctorShort;

  /// No description provided for @captureMedicationName.
  ///
  /// In en, this message translates to:
  /// **'Medication and dosage'**
  String get captureMedicationName;

  /// No description provided for @captureIllnessName.
  ///
  /// In en, this message translates to:
  /// **'Illness'**
  String get captureIllnessName;

  /// No description provided for @captureComplaintName.
  ///
  /// In en, this message translates to:
  /// **'What is bothering you'**
  String get captureComplaintName;

  /// No description provided for @captureHospitalName.
  ///
  /// In en, this message translates to:
  /// **'Reason for hospitalization'**
  String get captureHospitalName;

  /// No description provided for @captureAllergyName.
  ///
  /// In en, this message translates to:
  /// **'Allergic to'**
  String get captureAllergyName;

  /// No description provided for @captureStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get captureStartDate;

  /// No description provided for @captureEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get captureEndDate;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get chooseDate;

  /// No description provided for @chooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose time'**
  String get chooseTime;

  /// No description provided for @chartShow.
  ///
  /// In en, this message translates to:
  /// **'Show chart'**
  String get chartShow;

  /// No description provided for @chartPreferenceError.
  ///
  /// In en, this message translates to:
  /// **'Could not save chart preferences. Select again to retry.'**
  String get chartPreferenceError;

  /// No description provided for @chartMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get chartMedicines;

  /// No description provided for @chartIllnesses.
  ///
  /// In en, this message translates to:
  /// **'Illnesses and hospital stays'**
  String get chartIllnesses;

  /// No description provided for @chartLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest result'**
  String get chartLatest;

  /// No description provided for @chartPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get chartPrevious;

  /// No description provided for @chartAnalysisDates.
  ///
  /// In en, this message translates to:
  /// **'Analysis dates'**
  String get chartAnalysisDates;

  /// No description provided for @chartPriorCourses.
  ///
  /// In en, this message translates to:
  /// **'Already taking at the first analysis'**
  String get chartPriorCourses;

  /// No description provided for @chartMedicinesOnDates.
  ///
  /// In en, this message translates to:
  /// **'Medicines on analysis dates'**
  String get chartMedicinesOnDates;

  /// No description provided for @chartNoMedicines.
  ///
  /// In en, this message translates to:
  /// **'No medicine intake recorded'**
  String get chartNoMedicines;

  /// No description provided for @visitChecklistTitle.
  ///
  /// In en, this message translates to:
  /// **'What {specialty} usually reviews'**
  String visitChecklistTitle(String specialty);

  /// No description provided for @visitChecklistNotice.
  ///
  /// In en, this message translates to:
  /// **'For reference: tests this specialist usually reviews, as listed in the prototype. This is not a prescription; ask your doctor for the exact list.'**
  String get visitChecklistNotice;

  /// No description provided for @visitChecklistRealNotice.
  ///
  /// In en, this message translates to:
  /// **'Explicitly linked records are shown without assigning an expiry date. An unlinked record does not mean the test was never performed.'**
  String get visitChecklistRealNotice;

  /// No description provided for @visitChecklistUnavailable.
  ///
  /// In en, this message translates to:
  /// **'A reference checklist is not yet available for this specialty.'**
  String get visitChecklistUnavailable;

  /// No description provided for @visitChecklistPresent.
  ///
  /// In en, this message translates to:
  /// **'Records available: {count}'**
  String visitChecklistPresent(int count);

  /// No description provided for @visitChecklistMissing.
  ///
  /// In en, this message translates to:
  /// **'No data or old in demo: {count}'**
  String visitChecklistMissing(int count);

  /// No description provided for @visitChecklistNoData.
  ///
  /// In en, this message translates to:
  /// **'No linked data'**
  String get visitChecklistNoData;

  /// No description provided for @visitChecklistOld.
  ///
  /// In en, this message translates to:
  /// **'Old in demo · {date}'**
  String visitChecklistOld(String date);

  /// No description provided for @visitChecklistHasData.
  ///
  /// In en, this message translates to:
  /// **'Available · {date}'**
  String visitChecklistHasData(String date);

  /// No description provided for @visitChecklistShare.
  ///
  /// In en, this message translates to:
  /// **'Show to a doctor'**
  String get visitChecklistShare;

  /// No description provided for @visitChecklistFind.
  ///
  /// In en, this message translates to:
  /// **'Find missing tests'**
  String get visitChecklistFind;

  /// No description provided for @visitChecklistButton.
  ///
  /// In en, this message translates to:
  /// **'Which tests to bring →'**
  String get visitChecklistButton;

  /// No description provided for @resultUIExplain0What.
  ///
  /// In en, this message translates to:
  /// **'The total number of white blood cells. They help protect the body against infection and inflammation.'**
  String get resultUIExplain0What;

  /// No description provided for @resultUIExplain0Why.
  ///
  /// In en, this message translates to:
  /// **'Higher counts can occur with infection or inflammation, during recovery, after exertion or stress, with smoking or certain medicines, including hormonal medicines. Lower counts can occur with some viral infections or medicines.'**
  String get resultUIExplain0Why;

  /// No description provided for @resultUIExplain0Influences.
  ///
  /// In en, this message translates to:
  /// **'Recent illness, exertion the day before, eating before the test, smoking and medicines.'**
  String get resultUIExplain0Influences;

  /// No description provided for @resultUIExplain1What.
  ///
  /// In en, this message translates to:
  /// **'The most numerous white blood cells. They respond early to bacterial infection and inflammation.'**
  String get resultUIExplain1What;

  /// No description provided for @resultUIExplain1Why.
  ///
  /// In en, this message translates to:
  /// **'Higher counts are often associated with bacterial infection, inflammation, stress, exertion or hormonal medicines. Lower counts can occur with some viral infections and medicines.'**
  String get resultUIExplain1Why;

  /// No description provided for @resultUIExplain1Influences.
  ///
  /// In en, this message translates to:
  /// **'Recent illness, exertion, smoking and medicines.'**
  String get resultUIExplain1Influences;

  /// No description provided for @resultUIExplain2What.
  ///
  /// In en, this message translates to:
  /// **'White blood cells that remove damaged cells and microbes.'**
  String get resultUIExplain2What;

  /// No description provided for @resultUIExplain2Why.
  ///
  /// In en, this message translates to:
  /// **'Higher counts can occur while recovering from infection, with chronic inflammation or other conditions assessed by a doctor.'**
  String get resultUIExplain2Why;

  /// No description provided for @resultUIExplain2Influences.
  ///
  /// In en, this message translates to:
  /// **'A recent infection.'**
  String get resultUIExplain2Influences;

  /// No description provided for @resultUIExplain3What.
  ///
  /// In en, this message translates to:
  /// **'White blood cells involved in allergic reactions and defence against parasites.'**
  String get resultUIExplain3What;

  /// No description provided for @resultUIExplain3Why.
  ///
  /// In en, this message translates to:
  /// **'Higher counts can occur with allergies, including seasonal allergies, asthma, parasitic infections or certain medicines.'**
  String get resultUIExplain3Why;

  /// No description provided for @resultUIExplain3Influences.
  ///
  /// In en, this message translates to:
  /// **'Pollen season, allergen exposure and medicines.'**
  String get resultUIExplain3Influences;

  /// No description provided for @resultUIExplain4What.
  ///
  /// In en, this message translates to:
  /// **'White blood cells involved in immune memory and defence against viruses.'**
  String get resultUIExplain4What;

  /// No description provided for @resultUIExplain4Why.
  ///
  /// In en, this message translates to:
  /// **'Higher counts can occur during or after viral infections. Lower counts can occur with severe stress, some infections or medicines.'**
  String get resultUIExplain4Why;

  /// No description provided for @resultUIExplain4Influences.
  ///
  /// In en, this message translates to:
  /// **'A recent viral infection.'**
  String get resultUIExplain4Influences;

  /// No description provided for @resultUIExplain5What.
  ///
  /// In en, this message translates to:
  /// **'Red blood cell measures: how many cells carry oxygen and what proportion of the blood they occupy.'**
  String get resultUIExplain5What;

  /// No description provided for @resultUIExplain5Why.
  ///
  /// In en, this message translates to:
  /// **'Higher values can occur with dehydration, smoking, living at altitude or other conditions. Lower values are more often associated with anaemia.'**
  String get resultUIExplain5Why;

  /// No description provided for @resultUIExplain5Influences.
  ///
  /// In en, this message translates to:
  /// **'Fluid intake the day before and smoking.'**
  String get resultUIExplain5Influences;

  /// No description provided for @resultUIExplain6What.
  ///
  /// In en, this message translates to:
  /// **'Blood sugar at the time the sample was taken.'**
  String get resultUIExplain6What;

  /// No description provided for @resultUIExplain6Why.
  ///
  /// In en, this message translates to:
  /// **'Higher values can occur after eating, with stress, carbohydrate metabolism disorders or certain medicines, including hormonal medicines.'**
  String get resultUIExplain6Why;

  /// No description provided for @resultUIExplain6Influences.
  ///
  /// In en, this message translates to:
  /// **'Food or sweet drinks before the test, stress, illness and medicines.'**
  String get resultUIExplain6Influences;

  /// No description provided for @resultUIExplain7What.
  ///
  /// In en, this message translates to:
  /// **'Glycated haemoglobin reflects average blood sugar over roughly the previous three months.'**
  String get resultUIExplain7What;

  /// No description provided for @resultUIExplain7Why.
  ///
  /// In en, this message translates to:
  /// **'Higher values are associated with higher blood sugar over recent months. Anaemia and some red blood cell characteristics can affect the result.'**
  String get resultUIExplain7Why;

  /// No description provided for @resultUIExplain7Influences.
  ///
  /// In en, this message translates to:
  /// **'Eating on the day of the test has little effect.'**
  String get resultUIExplain7Influences;

  /// No description provided for @resultUIExplain8What.
  ///
  /// In en, this message translates to:
  /// **'A pancreatic hormone that helps cells take up sugar.'**
  String get resultUIExplain8What;

  /// No description provided for @resultUIExplain8Why.
  ///
  /// In en, this message translates to:
  /// **'Higher fasting values can occur with reduced tissue sensitivity to insulin, excess weight or certain medicines.'**
  String get resultUIExplain8Why;

  /// No description provided for @resultUIExplain8Influences.
  ///
  /// In en, this message translates to:
  /// **'The sample must be fasting; food beforehand can substantially change the result.'**
  String get resultUIExplain8Influences;

  /// No description provided for @resultUIExplain9What.
  ///
  /// In en, this message translates to:
  /// **'An index calculated from fasting glucose and insulin, reflecting tissue sensitivity to insulin.'**
  String get resultUIExplain9What;

  /// No description provided for @resultUIExplain9Why.
  ///
  /// In en, this message translates to:
  /// **'Higher values indicate reduced insulin sensitivity. The index is calculated only from fasting samples.'**
  String get resultUIExplain9Why;

  /// No description provided for @resultUIExplain9Influences.
  ///
  /// In en, this message translates to:
  /// **'A non-fasting sample makes the index unreliable.'**
  String get resultUIExplain9Influences;

  /// No description provided for @resultUIExplain10What.
  ///
  /// In en, this message translates to:
  /// **'Low-density lipoprotein cholesterol, often called “bad” cholesterol.'**
  String get resultUIExplain10What;

  /// No description provided for @resultUIExplain10Why.
  ///
  /// In en, this message translates to:
  /// **'Higher values are associated with atherosclerosis risk. Diet, heredity, weight and thyroid function affect the level. Individual targets are determined by a doctor.'**
  String get resultUIExplain10Why;

  /// No description provided for @resultUIExplain10Influences.
  ///
  /// In en, this message translates to:
  /// **'Fatty food the day before has little effect, but the sample is usually taken fasting.'**
  String get resultUIExplain10Influences;

  /// No description provided for @resultUIExplain11What.
  ///
  /// In en, this message translates to:
  /// **'High-density lipoprotein cholesterol, often called “good” cholesterol: it helps remove cholesterol from blood vessels.'**
  String get resultUIExplain11What;

  /// No description provided for @resultUIExplain11Why.
  ///
  /// In en, this message translates to:
  /// **'Lower values can occur with low physical activity, smoking, excess weight or carbohydrate metabolism disorders.'**
  String get resultUIExplain11Why;

  /// No description provided for @resultUIExplain11Influences.
  ///
  /// In en, this message translates to:
  /// **'Smoking and physical activity.'**
  String get resultUIExplain11Influences;

  /// No description provided for @resultUIExplain12What.
  ///
  /// In en, this message translates to:
  /// **'Total blood cholesterol or its non-HDL fraction.'**
  String get resultUIExplain12What;

  /// No description provided for @resultUIExplain12Why.
  ///
  /// In en, this message translates to:
  /// **'It is assessed together with the other lipid profile results. A doctor determines the target value.'**
  String get resultUIExplain12Why;

  /// No description provided for @resultUIExplain12Influences.
  ///
  /// In en, this message translates to:
  /// **'The sample is usually taken fasting.'**
  String get resultUIExplain12Influences;

  /// No description provided for @resultUIExplain13What.
  ///
  /// In en, this message translates to:
  /// **'Fats that the body uses as an energy reserve.'**
  String get resultUIExplain13What;

  /// No description provided for @resultUIExplain13Why.
  ///
  /// In en, this message translates to:
  /// **'Higher values can occur after food or alcohol, with excess weight, carbohydrate metabolism disorders or certain medicines.'**
  String get resultUIExplain13Why;

  /// No description provided for @resultUIExplain13Influences.
  ///
  /// In en, this message translates to:
  /// **'Food and alcohol over the previous one to two days have a strong effect; the sample is taken fasting.'**
  String get resultUIExplain13Influences;

  /// No description provided for @resultUIExplain14What.
  ///
  /// In en, this message translates to:
  /// **'The amount of serum iron at the time the sample was taken.'**
  String get resultUIExplain14What;

  /// No description provided for @resultUIExplain14Why.
  ///
  /// In en, this message translates to:
  /// **'Levels vary substantially during the day and with food, so one value provides little context. It is assessed together with ferritin and other iron measures.'**
  String get resultUIExplain14Why;

  /// No description provided for @resultUIExplain14Influences.
  ///
  /// In en, this message translates to:
  /// **'Time of day, food and iron medicines.'**
  String get resultUIExplain14Influences;

  /// No description provided for @resultUIExplain15What.
  ///
  /// In en, this message translates to:
  /// **'A protein that stores iron.'**
  String get resultUIExplain15What;

  /// No description provided for @resultUIExplain15Why.
  ///
  /// In en, this message translates to:
  /// **'Lower values usually reflect reduced iron stores. Higher values can occur with iron excess or inflammation, so high ferritin is assessed alongside other results.'**
  String get resultUIExplain15Why;

  /// No description provided for @resultUIExplain15Influences.
  ///
  /// In en, this message translates to:
  /// **'Recent illness or inflammation.'**
  String get resultUIExplain15Influences;

  /// No description provided for @resultUIExplain16What.
  ///
  /// In en, this message translates to:
  /// **'Antibodies associated with allergic reactions.'**
  String get resultUIExplain16What;

  /// No description provided for @resultUIExplain16Why.
  ///
  /// In en, this message translates to:
  /// **'Results are assessed alongside symptoms: both a high value without symptoms and a normal value with symptoms can occur.'**
  String get resultUIExplain16Why;

  /// No description provided for @resultUIExplain16Influences.
  ///
  /// In en, this message translates to:
  /// **'Anti-allergy medicines usually do not interfere with the blood test.'**
  String get resultUIExplain16Influences;

  /// No description provided for @resultUIExplain17What.
  ///
  /// In en, this message translates to:
  /// **'An end product of purine metabolism, removed by the kidneys.'**
  String get resultUIExplain17What;

  /// No description provided for @resultUIExplain17Why.
  ///
  /// In en, this message translates to:
  /// **'Higher values can occur with a diet high in meat and alcohol, kidney disorders or certain medicines.'**
  String get resultUIExplain17Why;

  /// No description provided for @resultUIExplain17Influences.
  ///
  /// In en, this message translates to:
  /// **'Meat or alcohol the day before and dehydration.'**
  String get resultUIExplain17Influences;

  /// No description provided for @resultUILatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get resultUILatest;

  /// No description provided for @resultUIPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get resultUIPrevious;

  /// No description provided for @resultUIChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get resultUIChange;

  /// No description provided for @resultUIValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get resultUIValue;

  /// No description provided for @resultUIDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get resultUIDate;

  /// No description provided for @resultUILaboratory.
  ///
  /// In en, this message translates to:
  /// **'Laboratory'**
  String get resultUILaboratory;

  /// No description provided for @resultUIOpenBlank.
  ///
  /// In en, this message translates to:
  /// **'Open lab report'**
  String get resultUIOpenBlank;

  /// No description provided for @resultUIReferenceHelp.
  ///
  /// In en, this message translates to:
  /// **'What does “reference range” mean?'**
  String get resultUIReferenceHelp;

  /// No description provided for @resultUIReferenceBody.
  ///
  /// In en, this message translates to:
  /// **'A reference range is the interval printed next to the result by the laboratory. Being above or below it describes the value and is not a diagnosis. Ranges can differ by laboratory, method, sex and age. Your doctor explains what the result means for you.'**
  String get resultUIReferenceBody;

  /// No description provided for @resultUIShowReference.
  ///
  /// In en, this message translates to:
  /// **'Laboratory reference range'**
  String get resultUIShowReference;

  /// No description provided for @resultUIExplain.
  ///
  /// In en, this message translates to:
  /// **'Explain this indicator'**
  String get resultUIExplain;

  /// No description provided for @resultUIExplanation.
  ///
  /// In en, this message translates to:
  /// **'Indicator reference information'**
  String get resultUIExplanation;

  /// No description provided for @resultUIWhat.
  ///
  /// In en, this message translates to:
  /// **'What it measures'**
  String get resultUIWhat;

  /// No description provided for @resultUIFacts.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get resultUIFacts;

  /// No description provided for @resultUIWhy.
  ///
  /// In en, this message translates to:
  /// **'General associations with values outside the range'**
  String get resultUIWhy;

  /// No description provided for @resultUIInfluences.
  ///
  /// In en, this message translates to:
  /// **'What can affect the result'**
  String get resultUIInfluences;

  /// No description provided for @resultUIQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions to ask your doctor'**
  String get resultUIQuestions;

  /// No description provided for @resultUIQuestionRepeat.
  ///
  /// In en, this message translates to:
  /// **'Should I repeat this test, and when?'**
  String get resultUIQuestionRepeat;

  /// No description provided for @resultUIQuestionContext.
  ///
  /// In en, this message translates to:
  /// **'Could my medicines or a recent illness affect the result?'**
  String get resultUIQuestionContext;

  /// No description provided for @resultUIQuestionMore.
  ///
  /// In en, this message translates to:
  /// **'Are additional tests needed?'**
  String get resultUIQuestionMore;

  /// No description provided for @resultUIExplainNotice.
  ///
  /// In en, this message translates to:
  /// **'This is reference information, not a diagnosis or treatment recommendation. Your doctor explains what the result means for you.'**
  String get resultUIExplainNotice;

  /// No description provided for @resultUIExplainFallback.
  ///
  /// In en, this message translates to:
  /// **'Discuss a result outside the laboratory reference range with your doctor. It does not by itself mean a disease.'**
  String get resultUIExplainFallback;

  /// No description provided for @resultUIInfluencesFallback.
  ///
  /// In en, this message translates to:
  /// **'Preparation for the test, recent illness and medicines.'**
  String get resultUIInfluencesFallback;

  /// No description provided for @resultUINoExplanation.
  ///
  /// In en, this message translates to:
  /// **'Detailed reference information for this indicator will be added later.'**
  String get resultUINoExplanation;

  /// No description provided for @resultUIAddToTests.
  ///
  /// In en, this message translates to:
  /// **'Add to tests to take'**
  String get resultUIAddToTests;

  /// No description provided for @resultUIInTests.
  ///
  /// In en, this message translates to:
  /// **'In tests to take'**
  String get resultUIInTests;

  /// No description provided for @resultUITestsHint.
  ///
  /// In en, this message translates to:
  /// **'Find a nearby laboratory'**
  String get resultUITestsHint;

  /// No description provided for @resultUISelectedHint.
  ///
  /// In en, this message translates to:
  /// **'Select again to remove'**
  String get resultUISelectedHint;

  /// No description provided for @resultUIInterpretedBy.
  ///
  /// In en, this message translates to:
  /// **'Reviewed by'**
  String get resultUIInterpretedBy;

  /// No description provided for @resultUIInDoctorSearch.
  ///
  /// In en, this message translates to:
  /// **'In doctor search'**
  String get resultUIInDoctorSearch;

  /// No description provided for @resultUIFindLabs.
  ///
  /// In en, this message translates to:
  /// **'Find a laboratory →'**
  String get resultUIFindLabs;

  /// No description provided for @resultUIFindDoctors.
  ///
  /// In en, this message translates to:
  /// **'Nearby doctors →'**
  String get resultUIFindDoctors;

  /// No description provided for @resultUISpecialists.
  ///
  /// In en, this message translates to:
  /// **'Specialists who usually review these tests'**
  String get resultUISpecialists;

  /// No description provided for @resultUIFindNearby.
  ///
  /// In en, this message translates to:
  /// **'Find nearby →'**
  String get resultUIFindNearby;

  /// No description provided for @resultUIChooseResult.
  ///
  /// In en, this message translates to:
  /// **'Indicator'**
  String get resultUIChooseResult;

  /// No description provided for @resultUIEmptyAdd.
  ///
  /// In en, this message translates to:
  /// **'Add an analysis'**
  String get resultUIEmptyAdd;

  /// No description provided for @resultUINoNumericDelta.
  ///
  /// In en, this message translates to:
  /// **'Changes are not calculated for comparison or qualitative values.'**
  String get resultUINoNumericDelta;

  /// No description provided for @resultUIReferenceDemo.
  ///
  /// In en, this message translates to:
  /// **'Demonstration data'**
  String get resultUIReferenceDemo;

  /// No description provided for @resultUILatestFact.
  ///
  /// In en, this message translates to:
  /// **'Latest result: {value} {unit}. Laboratory reference range: {reference}.'**
  String resultUILatestFact(String value, String unit, String reference);

  /// No description provided for @resultUIOutsideCount.
  ///
  /// In en, this message translates to:
  /// **'Of {count} samples, {outside} are outside the reference range.'**
  String resultUIOutsideCount(int count, int outside);

  /// No description provided for @resultUIChangeFact.
  ///
  /// In en, this message translates to:
  /// **'Change from the previous sample: {change}.'**
  String resultUIChangeFact(String change);

  /// No description provided for @resultUIGroupFallback.
  ///
  /// In en, this message translates to:
  /// **'An indicator in the “{group}” group.'**
  String resultUIGroupFallback(String group);

  /// No description provided for @resultUISpecialtyPhysician.
  ///
  /// In en, this message translates to:
  /// **'Physician'**
  String get resultUISpecialtyPhysician;

  /// No description provided for @resultUISpecialtyEndocrinologist.
  ///
  /// In en, this message translates to:
  /// **'Endocrinologist'**
  String get resultUISpecialtyEndocrinologist;

  /// No description provided for @resultUISpecialtyHaematologist.
  ///
  /// In en, this message translates to:
  /// **'Haematologist'**
  String get resultUISpecialtyHaematologist;

  /// No description provided for @resultUISpecialtyCardiologist.
  ///
  /// In en, this message translates to:
  /// **'Cardiologist'**
  String get resultUISpecialtyCardiologist;

  /// No description provided for @resultUISpecialtyGastroenterologist.
  ///
  /// In en, this message translates to:
  /// **'Gastroenterologist'**
  String get resultUISpecialtyGastroenterologist;

  /// No description provided for @resultUISpecialtyGynaecologist.
  ///
  /// In en, this message translates to:
  /// **'Gynaecologist'**
  String get resultUISpecialtyGynaecologist;

  /// No description provided for @resultUISpecialtyNephrologist.
  ///
  /// In en, this message translates to:
  /// **'Nephrologist'**
  String get resultUISpecialtyNephrologist;

  /// No description provided for @resultUISpecialtyAllergist.
  ///
  /// In en, this message translates to:
  /// **'Allergist-immunologist'**
  String get resultUISpecialtyAllergist;

  /// No description provided for @resultUISpecialtyUrologist.
  ///
  /// In en, this message translates to:
  /// **'Urologist'**
  String get resultUISpecialtyUrologist;

  /// No description provided for @resultUISpecialtyInfectious.
  ///
  /// In en, this message translates to:
  /// **'Infectious disease specialist'**
  String get resultUISpecialtyInfectious;

  /// No description provided for @resultUISpecialtyRheumatologist.
  ///
  /// In en, this message translates to:
  /// **'Rheumatologist'**
  String get resultUISpecialtyRheumatologist;

  /// No description provided for @resultUISpecialtyOncologist.
  ///
  /// In en, this message translates to:
  /// **'Oncologist'**
  String get resultUISpecialtyOncologist;

  /// No description provided for @summaryPresetAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get summaryPresetAll;

  /// No description provided for @summaryPresetWithData.
  ///
  /// In en, this message translates to:
  /// **'With data'**
  String get summaryPresetWithData;

  /// No description provided for @summaryPresetOutside.
  ///
  /// In en, this message translates to:
  /// **'Outside reference'**
  String get summaryPresetOutside;

  /// No description provided for @summaryPresetNone.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get summaryPresetNone;

  /// No description provided for @summarySelectGroup.
  ///
  /// In en, this message translates to:
  /// **'select all'**
  String get summarySelectGroup;

  /// No description provided for @summaryClearGroup.
  ///
  /// In en, this message translates to:
  /// **'clear'**
  String get summaryClearGroup;

  /// No description provided for @summarySelectionSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the selection. Try saving again.'**
  String get summarySelectionSaveError;

  /// No description provided for @summarySearchFound.
  ///
  /// In en, this message translates to:
  /// **'Found:'**
  String get summarySearchFound;

  /// No description provided for @summarySearchMore.
  ///
  /// In en, this message translates to:
  /// **'And {count} more'**
  String summarySearchMore(int count);

  /// No description provided for @accessDemoNotice.
  ///
  /// In en, this message translates to:
  /// **'Access demonstration. Changes below grant no server permissions and send no notifications.'**
  String get accessDemoNotice;

  /// No description provided for @accessMother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get accessMother;

  /// No description provided for @accessPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get accessPatient;

  /// No description provided for @accessVisitLink.
  ///
  /// In en, this message translates to:
  /// **'Visit link'**
  String get accessVisitLink;

  /// No description provided for @accessPermanent.
  ///
  /// In en, this message translates to:
  /// **'Permanent'**
  String get accessPermanent;

  /// No description provided for @accessOneDay.
  ///
  /// In en, this message translates to:
  /// **'One-time link, 24 h'**
  String get accessOneDay;

  /// No description provided for @accessOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get accessOpen;

  /// No description provided for @accessExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get accessExpired;

  /// No description provided for @accessClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get accessClosed;

  /// No description provided for @accessRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get accessRequested;

  /// No description provided for @accessOpenedDate.
  ///
  /// In en, this message translates to:
  /// **'Access opened: {date}'**
  String accessOpenedDate(String date);

  /// No description provided for @accessClosedDate.
  ///
  /// In en, this message translates to:
  /// **'Access closed: {date}'**
  String accessClosedDate(String date);

  /// No description provided for @accessViewedDate.
  ///
  /// In en, this message translates to:
  /// **'Last viewed: {date}'**
  String accessViewedDate(String date);

  /// No description provided for @accessAnalysisDate.
  ///
  /// In en, this message translates to:
  /// **'Latest analysis: {date}'**
  String accessAnalysisDate(String date);

  /// No description provided for @accessDataHidden.
  ///
  /// In en, this message translates to:
  /// **'Data hidden'**
  String get accessDataHidden;

  /// No description provided for @accessCloseAction.
  ///
  /// In en, this message translates to:
  /// **'Close access'**
  String get accessCloseAction;

  /// No description provided for @accessReopenAction.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get accessReopenAction;

  /// No description provided for @accessViewAction.
  ///
  /// In en, this message translates to:
  /// **'View analyses'**
  String get accessViewAction;

  /// No description provided for @accessRequestAction.
  ///
  /// In en, this message translates to:
  /// **'Request access again'**
  String get accessRequestAction;

  /// No description provided for @accessWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a response'**
  String get accessWaiting;

  /// No description provided for @accessReadOnlyNotice.
  ///
  /// In en, this message translates to:
  /// **'Read only · synthetic example'**
  String get accessReadOnlyNotice;

  /// No description provided for @accessExitView.
  ///
  /// In en, this message translates to:
  /// **'Exit shared view'**
  String get accessExitView;

  /// No description provided for @accessSameDemo.
  ///
  /// In en, this message translates to:
  /// **'All people in this demonstration display the same synthetic data.'**
  String get accessSameDemo;

  /// No description provided for @accessPreviewCount.
  ///
  /// In en, this message translates to:
  /// **'Indicators included: {count}'**
  String accessPreviewCount(int count);

  /// No description provided for @accessPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Specialist preview'**
  String get accessPreviewTitle;

  /// No description provided for @accessHistoryTab.
  ///
  /// In en, this message translates to:
  /// **'Analyses'**
  String get accessHistoryTab;

  /// No description provided for @accessHeight.
  ///
  /// In en, this message translates to:
  /// **'Height, cm'**
  String get accessHeight;

  /// No description provided for @accessCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get accessCity;

  /// No description provided for @uploadContextTitle.
  ///
  /// In en, this message translates to:
  /// **'What happened before this test?'**
  String get uploadContextTitle;

  /// No description provided for @uploadContextIntro.
  ///
  /// In en, this message translates to:
  /// **'Context is kept separately from report recognition. Fill it in now or return later. Leave dates you do not remember blank.'**
  String get uploadContextIntro;

  /// No description provided for @uploadContextDemo.
  ///
  /// In en, this message translates to:
  /// **'Synthetic questionnaire preview. These answers are not imported into your medical records.'**
  String get uploadContextDemo;

  /// No description provided for @uploadContextSampleDate.
  ///
  /// In en, this message translates to:
  /// **'Test date · if known'**
  String get uploadContextSampleDate;

  /// No description provided for @uploadContextRecentIllness.
  ///
  /// In en, this message translates to:
  /// **'Were you ill in the 3 weeks before the test?'**
  String get uploadContextRecentIllness;

  /// No description provided for @uploadContextIllnessName.
  ///
  /// In en, this message translates to:
  /// **'Illness'**
  String get uploadContextIllnessName;

  /// No description provided for @uploadContextAntibiotics.
  ///
  /// In en, this message translates to:
  /// **'Antibiotics · if taken'**
  String get uploadContextAntibiotics;

  /// No description provided for @uploadContextCurrentMedicines.
  ///
  /// In en, this message translates to:
  /// **'Current medicines and supplements'**
  String get uploadContextCurrentMedicines;

  /// No description provided for @uploadContextMedicineHint.
  ///
  /// In en, this message translates to:
  /// **'Uncheck medicines you no longer take. Enter the test date above to record the end of a course.'**
  String get uploadContextMedicineHint;

  /// No description provided for @uploadContextNewMedicine.
  ///
  /// In en, this message translates to:
  /// **'+ Started a new medicine'**
  String get uploadContextNewMedicine;

  /// No description provided for @uploadContextWeight.
  ///
  /// In en, this message translates to:
  /// **'Current weight'**
  String get uploadContextWeight;

  /// No description provided for @uploadContextWeightValue.
  ///
  /// In en, this message translates to:
  /// **'Weight, kg · optional'**
  String get uploadContextWeightValue;

  /// No description provided for @uploadContextFasting.
  ///
  /// In en, this message translates to:
  /// **'Was this a fasting test?'**
  String get uploadContextFasting;

  /// No description provided for @uploadContextUnusual.
  ///
  /// In en, this message translates to:
  /// **'Anything unusual beforehand?'**
  String get uploadContextUnusual;

  /// No description provided for @uploadContextNote.
  ///
  /// In en, this message translates to:
  /// **'Exercise, alcohol, stress, lack of sleep'**
  String get uploadContextNote;

  /// No description provided for @uploadContextYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get uploadContextYes;

  /// No description provided for @uploadContextSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the draft on this device. Retry before closing.'**
  String get uploadContextSaveFailed;

  /// No description provided for @uploadContextConfirmFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm the context. The draft is kept; review it and retry.'**
  String get uploadContextConfirmFailed;

  /// No description provided for @uploadContextConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Context confirmed on this device.'**
  String get uploadContextConfirmed;

  /// No description provided for @uploadContextDraftNotice.
  ///
  /// In en, this message translates to:
  /// **'Saving a draft does not add records to medical history. Confirmation is a separate action.'**
  String get uploadContextDraftNotice;

  /// No description provided for @uploadContextSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get uploadContextSaveDraft;

  /// No description provided for @uploadContextDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved on this device'**
  String get uploadContextDraftSaved;

  /// No description provided for @uploadContextConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm context'**
  String get uploadContextConfirm;

  /// No description provided for @visitReasonPreHospital.
  ///
  /// In en, this message translates to:
  /// **'Before hospital admission or surgery'**
  String get visitReasonPreHospital;

  /// No description provided for @visitReasonOccupational.
  ///
  /// In en, this message translates to:
  /// **'Occupational examination'**
  String get visitReasonOccupational;

  /// No description provided for @visitReasonSelf.
  ///
  /// In en, this message translates to:
  /// **'Personal check'**
  String get visitReasonSelf;

  /// No description provided for @visitReasonCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom reason'**
  String get visitReasonCustom;

  /// No description provided for @visitReasonCustomHint.
  ///
  /// In en, this message translates to:
  /// **'For example: a health retreat in March'**
  String get visitReasonCustomHint;

  /// No description provided for @visitReasonRememberHint.
  ///
  /// In en, this message translates to:
  /// **'Custom reasons are kept so you can choose them with one tap next time.'**
  String get visitReasonRememberHint;

  /// No description provided for @visitReasonPreviewOnly.
  ///
  /// In en, this message translates to:
  /// **'Reasons in this preview are kept only until the app closes.'**
  String get visitReasonPreviewOnly;

  /// No description provided for @visitReasonExplanation.
  ///
  /// In en, this message translates to:
  /// **'Choose why the tests were taken to find results from health retreats, routine examinations or hospital stays.'**
  String get visitReasonExplanation;

  /// No description provided for @visitReasonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear reason'**
  String get visitReasonClear;

  /// No description provided for @uploadContextResume.
  ///
  /// In en, this message translates to:
  /// **'Test context'**
  String get uploadContextResume;

  /// No description provided for @uploadContextOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the context. The attachment remains selected; try again.'**
  String get uploadContextOpenFailed;

  /// No description provided for @resultUIFilterName.
  ///
  /// In en, this message translates to:
  /// **'Filter by name'**
  String get resultUIFilterName;

  /// No description provided for @plannedResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'From your indicator list'**
  String get plannedResultsTitle;

  /// No description provided for @plannedResultFind.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get plannedResultFind;

  /// No description provided for @plannedResultRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get plannedResultRemove;

  /// No description provided for @resultUIValidityFourteenDays.
  ///
  /// In en, this message translates to:
  /// **'14 days'**
  String get resultUIValidityFourteenDays;

  /// No description provided for @resultUIValidityMonth.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get resultUIValidityMonth;

  /// No description provided for @resultUIValidityCommon.
  ///
  /// In en, this message translates to:
  /// **'usually 10–14 days, sometimes up to 30 for an outpatient appointment'**
  String get resultUIValidityCommon;

  /// No description provided for @resultUIValidityBiochemistry.
  ///
  /// In en, this message translates to:
  /// **'biochemistry: usually 10–14 days, sometimes up to 30 for an outpatient appointment'**
  String get resultUIValidityBiochemistry;

  /// No description provided for @resultUIValidityInfections.
  ///
  /// In en, this message translates to:
  /// **'no more than a month before hospital admission; sometimes up to three months for other purposes'**
  String get resultUIValidityInfections;

  /// No description provided for @resultUIValidityDemo.
  ///
  /// In en, this message translates to:
  /// **'Demonstration reference'**
  String get resultUIValidityDemo;

  /// No description provided for @resultUIRenewSystem.
  ///
  /// In en, this message translates to:
  /// **'Repeat tests: find nearby laboratories →'**
  String get resultUIRenewSystem;

  /// No description provided for @resultUIPrimaryCareHelp.
  ///
  /// In en, this message translates to:
  /// **'A physician can help clarify the problem, choose another specialist and plan an examination.'**
  String get resultUIPrimaryCareHelp;

  /// No description provided for @resultUIAlso0.
  ///
  /// In en, this message translates to:
  /// **'dietitian, cardiologist, neurologist, psychiatrist'**
  String get resultUIAlso0;

  /// No description provided for @resultUIAlsoAlmostAll.
  ///
  /// In en, this message translates to:
  /// **'reviewed by almost all specialists'**
  String get resultUIAlsoAlmostAll;

  /// No description provided for @resultUIAlso2.
  ///
  /// In en, this message translates to:
  /// **'dietitian, neurologist, phlebologist, ophthalmologist'**
  String get resultUIAlso2;

  /// No description provided for @resultUIAlso3.
  ///
  /// In en, this message translates to:
  /// **'dietitian, neurologist, psychiatrist, cardiologist'**
  String get resultUIAlso3;

  /// No description provided for @resultUIAlso5.
  ///
  /// In en, this message translates to:
  /// **'neurologist, orthopedic trauma surgeon'**
  String get resultUIAlso5;

  /// No description provided for @resultUIAlso6.
  ///
  /// In en, this message translates to:
  /// **'physician, dermatologist, pulmonologist'**
  String get resultUIAlso6;

  /// No description provided for @resultUIAlso7.
  ///
  /// In en, this message translates to:
  /// **'cardiologist, neurologist, paediatrician'**
  String get resultUIAlso7;

  /// No description provided for @resultUIAlso8.
  ///
  /// In en, this message translates to:
  /// **'neurologist'**
  String get resultUIAlso8;

  /// No description provided for @resultUIAlso9.
  ///
  /// In en, this message translates to:
  /// **'rheumatologist, neurologist'**
  String get resultUIAlso9;

  /// No description provided for @resultUIAlso10.
  ///
  /// In en, this message translates to:
  /// **'surgeon, oncologist, dentist'**
  String get resultUIAlso10;

  /// No description provided for @resultUIAlso12.
  ///
  /// In en, this message translates to:
  /// **'the treating doctor before surgery, surgeon'**
  String get resultUIAlso12;

  /// No description provided for @resultUIAlso13.
  ///
  /// In en, this message translates to:
  /// **'neurologist, orthopedic trauma surgeon'**
  String get resultUIAlso13;

  /// No description provided for @resultUIAlso14.
  ///
  /// In en, this message translates to:
  /// **'neurologist, psychiatrist, surgeon before surgery'**
  String get resultUIAlso14;

  /// No description provided for @resultUIAlso15.
  ///
  /// In en, this message translates to:
  /// **'surgeon'**
  String get resultUIAlso15;

  /// No description provided for @resultUIHighShort.
  ///
  /// In en, this message translates to:
  /// **'high'**
  String get resultUIHighShort;

  /// No description provided for @resultUILowShort.
  ///
  /// In en, this message translates to:
  /// **'low'**
  String get resultUILowShort;

  /// No description provided for @resultUIValidityDescription.
  ///
  /// In en, this message translates to:
  /// **'The demonstration lists {duration} for admission and surgery: {details}. The clinic specifies the exact period.'**
  String resultUIValidityDescription(String duration, String details);

  /// No description provided for @resultUILastSample.
  ///
  /// In en, this message translates to:
  /// **'Latest sample: {date}.'**
  String resultUILastSample(String date);

  /// No description provided for @resultUIAlsoSpecialists.
  ///
  /// In en, this message translates to:
  /// **'Also reviewed by: {names}.'**
  String resultUIAlsoSpecialists(String names);

  /// System picker modal title from index.html openSysPick.
  ///
  /// In en, this message translates to:
  /// **'Which systems to show'**
  String get summaryPickerTitle;

  /// Sticky system-picker footer; selection is saved on each change.
  ///
  /// In en, this message translates to:
  /// **'Selected {count} of {total}. We’ll remember your choice.'**
  String summaryPickerCount(int count, int total);

  /// No description provided for @summaryPickerDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get summaryPickerDone;

  /// Compact system-picker subtitle for a system with source measures.
  ///
  /// In en, this message translates to:
  /// **'{count} measures'**
  String summaryPickerIndicators(int count);

  /// No description provided for @summaryPickerNoData.
  ///
  /// In en, this message translates to:
  /// **'no data'**
  String get summaryPickerNoData;

  /// No description provided for @summaryPickerOutside.
  ///
  /// In en, this message translates to:
  /// **'outside reference'**
  String get summaryPickerOutside;

  /// Compact visible count for narrow or large-text system picker. The full saved-selection message remains its semantic label.
  ///
  /// In en, this message translates to:
  /// **'{count}/{total}'**
  String summaryPickerCountCompact(int count, int total);

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @homeClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get homeClassic;

  /// No description provided for @homePersonal.
  ///
  /// In en, this message translates to:
  /// **'My dashboard'**
  String get homePersonal;

  /// No description provided for @homeWidgets.
  ///
  /// In en, this message translates to:
  /// **'My widgets'**
  String get homeWidgets;

  /// No description provided for @homeConfigure.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get homeConfigure;

  /// No description provided for @homeConfigureTitle.
  ///
  /// In en, this message translates to:
  /// **'Add widgets'**
  String get homeConfigureTitle;

  /// No description provided for @homeOtherWidgets.
  ///
  /// In en, this message translates to:
  /// **'Other widgets'**
  String get homeOtherWidgets;

  /// No description provided for @homeWidgetsTab.
  ///
  /// In en, this message translates to:
  /// **'Widgets'**
  String get homeWidgetsTab;

  /// No description provided for @homeMetricsTab.
  ///
  /// In en, this message translates to:
  /// **'Indicators'**
  String get homeMetricsTab;

  /// No description provided for @homeChart.
  ///
  /// In en, this message translates to:
  /// **'Chart'**
  String get homeChart;

  /// No description provided for @homeTwoVisits.
  ///
  /// In en, this message translates to:
  /// **'Last two tests'**
  String get homeTwoVisits;

  /// No description provided for @homeOrder.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get homeOrder;

  /// No description provided for @homeOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Drag a widget by its handle or use the arrow buttons.'**
  String get homeOrderHint;

  /// No description provided for @homeDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get homeDone;

  /// No description provided for @homeMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get homeMoveUp;

  /// No description provided for @homeMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get homeMoveDown;

  /// No description provided for @homeAddWidgetsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the indicators and systems you want to see on Home.'**
  String get homeAddWidgetsHint;

  /// No description provided for @homeSettingsError.
  ///
  /// In en, this message translates to:
  /// **'Could not save Home settings. Try again.'**
  String get homeSettingsError;

  /// No description provided for @homeFirstAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Add your first test'**
  String get homeFirstAnalysis;

  /// No description provided for @homeFirstAnalysisHint.
  ///
  /// In en, this message translates to:
  /// **'Use a photo or PDF, including a previous test. After a second test, you can see changes over time.'**
  String get homeFirstAnalysisHint;

  /// No description provided for @homeFillProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete profile'**
  String get homeFillProfile;

  /// No description provided for @homeProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Sex, age and height'**
  String get homeProfileHint;

  /// No description provided for @homeEventHint.
  ///
  /// In en, this message translates to:
  /// **'Illness, symptom or medication'**
  String get homeEventHint;

  /// No description provided for @homeMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get homeMore;

  /// No description provided for @homeProfileMenu.
  ///
  /// In en, this message translates to:
  /// **'Profile menu'**
  String get homeProfileMenu;

  /// No description provided for @homeNoNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get homeNoNotifications;

  /// No description provided for @homeExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand card'**
  String get homeExpand;

  /// No description provided for @homeCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse card'**
  String get homeCollapse;

  /// No description provided for @homeHelp.
  ///
  /// In en, this message translates to:
  /// **'How to use My dashboard'**
  String get homeHelp;

  /// No description provided for @homeGuideConfigure.
  ///
  /// In en, this message translates to:
  /// **'Choose widgets and indicators for Home. Each system can show a chart or compare its last two tests.'**
  String get homeGuideConfigure;

  /// No description provided for @homeGuideExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand a system card to see more indicators. Select its name to open details.'**
  String get homeGuideExpand;

  /// No description provided for @homeGuideOrder.
  ///
  /// In en, this message translates to:
  /// **'Open Reorder to move the cards.'**
  String get homeGuideOrder;

  /// No description provided for @homeGuideEmpty.
  ///
  /// In en, this message translates to:
  /// **'After your first entry, you can choose widgets for My dashboard.'**
  String get homeGuideEmpty;

  /// No description provided for @homeEmailImport.
  ///
  /// In en, this message translates to:
  /// **'Send by email'**
  String get homeEmailImport;

  /// No description provided for @homeEmailImportHint.
  ///
  /// In en, this message translates to:
  /// **'Copy the sample address to try forwarding a test message.'**
  String get homeEmailImportHint;

  /// No description provided for @profilePartiallyFilled.
  ///
  /// In en, this message translates to:
  /// **'Partially complete'**
  String get profilePartiallyFilled;

  /// No description provided for @profileNotFilled.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get profileNotFilled;

  /// No description provided for @resultQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question for a doctor'**
  String get resultQuestion;

  /// No description provided for @resultQuestionSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved for the doctor'**
  String get resultQuestionSaved;

  /// No description provided for @directoryDoctorQuestions.
  ///
  /// In en, this message translates to:
  /// **'My questions for the doctor'**
  String get directoryDoctorQuestions;

  /// No description provided for @uploadNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Review needed'**
  String get uploadNeedsReview;

  /// No description provided for @homeConfigureFromSettings.
  ///
  /// In en, this message translates to:
  /// **'Customize Home'**
  String get homeConfigureFromSettings;

  /// No description provided for @introductionExampleBody.
  ///
  /// In en, this message translates to:
  /// **'After a second test, you can compare the results. Open the example to see the table and charts.'**
  String get introductionExampleBody;

  /// No description provided for @introductionDiaryBody.
  ///
  /// In en, this message translates to:
  /// **'Record glucose, blood pressure and sleep. Repeated readings appear in the diary widget charts.'**
  String get introductionDiaryBody;

  /// No description provided for @introductionEventBody.
  ///
  /// In en, this message translates to:
  /// **'Add an illness, symptom or medication course to see what happened between tests.'**
  String get introductionEventBody;

  /// No description provided for @captureDictationConsent.
  ///
  /// In en, this message translates to:
  /// **'Your browser will request microphone access and may send the audio to its speech service. You can review and edit the transcript in the text field.'**
  String get captureDictationConsent;

  /// No description provided for @captureDictationActive.
  ///
  /// In en, this message translates to:
  /// **'Browser dictation is running.'**
  String get captureDictationActive;

  /// No description provided for @captureDictationStop.
  ///
  /// In en, this message translates to:
  /// **'Stop dictation'**
  String get captureDictationStop;

  /// No description provided for @captureDictationFailed.
  ///
  /// In en, this message translates to:
  /// **'Dictation is unavailable. Check microphone access or type your story.'**
  String get captureDictationFailed;

  /// No description provided for @directoryOtherDoctors.
  ///
  /// In en, this message translates to:
  /// **'Other doctors nearby'**
  String get directoryOtherDoctors;

  /// No description provided for @directoryAllDoctorsNearby.
  ///
  /// In en, this message translates to:
  /// **'All doctors nearby'**
  String get directoryAllDoctorsNearby;

  /// No description provided for @directoryDoctorResults.
  ///
  /// In en, this message translates to:
  /// **'Doctors nearby: {count}'**
  String directoryDoctorResults(int count);

  /// No description provided for @directoryExampleDoctorNote.
  ///
  /// In en, this message translates to:
  /// **'Example doctors and prices are illustrative. Book on the clinic\'s website.'**
  String get directoryExampleDoctorNote;

  /// No description provided for @exampleContactsSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in to the example. The data is stored on this device.'**
  String get exampleContactsSignedIn;

  /// No description provided for @exampleContactsSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the example contact details.'**
  String get exampleContactsSaveError;

  /// No description provided for @exampleNotificationsLocal.
  ///
  /// In en, this message translates to:
  /// **'The example does not send notifications.'**
  String get exampleNotificationsLocal;

  /// No description provided for @directoryInitialAppointment.
  ///
  /// In en, this message translates to:
  /// **'initial consultation'**
  String get directoryInitialAppointment;

  /// No description provided for @directoryResearchReference.
  ///
  /// In en, this message translates to:
  /// **'Test reference →'**
  String get directoryResearchReference;

  /// No description provided for @directoryBalanced.
  ///
  /// In en, this message translates to:
  /// **'Best balance'**
  String get directoryBalanced;

  /// No description provided for @directoryCheapest.
  ///
  /// In en, this message translates to:
  /// **'Lowest price'**
  String get directoryCheapest;

  /// No description provided for @demoLabDefaultAddress.
  ///
  /// In en, this message translates to:
  /// **'Saint Petersburg, Marata Street'**
  String get demoLabDefaultAddress;

  /// No description provided for @demoLabLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Where are you?'**
  String get demoLabLocationTitle;

  /// No description provided for @demoLabLocationNote.
  ///
  /// In en, this message translates to:
  /// **'This address is used in the example. Distances and travel times are illustrative.'**
  String get demoLabLocationNote;

  /// No description provided for @demoLabAddressField.
  ///
  /// In en, this message translates to:
  /// **'City, street'**
  String get demoLabAddressField;

  /// No description provided for @demoLabSearch.
  ///
  /// In en, this message translates to:
  /// **'Find a test, for example ferritin'**
  String get demoLabSearch;

  /// No description provided for @demoLabUseSamplePosition.
  ///
  /// In en, this message translates to:
  /// **'Use the demo location'**
  String get demoLabUseSamplePosition;

  /// No description provided for @demoLabSamplePosition.
  ///
  /// In en, this message translates to:
  /// **'Saint Petersburg, demo location'**
  String get demoLabSamplePosition;

  /// No description provided for @demoLabApplyAddress.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get demoLabApplyAddress;

  /// No description provided for @demoLabAddressSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the example address. Try again.'**
  String get demoLabAddressSaveFailed;

  /// No description provided for @demoLabAroundClock.
  ///
  /// In en, this message translates to:
  /// **'open 24 hours'**
  String get demoLabAroundClock;

  /// No description provided for @demoLabSameDay.
  ///
  /// In en, this message translates to:
  /// **'on the day of the test'**
  String get demoLabSameDay;

  /// No description provided for @demoLabOneDay.
  ///
  /// In en, this message translates to:
  /// **'in 1 day'**
  String get demoLabOneDay;

  /// No description provided for @demoLabOneToTwoDays.
  ///
  /// In en, this message translates to:
  /// **'in 1–2 days'**
  String get demoLabOneToTwoDays;

  /// No description provided for @demoLabTwoDays.
  ///
  /// In en, this message translates to:
  /// **'in 2 days'**
  String get demoLabTwoDays;

  /// No description provided for @demoLabResultTime.
  ///
  /// In en, this message translates to:
  /// **'results {time}'**
  String demoLabResultTime(String time);

  /// No description provided for @demoLabPriceBreakdown.
  ///
  /// In en, this message translates to:
  /// **'tests {tests} ₽ + blood draw {draw} ₽'**
  String demoLabPriceBreakdown(String tests, String draw);

  /// No description provided for @demoLabDistance.
  ///
  /// In en, this message translates to:
  /// **'{distance} km'**
  String demoLabDistance(String distance);

  /// No description provided for @demoLabTravelTime.
  ///
  /// In en, this message translates to:
  /// **'~{minutes} min travel time'**
  String demoLabTravelTime(int minutes);

  /// No description provided for @demoOtherLabs.
  ///
  /// In en, this message translates to:
  /// **'Other labs nearby'**
  String get demoOtherLabs;

  /// No description provided for @demoLabOffersNote.
  ///
  /// In en, this message translates to:
  /// **'Labs, prices, opening hours and turnaround times are illustrative. Use the live directory to check details or book with the lab.'**
  String get demoLabOffersNote;

  /// No description provided for @directorySoonest.
  ///
  /// In en, this message translates to:
  /// **'Earliest appointment'**
  String get directorySoonest;

  /// No description provided for @directoryAppointment.
  ///
  /// In en, this message translates to:
  /// **'Next appointment: {slot}'**
  String directoryAppointment(String slot);

  /// No description provided for @directoryCheckWebsite.
  ///
  /// In en, this message translates to:
  /// **'check the clinic website'**
  String get directoryCheckWebsite;

  /// No description provided for @directoryBookWebsite.
  ///
  /// In en, this message translates to:
  /// **'Book on the clinic website'**
  String get directoryBookWebsite;

  /// No description provided for @directoryDemoBooking.
  ///
  /// In en, this message translates to:
  /// **'This example shows booking on the {clinic} website. The clinic, prices and times are for demonstration.'**
  String directoryDemoBooking(String clinic);

  /// No description provided for @homeTwoVisitsShort.
  ///
  /// In en, this message translates to:
  /// **'2 tests'**
  String get homeTwoVisitsShort;

  /// No description provided for @homeOnScreen.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get homeOnScreen;

  /// No description provided for @homeAboveRange.
  ///
  /// In en, this message translates to:
  /// **'Above reference'**
  String get homeAboveRange;

  /// No description provided for @homeAllWithinReference.
  ///
  /// In en, this message translates to:
  /// **'Within reference limits'**
  String get homeAllWithinReference;

  /// No description provided for @homeWithinReference.
  ///
  /// In en, this message translates to:
  /// **'within reference'**
  String get homeWithinReference;

  /// No description provided for @homeOutsideReference.
  ///
  /// In en, this message translates to:
  /// **'{count} outside reference limits'**
  String homeOutsideReference(int count);

  /// No description provided for @homeReferenceMissing.
  ///
  /// In en, this message translates to:
  /// **'no reference'**
  String get homeReferenceMissing;

  /// No description provided for @homeHasResults.
  ///
  /// In en, this message translates to:
  /// **'Results available'**
  String get homeHasResults;

  /// No description provided for @homeBelowRange.
  ///
  /// In en, this message translates to:
  /// **'Below reference'**
  String get homeBelowRange;

  /// No description provided for @homeGuideSpecialWidget.
  ///
  /// In en, this message translates to:
  /// **'Select the diary, events or history to add them to Home.'**
  String get homeGuideSpecialWidget;

  /// No description provided for @homeGuidePickMetric.
  ///
  /// In en, this message translates to:
  /// **'Search by indicator name and select it.'**
  String get homeGuidePickMetric;

  /// No description provided for @homeGuideFormat.
  ///
  /// In en, this message translates to:
  /// **'Try switching between a chart and the last two tests.'**
  String get homeGuideFormat;

  /// No description provided for @homeGuideVisibility.
  ///
  /// In en, this message translates to:
  /// **'Use Show to add a system card to Home.'**
  String get homeGuideVisibility;

  /// No description provided for @homeGuideSave.
  ///
  /// In en, this message translates to:
  /// **'Select Done to save the widgets.'**
  String get homeGuideSave;

  /// No description provided for @homeAllSystemIndicators.
  ///
  /// In en, this message translates to:
  /// **'All system indicators'**
  String get homeAllSystemIndicators;

  /// No description provided for @homeGuideOpenMetrics.
  ///
  /// In en, this message translates to:
  /// **'Open Indicators to search for a test.'**
  String get homeGuideOpenMetrics;

  /// No description provided for @homeGuideMove.
  ///
  /// In en, this message translates to:
  /// **'Use an arrow or drag a card to move it. The new order saves immediately.'**
  String get homeGuideMove;

  /// No description provided for @homeSystolic.
  ///
  /// In en, this message translates to:
  /// **'Systolic'**
  String get homeSystolic;

  /// No description provided for @homeDiastolic.
  ///
  /// In en, this message translates to:
  /// **'Diastolic'**
  String get homeDiastolic;

  /// No description provided for @historyDynamics.
  ///
  /// In en, this message translates to:
  /// **'Analysis trends'**
  String get historyDynamics;

  /// No description provided for @historyNoVisits.
  ///
  /// In en, this message translates to:
  /// **'Confirmed results will appear here.'**
  String get historyNoVisits;

  /// No description provided for @historyNoVisitsInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No visits in this period. Choose another date range.'**
  String get historyNoVisitsInPeriod;

  /// No description provided for @historyShareReport.
  ///
  /// In en, this message translates to:
  /// **'Share analyses'**
  String get historyShareReport;

  /// No description provided for @historyFilterClose.
  ///
  /// In en, this message translates to:
  /// **'Close date filters'**
  String get historyFilterClose;

  /// No description provided for @historyFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get historyFilters;

  /// No description provided for @historyFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'History filters'**
  String get historyFilterTitle;

  /// No description provided for @historyFilterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get historyFilterApply;

  /// No description provided for @historyBetweenVisits.
  ///
  /// In en, this message translates to:
  /// **'Events between visits'**
  String get historyBetweenVisits;

  /// No description provided for @supportMeasurement.
  ///
  /// In en, this message translates to:
  /// **'New measurement type'**
  String get supportMeasurement;

  /// No description provided for @supportSuggestMeasurement.
  ///
  /// In en, this message translates to:
  /// **'Suggest a measurement type'**
  String get supportSuggestMeasurement;

  /// No description provided for @supportDeleteData.
  ///
  /// In en, this message translates to:
  /// **'Delete all my data'**
  String get supportDeleteData;

  /// No description provided for @supportDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Prepare a request for support and include an email address for the reply.'**
  String get supportDeleteBody;

  /// No description provided for @supportDeleteTemplate.
  ///
  /// In en, this message translates to:
  /// **'Please delete all my data and tell me the outcome.'**
  String get supportDeleteTemplate;

  /// No description provided for @supportLocalDraft.
  ///
  /// In en, this message translates to:
  /// **'This form saves a draft on this device.'**
  String get supportLocalDraft;

  /// No description provided for @supportSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get supportSaveDraft;

  /// No description provided for @supportDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved on this device.'**
  String get supportDraftSaved;

  /// No description provided for @supportDraftError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the draft. Copy your message and try again.'**
  String get supportDraftError;

  /// No description provided for @supportDraftLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the saved draft.'**
  String get supportDraftLoadError;

  /// No description provided for @supportReplyEmail.
  ///
  /// In en, this message translates to:
  /// **'Reply email'**
  String get supportReplyEmail;

  /// No description provided for @supportCheckEmail.
  ///
  /// In en, this message translates to:
  /// **'Check the email address.'**
  String get supportCheckEmail;

  /// No description provided for @shareSendLink.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get shareSendLink;

  /// No description provided for @shareSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get shareSend;

  /// No description provided for @sharePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get sharePageTitle;

  /// No description provided for @shareOpenExample.
  ///
  /// In en, this message translates to:
  /// **'Open sample report'**
  String get shareOpenExample;

  /// No description provided for @shareOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the sample. Copy the link to open it.'**
  String get shareOpenFailed;

  /// No description provided for @sharePublicSampleNote.
  ///
  /// In en, this message translates to:
  /// **'The link opens a synthetic sample report.'**
  String get sharePublicSampleNote;

  /// No description provided for @accountLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of your account?'**
  String get accountLogoutTitle;

  /// No description provided for @accountLogoutBody.
  ///
  /// In en, this message translates to:
  /// **'You can sign in again to use cloud features on this device.'**
  String get accountLogoutBody;

  /// No description provided for @demoLogin.
  ///
  /// In en, this message translates to:
  /// **'Demo sign-in'**
  String get demoLogin;

  /// No description provided for @demoLoginExplanation.
  ///
  /// In en, this message translates to:
  /// **'Use a test phone number or email. Messages are not sent.'**
  String get demoLoginExplanation;

  /// No description provided for @demoLoginByPhone.
  ///
  /// In en, this message translates to:
  /// **'By phone'**
  String get demoLoginByPhone;

  /// No description provided for @demoLoginByEmail.
  ///
  /// In en, this message translates to:
  /// **'By email'**
  String get demoLoginByEmail;

  /// No description provided for @demoLoginGetCode.
  ///
  /// In en, this message translates to:
  /// **'Get code'**
  String get demoLoginGetCode;

  /// No description provided for @demoLoginCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Test code: 123456.'**
  String get demoLoginCodeHint;

  /// No description provided for @demoLoginWrongCode.
  ///
  /// In en, this message translates to:
  /// **'Check the code and try again.'**
  String get demoLoginWrongCode;

  /// No description provided for @demoLoginBadPhone.
  ///
  /// In en, this message translates to:
  /// **'Check the phone number.'**
  String get demoLoginBadPhone;

  /// No description provided for @demoLoginEditContact.
  ///
  /// In en, this message translates to:
  /// **'Change contact'**
  String get demoLoginEditContact;

  /// No description provided for @demoLoginResendCode.
  ///
  /// In en, this message translates to:
  /// **'Get code again'**
  String get demoLoginResendCode;

  /// No description provided for @demoLoginSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in to the demo'**
  String get demoLoginSignedIn;

  /// No description provided for @demoLoginSharedPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view the sample incoming access list.'**
  String get demoLoginSharedPrompt;

  /// No description provided for @labVisitSource.
  ///
  /// In en, this message translates to:
  /// **'Laboratory or clinic'**
  String get labVisitSource;

  /// No description provided for @labVisitAddIndicator.
  ///
  /// In en, this message translates to:
  /// **'Add indicator'**
  String get labVisitAddIndicator;

  /// No description provided for @labVisitRemoveIndicator.
  ///
  /// In en, this message translates to:
  /// **'Remove indicator'**
  String get labVisitRemoveIndicator;

  /// No description provided for @labVisitReferenceType.
  ///
  /// In en, this message translates to:
  /// **'Reference from the report'**
  String get labVisitReferenceType;

  /// No description provided for @labVisitReferenceBoth.
  ///
  /// In en, this message translates to:
  /// **'Lower and upper bounds'**
  String get labVisitReferenceBoth;

  /// No description provided for @labVisitReferenceLower.
  ///
  /// In en, this message translates to:
  /// **'Lower bound only'**
  String get labVisitReferenceLower;

  /// No description provided for @labVisitReferenceUpper.
  ///
  /// In en, this message translates to:
  /// **'Upper bound only'**
  String get labVisitReferenceUpper;

  /// No description provided for @labVisitReferenceText.
  ///
  /// In en, this message translates to:
  /// **'Text or unavailable'**
  String get labVisitReferenceText;

  /// No description provided for @labVisitLower.
  ///
  /// In en, this message translates to:
  /// **'Lower bound'**
  String get labVisitLower;

  /// No description provided for @labVisitUpper.
  ///
  /// In en, this message translates to:
  /// **'Upper bound'**
  String get labVisitUpper;

  /// No description provided for @labVisitReferenceOrder.
  ///
  /// In en, this message translates to:
  /// **'The upper bound must be at least the lower bound.'**
  String get labVisitReferenceOrder;

  /// No description provided for @labVisitConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm results'**
  String get labVisitConfirmTitle;

  /// No description provided for @labVisitConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Check values, units and reference ranges against the original before saving.'**
  String get labVisitConfirmBody;

  /// No description provided for @labVisitConfirmSave.
  ///
  /// In en, this message translates to:
  /// **'Confirm and save'**
  String get labVisitConfirmSave;

  /// No description provided for @labVisitDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this lab visit?'**
  String get labVisitDeleteTitle;

  /// No description provided for @labVisitDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'All results from this visit will disappear from history and charts.'**
  String get labVisitDeleteBody;

  /// No description provided for @labVisitSaved.
  ///
  /// In en, this message translates to:
  /// **'Lab visit saved'**
  String get labVisitSaved;

  /// No description provided for @diaryTrends.
  ///
  /// In en, this message translates to:
  /// **'Measurement trends'**
  String get diaryTrends;

  /// No description provided for @homeEmailCopied.
  ///
  /// In en, this message translates to:
  /// **'Sample address copied. Paste it into the To field when forwarding a test message.'**
  String get homeEmailCopied;

  /// No description provided for @demoLoginCode.
  ///
  /// In en, this message translates to:
  /// **'Test code'**
  String get demoLoginCode;

  /// No description provided for @originalsPreview.
  ///
  /// In en, this message translates to:
  /// **'Open original'**
  String get originalsPreview;

  /// No description provided for @originalsRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this attachment?'**
  String get originalsRemoveTitle;

  /// No description provided for @originalsRemoveInUse.
  ///
  /// In en, this message translates to:
  /// **'This attachment has a processing history or cloud copy.'**
  String get originalsRemoveInUse;

  /// No description provided for @originalsRemoved.
  ///
  /// In en, this message translates to:
  /// **'Attachment deleted'**
  String get originalsRemoved;

  /// No description provided for @demoLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get demoLogout;

  /// No description provided for @labVisitTime.
  ///
  /// In en, this message translates to:
  /// **'Time (optional)'**
  String get labVisitTime;

  /// No description provided for @labVisitTimeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter time as HH:MM.'**
  String get labVisitTimeInvalid;

  /// No description provided for @labVisitEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your uploaded lab reports will appear here.'**
  String get labVisitEmpty;

  /// No description provided for @labVisitManage.
  ///
  /// In en, this message translates to:
  /// **'Manage records'**
  String get labVisitManage;

  /// No description provided for @labVisitInputMethod.
  ///
  /// In en, this message translates to:
  /// **'Added via'**
  String get labVisitInputMethod;

  /// No description provided for @labVisitFromManual.
  ///
  /// In en, this message translates to:
  /// **'Manual entry'**
  String get labVisitFromManual;

  /// No description provided for @labVisitFromFile.
  ///
  /// In en, this message translates to:
  /// **'Lab report'**
  String get labVisitFromFile;

  /// No description provided for @labVisitEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter results manually'**
  String get labVisitEntryTitle;

  /// No description provided for @labVisitSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get labVisitSourceLabel;

  /// No description provided for @labVisitDate.
  ///
  /// In en, this message translates to:
  /// **'Sample date'**
  String get labVisitDate;

  /// No description provided for @labVisitIndicators.
  ///
  /// In en, this message translates to:
  /// **'Indicators'**
  String get labVisitIndicators;

  /// No description provided for @labVisitIndicator.
  ///
  /// In en, this message translates to:
  /// **'Indicator'**
  String get labVisitIndicator;

  /// No description provided for @labVisitAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Additional details'**
  String get labVisitAdvanced;

  /// No description provided for @labVisitSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get labVisitSave;

  /// No description provided for @labVisitFromExample.
  ///
  /// In en, this message translates to:
  /// **'The results you enter will be saved to your own history on this device.'**
  String get labVisitFromExample;

  /// No description provided for @labVisitDefaultProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get labVisitDefaultProfile;

  /// No description provided for @labVisitManualHint.
  ///
  /// In en, this message translates to:
  /// **'Copy the values from the lab report'**
  String get labVisitManualHint;

  /// No description provided for @labVisitValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get labVisitValue;

  /// No description provided for @labVisitUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit of measure'**
  String get labVisitUnit;

  /// No description provided for @labVisitIndicatorHint.
  ///
  /// In en, this message translates to:
  /// **'Start typing a name'**
  String get labVisitIndicatorHint;

  /// No description provided for @labVisitUnitHint.
  ///
  /// In en, this message translates to:
  /// **'For example, mmol/L'**
  String get labVisitUnitHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
