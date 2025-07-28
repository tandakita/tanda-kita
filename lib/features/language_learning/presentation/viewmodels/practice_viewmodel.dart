import 'package:flutter/foundation.dart';

class SignLanguageWord {
  final String title;
  final String subtitle;
  final String gifPath;
  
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

  // Private methods
  void _setState(PracticeState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _setState(PracticeState.error);
  }

  // Initialize sign language words based on available gif files
  Future<void> initializeWords() async {
    _setState(PracticeState.loading);
    
    try {
      // Define sign language words with their corresponding gif files
      _signLanguageWords = [
        SignLanguageWord(
          title: 'Friday',
          subtitle: 'Jumat',
          gifPath: 'assets/gif/FRIDAY.gif',
        ),
        SignLanguageWord(
          title: 'Kiss',
          subtitle: 'Cium',
          gifPath: 'assets/gif/KISS.gif',
        ),
        SignLanguageWord(
          title: 'Dizzy',
          subtitle: 'Pusing',
          gifPath: 'assets/gif/DIZZY.gif',
        ),
        SignLanguageWord(
          title: 'Overwhelmed',
          subtitle: 'Kewalahan',
          gifPath: 'assets/gif/OVERWHELMED.gif',
        ),
        SignLanguageWord(
          title: 'Everything',
          subtitle: 'Semuanya',
          gifPath: 'assets/gif/EVERYTHIG.gif',
        ),
        SignLanguageWord(
          title: 'Cool',
          subtitle: 'Dingin',
          gifPath: 'assets/gif/COOL.gif',
        ),
        SignLanguageWord(
          title: 'Sorry',
          subtitle: 'Maaf',
          gifPath: 'assets/gif/SORRY.gif',
        ),
        SignLanguageWord(
          title: 'Food',
          subtitle: 'Makanan',
          gifPath: 'assets/gif/FOOD.gif',
        ),
        SignLanguageWord(
          title: 'You Are Welcome',
          subtitle: 'Sama-sama',
          gifPath: 'assets/gif/YOU ARE WELCOME.gif',
        ),
        SignLanguageWord(
          title: 'Fascinated',
          subtitle: 'Terpesona',
          gifPath: 'assets/gif/FASCINATED.gif',
        ),
        SignLanguageWord(
          title: 'Touched',
          subtitle: 'Tersentuh',
          gifPath: 'assets/gif/TOUCHED.gif',
        ),
        SignLanguageWord(
          title: 'Distracted',
          subtitle: 'Terganggu',
          gifPath: 'assets/gif/DISTRACTED.gif',
        ),
        SignLanguageWord(
          title: 'Need',
          subtitle: 'Butuh',
          gifPath: 'assets/gif/NEED.gif',
        ),
        SignLanguageWord(
          title: 'Thirsty',
          subtitle: 'Haus',
          gifPath: 'assets/gif/THIRSTY.gif',
        ),
        SignLanguageWord(
          title: 'See You Later',
          subtitle: 'Sampai Jumpa',
          gifPath: 'assets/gif/SEE YOU LATER.gif',
        ),
      ];

      // Initialize filtered words with all words
      _filteredWords = List.from(_signLanguageWords);
      
      _setState(PracticeState.loaded);
      
      if (kDebugMode) {
        print('Loaded ${_signLanguageWords.length} sign language words');
      }
    } catch (e) {
      _setError('Failed to load sign language words: $e');
      if (kDebugMode) {
        print('Error loading words: $e');
      }
    }
  }

  // Search functionality
  void searchWords(String query) {
    _searchQuery = query;
    
    if (query.isEmpty) {
      _filteredWords = List.from(_signLanguageWords);
    } else {
      _filteredWords = _signLanguageWords.where((word) =>
        word.title.toLowerCase().contains(query.toLowerCase()) ||
        word.subtitle.toLowerCase().contains(query.toLowerCase())
      ).toList();
    }
    
    notifyListeners();
  }

  // Reset state
  void resetState() {
    _state = PracticeState.initial;
    _signLanguageWords.clear();
    _filteredWords.clear();
    _searchQuery = '';
    _errorMessage = '';
    notifyListeners();
  }
} 