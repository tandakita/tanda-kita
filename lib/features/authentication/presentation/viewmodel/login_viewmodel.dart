import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginViewModel extends ChangeNotifier {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool _isLoading1 = false;
  bool get isLoading1 => _isLoading1;

  bool _obscureText = true;
  bool get obscureText => _obscureText;

  bool _rememberMe = false;
  bool get rememberMe => _rememberMe;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String? errorMessage;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email'],
  );

  // ✅ Tambahkan getter user
  User? get user => _firebaseAuth.currentUser;

  void togglePassword() {
    _obscureText = !_obscureText;
    notifyListeners();
  }

  void toggleRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  Future<bool> login() async {
    _isLoading = true;
    notifyListeners();

    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      return credential.user != null; // true jika login berhasil
    } on FirebaseAuthException catch (e) {
      errorMessage = e.message ?? "Login error";
      return false; // gagal
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// ✅ Sign in with Google (7.2.0 compatible)
  Future<UserCredential?> signInWithGoogle() async {
    try {
      _isLoading1 = true;
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      log("Google Sign-In Error: $e");
      rethrow;
    } finally {
      _isLoading1 = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Firebase sign-out
      await _firebaseAuth.signOut();

      // Jika menggunakan Google Sign-In juga
      await _googleSignIn.signOut();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
