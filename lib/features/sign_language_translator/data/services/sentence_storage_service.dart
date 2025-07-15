import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/sentence.dart';
import '../../domain/entities/word.dart';
import '../../domain/entities/detected_sign.dart';

class SentenceStorageService {
  static const String _sentenceHistoryKey = 'sentence_history';
  static const String _settingsKey = 'translator_settings';
  static const int _maxHistorySize = 100;

  Future<void> saveSentence(Sentence sentence) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get current history
    final history = await getSentenceHistory();
    
    // Add new sentence to the beginning
    history.insert(0, sentence);
    
    // Keep only the latest entries
    if (history.length > _maxHistorySize) {
      history.removeRange(_maxHistorySize, history.length);
    }
    
    // Convert to JSON and save
    final jsonList = history.map((sentence) => _sentenceToJson(sentence)).toList();
    await prefs.setString(_sentenceHistoryKey, jsonEncode(jsonList));
  }

  Future<List<Sentence>> getSentenceHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_sentenceHistoryKey);
    
    if (jsonString == null) return [];
    
    try {
      final jsonList = jsonDecode(jsonString) as List<dynamic>;
      return jsonList.map((json) => _sentenceFromJson(json)).toList();
    } catch (e) {
      // If there's an error parsing, return empty list
      return [];
    }
  }

  Future<void> clearSentenceHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sentenceHistoryKey);
  }

  Future<void> saveSettings({
    double? confidenceThreshold,
    int? wordCompletionTimeout,
    bool? enableWordSuggestions,
    bool? enableAutoComplete,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get current settings
    final currentSettings = await getSettings();
    
    // Update with new values
    final updatedSettings = {
      ...currentSettings,
      if (confidenceThreshold != null) 'confidenceThreshold': confidenceThreshold,
      if (wordCompletionTimeout != null) 'wordCompletionTimeout': wordCompletionTimeout,
      if (enableWordSuggestions != null) 'enableWordSuggestions': enableWordSuggestions,
      if (enableAutoComplete != null) 'enableAutoComplete': enableAutoComplete,
    };
    
    await prefs.setString(_settingsKey, jsonEncode(updatedSettings));
  }

  Future<Map<String, dynamic>> getSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_settingsKey);
    
    if (jsonString == null) {
      // Return default settings
      return {
        'confidenceThreshold': 0.7,
        'wordCompletionTimeout': 1000,
        'enableWordSuggestions': true,
        'enableAutoComplete': false,
      };
    }
    
    try {
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      // If there's an error parsing, return default settings
      return {
        'confidenceThreshold': 0.7,
        'wordCompletionTimeout': 1000,
        'enableWordSuggestions': true,
        'enableAutoComplete': false,
      };
    }
  }

  Future<double> getConfidenceThreshold() async {
    final settings = await getSettings();
    return settings['confidenceThreshold'] as double;
  }

  Future<int> getWordCompletionTimeout() async {
    final settings = await getSettings();
    return settings['wordCompletionTimeout'] as int;
  }

  Future<bool> isWordSuggestionsEnabled() async {
    final settings = await getSettings();
    return settings['enableWordSuggestions'] as bool;
  }

  Future<bool> isAutoCompleteEnabled() async {
    final settings = await getSettings();
    return settings['enableAutoComplete'] as bool;
  }

  // Helper methods for JSON serialization
  Map<String, dynamic> _sentenceToJson(Sentence sentence) {
    return {
      'words': sentence.words.map((word) => _wordToJson(word)).toList(),
      'createdAt': sentence.createdAt.toIso8601String(),
      'lastUpdated': sentence.lastUpdated.toIso8601String(),
      'fullText': sentence.fullText,
    };
  }

  Sentence _sentenceFromJson(Map<String, dynamic> json) {
    return Sentence(
      words: (json['words'] as List<dynamic>)
          .map((wordJson) => _wordFromJson(wordJson))
          .toList(),
      createdAt: DateTime.parse(json['createdAt']),
      lastUpdated: DateTime.parse(json['lastUpdated']),
      fullText: json['fullText'],
    );
  }

  Map<String, dynamic> _wordToJson(Word word) {
    return {
      'text': word.text,
      'signs': word.signs.map((sign) => _signToJson(sign)).toList(),
      'createdAt': word.createdAt.toIso8601String(),
      'averageConfidence': word.averageConfidence,
      'isComplete': word.isComplete,
    };
  }

  Word _wordFromJson(Map<String, dynamic> json) {
    return Word(
      text: json['text'],
      signs: (json['signs'] as List<dynamic>)
          .map((signJson) => _signFromJson(signJson))
          .toList(),
      createdAt: DateTime.parse(json['createdAt']),
      averageConfidence: json['averageConfidence'],
      isComplete: json['isComplete'],
    );
  }

  Map<String, dynamic> _signToJson(DetectedSign sign) {
    return {
      'letter': sign.letter,
      'confidence': sign.confidence,
      'timestamp': sign.timestamp.toIso8601String(),
      'duration': sign.duration,
    };
  }

  DetectedSign _signFromJson(Map<String, dynamic> json) {
    return DetectedSign(
      letter: json['letter'],
      confidence: json['confidence'],
      timestamp: DateTime.parse(json['timestamp']),
      duration: json['duration'],
    );
  }

  /// Get statistics about the user's usage
  Future<Map<String, dynamic>> getUsageStatistics() async {
    final history = await getSentenceHistory();
    
    if (history.isEmpty) {
      return {
        'totalSentences': 0,
        'totalWords': 0,
        'totalLetters': 0,
        'averageWordsPerSentence': 0.0,
        'averageLettersPerWord': 0.0,
        'mostCommonWords': <String>[],
        'recentActivity': <String>[],
      };
    }
    
    final totalSentences = history.length;
    final totalWords = history.fold(0, (sum, sentence) => sum + sentence.wordCount);
    final totalLetters = history.fold(0, (sum, sentence) => sum + sentence.letterCount);
    
    // Calculate word frequency
    final wordFrequency = <String, int>{};
    for (final sentence in history) {
      for (final word in sentence.words) {
        wordFrequency[word.text] = (wordFrequency[word.text] ?? 0) + 1;
      }
    }
    
    // Get most common words
    final mostCommonWords = wordFrequency.entries
        .toList()
        ..sort((a, b) => b.value.compareTo(a.value));
    
    // Get recent activity (last 7 days)
    final now = DateTime.now();
    final recentActivity = history
        .where((sentence) => 
            now.difference(sentence.createdAt).inDays <= 7)
        .map((sentence) => sentence.fullText)
        .toList();
    
    return {
      'totalSentences': totalSentences,
      'totalWords': totalWords,
      'totalLetters': totalLetters,
      'averageWordsPerSentence': totalWords / totalSentences,
      'averageLettersPerWord': totalLetters / totalWords,
      'mostCommonWords': mostCommonWords.take(10).map((e) => e.key).toList(),
      'recentActivity': recentActivity.take(20).toList(),
    };
  }
} 