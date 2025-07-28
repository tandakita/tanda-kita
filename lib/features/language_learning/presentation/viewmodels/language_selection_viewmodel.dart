import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SupportedLanguage {
  indonesian('id', 'Indonesia'),
  english('en', 'English');

  const SupportedLanguage(this.code, this.name);
  final String code;
  final String name;
}

class LanguageSelectionViewModel extends ChangeNotifier {
  static const String _languageKey = 'selected_language';
  
  SupportedLanguage _selectedLanguage = SupportedLanguage.indonesian;
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  SupportedLanguage get selectedLanguage => _selectedLanguage;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  Locale get currentLocale => Locale(_selectedLanguage.code);

  Future<void> initializeLanguage() async {
    _setLoading(true);
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLanguageCode = prefs.getString(_languageKey);
      
      if (savedLanguageCode != null) {
        final savedLanguage = SupportedLanguage.values.firstWhere(
          (lang) => lang.code == savedLanguageCode,
          orElse: () => SupportedLanguage.indonesian,
        );
        _selectedLanguage = savedLanguage;
      }
      
      _clearError();
    } catch (e) {
      _setError('Failed to load saved language: $e');
    }
    
    _setLoading(false);
  }

  Future<void> selectLanguage(SupportedLanguage language) async {
    if (_selectedLanguage == language) return;
    
    _setLoading(true);
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageKey, language.code);
      
      _selectedLanguage = language;
      _clearError();
      
      notifyListeners();
    } catch (e) {
      _setError('Failed to save language selection: $e');
    }
    
    _setLoading(false);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = '';
  }

  void resetState() {
    _selectedLanguage = SupportedLanguage.indonesian;
    _isLoading = false;
    _errorMessage = '';
    notifyListeners();
  }
} 