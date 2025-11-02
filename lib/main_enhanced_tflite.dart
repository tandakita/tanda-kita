import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tandakita/features/language_learning/presentation/viewmodels/language_selection_viewmodel.dart';
import 'package:tandakita/features/sign_language_translator/presentation/pages/enhanced_tflite_screen.dart';

void main() {
  runApp(const EnhancedTFLiteApp());
}

class EnhancedTFLiteApp extends StatelessWidget {
  const EnhancedTFLiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LanguageSelectionViewModel>(
          create: (context) =>
              LanguageSelectionViewModel()..initializeLanguage(),
        ),
      ],
      child: Consumer<LanguageSelectionViewModel>(
        builder: (context, languageViewModel, child) {
          return MaterialApp(
            title: 'TandaKita - Enhanced TFLite',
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
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.deepPurple,
                brightness: Brightness.light,
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.transparent,
                elevation: 0,
                centerTitle: true,
                titleTextStyle: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
                iconTheme: IconThemeData(color: Colors.black),
              ),
            ),

            home: const EnhancedTFLiteScreen(),
          );
        },
      ),
    );
  }
}



