// Flutter 3.50 gen_l10n still emits deprecated compatibility delegates.
// Keep this exception limited to SDK-generated localization code.
// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Orange of Health';

  @override
  String get summary => 'Summary';

  @override
  String get results => 'Results';

  @override
  String get documents => 'Documents';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get summaryIntro => 'Your results and health history in one place.';

  @override
  String get summaryEmptyTitle => 'Your health history starts here';

  @override
  String get summaryEmptyMessage =>
      'No results have been saved yet. Changes in your results and the context of each test will appear here.';

  @override
  String get openResults => 'View results';

  @override
  String get resultsEmptyTitle => 'No results yet';

  @override
  String get resultsEmptyMessage =>
      'Your results and trends will appear here. Adding and saving results will be available in a future update.';

  @override
  String get documentsEmptyTitle => 'No documents yet';

  @override
  String get documentsEmptyMessage =>
      'Original lab reports and discharge summaries will appear here. Document import is not available yet.';

  @override
  String get profileEmptyTitle => 'Your profile is empty';

  @override
  String get profileEmptyMessage =>
      'A health profile will bring together one person’s results, events, medications and home measurements. Editing will be available in a future update.';

  @override
  String get appearance => 'Language and appearance';

  @override
  String get preferencesDescription =>
      'These preferences are saved on this device and work offline.';

  @override
  String get language => 'Interface language';

  @override
  String get systemLanguage => 'Device language';

  @override
  String get russian => 'Русский';

  @override
  String get english => 'English';

  @override
  String get theme => 'Theme';

  @override
  String get systemTheme => 'System';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get savingPreferences => 'Saving preferences';

  @override
  String get preferencesLoadError =>
      'Could not load preferences. Device defaults are in use. Please try again.';

  @override
  String get preferencesSaveError =>
      'Could not save your choice. Please select the value again.';

  @override
  String get retry => 'Retry';

  @override
  String get returnToSummary => 'Go to summary';

  @override
  String get demoTitle => 'You are viewing demo data.';

  @override
  String get demoIntro => 'Sign in to upload your results and save changes.';

  @override
  String get signIn => 'Sign in';

  @override
  String get previewOnly => 'This feature is not available yet.';

  @override
  String get close => 'Close';

  @override
  String get patientOffice => 'Patient account';

  @override
  String get addAnalysis => 'Add results';

  @override
  String get labsNav => 'Find a lab';

  @override
  String get doctorsNav => 'Doctors';

  @override
  String get showDoctor => 'Show a doctor';

  @override
  String get latestVisit => 'Latest tests';

  @override
  String visitCompare(String date) {
    return 'Compare with $date';
  }

  @override
  String get inRange => 'In range';

  @override
  String get outOfRange => 'Out of range';

  @override
  String get notRecently => 'Not tested recently';

  @override
  String get allResults => 'All results';

  @override
  String get visitEvents => 'Events around testing';

  @override
  String eventCount(int count) {
    return '$count events';
  }

  @override
  String get moreEvents => 'More';

  @override
  String get moreShare => 'Share';

  @override
  String get moreEventEntries => 'Events';

  @override
  String get labVisitRussianDateHint => 'DD.MM.YYYY';

  @override
  String get homeOwnData => 'Back to my data';

  @override
  String homeVisitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visits',
      one: '$count visit',
    );
    return '$_temp0';
  }

  @override
  String get addEvent => 'Add an event';

  @override
  String get measurementDiary => 'Measurement diary';

  @override
  String get systemsHeading => 'Results by body system';

  @override
  String get systemSearch => 'Find a result or body system';

  @override
  String shownSystems(int count, int total) {
    return 'Showing $count of $total systems';
  }

  @override
  String get chooseSystems => 'Choose systems';

  @override
  String get showHints => 'View tips';

  @override
  String get noMatches =>
      'No results found. Check the spelling or search by body system.';

  @override
  String get sectionBlood => 'Blood';

  @override
  String get sectionMetabolism => 'Metabolism';

  @override
  String get sectionOrgans => 'Organs';

  @override
  String get sectionImmunity => 'Immunity and infections';

  @override
  String get systemCarbs => 'Carbohydrate metabolism';

  @override
  String get systemBlood => 'Complete blood count';

  @override
  String get systemLipids => 'Lipid profile';

  @override
  String get systemVitamins => 'Vitamins';

  @override
  String get systemIron => 'Iron metabolism';

  @override
  String get systemElectro => 'Electrolytes and minerals';

  @override
  String get systemAllergy => 'Allergy profile';

  @override
  String get systemHormones => 'Hormones';

  @override
  String get systemLiver => 'Liver and protein metabolism';

  @override
  String get systemKidney => 'Kidneys and purine metabolism';

  @override
  String get systemGut => 'Digestive system and infections';

  @override
  String get systemTumor => 'Tumor markers';

  @override
  String get systemCoag => 'Coagulation tests';

  @override
  String get systemInflammation => 'Inflammation';

  @override
  String get systemInfections => 'Infections';

  @override
  String get systemUrine => 'Urinalysis';

  @override
  String get subCarbs => 'Glucose, HbA1c, insulin';

  @override
  String get subBlood => 'Red cells, white cells, platelets';

  @override
  String get subLipids => 'Cholesterol fractions, triglycerides';

  @override
  String get subVitamins => 'D, B12, folic acid';

  @override
  String get subIron => 'Serum iron, ferritin';

  @override
  String get subElectro => 'Potassium, sodium, chloride, magnesium';

  @override
  String get subAllergy => 'Total and specific IgE, IgG';

  @override
  String get subHormones => 'Thyroid hormones, testosterone';

  @override
  String get subLiver => 'Liver enzymes, bilirubin, protein';

  @override
  String get subKidney => 'Creatinine, urea, uric acid';

  @override
  String get subGut => 'Helicobacter pylori';

  @override
  String get subTumor => 'PSA, CEA, CA 19-9 and others';

  @override
  String get subCoag => 'INR, aPTT, fibrinogen, D-dimer';

  @override
  String get subInflammation => 'CRP, ESR, rheumatology tests';

  @override
  String get subInfections => 'HIV, syphilis, hepatitis B and C';

  @override
  String get subUrine => 'Specific gravity, protein, white cells';

  @override
  String withData(int count, int total) {
    return '$count of $total with data';
  }

  @override
  String resultCount(int count) {
    return '$count results';
  }

  @override
  String abnormalCount(int count) {
    return '$count out of range';
  }

  @override
  String get allNormal => 'all in range';

  @override
  String get noData => 'no data';

  @override
  String get notUploaded => 'not uploaded yet';

  @override
  String get noSystemData =>
      'The uploaded reports contain no results for this system.';

  @override
  String get fullHistory => 'Complete result history';

  @override
  String get historySub => '9 visits · 59 results';

  @override
  String get openTable => 'Open table';

  @override
  String get sourceDisclaimer =>
      'The service displays values, units and laboratory reference ranges from reports. It does not diagnose or recommend treatment. Your doctor interprets the results.';

  @override
  String get indicator => 'Test';

  @override
  String get latestValue => 'Latest';

  @override
  String get labReference => 'Lab reference';

  @override
  String get previousValue => 'Previous';

  @override
  String get aboveRange => 'above range';

  @override
  String get belowRange => 'below range';

  @override
  String get resultHistory => 'Result history';

  @override
  String get dateLabel => 'Date';

  @override
  String get valueLabel => 'Value';

  @override
  String get originalName => 'Original report name';

  @override
  String get uploadTitle => 'Upload test reports';

  @override
  String get uploadIntro =>
      'Add a report from any laboratory. Review extracted results before saving. The original document stays with the results.';

  @override
  String get uploadDrop =>
      'A photo, a screenshot from your lab app, or a PDF from email.';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get fromGallery => 'From gallery';

  @override
  String get filePdf => 'File or PDF';

  @override
  String get uploadPermission =>
      'The app will ask for access to your camera, gallery or files when import is available.';

  @override
  String get photoScreenshot => 'Photo or screenshot';

  @override
  String get photoAdvice =>
      'Capture the full report, including its date and reference ranges.';

  @override
  String get pdfAdvice => 'A file from your laboratory app or account.';

  @override
  String get forwardMail => 'Forward an email';

  @override
  String get mailAdvice => 'Forward a laboratory email to';

  @override
  String get demoEmail => 'Example address';

  @override
  String get labLabel => 'Laboratory';

  @override
  String get statusLabel => 'Status';

  @override
  String get fileLabel => 'File';

  @override
  String get verified => 'Reviewed';

  @override
  String get openReport => 'Open report';

  @override
  String get testReason => 'Reason for testing';

  @override
  String get profileIntro =>
      'Information that helps your doctor interpret tests. Medications, weight and illnesses appear alongside results by date. The service does not assess your profile.';

  @override
  String get profileComplete => '100% complete';

  @override
  String get profileCompleteHint =>
      'All filled in. Update your weight and medications when something changes.';

  @override
  String get profileComplaints => 'Symptoms';

  @override
  String get profileBase => 'Basics';

  @override
  String get profileMedicines => 'Medications and supplements';

  @override
  String get profileWeight => 'Weight';

  @override
  String get profileIllness => 'Illnesses';

  @override
  String get profileHospital => 'Hospital stays';

  @override
  String get profileAllergies => 'Allergies';

  @override
  String get profileHistory => 'Medical history';

  @override
  String get profileLifestyle => 'Lifestyle';

  @override
  String get profileDocuments => 'Documents and imaging';

  @override
  String get profileComplaintsSub => 'Symptoms';

  @override
  String get profileBaseSub => 'Sex, age, height';

  @override
  String get profileMedicinesSub => 'What you take';

  @override
  String get profileWeightSub => 'Weight history';

  @override
  String get profileIllnessSub => 'Illnesses and dates';

  @override
  String get profileHospitalSub => 'Hospital and dates';

  @override
  String get profileAllergiesSub => 'Triggers and reactions';

  @override
  String get profileHistorySub =>
      'Conditions, operations, injuries, family history';

  @override
  String get profileLifestyleSub => 'Activity, sleep, diet, alcohol';

  @override
  String get profileDocumentsSub => 'ECG, ultrasound, X-rays, CT, MRI';

  @override
  String get filled => 'filled in';

  @override
  String get comingSoon => 'coming soon';

  @override
  String get addPhotoTitle => 'Photograph a report';

  @override
  String get addGalleryTitle => 'Photo or screenshot from gallery';

  @override
  String get addFilesHint => 'From email or your laboratory account';

  @override
  String get addGalleryHint => 'For example, a screenshot from your lab app';

  @override
  String get addMailTitle => 'Forward a laboratory email';

  @override
  String get labsTitle => 'Find a laboratory';

  @override
  String get locationExample => 'Saint Petersburg, Nevsky Prospekt 28';

  @override
  String get change => 'Change';

  @override
  String get labSearch => 'Find a test: ferritin, complete blood count…';

  @override
  String get basicSet => '+ Basic set';

  @override
  String get basicSetHint =>
      'Blood count, chemistry, urinalysis, glucose, vitamin D';

  @override
  String get testList => 'My test list';

  @override
  String get nearbyLabs => 'Nearby laboratories';

  @override
  String get nearbyDoctors => 'Nearby doctors';

  @override
  String get selectedSpecialists => 'Selected specialties';

  @override
  String get specialistSearch =>
      'Find a specialty: primary care, endocrinology…';

  @override
  String get demoDirectory =>
      'Demo: laboratories, doctors and prices are illustrative. Booking is not connected.';

  @override
  String get bookWebsite => 'Book on website';

  @override
  String get bestChoice => 'Best option';

  @override
  String get lowestPrice => 'Lowest price';

  @override
  String get nearest => 'Nearest';

  @override
  String get whatTests => 'Which results to bring →';

  @override
  String get sharingTitle => 'Share results';

  @override
  String get doctorView => 'Open doctor view';

  @override
  String get sharingIntro =>
      'Send a link or show the QR code to your clinician.';

  @override
  String get sharingDemo => 'Demo · example link and QR code.';

  @override
  String get accessDuration => 'Access duration';

  @override
  String get durationHour => '1 hour';

  @override
  String get durationDay => '24 hours';

  @override
  String get durationWeek => '7 days';

  @override
  String get analysisPeriod => 'Result period';

  @override
  String get allHistory => 'All history';

  @override
  String get whatToShow => 'What to show';

  @override
  String get allSystems => 'All systems';

  @override
  String get selectedSystems => 'Selected systems';

  @override
  String get includeEvents =>
      'Include events and measurements for the selected period';

  @override
  String get copyLink => 'Copy link';

  @override
  String get printPdf => 'Printable PDF';

  @override
  String get shareExample => 'Example QR code';

  @override
  String get account => 'Account';

  @override
  String get nameLabel => 'Name';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get emailLabel => 'Email';

  @override
  String get accessToMine => 'People I shared with';

  @override
  String get sharedWithMe => 'Shared with me';

  @override
  String get notifications => 'Notifications';

  @override
  String get appPermissions => 'App permissions';

  @override
  String get support => 'Support';

  @override
  String get supportHint =>
      'Something not working, or have an idea? Let us know.';

  @override
  String get supportSubject => 'Subject';

  @override
  String get supportMessage => 'Message';

  @override
  String get send => 'Send';

  @override
  String get appIntroduction => 'Getting started';

  @override
  String get restartTour => 'Start the introduction again';

  @override
  String get signOut => 'Sign out';

  @override
  String get demoAccount => 'Example profile. No account is connected.';

  @override
  String get noSharedAccess =>
      'Shared access will appear here when accounts are available.';

  @override
  String get birthDate => 'Date of birth';

  @override
  String get heightLabel => 'Height';

  @override
  String get localTitle => 'My records';

  @override
  String get localOnly =>
      'Saved on this device. Cloud sync is not connected yet.';

  @override
  String get localExample => 'View example';

  @override
  String get localBack => 'Back to my records';

  @override
  String get localEmpty => 'No records yet';

  @override
  String get localStart =>
      'Create a profile, then add a lab result, medication course or home measurement.';

  @override
  String get localCreateProfile => 'Create profile';

  @override
  String get localEditProfile => 'Edit profile';

  @override
  String get localAddResult => 'Add manually';

  @override
  String get localAddMedication => 'Add course';

  @override
  String get localAddMeasurement => 'Add measurement';

  @override
  String get localResults => 'Lab results';

  @override
  String get localMedications => 'Medication courses';

  @override
  String get localMeasurements => 'Home measurements';

  @override
  String get localSave => 'Save on device';

  @override
  String get localSaved => 'Saved on device';

  @override
  String get localCancel => 'Cancel';

  @override
  String get localClose => 'Close';

  @override
  String get localEdit => 'Edit';

  @override
  String get localDelete => 'Delete';

  @override
  String get localDeleteQuestion =>
      'Delete this record? Previous revisions will remain in history.';

  @override
  String get localDiscard => 'Close without saving?';

  @override
  String get localDiscardText => 'Your entered changes will not be saved.';

  @override
  String get localKeepEditing => 'Keep editing';

  @override
  String get localLoadError =>
      'Could not open local records. Retry loading. The browser needs persistent storage that safely supports multiple tabs.';

  @override
  String get localSaveError =>
      'Could not save. Your input is still in the form; you can retry.';

  @override
  String get localConflict =>
      'The saved record has changed. Your input remains in this form. Review the saved version, then close this form and refresh the list before editing again.';

  @override
  String get localInvalid => 'Check the entered fields.';

  @override
  String get localRequired => 'This field is required';

  @override
  String get localDateInvalid => 'Enter a valid date as YYYY-MM-DD';

  @override
  String get localDateHint => 'YYYY-MM-DD';

  @override
  String get localOptional => 'Optional';

  @override
  String get localOriginalName => 'Original test name';

  @override
  String get localValue => 'Value as recorded';

  @override
  String get localValueKind => 'Value type';

  @override
  String get localNumeric => 'Numeric';

  @override
  String get localComparison => 'Comparison: <, ≤, >, ≥';

  @override
  String get localQualitative => 'Qualitative answer';

  @override
  String get localMissing => 'No value';

  @override
  String get localValueHint =>
      'Decimal separator, precision and comparison operator are preserved.';

  @override
  String get localValueInvalid => 'Check the value and selected value type';

  @override
  String get localUnit => 'Original unit';

  @override
  String get localReference => 'Original reference';

  @override
  String get localCategory => 'Display group';

  @override
  String get localMethod => 'Method';

  @override
  String get localSpecimen => 'Specimen';

  @override
  String get localNotes => 'Notes';

  @override
  String get localDosage => 'Dosage';

  @override
  String get localSchedule => 'Schedule';

  @override
  String get localPrescribedBy => 'Prescribed by';

  @override
  String get localStartDate => 'Start date';

  @override
  String get localEndDate => 'End date';

  @override
  String get localEndInvalid => 'End date is before start date';

  @override
  String get localMeasurementName => 'Measurement name';

  @override
  String get localSource => 'Device or source';

  @override
  String get localTime => 'Local time (HH:MM)';

  @override
  String get localOffset => 'UTC offset (±HH:MM)';

  @override
  String get localTimeHint =>
      'Leave blank if time is unknown. If entering a time, specify its UTC offset.';

  @override
  String get localTimeInvalid => 'Check time and UTC offset';

  @override
  String get localManual => 'Manually entered and confirmed';

  @override
  String get localNoInterpretation =>
      'References are stored as text. Results are not automatically assessed or merged yet.';

  @override
  String get localHistory => 'Revision history';

  @override
  String get localRevision => 'Revision';

  @override
  String get localDeleted => 'Deleted';

  @override
  String get localActive => 'Active on the selected date';

  @override
  String get localOnDate => 'On date';

  @override
  String get localSearch => 'Search by name, value or laboratory';

  @override
  String get localRefresh => 'Refresh records';

  @override
  String get localHistoryError => 'Could not read history. Try again.';

  @override
  String get deviceAccessWelcome => 'Device access';

  @override
  String get deviceAccessIntro =>
      'Choose what to allow. You can continue without permissions and return when adding a document or choosing a clinic. Camera access is requested when taking a photo.';

  @override
  String get fileAccessExplanation =>
      'Files and photos are accessed through the system picker when you choose a document or photo. The app receives only the selected file.';

  @override
  String get chooseAttachment => 'Choose a file';

  @override
  String get continueToApp => 'Continue';

  @override
  String get accessIntroSaveError =>
      'Could not save your choice. Try continuing again.';

  @override
  String get locationAccessExplanation =>
      'Location is used to choose nearby clinics. Use your device location or enter a city and address manually.';

  @override
  String get locationNotSelected => 'Location not selected';

  @override
  String get useCurrentLocation => 'Use my current location';

  @override
  String get deviceAccessBusy => 'Waiting for your device';

  @override
  String get manualLocation => 'Enter location manually';

  @override
  String get manualLocationHint => 'City, street and building';

  @override
  String get locationRequired => 'Enter a city or address';

  @override
  String get useThisLocation => 'Use this address';

  @override
  String get chooseLocation => 'Choose location';

  @override
  String get deviceAccessDenied =>
      'Access was denied. Try again, change the permission in your device settings or choose another method.';

  @override
  String get deviceAccessPermanentlyDenied =>
      'Permission requests are blocked. Change the permission in your device or browser settings. You can enter an address manually.';

  @override
  String get deviceAccessRestricted =>
      'Access is restricted by your device settings. Choose another method.';

  @override
  String get locationServicesDisabled =>
      'Location services are off or unavailable. Enable them in device settings; use HTTPS in a browser. You can also enter an address manually.';

  @override
  String get deviceAccessUnsupported =>
      'This feature is unavailable on this device. Choose another method; you can enter a location manually.';

  @override
  String get attachmentCancelled => 'Selection cancelled. No file was added.';

  @override
  String get locationTimedOut =>
      'Finding your location timed out. Try again or enter an address manually.';

  @override
  String get deviceAccessFailed =>
      'Could not complete the action. Try again or choose another method.';

  @override
  String get openDeviceSettings => 'Open device settings';

  @override
  String get selectedAttachments => 'Selected files';

  @override
  String get removeAttachment => 'Remove selected file';

  @override
  String get attachmentSessionOnly =>
      'Files are selected for this app session. Saving to medical history and processing are not connected yet; select the files again after restarting.';

  @override
  String get cameraUnavailable =>
      'Taking photos is unavailable on this device. Choose a photo from your library or files.';

  @override
  String get directoryLocationPreview =>
      'Your selected location does not yet change the demo addresses and distances.';

  @override
  String introductionStep(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get introductionProfileTitle => 'Start with your profile';

  @override
  String get introductionProfileBody =>
      'Enter your date of birth and height. You can add other details later.';

  @override
  String get introductionReportsTitle => 'Add a test';

  @override
  String get introductionReportsBody =>
      'Upload a photo, screenshot or PDF. Check the values against the report before saving.';

  @override
  String get introductionSummaryTitle => 'Compare results';

  @override
  String get introductionSummaryBody =>
      'The summary shows your latest visit. Open history to compare tests by date.';

  @override
  String get introductionLabsTitle => 'Choose a laboratory';

  @override
  String get introductionLabsBody =>
      'Build a test list and compare laboratories by price and distance.';

  @override
  String get introductionDoctorsTitle => 'Find a specialist';

  @override
  String get introductionDoctorsBody =>
      'See which tests to bring to your appointment. Open the clinic website from the card to book.';

  @override
  String get introductionAppointmentTitle => 'Share your results';

  @override
  String get introductionAppointmentBody =>
      'Show the QR code or send a link at your appointment. Set the access duration here.';

  @override
  String get introductionNotice =>
      'This introduction shows sections without changing your records. Actions unavailable in this version are labelled in the interface.';

  @override
  String get introductionSkip => 'Skip';

  @override
  String get introductionBack => 'Back';

  @override
  String get introductionNext => 'Next';

  @override
  String get introductionDone => 'Done';

  @override
  String get introductionSaveError =>
      'Could not save completion. Tap Skip or Done again to retry.';

  @override
  String get addManually => 'Add manually';

  @override
  String get terminologyTitle => 'Indicator dictionary';

  @override
  String get terminologyHint =>
      'Link this result to an indicator and unit. Your original text is kept. Linking is optional.';

  @override
  String get terminologyUnknown =>
      'No exact match. Choose a concept or save without linking.';

  @override
  String get terminologyAmbiguous =>
      'Several concepts match. Check the specimen and choose, or leave unlinked.';

  @override
  String terminologySuggestion(String name) {
    return 'Suggested: $name. Select explicitly to link.';
  }

  @override
  String get terminologyChanged =>
      'Source details changed. Choose the concept again if needed.';

  @override
  String get terminologyIndicator => 'Dictionary indicator';

  @override
  String get terminologyUnit => 'Dictionary unit';

  @override
  String get terminologyUnlinked => 'Leave unlinked';

  @override
  String get terminologySelected =>
      'Your selection will be saved with this result. Values and reference ranges are kept as entered.';

  @override
  String get originalsTitle => 'Original documents';

  @override
  String get originalsConnect => 'Connect storage';

  @override
  String get originalsDisconnect => 'Disconnect storage';

  @override
  String get originalsConnectionHint =>
      'Enter the Documents server address and access token. The token is kept only for this app session. Uploads start only when you choose them.';

  @override
  String get originalsEndpoint => 'Server address';

  @override
  String get originalsToken => 'Access token';

  @override
  String get originalsConnectionError =>
      'Check the address and token. HTTPS is required except for a local development server.';

  @override
  String get originalsHint =>
      'Keep the original PDF, PNG or JPEG on this device (up to 20 MiB). Importing does not create medical results or send files to AI. Cloud upload is a separate action.';

  @override
  String get originalsImport => 'Import file';

  @override
  String get originalsTooLarge => 'Choose a non-empty file up to 20 MiB.';

  @override
  String get originalsUnsupported =>
      'Supported originals: PDF, PNG and JPEG. The file type is checked from its bytes.';

  @override
  String get originalsIntegrityError =>
      'Integrity check failed. The original has not been accepted.';

  @override
  String get originalsQuota =>
      'The cloud storage quota is full. The local original is kept.';

  @override
  String get originalsAccess => 'Cloud access is unavailable for this profile.';

  @override
  String get originalsProfileRequired =>
      'Create a local medical profile before importing.';

  @override
  String get originalsFailed =>
      'The operation failed. Your saved local originals are kept; try again.';

  @override
  String get originalsLocalSaved => 'Original saved on this device.';

  @override
  String get originalsCloudSaved => 'Verified original saved in the cloud.';

  @override
  String get originalsVerified =>
      'Downloaded bytes match the original SHA-256.';

  @override
  String get originalsEmpty => 'No originals saved yet.';

  @override
  String get originalsLocal => 'On this device only';

  @override
  String get originalsPending => 'Cloud transfer pending — retry is safe';

  @override
  String get originalsIntegrity => 'File integrity';

  @override
  String get originalsExport => 'Save a local copy';

  @override
  String get originalsUpload => 'Upload to cloud';

  @override
  String get originalsDownloadVerify => 'Download and verify';

  @override
  String get originalsOtherConnection =>
      'Saved through a different connection. Upload again to confirm this storage destination.';

  @override
  String get processingTitle => 'Document draft';

  @override
  String get processingConsent =>
      'Choose where to process this original. Local mode sends nothing to the server. Server mode uses your own server; no external AI API is enabled. All fields require review before medical records are created.';

  @override
  String get processingLocal => 'Process locally';

  @override
  String get processingServer => 'Process on my server';

  @override
  String get processingCancel => 'Cancel processing';

  @override
  String get processingBackground =>
      'You can leave this screen. The job is kept and can be resumed.';

  @override
  String get processingDateRequired =>
      'Enter a complete result date before confirming. An unknown date is never replaced with today.';

  @override
  String get processingUnavailable =>
      'Processing in this mode is unavailable on this device. Review the document manually or choose another mode.';

  @override
  String get processingUploadFirst =>
      'Upload this original to the connected Documents storage before server processing.';

  @override
  String get processingAlreadyConfirmed =>
      'This original already has confirmed records. Edit those records instead of importing it again.';

  @override
  String get processingConflict =>
      'The draft changed elsewhere. Reopen the saved draft before continuing.';

  @override
  String get processingRuntimeChanged =>
      'The processing runtime changed. Start a new run to use the new version.';

  @override
  String get processingEmpty =>
      'No result rows were extracted. Review the OCR text or enter results manually.';

  @override
  String get processingCancelled =>
      'Processing cancelled. Saved originals and drafts are kept.';

  @override
  String get processingFailed =>
      'Processing or saving failed. The original and saved draft are kept. You can retry or review the OCR text.';

  @override
  String get processingRuns => 'Processing runs';

  @override
  String get processingQueued => 'Queued';

  @override
  String get processingOcr => 'Reading document (OCR)';

  @override
  String get processingLlm => 'Extracting fields (LLM)';

  @override
  String get processingReview => 'Draft — review and correct';

  @override
  String get processingConfirmed => 'Records confirmed';

  @override
  String get processingReviewHint =>
      'Check names, values, comparison signs, units, references and dates against the original. Dictionary matches are suggestions until you select them. Excluded rows are not confirmed.';

  @override
  String get processingOcrText => 'Recognized source text';

  @override
  String get processingUnknown => 'Unknown — check the original';

  @override
  String get processingUnbacked =>
      'The AI field differs from the source or combines columns. Check the OCR and fill it in manually.';

  @override
  String processingSourceValue(String value) {
    return 'Extracted source: $value';
  }

  @override
  String get processingSaveDraft => 'Save draft';

  @override
  String get processingConfirm => 'Confirm selected results';

  @override
  String get processingOpen => 'Recognize and review';

  @override
  String get processingImported => 'Confirmed from a document';

  @override
  String get processingManual => 'Review OCR manually';

  @override
  String get processingAddRow => 'Add result';

  @override
  String get reportTitle => 'Period report';

  @override
  String get reportSummary => 'Period summary';

  @override
  String get reportFrom => 'From';

  @override
  String get reportTo => 'Through';

  @override
  String get reportInvalid => 'Enter a valid period: YYYY-MM-DD';

  @override
  String get reportScope =>
      'Results and measurements use their source dates; courses are included when they overlap the period. The full profile is included. Original files are not included.';

  @override
  String get reportNoInterpretation =>
      'Original values and references are preserved without conversion.';

  @override
  String get reportPrevious => 'Previous compatible result in period';

  @override
  String get reportExport => 'Save HTML for viewing and printing';

  @override
  String get reportSaved =>
      'Printable version saved. Open it in a browser and choose Print → Save as PDF.';

  @override
  String get reportExportError => 'Could not save the report. Try again.';

  @override
  String get reportOriginal => 'Original document fragment';

  @override
  String get syncTitle => 'Record synchronization';

  @override
  String get syncScope =>
      'Confirmed records and deletions are synchronized. Local saving works offline. Originals and recognition drafts are separate. Connecting enables exchange and retries while the app is open; the token stays in memory.';

  @override
  String get syncConnect => 'Connect and synchronize';

  @override
  String get syncConnected => 'Connected to record storage';

  @override
  String get syncNow => 'Synchronize / retry';

  @override
  String get syncDisconnect => 'Disconnect';

  @override
  String syncPending(int count) {
    return 'Awaiting server acknowledgement: $count';
  }

  @override
  String syncConflictCount(int count) {
    return 'Edit conflicts: $count';
  }

  @override
  String syncLast(String date) {
    return 'Last completed exchange: $date';
  }

  @override
  String syncRetryAt(String date) {
    return 'Automatic retry after: $date';
  }

  @override
  String get syncUnauthorized =>
      'The token is invalid. Reconnect with a valid token.';

  @override
  String get syncAccess =>
      'The server denied exchange. Local records are preserved.';

  @override
  String get syncAccount =>
      'This local profile is already bound to another record storage or owner.';

  @override
  String get syncServerChanged =>
      'The server history changed or was restored from a different copy. The binding needs review; local data is preserved.';

  @override
  String get syncConflictChanged =>
      'A version changed during selection. Review the refreshed data and try again.';

  @override
  String get syncFailed =>
      'Exchange did not finish. The queue is preserved; you can retry.';

  @override
  String get syncLocalVersion => 'On this device';

  @override
  String get syncRemoteVersion => 'On the server';

  @override
  String get syncDeleted => 'Deleted';

  @override
  String get syncResolveHint =>
      'Both versions remain in history. Choosing the local version after a server deletion restores the record when sent.';

  @override
  String get syncKeepLocal => 'Use local version';

  @override
  String get syncUseServer => 'Use server version';

  @override
  String get reportSaveUnavailable =>
      'Saving a file is unavailable on this device. You can copy the report.';

  @override
  String get reportCopy => 'Copy report';

  @override
  String get reportCopied => 'Report copied';

  @override
  String get reportCopyError => 'Could not copy the report.';

  @override
  String get accountDescription =>
      'Sign in or create an account to connect to the cloud. Local records are available without signing in.';

  @override
  String get accountManage => 'Sign-in and devices';

  @override
  String get accountAction => 'Action';

  @override
  String get accountLogin => 'Sign in';

  @override
  String get accountRegister => 'Create account';

  @override
  String get accountRecover => 'Recover access';

  @override
  String get accountSendCode => 'Send email code';

  @override
  String get accountCode => 'Email code';

  @override
  String get accountCodeSent =>
      'If this request applies to this address, an email has been sent. The 8-digit code expires in 15 minutes. Check your spam folder.';

  @override
  String get accountPassword => 'Password';

  @override
  String get accountNewPassword => 'New password';

  @override
  String get accountPasswordHint => '15–128 characters. Spaces are allowed.';

  @override
  String get accountShowPassword => 'Show password';

  @override
  String get accountHidePassword => 'Hide password';

  @override
  String get accountDeviceName => 'Device name';

  @override
  String get accountThisDevice => 'This device';

  @override
  String get accountResetPassword => 'Reset password';

  @override
  String get accountChangeEmail => 'Change address or request a new code';

  @override
  String get accountRecovered =>
      'Password reset. Previous sessions have ended. Sign in with your new password.';

  @override
  String get accountSecondDeviceHint =>
      'On your second device, sign in with the same email and password, then connect synchronization.';

  @override
  String get accountConnectHint =>
      'Connecting sends confirmed local records to this account and downloads cloud records. Conflicts require your choice.';

  @override
  String get accountConnect => 'Connect records on this device';

  @override
  String get accountReconnect => 'Reconnect synchronization';

  @override
  String get accountDevices => 'Devices and sessions';

  @override
  String get accountRefreshDevices => 'Refresh list';

  @override
  String get accountThisSession => 'current session';

  @override
  String get accountRevoke => 'End session';

  @override
  String get accountLogout => 'Sign out on this device';

  @override
  String get accountLogoutAll => 'End all sessions';

  @override
  String get accountEmailError => 'Enter a valid email address.';

  @override
  String get accountCodeError =>
      'The code is invalid, expired or already used. Check all 8 digits or request a new code.';

  @override
  String get accountCredentialsError => 'Incorrect email or password.';

  @override
  String get accountExists =>
      'This account already exists. Sign in or recover access.';

  @override
  String get accountRateLimited =>
      'Too many attempts. Try again in 15 minutes.';

  @override
  String get accountBindingError =>
      'Could not connect synchronization. Check its status. If local records are already bound to another account or server, connection is blocked to prevent mixing data.';

  @override
  String get accountStorageError =>
      'Signed in, but the session could not be saved to secure storage. You may need to sign in after restarting.';

  @override
  String get accountSessionExpired =>
      'Your session ended or expired. Sign in again. Local records are preserved.';

  @override
  String get accountNetworkError =>
      'Request failed. Check your connection and retry. If the operation already completed, try signing in.';

  @override
  String get accountPushTest => 'Send a test notification';

  @override
  String get accountPushAccepted =>
      'Firebase accepted the test. Waiting for it to reach this device.';

  @override
  String get accountPushReceived =>
      'This device received the test notification.';

  @override
  String get accountPushPermission =>
      'Allow notifications in Android settings and try again.';

  @override
  String get accountPushUncertain =>
      'Firebase delivery could not be confirmed. Check your notifications before trying again.';

  @override
  String get accountPushRetry =>
      'The notification registration expired. Try again in 30 seconds.';

  @override
  String get accountPushRateLimited =>
      'Too many test requests. Try again later.';

  @override
  String get accountPushUnavailable =>
      'Android push notifications are unavailable. Check your connection and try again.';

  @override
  String get cloudTitle => 'Cloud access and quotas';

  @override
  String get cloudRefresh => 'Refresh access and usage';

  @override
  String get cloudEnabled => 'enabled';

  @override
  String get cloudDisabled => 'disabled';

  @override
  String get cloudSync => 'Synchronization';

  @override
  String get cloudStorage => 'Cloud originals';

  @override
  String get cloudProcessing => 'Server recognition';

  @override
  String get cloudUnavailable =>
      'Could not check cloud access and quotas. Try again later. Local data remains available.';

  @override
  String get cloudLastKnown =>
      'The last received values below may be out of date.';

  @override
  String get cloudLocalKept =>
      'Disabled cloud access or a full quota preserves local records, originals and pending uploads.';

  @override
  String get cloudSyncDenied =>
      'Cloud record writes are disabled. Pending changes are kept; existing cloud records can still be downloaded.';

  @override
  String get cloudSyncQuota =>
      'Cloud record limit reached. The local record and pending change are kept.';

  @override
  String get cloudProcessingDenied =>
      'Server recognition is disabled for this account. Available local processing and manual entry remain accessible.';

  @override
  String get cloudProcessingQuota =>
      'The monthly recognition quota is full. Wait for pending jobs or the next month. The original is kept.';

  @override
  String cloudRecordUsage(int used, int limit) {
    return 'Records: $used of $limit';
  }

  @override
  String cloudByteUsage(String used, String reserved, String limit) {
    return 'Bytes: $used; reserved: $reserved; limit: $limit';
  }

  @override
  String cloudJobUsage(int used, int reserved, int limit, String period) {
    return 'For $period: $used of $limit; queued or running: $reserved';
  }

  @override
  String cloudUntil(String date) {
    return 'Access valid until $date';
  }

  @override
  String get confirmCurrentLocation => 'Are you here?';

  @override
  String get confirmLocationYes => 'Yes, I am here';

  @override
  String get enterAnotherLocation => 'No, enter another address';

  @override
  String get locationAddressUnavailable =>
      'Could not find an address for your GPS location. Check the last address or enter a new one manually.';

  @override
  String get locationSaveFailed =>
      'This address is available for this session, but could not be saved on this device. Try selecting it again.';

  @override
  String get searchingAddresses => 'Searching for addresses…';

  @override
  String get addressSuggestionsUnavailable =>
      'Address suggestions are unavailable. You can enter an address manually.';

  @override
  String get addressSuggestionsEmpty =>
      'No addresses found. Refine your search or use the address you entered.';

  @override
  String get addressSearchProvider =>
      'Address lookup: Photon · © OpenStreetMap contributors. Your query or coordinates are sent to the address search service.';

  @override
  String lastLocationAddress(String address) {
    return 'Last address: $address';
  }

  @override
  String get directoryCity => 'City';

  @override
  String get directorySpb => 'Saint Petersburg';

  @override
  String get directoryVoronezh => 'Voronezh';

  @override
  String get directoryNeedPoint =>
      'Could not determine coordinates for this address. Select an address suggestion with a house number or confirm your device location to calculate distances.';

  @override
  String get directorySorted => 'Nearest first · straight-line distance';

  @override
  String get directoryDoctorSearch => 'Doctor, specialty or clinic';

  @override
  String get demoDoctorSearch => 'Specialty or surname';

  @override
  String get directoryLabSearch => 'Test, provider or address';

  @override
  String get directorySpecialty => 'Specialty';

  @override
  String get directoryAllSpecialties => 'All specialties';

  @override
  String get directoryTestDetails => 'Panel, specimen and method';

  @override
  String get directorySpecimen => 'Specimen';

  @override
  String get directoryMethod => 'Method';

  @override
  String get directoryComponents => 'Panel components';

  @override
  String get directoryNotPublished => 'Not specified by the source';

  @override
  String get directoryChooseTests => 'Choose tests';

  @override
  String get directoryTestSearchNotice =>
      'Choose a test type. The dictionary groups provider name variants; cards show the original formulations.';

  @override
  String get directoryLinkFailed =>
      'Could not open the link. Copy the website address from the card or use its phone number.';

  @override
  String directoryResults(int count) {
    return 'Results: $count';
  }

  @override
  String directorySnapshot(String date) {
    return 'Doctors and tests: reviewed selection from $date.';
  }

  @override
  String get directoryOutsideCoverage =>
      'This location is outside the pilot search area. Choose an address in Saint Petersburg or Voronezh.';

  @override
  String get directoryEmpty =>
      'No matches in this directory selection. Change your search, city, network or selected tests.';

  @override
  String get directoryCoverage =>
      'A selection of providers in Saint Petersburg and Voronezh. The provider confirms your booking.';

  @override
  String get directoryMapAttribution => 'Geodata © OpenStreetMap contributors';

  @override
  String get directoryUnknownDistance => 'Distance unavailable';

  @override
  String directoryMeters(String value) {
    return '$value m straight-line distance';
  }

  @override
  String directoryKilometers(String value) {
    return '$value km straight-line distance';
  }

  @override
  String get directoryAvailabilityUnknown =>
      'Tests appear in the network catalogue. Confirm availability at this branch.';

  @override
  String get directoryAllTests => 'Test catalogue';

  @override
  String get directorySource => 'Source';

  @override
  String get directoryContactNotice => 'Published provider or network contact.';

  @override
  String get addressEntrySequence =>
      'Start with a city, then choose a street and building.';

  @override
  String get addressEnterStreet => 'City selected. Now enter a street.';

  @override
  String get addressEnterBuilding =>
      'Street selected. Now enter a building number.';

  @override
  String get addressReady =>
      'Address selected. Confirm it using the button below.';

  @override
  String get directoryRefresh => 'Refresh directory';

  @override
  String get directoryRefreshFailed =>
      'Unable to refresh. Showing the last saved version.';

  @override
  String directorySourceChecked(String date) {
    return 'Address checked: $date';
  }

  @override
  String get directoryNetwork => 'Clinic or laboratory network';

  @override
  String get directoryAllNetworks => 'All networks';

  @override
  String directoryPublished(String date) {
    return 'Directory updated: $date';
  }

  @override
  String get directoryPublicationNotice =>
      'Updates add branch addresses. New doctors, services and prices appear after review. Check availability and prices on the provider’s website.';

  @override
  String directoryDoctorChecked(String date) {
    return 'Doctor details checked: $date';
  }

  @override
  String get directoryNetworkPhone =>
      'Network contact number. Specify the branch when calling.';

  @override
  String get directoryPhoneUnavailable =>
      'No phone number listed. Open the provider’s website to contact them.';

  @override
  String get analysisHistory => 'Analysis history';

  @override
  String get historyRecent => 'Latest two visits';

  @override
  String get historyAll => 'All history';

  @override
  String get historyCustom => 'Choose dates';

  @override
  String get historyPeriod => 'Visit period';

  @override
  String get historyRotate => 'Rotate view';

  @override
  String get historyEvents => 'Event timeline';

  @override
  String get historyIllnesses => 'Illnesses';

  @override
  String get historyComplaints => 'Symptoms';

  @override
  String get historyNoEvents => 'No events in this period.';

  @override
  String get historyEmpty =>
      'No results in this period. Change the dates or selected indicators.';

  @override
  String get historySearch => 'Find and select indicators';

  @override
  String get historyReset => 'Reset selection';

  @override
  String get historyScrollBack => 'Scroll to earlier dates';

  @override
  String get historyScrollForward => 'Scroll to later dates';

  @override
  String get historyTableHint =>
      'Select an indicator for details. Scroll dates horizontally.';

  @override
  String get historyPrint => 'Print / PDF';

  @override
  String get sharingAccess => 'Link and QR access';

  @override
  String get sharingOptions => 'Choose what to share';

  @override
  String get profileHelp => 'How this relates to your tests';

  @override
  String get profileHelpBody =>
      'Medications, weight and illnesses appear on timelines beside test dates.';

  @override
  String get profileOverview =>
      'Information about you for your conversation with a doctor.';

  @override
  String get copyAddress => 'Copy address';

  @override
  String get addressCopied => 'Address copied';

  @override
  String get copyFailed =>
      'Could not copy. Select and copy the address manually.';

  @override
  String get historyExportHint =>
      'Save the printable HTML version. Open it in a browser and choose Print → Save as PDF.';

  @override
  String get tourShareTitle => 'Share your tests';

  @override
  String get tourShareBody =>
      'Show a QR code or send a link to a specialist. Access duration and shared data are set separately.';

  @override
  String get tourAddAnalysis => 'Add a test';

  @override
  String get historyOpen => 'Open history';

  @override
  String get visitHistory => 'Test visits';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get manageSharing => 'Manage access in settings';

  @override
  String get history30Days => 'Last 30 days';

  @override
  String get history180Days => 'Last 180 days';

  @override
  String get uploadReviewHint =>
      'Check values against the original report before saving.';

  @override
  String get supportRecognition => 'Report recognition';

  @override
  String get supportBug => 'Application error';

  @override
  String get supportAccess => 'Doctor access';

  @override
  String get supportIdea => 'Idea or suggestion';

  @override
  String get supportOther => 'Other';

  @override
  String get addShort => '+ Add';

  @override
  String get clearSelection => 'Clear all';

  @override
  String get verifyHospitalValidity => 'confirm validity for admission';

  @override
  String get validityFortnight => 'valid for 14 days';

  @override
  String get validityMonth => 'valid for 1 month';

  @override
  String get historyShort => 'History';

  @override
  String get historyLegend => 'Table legend';

  @override
  String get historyPdfActions => 'PDF actions';

  @override
  String get historySavePdf => 'Save PDF';

  @override
  String get historySharePdf => 'Share PDF';

  @override
  String get diaryTileSubtitle => 'Glucose, blood pressure, sleep';

  @override
  String get visitReason => 'Reason:';

  @override
  String get reasonDoctor => 'Prescribed by doctor';

  @override
  String get reasonCheckup => 'Checkup';

  @override
  String get reasonRoutine => 'Routine screening';

  @override
  String get reasonHospital => 'In hospital';

  @override
  String get reasonSanatorium => 'White Nights sanatorium';

  @override
  String get reasonAdd => '+ reason';

  @override
  String get myAnalyses => 'My tests';

  @override
  String get allOption => 'All';

  @override
  String get historyPeriodEvents => 'Events in period';

  @override
  String get durationMonth => '30 days';

  @override
  String get onlyOutsideRange => 'Outside reference only';

  @override
  String get selectedBlocks => 'Selected sections';

  @override
  String get notificationsAndPermissions => 'Notifications and permissions';

  @override
  String get selectedSpecialties => 'Selected specialties';

  @override
  String get testsToTake => 'Tests to take';

  @override
  String get basicTestSet => '+ Basic set';

  @override
  String get directoryFilters => 'Directory filters';

  @override
  String get directoryPriceUnknown => 'Price not published';

  @override
  String get directoryContactsAndSource => 'Contacts and source';

  @override
  String get profileFieldSex => 'Sex';

  @override
  String get profileFieldHeight => 'Height, cm';

  @override
  String get profileFieldWaist => 'Waist, cm';

  @override
  String get profileFieldHips => 'Hips, cm';

  @override
  String get profileFieldChest => 'Chest, cm';

  @override
  String get profileFieldCycle => 'Cycle day at visit';

  @override
  String get profileFieldCity => 'City';

  @override
  String get profileFieldTravel => 'Travel in the last year: where and when';

  @override
  String get profileFieldActivity => 'Sport and physical activity';

  @override
  String get profileFieldSport => 'Type of sport';

  @override
  String get profileFieldFoodNotes => 'Diet details';

  @override
  String get profileFieldStress => 'Stress in the last month';

  @override
  String get profileFieldSleep => 'Average sleep, hours per night';

  @override
  String get profileFieldDiet => 'Diet';

  @override
  String get profileFieldSmoking => 'Smoking';

  @override
  String get profileFieldPacksPerDay => 'Packs per day';

  @override
  String get profileFieldSmokingQuitPrecision => 'When you stopped smoking';

  @override
  String get profileFieldSmokingQuitDate => 'Date';

  @override
  String get profileFieldSmokingQuitYear => 'Approximate year';

  @override
  String get profileFieldAlcohol => 'Alcohol, how often';

  @override
  String get profileFieldAlcoholAmount => 'Alcohol per occasion';

  @override
  String get profileFieldAlcoholQuitPrecision => 'When you stopped drinking';

  @override
  String get profileFieldAlcoholQuitDate => 'Date';

  @override
  String get profileFieldAlcoholQuitYear => 'Approximate year';

  @override
  String get profileSexMale => 'Male';

  @override
  String get profileSexFemale => 'Female';

  @override
  String get profileOptionalMeasures => 'Circumferences · optional';

  @override
  String get profileAddRecord => '+ Add entry';

  @override
  String get profileDescription => 'Description';

  @override
  String get profileWhen => 'When';

  @override
  String get profileUnknownDate => 'Date unknown';

  @override
  String get profileExactDate => 'Exact date';

  @override
  String get profileApproximateYear => 'Approximate year';

  @override
  String get profileChildhood => 'Since childhood';

  @override
  String get profileRemoveEntry => 'Remove entry';

  @override
  String get profileChronic => 'Chronic conditions';

  @override
  String get profileSurgery => 'Surgery and injuries';

  @override
  String get profileFamily => 'Hereditary and genetic conditions';

  @override
  String get profileOtherHistory => 'Other information for your doctor';

  @override
  String get profileActivity1 => 'Little activity, sedentary work';

  @override
  String get profileActivity2 => '1–2 workouts or walks a week';

  @override
  String get profileActivity3 => '3–4 workouts a week';

  @override
  String get profileActivity4 => '5+ workouts or physical work';

  @override
  String get profileNo => 'No';

  @override
  String get profileSometimes => 'Yes, sometimes';

  @override
  String get profileOften => 'Yes, almost constantly';

  @override
  String get profileDietNormal => 'Regular';

  @override
  String get profileDietVegetarian => 'Vegetarian';

  @override
  String get profileDietVegan => 'Vegan';

  @override
  String get profileDietKeto => 'Low carbohydrate / keto';

  @override
  String get profileDietFasting => 'Intermittent fasting';

  @override
  String get profileNeverSmoked => 'Do not smoke';

  @override
  String get profileSmokes => 'Smoke';

  @override
  String get profileFormerSmoker => 'Stopped smoking';

  @override
  String get profileNoAlcohol => 'Do not drink';

  @override
  String get profileFormerDrinker => 'Previously drank';

  @override
  String get profileAlcoholRare => 'Less than weekly';

  @override
  String get profileAlcoholWeekly => '1–3 times a week';

  @override
  String get profileAlcoholOften => 'More often';

  @override
  String get profilePacksHalf => 'Half a pack';

  @override
  String get profileNotStated => 'Not stated';

  @override
  String get profileEventName => 'What happened';

  @override
  String get profileFrom => 'From';

  @override
  String get profileTo => 'To';

  @override
  String get profileTemperature => 'Maximum temperature, °C (optional)';

  @override
  String get profileInstitution => 'Where';

  @override
  String get profileOutcomes => 'Hospitalization outcome';

  @override
  String get profileReaction => 'Reaction';

  @override
  String get profileAdd => 'Add';

  @override
  String get profileSave => 'Save';

  @override
  String get medicationExperience => 'Course experience';

  @override
  String get medicationFirstCourse => 'First course';

  @override
  String get medicationRepeatCourse => 'Repeat course';

  @override
  String get medicationUnknownCourse => 'Do not remember';

  @override
  String get medicationReason => 'Reason for prescription';

  @override
  String profileFilledPercent(int percent) {
    return '$percent% complete';
  }

  @override
  String profileEntries(int count) {
    return '$count entries';
  }

  @override
  String get tourOpenBasics => 'Open basic details';

  @override
  String get tourOpenUpload => 'Open upload options';

  @override
  String get otherRecords => 'Other records';

  @override
  String get pdfUnit => 'Unit';

  @override
  String get pdfReference => 'Reference';

  @override
  String get captureWhat => 'What happened?';

  @override
  String get captureHint => 'Describe what happened…';

  @override
  String get captureDictate => 'Dictate';

  @override
  String get captureExample => 'View example';

  @override
  String get captureCheck => 'Review entries';

  @override
  String get captureReview => 'Review entries';

  @override
  String get captureSource => 'Original story';

  @override
  String get captureConfirm => 'Confirm and save';

  @override
  String get captureVoiceHint =>
      'Use your device keyboard dictation or type your story.';

  @override
  String get captureLocalHint =>
      'Local draft. Check names, dates and sections before saving.';

  @override
  String get captureMissingDate =>
      'Specify the date: the year is missing or the date was not recognized.';

  @override
  String get captureKind => 'Section';

  @override
  String get captureIllness => 'Illness';

  @override
  String get captureMedication => 'Medication';

  @override
  String get captureHospital => 'Hospitalization';

  @override
  String get captureComplaint => 'Symptom';

  @override
  String get captureWeight => 'Weight';

  @override
  String get captureAllergy => 'Allergy';

  @override
  String get captureTravel => 'Travel';

  @override
  String get captureSample =>
      'I was ill with flu on 10.11.2026; taking vitamin D from 11.11.2026. A trip to a health resort.';

  @override
  String get medicationMode => 'Course mode';

  @override
  String get medicationConstant => 'Ongoing';

  @override
  String get medicationCourse => 'Course';

  @override
  String get diaryWhat => 'What did you measure?';

  @override
  String get diaryGlucose => 'Blood glucose';

  @override
  String get diaryPressure => 'Blood pressure';

  @override
  String get diarySleep => 'Sleep';

  @override
  String get diaryGlucoseValue => 'Glucose, mmol/L';

  @override
  String get diarySystolic => 'Systolic, mmHg';

  @override
  String get diaryDiastolic => 'Diastolic, mmHg';

  @override
  String get diarySleepValue => 'Duration, h';

  @override
  String get diarySave => 'Save measurement';

  @override
  String get diaryEntries => 'Entries';

  @override
  String get diaryEmpty => 'No entries yet.';

  @override
  String get selectPrint => 'Select for printing';

  @override
  String get printSelected => 'Print selected';

  @override
  String get medicationActive => 'taking';

  @override
  String get medicationCompleted => 'completed';

  @override
  String get guestCaption => 'Guest · example data';

  @override
  String get signInRegister => 'Sign in or register';

  @override
  String get labShort => 'Lab';

  @override
  String get reasonDoctorShort => 'Doctor prescribed';

  @override
  String get captureMedicationName => 'Medication and dosage';

  @override
  String get captureIllnessName => 'Illness';

  @override
  String get captureComplaintName => 'What is bothering you';

  @override
  String get captureHospitalName => 'Reason for hospitalization';

  @override
  String get captureAllergyName => 'Allergic to';

  @override
  String get captureStartDate => 'Start date';

  @override
  String get captureEndDate => 'End date';

  @override
  String get chooseDate => 'Choose date';

  @override
  String get chooseTime => 'Choose time';

  @override
  String get chartShow => 'Show chart';

  @override
  String get chartPreferenceError =>
      'Could not save chart preferences. Select again to retry.';

  @override
  String get chartMedicines => 'Medicines';

  @override
  String get chartIllnesses => 'Illnesses and hospital stays';

  @override
  String get chartLatest => 'Latest result';

  @override
  String get chartPrevious => 'Previous';

  @override
  String get chartAnalysisDates => 'Analysis dates';

  @override
  String get chartPriorCourses => 'Already taking at the first analysis';

  @override
  String get chartMedicinesOnDates => 'Medicines on analysis dates';

  @override
  String get chartNoMedicines => 'No medicine intake recorded';

  @override
  String visitChecklistTitle(String specialty) {
    return 'What $specialty usually reviews';
  }

  @override
  String get visitChecklistNotice =>
      'For reference: tests this specialist usually reviews, as listed in the prototype. This is not a prescription; ask your doctor for the exact list.';

  @override
  String get visitChecklistRealNotice =>
      'Explicitly linked records are shown without assigning an expiry date. An unlinked record does not mean the test was never performed.';

  @override
  String get visitChecklistUnavailable =>
      'A reference checklist is not yet available for this specialty.';

  @override
  String visitChecklistPresent(int count) {
    return 'Records available: $count';
  }

  @override
  String visitChecklistMissing(int count) {
    return 'No data or old in demo: $count';
  }

  @override
  String get visitChecklistNoData => 'No linked data';

  @override
  String visitChecklistOld(String date) {
    return 'Old in demo · $date';
  }

  @override
  String visitChecklistHasData(String date) {
    return 'Available · $date';
  }

  @override
  String get visitChecklistShare => 'Show to a doctor';

  @override
  String get visitChecklistFind => 'Find missing tests';

  @override
  String get visitChecklistButton => 'Which tests to bring →';

  @override
  String get resultUIExplain0What =>
      'The total number of white blood cells. They help protect the body against infection and inflammation.';

  @override
  String get resultUIExplain0Why =>
      'Higher counts can occur with infection or inflammation, during recovery, after exertion or stress, with smoking or certain medicines, including hormonal medicines. Lower counts can occur with some viral infections or medicines.';

  @override
  String get resultUIExplain0Influences =>
      'Recent illness, exertion the day before, eating before the test, smoking and medicines.';

  @override
  String get resultUIExplain1What =>
      'The most numerous white blood cells. They respond early to bacterial infection and inflammation.';

  @override
  String get resultUIExplain1Why =>
      'Higher counts are often associated with bacterial infection, inflammation, stress, exertion or hormonal medicines. Lower counts can occur with some viral infections and medicines.';

  @override
  String get resultUIExplain1Influences =>
      'Recent illness, exertion, smoking and medicines.';

  @override
  String get resultUIExplain2What =>
      'White blood cells that remove damaged cells and microbes.';

  @override
  String get resultUIExplain2Why =>
      'Higher counts can occur while recovering from infection, with chronic inflammation or other conditions assessed by a doctor.';

  @override
  String get resultUIExplain2Influences => 'A recent infection.';

  @override
  String get resultUIExplain3What =>
      'White blood cells involved in allergic reactions and defence against parasites.';

  @override
  String get resultUIExplain3Why =>
      'Higher counts can occur with allergies, including seasonal allergies, asthma, parasitic infections or certain medicines.';

  @override
  String get resultUIExplain3Influences =>
      'Pollen season, allergen exposure and medicines.';

  @override
  String get resultUIExplain4What =>
      'White blood cells involved in immune memory and defence against viruses.';

  @override
  String get resultUIExplain4Why =>
      'Higher counts can occur during or after viral infections. Lower counts can occur with severe stress, some infections or medicines.';

  @override
  String get resultUIExplain4Influences => 'A recent viral infection.';

  @override
  String get resultUIExplain5What =>
      'Red blood cell measures: how many cells carry oxygen and what proportion of the blood they occupy.';

  @override
  String get resultUIExplain5Why =>
      'Higher values can occur with dehydration, smoking, living at altitude or other conditions. Lower values are more often associated with anaemia.';

  @override
  String get resultUIExplain5Influences =>
      'Fluid intake the day before and smoking.';

  @override
  String get resultUIExplain6What =>
      'Blood sugar at the time the sample was taken.';

  @override
  String get resultUIExplain6Why =>
      'Higher values can occur after eating, with stress, carbohydrate metabolism disorders or certain medicines, including hormonal medicines.';

  @override
  String get resultUIExplain6Influences =>
      'Food or sweet drinks before the test, stress, illness and medicines.';

  @override
  String get resultUIExplain7What =>
      'Glycated haemoglobin reflects average blood sugar over roughly the previous three months.';

  @override
  String get resultUIExplain7Why =>
      'Higher values are associated with higher blood sugar over recent months. Anaemia and some red blood cell characteristics can affect the result.';

  @override
  String get resultUIExplain7Influences =>
      'Eating on the day of the test has little effect.';

  @override
  String get resultUIExplain8What =>
      'A pancreatic hormone that helps cells take up sugar.';

  @override
  String get resultUIExplain8Why =>
      'Higher fasting values can occur with reduced tissue sensitivity to insulin, excess weight or certain medicines.';

  @override
  String get resultUIExplain8Influences =>
      'The sample must be fasting; food beforehand can substantially change the result.';

  @override
  String get resultUIExplain9What =>
      'An index calculated from fasting glucose and insulin, reflecting tissue sensitivity to insulin.';

  @override
  String get resultUIExplain9Why =>
      'Higher values indicate reduced insulin sensitivity. The index is calculated only from fasting samples.';

  @override
  String get resultUIExplain9Influences =>
      'A non-fasting sample makes the index unreliable.';

  @override
  String get resultUIExplain10What =>
      'Low-density lipoprotein cholesterol, often called “bad” cholesterol.';

  @override
  String get resultUIExplain10Why =>
      'Higher values are associated with atherosclerosis risk. Diet, heredity, weight and thyroid function affect the level. Individual targets are determined by a doctor.';

  @override
  String get resultUIExplain10Influences =>
      'Fatty food the day before has little effect, but the sample is usually taken fasting.';

  @override
  String get resultUIExplain11What =>
      'High-density lipoprotein cholesterol, often called “good” cholesterol: it helps remove cholesterol from blood vessels.';

  @override
  String get resultUIExplain11Why =>
      'Lower values can occur with low physical activity, smoking, excess weight or carbohydrate metabolism disorders.';

  @override
  String get resultUIExplain11Influences => 'Smoking and physical activity.';

  @override
  String get resultUIExplain12What =>
      'Total blood cholesterol or its non-HDL fraction.';

  @override
  String get resultUIExplain12Why =>
      'It is assessed together with the other lipid profile results. A doctor determines the target value.';

  @override
  String get resultUIExplain12Influences =>
      'The sample is usually taken fasting.';

  @override
  String get resultUIExplain13What =>
      'Fats that the body uses as an energy reserve.';

  @override
  String get resultUIExplain13Why =>
      'Higher values can occur after food or alcohol, with excess weight, carbohydrate metabolism disorders or certain medicines.';

  @override
  String get resultUIExplain13Influences =>
      'Food and alcohol over the previous one to two days have a strong effect; the sample is taken fasting.';

  @override
  String get resultUIExplain14What =>
      'The amount of serum iron at the time the sample was taken.';

  @override
  String get resultUIExplain14Why =>
      'Levels vary substantially during the day and with food, so one value provides little context. It is assessed together with ferritin and other iron measures.';

  @override
  String get resultUIExplain14Influences =>
      'Time of day, food and iron medicines.';

  @override
  String get resultUIExplain15What => 'A protein that stores iron.';

  @override
  String get resultUIExplain15Why =>
      'Lower values usually reflect reduced iron stores. Higher values can occur with iron excess or inflammation, so high ferritin is assessed alongside other results.';

  @override
  String get resultUIExplain15Influences => 'Recent illness or inflammation.';

  @override
  String get resultUIExplain16What =>
      'Antibodies associated with allergic reactions.';

  @override
  String get resultUIExplain16Why =>
      'Results are assessed alongside symptoms: both a high value without symptoms and a normal value with symptoms can occur.';

  @override
  String get resultUIExplain16Influences =>
      'Anti-allergy medicines usually do not interfere with the blood test.';

  @override
  String get resultUIExplain17What =>
      'An end product of purine metabolism, removed by the kidneys.';

  @override
  String get resultUIExplain17Why =>
      'Higher values can occur with a diet high in meat and alcohol, kidney disorders or certain medicines.';

  @override
  String get resultUIExplain17Influences =>
      'Meat or alcohol the day before and dehydration.';

  @override
  String get resultUILatest => 'Latest';

  @override
  String get resultUIPrevious => 'Previous';

  @override
  String get resultUIChange => 'Change';

  @override
  String get resultUIValue => 'Value';

  @override
  String get resultUIDate => 'Date';

  @override
  String get resultUILaboratory => 'Laboratory';

  @override
  String get resultUIOpenBlank => 'Open lab report';

  @override
  String get resultUIReferenceHelp => 'What does “reference range” mean?';

  @override
  String get resultUIReferenceBody =>
      'A reference range is the interval printed next to the result by the laboratory. Being above or below it describes the value and is not a diagnosis. Ranges can differ by laboratory, method, sex and age. Your doctor explains what the result means for you.';

  @override
  String get resultUIShowReference => 'Laboratory reference range';

  @override
  String get resultUIExplain => 'Explain this indicator';

  @override
  String get resultUIExplanation => 'Indicator reference information';

  @override
  String get resultUIWhat => 'What it measures';

  @override
  String get resultUIFacts => 'Your data';

  @override
  String get resultUIWhy =>
      'General associations with values outside the range';

  @override
  String get resultUIInfluences => 'What can affect the result';

  @override
  String get resultUIQuestions => 'Questions to ask your doctor';

  @override
  String get resultUIQuestionRepeat => 'Should I repeat this test, and when?';

  @override
  String get resultUIQuestionContext =>
      'Could my medicines or a recent illness affect the result?';

  @override
  String get resultUIQuestionMore => 'Are additional tests needed?';

  @override
  String get resultUIExplainNotice =>
      'This is reference information, not a diagnosis or treatment recommendation. Your doctor explains what the result means for you.';

  @override
  String get resultUIExplainFallback =>
      'Discuss a result outside the laboratory reference range with your doctor. It does not by itself mean a disease.';

  @override
  String get resultUIInfluencesFallback =>
      'Preparation for the test, recent illness and medicines.';

  @override
  String get resultUINoExplanation =>
      'Detailed reference information for this indicator will be added later.';

  @override
  String get resultUIAddToTests => 'Add to tests to take';

  @override
  String get resultUIInTests => 'In tests to take';

  @override
  String get resultUITestsHint => 'Find a nearby laboratory';

  @override
  String get resultUISelectedHint => 'Select again to remove';

  @override
  String get resultUIInterpretedBy => 'Reviewed by';

  @override
  String get resultUIInDoctorSearch => 'In doctor search';

  @override
  String get resultUIFindLabs => 'Find a laboratory →';

  @override
  String get resultUIFindDoctors => 'Nearby doctors →';

  @override
  String get resultUISpecialists =>
      'Specialists who usually review these tests';

  @override
  String get resultUIFindNearby => 'Find nearby →';

  @override
  String get resultUIChooseResult => 'Indicator';

  @override
  String get resultUIEmptyAdd => 'Add an analysis';

  @override
  String get resultUINoNumericDelta =>
      'Changes are not calculated for comparison or qualitative values.';

  @override
  String get resultUIReferenceDemo => 'Demonstration data';

  @override
  String resultUILatestFact(String value, String unit, String reference) {
    return 'Latest result: $value $unit. Laboratory reference range: $reference.';
  }

  @override
  String resultUIOutsideCount(int count, int outside) {
    return 'Of $count samples, $outside are outside the reference range.';
  }

  @override
  String resultUIChangeFact(String change) {
    return 'Change from the previous sample: $change.';
  }

  @override
  String resultUIGroupFallback(String group) {
    return 'An indicator in the “$group” group.';
  }

  @override
  String get resultUISpecialtyPhysician => 'Physician';

  @override
  String get resultUISpecialtyEndocrinologist => 'Endocrinologist';

  @override
  String get resultUISpecialtyHaematologist => 'Haematologist';

  @override
  String get resultUISpecialtyCardiologist => 'Cardiologist';

  @override
  String get resultUISpecialtyGastroenterologist => 'Gastroenterologist';

  @override
  String get resultUISpecialtyGynaecologist => 'Gynaecologist';

  @override
  String get resultUISpecialtyNephrologist => 'Nephrologist';

  @override
  String get resultUISpecialtyAllergist => 'Allergist-immunologist';

  @override
  String get resultUISpecialtyUrologist => 'Urologist';

  @override
  String get resultUISpecialtyInfectious => 'Infectious disease specialist';

  @override
  String get resultUISpecialtyRheumatologist => 'Rheumatologist';

  @override
  String get resultUISpecialtyOncologist => 'Oncologist';

  @override
  String get summaryPresetAll => 'All';

  @override
  String get summaryPresetWithData => 'With data';

  @override
  String get summaryPresetOutside => 'Outside reference';

  @override
  String get summaryPresetNone => 'Clear all';

  @override
  String get summarySelectGroup => 'select all';

  @override
  String get summaryClearGroup => 'clear';

  @override
  String get summarySelectionSaveError =>
      'Could not save the selection. Try saving again.';

  @override
  String get summarySearchFound => 'Found:';

  @override
  String summarySearchMore(int count) {
    return 'And $count more';
  }

  @override
  String get accessDemoNotice =>
      'Access demonstration. Changes below grant no server permissions and send no notifications.';

  @override
  String get accessMother => 'Mother';

  @override
  String get accessPatient => 'Patient';

  @override
  String get accessVisitLink => 'Visit link';

  @override
  String get accessPermanent => 'Permanent';

  @override
  String get accessOneDay => 'One-time link, 24 h';

  @override
  String get accessOpen => 'Open';

  @override
  String get accessExpired => 'Expired';

  @override
  String get accessClosed => 'Closed';

  @override
  String get accessRequested => 'Requested';

  @override
  String accessOpenedDate(String date) {
    return 'Access opened: $date';
  }

  @override
  String accessClosedDate(String date) {
    return 'Access closed: $date';
  }

  @override
  String accessViewedDate(String date) {
    return 'Last viewed: $date';
  }

  @override
  String accessAnalysisDate(String date) {
    return 'Latest analysis: $date';
  }

  @override
  String get accessDataHidden => 'Data hidden';

  @override
  String get accessCloseAction => 'Close access';

  @override
  String get accessReopenAction => 'Reopen';

  @override
  String get accessViewAction => 'View analyses';

  @override
  String get accessRequestAction => 'Request access again';

  @override
  String get accessWaiting => 'Waiting for a response';

  @override
  String get accessReadOnlyNotice => 'Read only · synthetic example';

  @override
  String get accessExitView => 'Exit shared view';

  @override
  String get accessSameDemo =>
      'All people in this demonstration display the same synthetic data.';

  @override
  String accessPreviewCount(int count) {
    return 'Indicators included: $count';
  }

  @override
  String get accessPreviewTitle => 'Specialist preview';

  @override
  String get accessHistoryTab => 'Analyses';

  @override
  String get accessHeight => 'Height, cm';

  @override
  String get accessCity => 'City';

  @override
  String get uploadContextTitle => 'What happened before this test?';

  @override
  String get uploadContextIntro =>
      'Context is kept separately from report recognition. Fill it in now or return later. Leave dates you do not remember blank.';

  @override
  String get uploadContextDemo =>
      'Synthetic questionnaire preview. These answers are not imported into your medical records.';

  @override
  String get uploadContextSampleDate => 'Test date · if known';

  @override
  String get uploadContextRecentIllness =>
      'Were you ill in the 3 weeks before the test?';

  @override
  String get uploadContextIllnessName => 'Illness';

  @override
  String get uploadContextAntibiotics => 'Antibiotics · if taken';

  @override
  String get uploadContextCurrentMedicines =>
      'Current medicines and supplements';

  @override
  String get uploadContextMedicineHint =>
      'Uncheck medicines you no longer take. Enter the test date above to record the end of a course.';

  @override
  String get uploadContextNewMedicine => '+ Started a new medicine';

  @override
  String get uploadContextWeight => 'Current weight';

  @override
  String get uploadContextWeightValue => 'Weight, kg · optional';

  @override
  String get uploadContextFasting => 'Was this a fasting test?';

  @override
  String get uploadContextUnusual => 'Anything unusual beforehand?';

  @override
  String get uploadContextNote => 'Exercise, alcohol, stress, lack of sleep';

  @override
  String get uploadContextYes => 'Yes';

  @override
  String get uploadContextSaveFailed =>
      'Could not save the draft on this device. Retry before closing.';

  @override
  String get uploadContextConfirmFailed =>
      'Could not confirm the context. The draft is kept; review it and retry.';

  @override
  String get uploadContextConfirmed => 'Context confirmed on this device.';

  @override
  String get uploadContextDraftNotice =>
      'Saving a draft does not add records to medical history. Confirmation is a separate action.';

  @override
  String get uploadContextSaveDraft => 'Save draft';

  @override
  String get uploadContextDraftSaved => 'Draft saved on this device';

  @override
  String get uploadContextConfirm => 'Confirm context';

  @override
  String get visitReasonPreHospital => 'Before hospital admission or surgery';

  @override
  String get visitReasonOccupational => 'Occupational examination';

  @override
  String get visitReasonSelf => 'Personal check';

  @override
  String get visitReasonCustom => 'Custom reason';

  @override
  String get visitReasonCustomHint => 'For example: a health retreat in March';

  @override
  String get visitReasonRememberHint =>
      'Custom reasons are kept so you can choose them with one tap next time.';

  @override
  String get visitReasonPreviewOnly =>
      'Reasons in this preview are kept only until the app closes.';

  @override
  String get visitReasonExplanation =>
      'Choose why the tests were taken to find results from health retreats, routine examinations or hospital stays.';

  @override
  String get visitReasonClear => 'Clear reason';

  @override
  String get uploadContextResume => 'Test context';

  @override
  String get uploadContextOpenFailed =>
      'Could not open the context. The attachment remains selected; try again.';

  @override
  String get resultUIFilterName => 'Filter by name';

  @override
  String get plannedResultsTitle => 'From your indicator list';

  @override
  String get plannedResultFind => 'Find';

  @override
  String get plannedResultRemove => 'Remove from list';

  @override
  String get resultUIValidityFourteenDays => '14 days';

  @override
  String get resultUIValidityMonth => '1 month';

  @override
  String get resultUIValidityCommon =>
      'usually 10–14 days, sometimes up to 30 for an outpatient appointment';

  @override
  String get resultUIValidityBiochemistry =>
      'biochemistry: usually 10–14 days, sometimes up to 30 for an outpatient appointment';

  @override
  String get resultUIValidityInfections =>
      'no more than a month before hospital admission; sometimes up to three months for other purposes';

  @override
  String get resultUIValidityDemo => 'Demonstration reference';

  @override
  String get resultUIRenewSystem => 'Repeat tests: find nearby laboratories →';

  @override
  String get resultUIPrimaryCareHelp =>
      'A physician can help clarify the problem, choose another specialist and plan an examination.';

  @override
  String get resultUIAlso0 =>
      'dietitian, cardiologist, neurologist, psychiatrist';

  @override
  String get resultUIAlsoAlmostAll => 'reviewed by almost all specialists';

  @override
  String get resultUIAlso2 =>
      'dietitian, neurologist, phlebologist, ophthalmologist';

  @override
  String get resultUIAlso3 =>
      'dietitian, neurologist, psychiatrist, cardiologist';

  @override
  String get resultUIAlso5 => 'neurologist, orthopedic trauma surgeon';

  @override
  String get resultUIAlso6 => 'physician, dermatologist, pulmonologist';

  @override
  String get resultUIAlso7 => 'cardiologist, neurologist, paediatrician';

  @override
  String get resultUIAlso8 => 'neurologist';

  @override
  String get resultUIAlso9 => 'rheumatologist, neurologist';

  @override
  String get resultUIAlso10 => 'surgeon, oncologist, dentist';

  @override
  String get resultUIAlso12 => 'the treating doctor before surgery, surgeon';

  @override
  String get resultUIAlso13 => 'neurologist, orthopedic trauma surgeon';

  @override
  String get resultUIAlso14 =>
      'neurologist, psychiatrist, surgeon before surgery';

  @override
  String get resultUIAlso15 => 'surgeon';

  @override
  String get resultUIHighShort => 'high';

  @override
  String get resultUILowShort => 'low';

  @override
  String resultUIValidityDescription(String duration, String details) {
    return 'The demonstration lists $duration for admission and surgery: $details. The clinic specifies the exact period.';
  }

  @override
  String resultUILastSample(String date) {
    return 'Latest sample: $date.';
  }

  @override
  String resultUIAlsoSpecialists(String names) {
    return 'Also reviewed by: $names.';
  }

  @override
  String get summaryPickerTitle => 'Which systems to show';

  @override
  String summaryPickerCount(int count, int total) {
    return 'Selected $count of $total. We’ll remember your choice.';
  }

  @override
  String get summaryPickerDone => 'Done';

  @override
  String summaryPickerIndicators(int count) {
    return '$count measures';
  }

  @override
  String get summaryPickerNoData => 'no data';

  @override
  String get summaryPickerOutside => 'outside reference';

  @override
  String summaryPickerCountCompact(int count, int total) {
    return '$count/$total';
  }

  @override
  String get homeTitle => 'Home';

  @override
  String get homeClassic => 'Classic';

  @override
  String get homePersonal => 'My dashboard';

  @override
  String get homeWidgets => 'My widgets';

  @override
  String get homeConfigure => 'Customize';

  @override
  String get homeConfigureTitle => 'Add widgets';

  @override
  String get homeOtherWidgets => 'Other widgets';

  @override
  String get homeWidgetsTab => 'Widgets';

  @override
  String get homeMetricsTab => 'Indicators';

  @override
  String get homeChart => 'Chart';

  @override
  String get homeTwoVisits => 'Last two tests';

  @override
  String get homeOrder => 'Reorder';

  @override
  String get homeOrderHint =>
      'Drag a widget by its handle or use the arrow buttons.';

  @override
  String get homeDone => 'Done';

  @override
  String get homeMoveUp => 'Move earlier';

  @override
  String get homeMoveDown => 'Move later';

  @override
  String get homeAddWidgetsHint =>
      'Choose the indicators and systems you want to see on Home.';

  @override
  String get homeSettingsError => 'Could not save Home settings. Try again.';

  @override
  String get homeFirstAnalysis => 'Add your first test';

  @override
  String get homeFirstAnalysisHint =>
      'Use a photo or PDF, including a previous test. After a second test, you can see changes over time.';

  @override
  String get homeFillProfile => 'Complete profile';

  @override
  String get homeProfileHint => 'Sex, age and height';

  @override
  String get homeEventHint => 'Illness, symptom or medication';

  @override
  String get homeMore => 'More';

  @override
  String get homeProfileMenu => 'Profile menu';

  @override
  String get homeNoNotifications => 'No notifications yet';

  @override
  String get homeExpand => 'Expand card';

  @override
  String get homeCollapse => 'Collapse card';

  @override
  String get homeHelp => 'How to use My dashboard';

  @override
  String get homeGuideConfigure =>
      'Choose widgets and indicators for Home. Each system can show a chart or compare its last two tests.';

  @override
  String get homeGuideExpand =>
      'Expand a system card to see more indicators. Select its name to open details.';

  @override
  String get homeGuideOrder => 'Open Reorder to move the cards.';

  @override
  String get homeGuideEmpty =>
      'After your first entry, you can choose widgets for My dashboard.';

  @override
  String get homeEmailImport => 'Send by email';

  @override
  String get homeEmailImportHint =>
      'Copy the sample address to try forwarding a test message.';

  @override
  String get profilePartiallyFilled => 'Partially complete';

  @override
  String get profileNotFilled => 'Incomplete';

  @override
  String get resultQuestion => 'Question for a doctor';

  @override
  String get resultQuestionSaved => 'Saved for the doctor';

  @override
  String get directoryDoctorQuestions => 'My questions for the doctor';

  @override
  String get uploadNeedsReview => 'Review needed';

  @override
  String get homeConfigureFromSettings => 'Customize Home';

  @override
  String get introductionExampleBody =>
      'After a second test, you can compare the results. Open the example to see the table and charts.';

  @override
  String get introductionDiaryBody =>
      'Record glucose, blood pressure and sleep. Repeated readings appear in the diary widget charts.';

  @override
  String get introductionEventBody =>
      'Add an illness, symptom or medication course to see what happened between tests.';

  @override
  String get captureDictationConsent =>
      'Your browser will request microphone access and may send the audio to its speech service. You can review and edit the transcript in the text field.';

  @override
  String get captureDictationActive => 'Browser dictation is running.';

  @override
  String get captureDictationStop => 'Stop dictation';

  @override
  String get captureDictationFailed =>
      'Dictation is unavailable. Check microphone access or type your story.';

  @override
  String get directoryOtherDoctors => 'Other doctors nearby';

  @override
  String get directoryAllDoctorsNearby => 'All doctors nearby';

  @override
  String directoryDoctorResults(int count) {
    return 'Doctors nearby: $count';
  }

  @override
  String get directoryExampleDoctorNote =>
      'Example doctors and prices are illustrative. Book on the clinic\'s website.';

  @override
  String get exampleContactsSignedIn =>
      'Signed in to the example. The data is stored on this device.';

  @override
  String get exampleContactsSaveError =>
      'Could not save the example contact details.';

  @override
  String get exampleNotificationsLocal =>
      'The example does not send notifications.';

  @override
  String get directoryInitialAppointment => 'initial consultation';

  @override
  String get directoryResearchReference => 'Test reference →';

  @override
  String get directoryBalanced => 'Best balance';

  @override
  String get directoryCheapest => 'Lowest price';

  @override
  String get demoLabDefaultAddress => 'Saint Petersburg, Marata Street';

  @override
  String get demoLabLocationTitle => 'Where are you?';

  @override
  String get demoLabLocationNote =>
      'This address is used in the example. Distances and travel times are illustrative.';

  @override
  String get demoLabAddressField => 'City, street';

  @override
  String get demoLabSearch => 'Find a test, for example ferritin';

  @override
  String get demoLabUseSamplePosition => 'Use the demo location';

  @override
  String get demoLabSamplePosition => 'Saint Petersburg, demo location';

  @override
  String get demoLabApplyAddress => 'Done';

  @override
  String get demoLabAddressSaveFailed =>
      'Could not save the example address. Try again.';

  @override
  String get demoLabAroundClock => 'open 24 hours';

  @override
  String get demoLabSameDay => 'on the day of the test';

  @override
  String get demoLabOneDay => 'in 1 day';

  @override
  String get demoLabOneToTwoDays => 'in 1–2 days';

  @override
  String get demoLabTwoDays => 'in 2 days';

  @override
  String demoLabResultTime(String time) {
    return 'results $time';
  }

  @override
  String demoLabPriceBreakdown(String tests, String draw) {
    return 'tests $tests ₽ + blood draw $draw ₽';
  }

  @override
  String demoLabDistance(String distance) {
    return '$distance km';
  }

  @override
  String demoLabTravelTime(int minutes) {
    return '~$minutes min travel time';
  }

  @override
  String get demoOtherLabs => 'Other labs nearby';

  @override
  String get demoLabOffersNote =>
      'Labs, prices, opening hours and turnaround times are illustrative. Use the live directory to check details or book with the lab.';

  @override
  String get directorySoonest => 'Earliest appointment';

  @override
  String directoryAppointment(String slot) {
    return 'Next appointment: $slot';
  }

  @override
  String get directoryCheckWebsite => 'check the clinic website';

  @override
  String get directoryBookWebsite => 'Book on the clinic website';

  @override
  String directoryDemoBooking(String clinic) {
    return 'This example shows booking on the $clinic website. The clinic, prices and times are for demonstration.';
  }

  @override
  String get homeTwoVisitsShort => '2 tests';

  @override
  String get homeOnScreen => 'Show';

  @override
  String get homeAboveRange => 'Above reference';

  @override
  String get homeAllWithinReference => 'Within reference limits';

  @override
  String get homeWithinReference => 'within reference';

  @override
  String homeOutsideReference(int count) {
    return '$count outside reference limits';
  }

  @override
  String get homeReferenceMissing => 'no reference';

  @override
  String get homeHasResults => 'Results available';

  @override
  String get homeBelowRange => 'Below reference';

  @override
  String get homeGuideSpecialWidget =>
      'Select the diary, events or history to add them to Home.';

  @override
  String get homeGuidePickMetric => 'Search by indicator name and select it.';

  @override
  String get homeGuideFormat =>
      'Try switching between a chart and the last two tests.';

  @override
  String get homeGuideVisibility => 'Use Show to add a system card to Home.';

  @override
  String get homeGuideSave => 'Select Done to save the widgets.';

  @override
  String get homeAllSystemIndicators => 'All system indicators';

  @override
  String get homeGuideOpenMetrics => 'Open Indicators to search for a test.';

  @override
  String get homeGuideMove =>
      'Use an arrow or drag a card to move it. The new order saves immediately.';

  @override
  String get homeSystolic => 'Systolic';

  @override
  String get homeDiastolic => 'Diastolic';

  @override
  String get historyDynamics => 'Analysis trends';

  @override
  String get historyNoVisits => 'Confirmed results will appear here.';

  @override
  String get historyNoVisitsInPeriod =>
      'No visits in this period. Choose another date range.';

  @override
  String get historyShareReport => 'Share analyses';

  @override
  String get historyFilterClose => 'Close date filters';

  @override
  String get historyFilters => 'Filters';

  @override
  String get historyFilterTitle => 'History filters';

  @override
  String get historyFilterApply => 'Apply';

  @override
  String get historyBetweenVisits => 'Events between visits';

  @override
  String get supportMeasurement => 'New measurement type';

  @override
  String get supportSuggestMeasurement => 'Suggest a measurement type';

  @override
  String get supportDeleteData => 'Delete all my data';

  @override
  String get supportDeleteBody =>
      'Prepare a request for support and include an email address for the reply.';

  @override
  String get supportDeleteTemplate =>
      'Please delete all my data and tell me the outcome.';

  @override
  String get supportLocalDraft => 'This form saves a draft on this device.';

  @override
  String get supportSaveDraft => 'Save draft';

  @override
  String get supportDraftSaved => 'Draft saved on this device.';

  @override
  String get supportDraftError =>
      'Could not save the draft. Copy your message and try again.';

  @override
  String get supportDraftLoadError => 'Could not open the saved draft.';

  @override
  String get supportReplyEmail => 'Reply email';

  @override
  String get supportCheckEmail => 'Check the email address.';

  @override
  String get shareSendLink => 'Send link';

  @override
  String get shareSend => 'Send';

  @override
  String get sharePageTitle => 'Share';

  @override
  String get shareOpenExample => 'Open sample report';

  @override
  String get shareOpenFailed =>
      'Could not open the sample. Copy the link to open it.';

  @override
  String get sharePublicSampleNote =>
      'The link opens a synthetic sample report.';

  @override
  String get accountLogoutTitle => 'Sign out of your account?';

  @override
  String get accountLogoutBody =>
      'You can sign in again to use cloud features on this device.';

  @override
  String get demoLogin => 'Demo sign-in';

  @override
  String get demoLoginExplanation =>
      'Use a test phone number or email. Messages are not sent.';

  @override
  String get demoLoginByPhone => 'By phone';

  @override
  String get demoLoginByEmail => 'By email';

  @override
  String get demoLoginGetCode => 'Get code';

  @override
  String get demoLoginCodeHint => 'Test code: 123456.';

  @override
  String get demoLoginWrongCode => 'Check the code and try again.';

  @override
  String get demoLoginBadPhone => 'Check the phone number.';

  @override
  String get demoLoginEditContact => 'Change contact';

  @override
  String get demoLoginResendCode => 'Get code again';

  @override
  String get demoLoginSignedIn => 'Signed in to the demo';

  @override
  String get demoLoginSharedPrompt =>
      'Sign in to view the sample incoming access list.';

  @override
  String get labVisitSource => 'Laboratory or clinic';

  @override
  String get labVisitAddIndicator => 'Add indicator';

  @override
  String get labVisitRemoveIndicator => 'Remove indicator';

  @override
  String get labVisitReferenceType => 'Reference from the report';

  @override
  String get labVisitReferenceBoth => 'Lower and upper bounds';

  @override
  String get labVisitReferenceLower => 'Lower bound only';

  @override
  String get labVisitReferenceUpper => 'Upper bound only';

  @override
  String get labVisitReferenceText => 'Text or unavailable';

  @override
  String get labVisitLower => 'Lower bound';

  @override
  String get labVisitUpper => 'Upper bound';

  @override
  String get labVisitReferenceOrder =>
      'The upper bound must be at least the lower bound.';

  @override
  String get labVisitConfirmTitle => 'Confirm results';

  @override
  String get labVisitConfirmBody =>
      'Check values, units and reference ranges against the original before saving.';

  @override
  String get labVisitConfirmSave => 'Confirm and save';

  @override
  String get labVisitDeleteTitle => 'Delete this lab visit?';

  @override
  String get labVisitDeleteBody =>
      'All results from this visit will disappear from history and charts.';

  @override
  String get labVisitSaved => 'Lab visit saved';

  @override
  String get diaryTrends => 'Measurement trends';

  @override
  String get homeEmailCopied =>
      'Sample address copied. Paste it into the To field when forwarding a test message.';

  @override
  String get demoLoginCode => 'Test code';

  @override
  String get originalsPreview => 'Open original';

  @override
  String get originalsRemoveTitle => 'Delete this attachment?';

  @override
  String get originalsRemoveInUse =>
      'This attachment has a processing history or cloud copy.';

  @override
  String get originalsRemoved => 'Attachment deleted';

  @override
  String get demoLogout => 'Sign out';

  @override
  String get labVisitTime => 'Time (optional)';

  @override
  String get labVisitTimeInvalid => 'Enter time as HH:MM.';

  @override
  String get labVisitEmpty => 'Your uploaded lab reports will appear here.';

  @override
  String get labVisitManage => 'Manage records';

  @override
  String get labVisitInputMethod => 'Added via';

  @override
  String get labVisitFromManual => 'Manual entry';

  @override
  String get labVisitFromFile => 'Lab report';

  @override
  String get labVisitEntryTitle => 'Enter results manually';

  @override
  String get labVisitSourceLabel => 'Source';

  @override
  String get labVisitDate => 'Sample date';

  @override
  String get labVisitIndicators => 'Indicators';

  @override
  String get labVisitIndicator => 'Indicator';

  @override
  String get labVisitAdvanced => 'Additional details';

  @override
  String get labVisitSave => 'Save';

  @override
  String get labVisitFromExample =>
      'The results you enter will be saved to your own history on this device.';

  @override
  String get labVisitDefaultProfile => 'My profile';

  @override
  String get labVisitManualHint => 'Copy the values from the lab report';

  @override
  String get labVisitValue => 'Value';

  @override
  String get labVisitUnit => 'Unit of measure';

  @override
  String get labVisitIndicatorHint => 'Start typing a name';

  @override
  String get labVisitUnitHint => 'For example, mmol/L';
}
