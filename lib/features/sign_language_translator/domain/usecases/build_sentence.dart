import 'package:equatable/equatable.dart';
import '../entities/detected_sign.dart';
import '../entities/word.dart';
import '../entities/sentence.dart';
import '../repositories/sign_translation_repository.dart';

class BuildSentence {
  final SignTranslationRepository repository;

  BuildSentence(this.repository);

  Future<BuildSentenceResult> call(BuildSentenceParams params) async {
    final currentSentence = params.currentSentence;
    final detectedSign = params.detectedSign;
    
    // Get current word being built
    Word? currentWord = await repository.getCurrentWord();
    
    // Add sign to current word
    currentWord = await repository.addSignToWord(currentWord, detectedSign);
    
    // Check if word is complete (based on pause duration or gesture)
    bool isWordComplete = await repository.isWordComplete(currentWord);
    
    if (isWordComplete) {
      // Complete the word and add to sentence
      final completedWord = await repository.completeWord(currentWord);
      final newSentence = currentSentence.addWord(completedWord);
      
      // Clear current word
      await repository.clearCurrentWord();
      
      return BuildSentenceResult(
        sentence: newSentence,
        currentWord: null,
        isWordCompleted: true,
        wordSuggestions: [],
      );
    } else {
      // Word is still being built, get suggestions
      final suggestions = await repository.getWordSuggestions(currentWord.text);
      
      return BuildSentenceResult(
        sentence: currentSentence,
        currentWord: currentWord,
        isWordCompleted: false,
        wordSuggestions: suggestions,
      );
    }
  }
}

class BuildSentenceParams extends Equatable {
  final Sentence currentSentence;
  final DetectedSign detectedSign;

  const BuildSentenceParams({
    required this.currentSentence,
    required this.detectedSign,
  });

  @override
  List<Object> get props => [currentSentence, detectedSign];
}

class BuildSentenceResult extends Equatable {
  final Sentence sentence;
  final Word? currentWord;
  final bool isWordCompleted;
  final List<String> wordSuggestions;

  const BuildSentenceResult({
    required this.sentence,
    required this.currentWord,
    required this.isWordCompleted,
    required this.wordSuggestions,
  });

  @override
  List<Object?> get props => [sentence, currentWord, isWordCompleted, wordSuggestions];
} 