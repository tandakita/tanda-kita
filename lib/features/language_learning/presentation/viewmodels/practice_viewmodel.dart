import 'package:flutter/foundation.dart';
import 'package:firebase_storage/firebase_storage.dart';

class SignLanguageWord {
  final String title;
  final String subtitle;
  final String gifPath; // sekarang ini URL dari Firebase

  SignLanguageWord({
    required this.title,
    required this.subtitle,
    required this.gifPath,
  });
}

enum PracticeState {
  initial,
  loading,
  loaded,
  error,
}

class PracticeViewModel extends ChangeNotifier {
  PracticeState _state = PracticeState.initial;
  List<SignLanguageWord> _signLanguageWords = [];
  List<SignLanguageWord> _filteredWords = [];
  String _searchQuery = '';
  String _errorMessage = '';

  // Getters
  PracticeState get state => _state;
  List<SignLanguageWord> get signLanguageWords => _filteredWords;
  String get searchQuery => _searchQuery;
  String get errorMessage => _errorMessage;
  bool get isLoading => _state == PracticeState.loading;

  void _setState(PracticeState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _setState(PracticeState.error);
  }

  // Load sign language words dari Firebase Storage
  Future<void> initializeWords() async {
    _setState(PracticeState.loading);

    try {
      final storageRef =
          FirebaseStorage.instance.ref().child('sign_language_gifs');
      final ListResult result = await storageRef.listAll();

      List<SignLanguageWord> firebaseWords = [];

      for (final item in result.items) {
        final url = await item.getDownloadURL();
        final title = item.name.split('.').first; // nama file tanpa extension
        firebaseWords.add(SignLanguageWord(
          title: title,
          subtitle: title, // bisa diubah sesuai mapping nama -> subtitle
          gifPath: url,
        ));
      }

      _signLanguageWords = firebaseWords;
      _filteredWords = List.from(_signLanguageWords);

      _setState(PracticeState.loaded);

      if (kDebugMode) {
        print(
            'Loaded ${_signLanguageWords.length} sign language words from Firebase');
      }
    } catch (e) {
      _setError('Failed to load sign language words from Firebase: $e');
      if (kDebugMode) {
        print('Error loading words from Firebase: $e');
      }
    }
  }

  void searchWords(String query) {
    _searchQuery = query;

    if (query.isEmpty) {
      _filteredWords = List.from(_signLanguageWords);
    } else {
      _filteredWords = _signLanguageWords
          .where((word) =>
              word.title.toLowerCase().contains(query.toLowerCase()) ||
              word.subtitle.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }

    notifyListeners();
  }

  void resetState() {
    _state = PracticeState.initial;
    _signLanguageWords.clear();
    _filteredWords.clear();
    _searchQuery = '';
    _errorMessage = '';
    notifyListeners();
  }
}
