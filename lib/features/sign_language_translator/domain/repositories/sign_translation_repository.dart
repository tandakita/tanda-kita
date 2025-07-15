import '../entities/detected_sign.dart';
import '../entities/word.dart';
import '../entities/sentence.dart';

abstract class SignTranslationRepository {
  /// Process a detected sign with temporal filtering and stability checking
  Future<DetectedSign?> processDetectedSign(DetectedSign sign);
  
  /// Get the current word being built
  Future<Word?> getCurrentWord();
  
  /// Add a detected sign to the current word
  Future<Word> addSignToWord(Word? currentWord, DetectedSign sign);
  
  /// Check if the current word is complete based on timing and gestures
  Future<bool> isWordComplete(Word? word);
  
  /// Complete the current word and make it ready for the sentence
  Future<Word> completeWord(Word? word);
  
  /// Get word suggestions based on partial text
  Future<List<String>> getWordSuggestions(String partialWord);
  
  /// Save a sentence to local storage
  Future<void> saveSentence(Sentence sentence);
  
  /// Get sentence history from local storage
  Future<List<Sentence>> getSentenceHistory();
  
  /// Clear the current word being built
  Future<void> clearCurrentWord();
  
  /// Set the minimum confidence threshold for sign detection
  Future<void> setConfidenceThreshold(double threshold);
  
  /// Get the current confidence threshold
  Future<double> getConfidenceThreshold();
  
  /// Set the word completion timeout (milliseconds)
  Future<void> setWordCompletionTimeout(int timeoutMs);
  
  /// Get the current word completion timeout
  Future<int> getWordCompletionTimeout();
  
  /// Check if a word is valid (exists in dictionary)
  Future<bool> isValidWord(String word);
  
  /// Get common words that start with the given letter
  Future<List<String>> getCommonWords(String startingLetter);
} 