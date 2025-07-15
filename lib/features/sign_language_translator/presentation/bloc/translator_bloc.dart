import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/detected_sign.dart';
import '../../domain/entities/word.dart';
import '../../domain/entities/sentence.dart';
import '../../domain/usecases/process_sign_detection.dart';
import '../../domain/usecases/build_sentence.dart';
import '../../domain/usecases/complete_word.dart';

// Events
abstract class TranslatorEvent extends Equatable {
  const TranslatorEvent();
}

class TranslatorInitialized extends TranslatorEvent {
  @override
  List<Object> get props => [];
}

class SignDetected extends TranslatorEvent {
  final String letter;
  final double confidence;
  final int duration;

  const SignDetected({
    required this.letter,
    required this.confidence,
    required this.duration,
  });

  @override
  List<Object> get props => [letter, confidence, duration];
}

class WordCompleted extends TranslatorEvent {
  const WordCompleted();

  @override
  List<Object> get props => [];
}

class SentenceCleared extends TranslatorEvent {
  const SentenceCleared();

  @override
  List<Object> get props => [];
}

class WordRemoved extends TranslatorEvent {
  const WordRemoved();

  @override
  List<Object> get props => [];
}

class SentenceSaved extends TranslatorEvent {
  const SentenceSaved();

  @override
  List<Object> get props => [];
}

class WordSuggestionSelected extends TranslatorEvent {
  final String suggestion;

  const WordSuggestionSelected(this.suggestion);

  @override
  List<Object> get props => [suggestion];
}

class SettingsUpdated extends TranslatorEvent {
  final double? confidenceThreshold;
  final int? wordCompletionTimeout;
  final bool? enableWordSuggestions;
  final bool? enableAutoComplete;

  const SettingsUpdated({
    this.confidenceThreshold,
    this.wordCompletionTimeout,
    this.enableWordSuggestions,
    this.enableAutoComplete,
  });

  @override
  List<Object?> get props => [
    confidenceThreshold,
    wordCompletionTimeout,
    enableWordSuggestions,
    enableAutoComplete,
  ];
}

// States
abstract class TranslatorState extends Equatable {
  const TranslatorState();
}

class TranslatorInitial extends TranslatorState {
  @override
  List<Object> get props => [];
}

class TranslatorLoading extends TranslatorState {
  @override
  List<Object> get props => [];
}

class TranslatorLoaded extends TranslatorState {
  final Sentence currentSentence;
  final Word? currentWord;
  final DetectedSign? lastDetectedSign;
  final List<String> wordSuggestions;
  final bool isProcessing;
  final String? errorMessage;

  const TranslatorLoaded({
    required this.currentSentence,
    this.currentWord,
    this.lastDetectedSign,
    this.wordSuggestions = const [],
    this.isProcessing = false,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [
    currentSentence,
    currentWord,
    lastDetectedSign,
    wordSuggestions,
    isProcessing,
    errorMessage,
  ];

  TranslatorLoaded copyWith({
    Sentence? currentSentence,
    Word? currentWord,
    DetectedSign? lastDetectedSign,
    List<String>? wordSuggestions,
    bool? isProcessing,
    String? errorMessage,
  }) {
    return TranslatorLoaded(
      currentSentence: currentSentence ?? this.currentSentence,
      currentWord: currentWord ?? this.currentWord,
      lastDetectedSign: lastDetectedSign ?? this.lastDetectedSign,
      wordSuggestions: wordSuggestions ?? this.wordSuggestions,
      isProcessing: isProcessing ?? this.isProcessing,
      errorMessage: errorMessage,
    );
  }
}

class TranslatorError extends TranslatorState {
  final String message;

  const TranslatorError(this.message);

  @override
  List<Object> get props => [message];
}

// BLoC
class TranslatorBloc extends Bloc<TranslatorEvent, TranslatorState> {
  final ProcessSignDetection _processSignDetection;
  final BuildSentence _buildSentence;
  final CompleteWord _completeWord;

  TranslatorBloc({
    required ProcessSignDetection processSignDetection,
    required BuildSentence buildSentence,
    required CompleteWord completeWord,
  })  : _processSignDetection = processSignDetection,
        _buildSentence = buildSentence,
        _completeWord = completeWord,
        super(TranslatorInitial()) {
    on<TranslatorInitialized>(_onInitialized);
    on<SignDetected>(_onSignDetected);
    on<WordCompleted>(_onWordCompleted);
    on<SentenceCleared>(_onSentenceCleared);
    on<WordRemoved>(_onWordRemoved);
    on<SentenceSaved>(_onSentenceSaved);
    on<WordSuggestionSelected>(_onWordSuggestionSelected);
    on<SettingsUpdated>(_onSettingsUpdated);
  }

  Future<void> _onInitialized(
    TranslatorInitialized event,
    Emitter<TranslatorState> emit,
  ) async {
    try {
      emit(TranslatorLoading());
      
      // Initialize with empty sentence
      final initialSentence = Sentence(
        words: [],
        createdAt: DateTime.now(),
        lastUpdated: DateTime.now(),
        fullText: '',
      );
      
      emit(TranslatorLoaded(currentSentence: initialSentence));
    } catch (e) {
      emit(TranslatorError(e.toString()));
    }
  }

  Future<void> _onSignDetected(
    SignDetected event,
    Emitter<TranslatorState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! TranslatorLoaded) return;

      // Set processing state
      emit(currentState.copyWith(isProcessing: true));

      // Process the detected sign
      final detectedSign = await _processSignDetection(
        ProcessSignParams(
          letter: event.letter,
          confidence: event.confidence,
          duration: event.duration,
        ),
      );

      if (detectedSign != null) {
        // Build sentence with the detected sign
        final result = await _buildSentence(
          BuildSentenceParams(
            currentSentence: currentState.currentSentence,
            detectedSign: detectedSign,
          ),
        );

        emit(currentState.copyWith(
          currentSentence: result.sentence,
          currentWord: result.currentWord,
          lastDetectedSign: detectedSign,
          wordSuggestions: result.wordSuggestions,
          isProcessing: false,
        ));
      } else {
        // No valid sign detected, just clear processing state
        emit(currentState.copyWith(isProcessing: false));
      }
    } catch (e) {
      emit(TranslatorError(e.toString()));
    }
  }

