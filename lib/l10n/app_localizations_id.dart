// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'TandaKita';

  @override
  String get languageSelection => 'Pilih Bahasa';

  @override
  String get indonesian => 'Indonesia';

  @override
  String get english => 'Inggris';

  @override
  String get next => 'Berikutnya';

  @override
  String get permissionTitle => 'Izinkan TandaKita untuk mengakses';

  @override
  String get cameraPermission => 'Kamera untuk mendeteksi\nbahasa isyarat';

  @override
  String get microphonePermission => 'Mikrofon untuk mengenali\nsuara';

  @override
  String get allow => 'Izinkan';

  @override
  String get requestingPermission => 'Meminta izin akses...';

  @override
  String get success => 'Berhasil!';

  @override
  String get permissionGrantedMessage =>
      'Semua izin telah diberikan. Anda dapat melanjutkan ke halaman login.';

  @override
  String get continueAction => 'Lanjut';

  @override
  String get permissionRequired => 'Izin Diperlukan';

  @override
  String permissionDeniedMessage(String permissions) {
    return 'Aplikasi memerlukan izin akses $permissions untuk berfungsi dengan baik. Silakan berikan izin atau buka pengaturan untuk mengaktifkan izin secara manual.';
  }

  @override
  String get cancel => 'Batal';

  @override
  String get tryAgain => 'Coba Lagi';

  @override
  String get settings => 'Pengaturan';

  @override
  String get error => 'Error';

  @override
  String get permissionErrorMessage =>
      'Terjadi kesalahan saat meminta izin. Silakan coba lagi.';

  @override
  String get ok => 'OK';

  @override
  String get home => 'Beranda';

  @override
  String get transcribe => 'Transkripsi';

  @override
  String get practice => 'Latihan';

  @override
  String get clickPlayToRecord =>
      'Klik Play untuk merekam dan menerjemahkan gerakan';

  @override
  String get detectedSign => 'Tanda Terdeteksi';

  @override
  String confidence(String percentage) {
    return 'Kepercayaan: $percentage%';
  }

  @override
  String get play => 'Putar';

  @override
  String get initializing => 'Menginisialisasi...';

  @override
  String get loadingModel => 'Memuat model...';

  @override
  String get modelLoadedSuccessfully => 'Model berhasil dimuat';

  @override
  String errorLoadingModel(String error) {
    return 'Error memuat model: $error';
  }

  @override
  String get noCamerasAvailable => 'Tidak ada kamera tersedia';

  @override
  String get initializingCamera => 'Menginisialisasi kamera...';

  @override
  String get readyForDetection => 'Siap untuk deteksi';

  @override
  String errorInitializingCamera(String error) {
    return 'Error menginisialisasi kamera: $error';
  }

  @override
  String get login => 'Masuk';

  @override
  String get register => 'Daftar';

  @override
  String get email => 'Email';

  @override
  String get password => 'Kata Sandi';

  @override
  String get confirmPassword => 'Konfirmasi Kata Sandi';

  @override
  String get username => 'Nama Pengguna';

  @override
  String get forgotPassword => 'Lupa Kata Sandi?';

  @override
  String get dontHaveAccount => 'Belum punya akun?';

  @override
  String get alreadyHaveAccount => 'Sudah punya akun?';

  @override
  String get signIn => 'Masuk';

  @override
  String get signUp => 'Daftar';

  @override
  String get rememberMe => 'Ingat Saya';

  @override
  String get camera => 'Kamera';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get and => 'dan';

  @override
  String get welcome => 'Selamat Datang!';

  @override
  String get welcomeMessage => 'Terjemahkan bahasa isyarat secara realtime';

  @override
  String get clickRecordToStart => 'Klik tombol rekam untuk memulai rekaman';

  @override
  String get delete => 'Hapus';

  @override
  String get playAudio => 'Putar';

  @override
  String get record => 'Rekam';

  @override
  String get stop => 'Stop';

  @override
  String get signLanguageWords => 'Kata Isyarat';

  @override
  String get addSignLanguage => 'Tambah Bahasa Isyarat';

  @override
  String get howToCreateGif => 'Cara Membuat GIF';

  @override
  String get enterWordDescription => 'Masukkan deskripsi kata';

  @override
  String get save => 'Simpan';

  @override
  String get uploadGif => 'Unggah GIF';

  @override
  String get selectGifFile => 'Pilih file GIF';

  @override
  String get signLanguageTranslator => 'Penerjemah Bahasa Isyarat';

  @override
  String get retry => 'Coba Lagi';

  @override
  String errorMessage(String message) {
    return 'Error: $message';
  }

  @override
  String get placeHandHere => 'Letakkan tangan di sini';

  @override
  String get handInstructionMessage =>
      'Tahan tangan Anda dengan stabil di depan kamera untuk mendeteksi huruf bahasa isyarat';

  @override
  String get sentence => 'Kalimat';

  @override
  String get speakSentence => 'Ucapkan kalimat';

  @override
  String get startSigningMessage =>
      'Mulai menandatangani untuk membuat kalimat Anda...';

  @override
  String get translationSettings => 'Pengaturan Terjemahan';

  @override
  String confidenceThreshold(String percentage) {
    return 'Ambang Kepercayaan: $percentage%';
  }

  @override
  String wordCompletionTimeout(String timeout) {
    return 'Timeout Penyelesaian Kata: ${timeout}ms';
  }

  @override
  String get enableWordSuggestions => 'Aktifkan Saran Kata';

  @override
  String get showWordCompletionSuggestions =>
      'Tampilkan saran penyelesaian kata';

  @override
  String get autoSaveTranslations => 'Simpan Otomatis Terjemahan';

  @override
  String get saveTranslationsAutomatically =>
      'Simpan terjemahan secara otomatis';

  @override
  String get wordCompleted => 'Kata Selesai';

  @override
  String get removeWord => 'Hapus Kata';

  @override
  String get clearSentence => 'Hapus Kalimat';

  @override
  String get saveSentence => 'Simpan Kalimat';

  @override
  String get pause => 'Jeda';

  @override
  String get resume => 'Lanjutkan';

  @override
  String get findWord => 'Cari Kata';

  @override
  String get enableAutoComplete => 'Aktifkan Pelengkapan Otomatis';

  @override
  String get autoCompleteDescription =>
      'Otomatis melengkapi kata jika memungkinkan';

  @override
  String get language => 'Bahasa';

  @override
  String get speechRate => 'Kecepatan Bicara';

  @override
  String get volume => 'Volume';

  @override
  String get pitch => 'Nada';

  @override
  String get testSpeech => 'Tes Suara';

  @override
  String get gifTutorialStep1 => '1. Download Gif Maker di Playstore';

  @override
  String get gifTutorialStep2 => '2. Buka Aplikasi Gif Maker';

  @override
  String get gifTutorialStep3 =>
      '3. Tambahkan File video yang ingin dibuat Gif';

  @override
  String get gifTutorialStep4 => '4. Silahkan edit durasi video Gifnya';

  @override
  String get gifTutorialStep5 => '5. Simpan video Gif';

  @override
  String get completeWord => 'Lengkapi Kata';

  @override
  String get clearAll => 'Hapus Semua';
}
