import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('id')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TandaKita'**
  String get appTitle;

  /// No description provided for @languageSelection.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get languageSelection;

  /// No description provided for @indonesian.
  ///
  /// In en, this message translates to:
  /// **'Indonesian'**
  String get indonesian;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @permissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow TandaKita to access'**
  String get permissionTitle;

  /// No description provided for @cameraPermission.
  ///
  /// In en, this message translates to:
  /// **'Camera to detect\nsign language'**
  String get cameraPermission;

  /// No description provided for @microphonePermission.
  ///
  /// In en, this message translates to:
  /// **'Microphone to recognize\nvoice'**
  String get microphonePermission;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @requestingPermission.
  ///
  /// In en, this message translates to:
  /// **'Requesting permission...'**
  String get requestingPermission;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success!'**
  String get success;

  /// No description provided for @permissionGrantedMessage.
  ///
  /// In en, this message translates to:
  /// **'All permissions have been granted. You can continue to the login page.'**
  String get permissionGrantedMessage;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @permissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Permission Required'**
  String get permissionRequired;

  /// No description provided for @permissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'The app requires access to {permissions} to function properly. Please grant permission or open settings to enable permissions manually.'**
  String permissionDeniedMessage(String permissions);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @permissionErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while requesting permission. Please try again.'**
  String get permissionErrorMessage;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @transcribe.
  ///
  /// In en, this message translates to:
  /// **'Transcribe'**
  String get transcribe;

  /// No description provided for @practice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practice;

  /// No description provided for @clickPlayToRecord.
  ///
  /// In en, this message translates to:
  /// **'Click Play to record and translate gestures'**
  String get clickPlayToRecord;

  /// No description provided for @detectedSign.
  ///
  /// In en, this message translates to:
  /// **'Detected Sign'**
  String get detectedSign;

  /// No description provided for @confidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence: {percentage}%'**
  String confidence(String percentage);

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @initializing.
  ///
  /// In en, this message translates to:
  /// **'Initializing...'**
  String get initializing;

  /// No description provided for @loadingModel.
  ///
  /// In en, this message translates to:
  /// **'Loading model...'**
  String get loadingModel;

  /// No description provided for @modelLoadedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Model loaded successfully'**
  String get modelLoadedSuccessfully;

  /// No description provided for @errorLoadingModel.
  ///
  /// In en, this message translates to:
  /// **'Error loading model: {error}'**
  String errorLoadingModel(String error);

  /// No description provided for @noCamerasAvailable.
  ///
  /// In en, this message translates to:
  /// **'No cameras available'**
  String get noCamerasAvailable;

  /// No description provided for @initializingCamera.
  ///
  /// In en, this message translates to:
  /// **'Initializing camera...'**
  String get initializingCamera;

  /// No description provided for @readyForDetection.
  ///
  /// In en, this message translates to:
  /// **'Ready for detection'**
  String get readyForDetection;

  /// No description provided for @errorInitializingCamera.
  ///
  /// In en, this message translates to:
  /// **'Error initializing camera: {error}'**
  String errorInitializingCamera(String error);

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember Me'**
  String get rememberMe;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @microphone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get microphone;

  /// No description provided for @and.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get and;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get welcome;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Translate sign language in real-time'**
  String get welcomeMessage;

  /// No description provided for @clickRecordToStart.
  ///
  /// In en, this message translates to:
  /// **'Click record button to start recording'**
  String get clickRecordToStart;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @playAudio.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playAudio;

  /// No description provided for @record.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get record;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @signLanguageWords.
  ///
  /// In en, this message translates to:
  /// **'Sign Language Words'**
  String get signLanguageWords;

  /// No description provided for @addSignLanguage.
  ///
  /// In en, this message translates to:
  /// **'Add Sign Language'**
  String get addSignLanguage;

  /// No description provided for @howToCreateGif.
  ///
  /// In en, this message translates to:
  /// **'How to Create GIF'**
  String get howToCreateGif;

  /// No description provided for @enterWordDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter word description'**
  String get enterWordDescription;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @uploadGif.
  ///
  /// In en, this message translates to:
  /// **'Upload GIF'**
  String get uploadGif;

  /// No description provided for @selectGifFile.
  ///
  /// In en, this message translates to:
  /// **'Select GIF file'**
  String get selectGifFile;

  /// No description provided for @signLanguageTranslator.
  ///
  /// In en, this message translates to:
  /// **'Sign Language Translator'**
  String get signLanguageTranslator;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @errorMessage.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String errorMessage(String message);

  /// No description provided for @placeHandHere.
  ///
  /// In en, this message translates to:
  /// **'Place hand here'**
  String get placeHandHere;

  /// No description provided for @handInstructionMessage.
  ///
  /// In en, this message translates to:
  /// **'Hold your hand steady in front of the camera to detect sign language letters'**
  String get handInstructionMessage;

  /// No description provided for @sentence.
  ///
  /// In en, this message translates to:
  /// **'Sentence'**
  String get sentence;

  /// No description provided for @speakSentence.
  ///
  /// In en, this message translates to:
  /// **'Speak sentence'**
  String get speakSentence;

  /// No description provided for @startSigningMessage.
  ///
  /// In en, this message translates to:
  /// **'Start signing to build your sentence...'**
  String get startSigningMessage;

  /// No description provided for @translationSettings.
  ///
  /// In en, this message translates to:
  /// **'Translation Settings'**
  String get translationSettings;

  /// No description provided for @confidenceThreshold.
  ///
  /// In en, this message translates to:
  /// **'Confidence Threshold: {percentage}%'**
  String confidenceThreshold(String percentage);

  /// No description provided for @wordCompletionTimeout.
  ///
  /// In en, this message translates to:
  /// **'Word Completion Timeout: {timeout}ms'**
  String wordCompletionTimeout(String timeout);

  /// No description provided for @enableWordSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Enable Word Suggestions'**
  String get enableWordSuggestions;

  /// No description provided for @showWordCompletionSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Show word completion suggestions'**
  String get showWordCompletionSuggestions;

  /// No description provided for @autoSaveTranslations.
  ///
  /// In en, this message translates to:
  /// **'Auto-save Translations'**
  String get autoSaveTranslations;

  /// No description provided for @saveTranslationsAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Save translations automatically'**
  String get saveTranslationsAutomatically;

  /// No description provided for @wordCompleted.
  ///
  /// In en, this message translates to:
  /// **'Word Completed'**
  String get wordCompleted;

  /// No description provided for @removeWord.
  ///
  /// In en, this message translates to:
  /// **'Remove Word'**
  String get removeWord;

  /// No description provided for @clearSentence.
  ///
  /// In en, this message translates to:
  /// **'Clear Sentence'**
  String get clearSentence;

  /// No description provided for @saveSentence.
  ///
  /// In en, this message translates to:
  /// **'Save Sentence'**
  String get saveSentence;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @findWord.
  ///
  /// In en, this message translates to:
  /// **'Find word'**
  String get findWord;

  /// No description provided for @enableAutoComplete.
  ///
  /// In en, this message translates to:
  /// **'Enable Auto-Complete'**
  String get enableAutoComplete;

  /// No description provided for @autoCompleteDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatically complete words when possible'**
  String get autoCompleteDescription;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @speechRate.
  ///
  /// In en, this message translates to:
  /// **'Speech Rate'**
  String get speechRate;

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volume;

  /// No description provided for @pitch.
  ///
  /// In en, this message translates to:
  /// **'Pitch'**
  String get pitch;

  /// No description provided for @testSpeech.
  ///
  /// In en, this message translates to:
  /// **'Test Speech'**
  String get testSpeech;

  /// No description provided for @gifTutorialStep1.
  ///
  /// In en, this message translates to:
  /// **'1. Download Gif Maker from Play Store'**
  String get gifTutorialStep1;

  /// No description provided for @gifTutorialStep2.
  ///
  /// In en, this message translates to:
  /// **'2. Open Gif Maker App'**
  String get gifTutorialStep2;

  /// No description provided for @gifTutorialStep3.
  ///
  /// In en, this message translates to:
  /// **'3. Add the video file you want to make into GIF'**
  String get gifTutorialStep3;

  /// No description provided for @gifTutorialStep4.
  ///
  /// In en, this message translates to:
  /// **'4. Please edit the duration of the GIF video'**
  String get gifTutorialStep4;

  /// No description provided for @gifTutorialStep5.
  ///
  /// In en, this message translates to:
  /// **'5. Save the GIF video'**
  String get gifTutorialStep5;

  /// No description provided for @completeWord.
  ///
  /// In en, this message translates to:
  /// **'Complete Word'**
  String get completeWord;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;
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
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
