import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:tandakita/features/language_learning/presentation/pages/home_screen.dart';
import 'package:tandakita/features/language_learning/presentation/pages/language_selection_screen.dart';

class SplashViewModel {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> checkUserLogin(BuildContext context) async {
    await Future.delayed(const Duration(seconds: 3));
    final user = _auth.currentUser;
    if (!context.mounted) return;
    if (user != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LanguageSelectionScreen()),
      );
    }
  }
}
