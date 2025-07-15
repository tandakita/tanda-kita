import 'dart:async';
import 'dart:collection';
import '../../domain/entities/detected_sign.dart';

class EnhancedDetectionService {
  static const int _bufferSize = 10;
  static const double _minConfidence = 0.7;
  static const int _pauseThreshold = 1000; // milliseconds for word completion
  
  final Queue<DetectedSign> _detectionBuffer = Queue<DetectedSign>();
  Timer? _stabilityTimer;
  Timer? _pauseTimer;
  String? _lastStableSign;
  DateTime? _lastSignTime;
  bool _isInPause = false;
  
  final StreamController<DetectedSign> _signController = StreamController<DetectedSign>.broadcast();
  final StreamController<void> _wordCompletionController = StreamController<void>.broadcast();
  
  Stream<DetectedSign> get signStream => _signController.stream;
  Stream<void> get wordCompletionStream => _wordCompletionController.stream;
  
  Future<DetectedSign?> processDetection(String letter, double confidence) async {
    final now = DateTime.now();
    
    // Skip if confidence is too low
    if (confidence < _minConfidence) return null;
    
    // Calculate duration since last sign
    final duration = _lastSignTime != null 
        ? now.difference(_lastSignTime!).inMilliseconds 
        : 0;
    
    // Create detection
    final detection = DetectedSign(
      letter: letter,
      confidence: confidence,
      timestamp: now,
      duration: duration,
    );
    
    // Add to buffer
    _detectionBuffer.add(detection);
    if (_detectionBuffer.length > _bufferSize) {
      _detectionBuffer.removeFirst();
    }
    
    // Reset pause if we get a new sign
    if (_isInPause) {
      _isInPause = false;
    }
    
    // Check for stability and apply temporal filtering
    final filteredDetection = _applyTemporalFiltering(detection);
    
    // Set pause timer for word completion
    _pauseTimer?.cancel();
    _pauseTimer = Timer(Duration(milliseconds: _pauseThreshold), () {
      _isInPause = true;
      _wordCompletionController.add(null);
    });
    
    _lastSignTime = now;
    
    if (filteredDetection != null) {
      _signController.add(filteredDetection);
      return filteredDetection;
    }
    
    return null;
  }
  
  DetectedSign? _applyTemporalFiltering(DetectedSign detection) {
    // Minimum duration filter
    if (detection.duration < 100 && detection.duration > 0) {
      return null; // Too quick, likely noise
    }
    
    // Stability check
    if (!_isStable(detection.letter)) {
      return null; // Not stable enough
    }
    
    // Check if this is a different sign from the last stable one
    if (_lastStableSign != detection.letter) {
      _lastStableSign = detection.letter;
      return detection;
    }
    
    // Same sign, check minimum interval
    if (detection.duration > 200) { // Minimum interval between same signs
      return detection;
    }
    
    return null;
  }
  
  bool _isStable(String letter) {
    if (_detectionBuffer.length < 3) return false;
    
    // Check if the last 3 detections are the same letter
    final recentDetections = _detectionBuffer.toList().reversed.take(3);
    return recentDetections.every((d) => d.letter == letter);
  }
  
  void forceWordCompletion() {
    _pauseTimer?.cancel();
    _isInPause = true;
    _wordCompletionController.add(null);
  }
  
  void reset() {
    _detectionBuffer.clear();
    _stabilityTimer?.cancel();
    _pauseTimer?.cancel();
    _lastStableSign = null;
    _lastSignTime = null;
    _isInPause = false;
  }
  
  void dispose() {
    _stabilityTimer?.cancel();
    _pauseTimer?.cancel();
    _signController.close();
    _wordCompletionController.close();
  }
  
  // Getters for current state
  bool get isInPause => _isInPause;
  String? get lastStableSign => _lastStableSign;
  DateTime? get lastSignTime => _lastSignTime;
  int get bufferSize => _detectionBuffer.length;
} 