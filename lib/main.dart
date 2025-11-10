import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tandakita/features/authentication/presentation/viewmodel/login_viewmodel.dart';
import 'package:tandakita/features/language_learning/presentation/viewmodels/language_selection_viewmodel.dart';
import 'package:tandakita/features/language_learning/presentation/viewmodels/home_viewmodel.dart';
import 'package:tandakita/features/language_learning/presentation/viewmodels/practice_viewmodel.dart';
import 'package:tandakita/features/language_learning/presentation/viewmodels/add_sign_language_viewmodel.dart';
import 'package:tandakita/features/language_learning/presentation/viewmodels/transcribe_viewmodel.dart';
import 'package:tandakita/features/profile/presentation/viewmodel/profile_viewmodel.dart';
import 'package:tandakita/features/splash/presentation/pages/splash_screen.dart';
import 'package:tandakita/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load environment variables
  ///init firebase core
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAppCheck.instance.activate();
  await FirebaseAuth.instance.setLanguageCode('id');

  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LanguageSelectionViewModel>(
          create: (context) =>
              LanguageSelectionViewModel()..initializeLanguage(),
        ),
        ChangeNotifierProvider<HomeViewModel>(
          create: (context) => HomeViewModel(),
        ),
        ChangeNotifierProvider<PracticeViewModel>(
          create: (context) => PracticeViewModel(),
        ),
        ChangeNotifierProvider<AddSignLanguageViewModel>(
          create: (context) => AddSignLanguageViewModel(),
        ),
        ChangeNotifierProvider<TranscribeViewModel>(
          create: (context) => TranscribeViewModel(),
        ),
        ChangeNotifierProvider<LoginViewModel>(
          create: (_) => LoginViewModel(),
        ),
        ChangeNotifierProvider<ProfileViewModel>(
          create: (_) => ProfileViewModel(),
        ),
      ],
      child: Consumer<LanguageSelectionViewModel>(
        builder: (context, languageViewModel, child) {
          return MaterialApp(
            title: 'TandaKita',
            debugShowCheckedModeBanner: false,

            // Localization configuration
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('id'), // Indonesian
              Locale('en'), // English
            ],
            locale: languageViewModel.currentLocale,

            theme: ThemeData(
              scaffoldBackgroundColor: Colors.white,
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.white,
                titleTextStyle: TextStyle(color: Colors.black),
                elevation: 0,
                iconTheme: IconThemeData(color: Colors.black),
              ),
              bottomNavigationBarTheme: const BottomNavigationBarThemeData(
                backgroundColor: Colors.white,
                selectedItemColor: Colors.black,
                selectedIconTheme: IconThemeData(color: Colors.black, size: 30),
                unselectedItemColor: Colors.grey,
                selectedLabelStyle: TextStyle(color: Colors.black),
                showUnselectedLabels: true,
              ),
              floatingActionButtonTheme: FloatingActionButtonThemeData(
                backgroundColor: Colors.red[800],
                foregroundColor: Colors.white,
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 2,
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
