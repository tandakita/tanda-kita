import 'package:equatable/equatable.dart';
import '../entities/detected_sign.dart';
import '../repositories/sign_translation_repository.dart';

class ProcessSignDetection {
  final SignTranslationRepository repository;

  ProcessSignDetection(this.repository);

  Future<DetectedSign?> call(ProcessSignParams params) async {
    // Apply confidence threshold
    if (params.confidence < params.minConfidence) {
      return null;
    }

    // Create detected sign
    final detectedSign = DetectedSign(
      letter: params.letter,
      confidence: params.confidence,
      timestamp: DateTime.now(),
      duration: params.duration,
    );

    // Apply temporal filtering (debouncing)
    return await repository.processDetectedSign(detectedSign);
  }
}

class ProcessSignParams extends Equatable {
  final String letter;
  final double confidence;
  final int duration;
  final double minConfidence;

  const ProcessSignParams({
    required this.letter,
    required this.confidence,
    required this.duration,
    this.minConfidence = 0.7,
  });

  @override
  List<Object> get props => [letter, confidence, duration, minConfidence];
} 