  Future<void> _onWordCompleted(
    WordCompleted event,
    Emitter<TranslatorState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! TranslatorLoaded) return;

      // Force complete current word
      final result = await _completeWord(
        CompleteWordParams(currentSentence: currentState.currentSentence),
      );

      if (result.wasWordCompleted) {
        emit(currentState.copyWith(
          currentSentence: result.sentence,
          currentWord: null,
          wordSuggestions: [],
        ));
      }
    } catch (e) {
      emit(TranslatorError(e.toString()));
    }
  }

  Future<void> _onSentenceCleared(
    SentenceCleared event,
    Emitter<TranslatorState> emit,
  ) async {
    try {
      final newSentence = Sentence(
        words: [],
        createdAt: DateTime.now(),
        lastUpdated: DateTime.now(),
        fullText: '',
      );

      emit(TranslatorLoaded(
        currentSentence: newSentence,
        currentWord: null,
        wordSuggestions: [],
      ));
    } catch (e) {
      emit(TranslatorError(e.toString()));
    }
  }

  Future<void> _onWordRemoved(
    WordRemoved event,
    Emitter<TranslatorState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! TranslatorLoaded) return;

      final newSentence = currentState.currentSentence.removeLastWord();
      
      emit(currentState.copyWith(
        currentSentence: newSentence,
        currentWord: null,
        wordSuggestions: [],
      ));
    } catch (e) {
      emit(TranslatorError(e.toString()));
    }
  }

  Future<void> _onSentenceSaved(
    SentenceSaved event,
    Emitter<TranslatorState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! TranslatorLoaded) return;

      // Save sentence logic would go here
      // For now, just clear the sentence after saving
      add(const SentenceCleared());
    } catch (e) {
      emit(TranslatorError(e.toString()));
    }
  }

  Future<void> _onWordSuggestionSelected(
    WordSuggestionSelected event,
    Emitter<TranslatorState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! TranslatorLoaded || currentState.currentWord == null) return;

      // Create completed word with the suggestion
      final completedWord = currentState.currentWord!.copyWith(
        text: event.suggestion,
        isComplete: true,
      );

      // Add to sentence
      final newSentence = currentState.currentSentence.addWord(completedWord);

      emit(currentState.copyWith(
        currentSentence: newSentence,
        currentWord: null,
        wordSuggestions: [],
      ));
    } catch (e) {
      emit(TranslatorError(e.toString()));
    }
  }

  Future<void> _onSettingsUpdated(
    SettingsUpdated event,
    Emitter<TranslatorState> emit,
  ) async {
    try {
      // Settings update logic would go here
      // This would typically update the repository settings
    } catch (e) {
      emit(TranslatorError(e.toString()));
    }
  }
} 