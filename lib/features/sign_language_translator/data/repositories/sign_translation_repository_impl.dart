import '../../domain/entities/detected_sign.dart';
import '../../domain/entities/word.dart';
import '../../domain/entities/sentence.dart';
import '../../domain/repositories/sign_translation_repository.dart';
import '../services/enhanced_detection_service.dart';
import '../services/word_completion_service.dart';
import '../services/sentence_storage_service.dart';

class SignTranslationRepositoryImpl implements SignTranslationRepository {
  final EnhancedDetectionService _detectionService;
  final WordCompletionService _wordCompletionService;
  final SentenceStorageService _storageService;

  Word? _currentWord;
  bool _isWordComplete = false;

  SignTranslationRepositoryImpl({
    required EnhancedDetectionService detectionService,
    required WordCompletionService wordCompletionService,
    required SentenceStorageService storageService,
  }) : _detectionService = detectionService,
       _wordCompletionService = wordCompletionService,
       _storageService = storageService {
    
    // Listen for word completion events
    _detectionService.wordCompletionStream.listen((_) {
      _isWordComplete = true;
    });
  }

  @override
  Future<DetectedSign?> processDetectedSign(DetectedSign sign) async {
    return await _detectionService.processDetection(sign.letter, sign.confidence);
  }

  @override
  Future<Word?> getCurrentWord() async {
    return _currentWord;
  }

  @override
  Future<Word> addSignToWord(Word? currentWord, DetectedSign sign) async {
    if (currentWord == null) {
      // Create new word
      _currentWord = Word(
        text: sign.letter,
        signs: [sign],
        createdAt: DateTime.now(),
        averageConfidence: sign.confidence,
        isComplete: false,
      );
    } else {
      // Add to existing word
      _currentWord = currentWord.addSign(sign);
    }
    
    // Reset word completion flag when adding new signs
    _isWordComplete = false;
    
    return _currentWord!;
  }

  @override
  Future<bool> isWordComplete(Word? word) async {
    if (word == null || word.isEmpty) return false;
    
    // Check if word completion was triggered by pause
    if (_isWordComplete) return true;
    
    // Check if it's a valid single letter word
    if (word.text.length == 1) {
      final singleLetterWords = ['A', 'I'];
      if (singleLetterWords.contains(word.text.toUpperCase())) {
        return true;
      }
    }
    
    // Check if it's a valid word
    final isValid = await _wordCompletionService.isValidWord(word.text);
    if (isValid && word.text.length >= 2) {
      return true;
    }
    
    return false;
  }

  @override
  Future<Word> completeWord(Word? word) async {
    if (word == null) {
      throw Exception('Cannot complete null word');
    }
    
    // Check if auto-complete is enabled
    final isAutoCompleteEnabled = await _storageService.isAutoCompleteEnabled();
    
    if (isAutoCompleteEnabled && word.text.length >= 2) {
      // Try to auto-complete the word
      final autoCompleted = await _wordCompletionService.autoCompleteWord(word.text);
      if (autoCompleted != null) {
        // Create a completed word with the auto-completed text
        return word.copyWith(
          text: autoCompleted,
          isComplete: true,
        );
      }
    }
    
    // Just mark the current word as complete
    return word.complete();
  }

  @override
  Future<List<String>> getWordSuggestions(String partialWord) async {
    final isEnabled = await _storageService.isWordSuggestionsEnabled();
    if (!isEnabled) return [];
    
    return await _wordCompletionService.getWordSuggestions(partialWord);
  }

  @override
  Future<void> saveSentence(Sentence sentence) async {
    await _storageService.saveSentence(sentence);
  }

  @override
  Future<List<Sentence>> getSentenceHistory() async {
    return await _storageService.getSentenceHistory();
  }

  @override
  Future<void> clearCurrentWord() async {
    _currentWord = null;
    _isWordComplete = false;
  }

  @override
  Future<void> setConfidenceThreshold(double threshold) async {
    await _storageService.saveSettings(confidenceThreshold: threshold);
  }

  @override
  Future<double> getConfidenceThreshold() async {
    return await _storageService.getConfidenceThreshold();
  }

  @override
  Future<void> setWordCompletionTimeout(int timeoutMs) async {
    await _storageService.saveSettings(wordCompletionTimeout: timeoutMs);
  }

  @override
  Future<int> getWordCompletionTimeout() async {
    return await _storageService.getWordCompletionTimeout();
  }

  @override
  Future<bool> isValidWord(String word) async {
    return await _wordCompletionService.isValidWord(word);
  }

  @override
  Future<List<String>> getCommonWords(String startingLetter) async {
    return await _wordCompletionService.getCommonWords(startingLetter);
  }

  // Additional methods for repository management
  Future<void> reset() async {
    _currentWord = null;
    _isWordComplete = false;
    _detectionService.reset();
  }

  Future<void> forceWordCompletion() async {
    _detectionService.forceWordCompletion();
  }

  Future<Map<String, dynamic>> getUsageStatistics() async {
    return await _storageService.getUsageStatistics();
  }

  Future<void> clearSentenceHistory() async {
    await _storageService.clearSentenceHistory();
  }

  Future<void> saveSettings({
    double? confidenceThreshold,
    int? wordCompletionTimeout,
    bool? enableWordSuggestions,
    bool? enableAutoComplete,
  }) async {
    await _storageService.saveSettings(
      confidenceThreshold: confidenceThreshold,
      wordCompletionTimeout: wordCompletionTimeout,
      enableWordSuggestions: enableWordSuggestions,
      enableAutoComplete: enableAutoComplete,
    );
  }

  Future<Map<String, dynamic>> getSettings() async {
    return await _storageService.getSettings();
  }

  void dispose() {
    _detectionService.dispose();
  }
} 