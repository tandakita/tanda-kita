import 'package:equatable/equatable.dart';
import 'detected_sign.dart';

class Word extends Equatable {
  final String text;
  final List<DetectedSign> signs;
  final DateTime createdAt;
  final double averageConfidence;
  final bool isComplete;

  const Word({
    required this.text,
    required this.signs,
    required this.createdAt,
    required this.averageConfidence,
    this.isComplete = false,
  });

  @override
  List<Object> get props => [
    text,
    signs,
    createdAt,
    averageConfidence,
    isComplete,
  ];

  Word copyWith({
    String? text,
    List<DetectedSign>? signs,
    DateTime? createdAt,
    double? averageConfidence,
    bool? isComplete,
  }) {
    return Word(
      text: text ?? this.text,
      signs: signs ?? this.signs,
      createdAt: createdAt ?? this.createdAt,
      averageConfidence: averageConfidence ?? this.averageConfidence,
      isComplete: isComplete ?? this.isComplete,
    );
  }

  Word addSign(DetectedSign sign) {
    final newSigns = [...signs, sign];
    final newText = text + sign.letter;
    final newAverageConfidence = newSigns.fold<double>(
      0.0,
      (sum, s) => sum + s.confidence,
    ) / newSigns.length;

    return copyWith(
      text: newText,
      signs: newSigns,
      averageConfidence: newAverageConfidence,
    );
  }

  Word removeLastSign() {
    if (signs.isEmpty) return this;
    
    final newSigns = signs.sublist(0, signs.length - 1);
    final newText = newSigns.map((s) => s.letter).join();
    final newAverageConfidence = newSigns.isNotEmpty
        ? newSigns.fold<double>(0.0, (sum, s) => sum + s.confidence) / newSigns.length
        : 0.0;

    return copyWith(
      text: newText,
      signs: newSigns,
      averageConfidence: newAverageConfidence,
    );
  }

  Word complete() {
    return copyWith(
      isComplete: true,
    );
  }

  bool get isEmpty => text.isEmpty;
  bool get isNotEmpty => text.isNotEmpty;

  @override
  String toString() {
    return 'Word(text: $text, signs: ${signs.length}, averageConfidence: $averageConfidence, isComplete: $isComplete)';
  }
} 