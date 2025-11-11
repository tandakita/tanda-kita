import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SignLanguageWord {
  final String id;
  final String title;
  final String subtitle;
  final String gifUrl;

  SignLanguageWord({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.gifUrl,
  });

  factory SignLanguageWord.fromMap(Map<String, dynamic> data, String id) {
    return SignLanguageWord(
      id: id,
      title: (data['title'] ?? 'Untitled'),
      subtitle: (data['subtitle'] ?? ''),
      gifUrl: (data['gifUrl'] ?? ''),
    );
  }
}

enum PracticeState { idle, loading, success, error }

class PracticeViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<SignLanguageWord> _allWords = [];
  List<SignLanguageWord> signLanguageWords = [];

  bool isLoading = false;
  PracticeState state = PracticeState.idle;
  String errorMessage = '';

  Future<void> initializeWords() async {
    isLoading = true;
    state = PracticeState.loading;
    notifyListeners();

    try {
      final snapshot = await _firestore.collection('sign_language_words').get();

      _allWords = snapshot.docs.map((doc) {
        final data = doc.data();
        return SignLanguageWord(
          id: doc.id,
          title: data['title'] ?? '',
          subtitle: data['subtitle'] ?? '',
          gifUrl: data['gifUrl'] ?? '',
        );
      }).toList();

      signLanguageWords = _allWords;
      state = PracticeState.success;
    } catch (e) {
      errorMessage = 'Error loading sign language words: $e';
      state = PracticeState.error;
    }

    isLoading = false;
    notifyListeners();
  }

  void searchWords(String query) {
    if (query.isEmpty) {
      signLanguageWords = _allWords;
    } else {
      signLanguageWords = _allWords
          .where((word) =>
              word.title.toLowerCase().contains(query.toLowerCase()) ||
              word.subtitle.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }
}
