import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/sign_language_translator/injection_container.dart' as di;
import 'features/sign_language_translator/presentation/bloc/translator_bloc.dart';
import 'features/sign_language_translator/presentation/pages/translator_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize dependency injection
  await di.init();
  
  runApp(const TranslatorApp());
}

class TranslatorApp extends StatelessWidget {
  const TranslatorApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sign Language Translator',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: BlocProvider(
        create: (context) => di.sl<TranslatorBloc>(),
        child: const TranslatorScreen(),
      ),
    );
  }
} 