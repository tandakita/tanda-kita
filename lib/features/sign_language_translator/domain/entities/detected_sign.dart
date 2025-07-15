import 'package:equatable/equatable.dart';

class DetectedSign extends Equatable {
  final String letter;
  final double confidence;
  final DateTime timestamp;
  final int duration; // milliseconds

  const DetectedSign({
    required this.letter,
    required this.confidence,
    required this.timestamp,
    required this.duration,
  });

  @override
  List<Object> get props => [letter, confidence, timestamp, duration];

  DetectedSign copyWith({
    String? letter,
    double? confidence,
    DateTime? timestamp,
    int? duration,
  }) {
    return DetectedSign(
      letter: letter ?? this.letter,
      confidence: confidence ?? this.confidence,
      timestamp: timestamp ?? this.timestamp,
      duration: duration ?? this.duration,
    );
  }

  @override
  String toString() {
    return 'DetectedSign(letter: $letter, confidence: $confidence, timestamp: $timestamp, duration: $duration)';
  }
} 