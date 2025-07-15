import 'package:equatable/equatable.dart';
import '../entities/word.dart';
import '../entities/sentence.dart';
import '../repositories/sign_translation_repository.dart';

class CompleteWord {
  final SignTranslationRepository repository;

  CompleteWord(this.repository);

  Future<CompleteWordResult> call(CompleteWordParams params) async {
    final currentSentence = params.currentSentence;
    
    // Get current word being built
    Word? currentWord = await repository.getCurrentWord();
    
    if (currentWord == null || currentWord.isEmpty) {
      return CompleteWordResult(
        sentence: currentSentence,
        wasWordCompleted: false,
      );
    }
    
    // Force complete the word
    final completedWord = await repository.completeWord(currentWord);
    
    // Add to sentence
    final newSentence = currentSentence.addWord(completedWord);
    
    // Clear current word
    await repository.clearCurrentWord();
    
    return CompleteWordResult(
      sentence: newSentence,
      wasWordCompleted: true,
    );
  }
}

class CompleteWordParams extends Equatable {
  final Sentence currentSentence;
  final String? suggestedWord; // Optional: complete with suggested word

  const CompleteWordParams({
    required this.currentSentence,
    this.suggestedWord,
  });

  @override
  List<Object?> get props => [currentSentence, suggestedWord];
}

class CompleteWordResult extends Equatable {
  final Sentence sentence;
  final bool wasWordCompleted;

  const CompleteWordResult({
    required this.sentence,
    required this.wasWordCompleted,
  });

  @override
  List<Object> get props => [sentence, wasWordCompleted];
} 