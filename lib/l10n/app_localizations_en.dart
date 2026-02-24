// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TandaKita';

  @override
  String get languageSelection => 'Select Language';

  @override
  String get indonesian => 'Indonesian';

  @override
  String get english => 'English';

  @override
  String get next => 'Next';

  @override
  String get permissionTitle => 'Allow TandaKita to access';

  @override
  String get cameraPermission => 'Camera to detect\nsign language';

  @override
  String get microphonePermission => 'Microphone to recognize\nvoice';

  @override
  String get allow => 'Allow';

  @override
  String get requestingPermission => 'Requesting permission...';

  @override
  String get success => 'Success!';

  @override
  String get permissionGrantedMessage =>
      'All permissions have been granted. You can continue to the login page.';

  @override
  String get continueAction => 'Continue';

  @override
  String get permissionRequired => 'Permission Required';

  @override
  String permissionDeniedMessage(String permissions) {
    return 'The app requires access to $permissions to function properly. Please grant permission or open settings to enable permissions manually.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get settings => 'Settings';

  @override
  String get error => 'Error';

  @override
  String get permissionErrorMessage =>
      'An error occurred while requesting permission. Please try again.';

  @override
  String get ok => 'OK';

  @override
  String get home => 'Home';

  @override
  String get transcribe => 'Transcribe';

  @override
  String get practice => 'Practice';

  @override
  String get clickPlayToRecord => 'Click Play to record and translate gestures';

  @override
  String get detectedSign => 'Detected Sign';

  @override
  String confidence(String percentage) {
    return 'Confidence: $percentage%';
  }

  @override
  String get play => 'Play';

  @override
  String get initializing => 'Initializing...';

  @override
  String get loadingModel => 'Loading model...';

  @override
  String get modelLoadedSuccessfully => 'Model loaded successfully';

  @override
  String errorLoadingModel(String error) {
    return 'Error loading model: $error';
  }

  @override
  String get noCamerasAvailable => 'No cameras available';

  @override
  String get initializingCamera => 'Initializing camera...';

  @override
  String get readyForDetection => 'Ready for detection';

  @override
  String errorInitializingCamera(String error) {
    return 'Error initializing camera: $error';
  }

  @override
  String get login => 'Login';

  @override
  String get register => 'Register';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get username => 'Username';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get signIn => 'Sign In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get rememberMe => 'Remember Me';

  @override
  String get camera => 'Camera';

  @override
  String get microphone => 'Microphone';

  @override
  String get and => 'and';

  @override
  String get welcome => 'Welcome!';

  @override
  String get welcomeMessage => 'Translate sign language in real-time';

  @override
  String get clickRecordToStart => 'Click record button to start recording';

  @override
  String get delete => 'Delete';

  @override
  String get playAudio => 'Play';

  @override
  String get record => 'Record';

  @override
  String get stop => 'Stop';

  @override
  String get signLanguageWords => 'Sign Language Words';

  @override
  String get addSignLanguage => 'Add Sign Language';

  @override
  String get howToCreateGif => 'How to Create GIF';

  @override
  String get enterWordDescription => 'Enter word description';

  @override
  String get save => 'Save';

  @override
  String get uploadGif => 'Upload GIF';

  @override
  String get selectGifFile => 'Select GIF file';

  @override
  String get signLanguageTranslator => 'Sign Language Translator';

  @override
  String get retry => 'Retry';

  @override
  String errorMessage(String message) {
    return 'Error: $message';
  }

  @override
  String get placeHandHere => 'Place hand here';

  @override
  String get handInstructionMessage =>
      'Hold your hand steady in front of the camera to detect sign language letters';

  @override
  String get sentence => 'Sentence';

  @override
  String get speakSentence => 'Speak sentence';

  @override
  String get startSigningMessage => 'Start signing to build your sentence...';

  @override
  String get translationSettings => 'Translation Settings';

  @override
  String confidenceThreshold(String percentage) {
    return 'Confidence Threshold: $percentage%';
  }

  @override
  String wordCompletionTimeout(String timeout) {
    return 'Word Completion Timeout: ${timeout}ms';
  }

  @override
  String get enableWordSuggestions => 'Enable Word Suggestions';

  @override
  String get showWordCompletionSuggestions =>
      'Show word completion suggestions';

  @override
  String get autoSaveTranslations => 'Auto-save Translations';

  @override
  String get saveTranslationsAutomatically => 'Save translations automatically';

  @override
  String get wordCompleted => 'Word Completed';

  @override
  String get removeWord => 'Remove Word';

  @override
  String get clearSentence => 'Clear Sentence';

  @override
  String get saveSentence => 'Save Sentence';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get findWord => 'Find word';

  @override
  String get enableAutoComplete => 'Enable Auto-Complete';

  @override
  String get autoCompleteDescription =>
      'Automatically complete words when possible';

  @override
  String get language => 'Language';

  @override
  String get speechRate => 'Speech Rate';

  @override
  String get volume => 'Volume';

  @override
  String get pitch => 'Pitch';

  @override
  String get testSpeech => 'Test Speech';

  @override
  String get gifTutorialStep1 => '1. Download Gif Maker from Play Store';

  @override
  String get gifTutorialStep2 => '2. Open Gif Maker App';

  @override
  String get gifTutorialStep3 =>
      '3. Add the video file you want to make into GIF';

  @override
  String get gifTutorialStep4 => '4. Please edit the duration of the GIF video';

  @override
  String get gifTutorialStep5 => '5. Save the GIF video';

  @override
  String get completeWord => 'Complete Word';

  @override
  String get clearAll => 'Clear All';
}
