import 'package:equatable/equatable.dart';
import 'word.dart';

class Sentence extends Equatable {
  final List<Word> words;
  final DateTime createdAt;
  final DateTime lastUpdated;
  final String fullText;

  const Sentence({
    required this.words,
    required this.createdAt,
    required this.lastUpdated,
    required this.fullText,
  });

  @override
  List<Object> get props => [words, createdAt, lastUpdated, fullText];

  Sentence copyWith({
    List<Word>? words,
    DateTime? createdAt,
    DateTime? lastUpdated,
    String? fullText,
  }) {
    return Sentence(
      words: words ?? this.words,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      fullText: fullText ?? this.fullText,
    );
  }

  Sentence addWord(Word word) {
    final newWords = List<Word>.from(words)..add(word);
    return copyWith(
      words: newWords,
      lastUpdated: DateTime.now(),
      fullText: newWords.map((w) => w.text).join(' '),
    );
  }

  Sentence removeLastWord() {
    if (words.isEmpty) return this;
    final newWords = words.sublist(0, words.length - 1);
    return copyWith(
      words: newWords,
      lastUpdated: DateTime.now(),
      fullText: newWords.map((w) => w.text).join(' '),
    );
  }

  Sentence replaceWord(int index, Word newWord) {
    if (index < 0 || index >= words.length) return this;
    final newWords = List<Word>.from(words);
    newWords[index] = newWord;
    return copyWith(
      words: newWords,
      lastUpdated: DateTime.now(),
      fullText: newWords.map((w) => w.text).join(' '),
    );
  }

  bool get isEmpty => words.isEmpty;
  bool get isNotEmpty => words.isNotEmpty;
  int get wordCount => words.length;
  int get letterCount => fullText.replaceAll(' ', '').length;

  @override
  String toString() {
    return 'Sentence(words: ${words.length}, createdAt: $createdAt, lastUpdated: $lastUpdated, fullText: $fullText)';
  }
} 