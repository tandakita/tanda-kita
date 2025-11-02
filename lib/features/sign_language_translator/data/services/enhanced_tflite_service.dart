import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

/// Enhanced detection result with confidence and timing
class EnhancedDetectionResult {
  final String label;
  final double confidence;
  final int classIndex;
  final DateTime timestamp;
  final List<double> allProbabilities;

  const EnhancedDetectionResult({
    required this.label,
    required this.confidence,
    required this.classIndex,
    required this.timestamp,
    required this.allProbabilities,
  });

  bool get isConfident => confidence > 0.7;
  bool get isValid => confidence > 0.5 && label.isNotEmpty;

  @override
  String toString() => '$label (${(confidence * 100).toStringAsFixed(1)}%)';
}

/// Enhanced TensorFlow Lite service for Indonesian sign language detection
class EnhancedTFLiteService {
  static final EnhancedTFLiteService _instance =
      EnhancedTFLiteService._internal();
  factory EnhancedTFLiteService() => _instance;
  EnhancedTFLiteService._internal();

  // Model configuration
  static const String _modelPath = 'assets/model_unquant.tflite';
  static const String _labelsPath = 'assets/labels.txt';

  // Model parameters (adjust based on your model)
  static const int _inputSize = 224;
  static const int _numChannels = 3;
  static const double _mean = 127.5;
  static const double _std = 127.5;

  // Detection parameters
  static const double _defaultConfidenceThreshold = 0.5;
  static const int _maxResults = 5;

  // Internal state
  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _isInitialized = false;

  // Performance tracking
  int _inferencesCount = 0;
  double _averageInferenceTime = 0.0;
  List<double> _recentInferenceTimes = [];

  // Configurable thresholds
  double _confidenceThreshold = _defaultConfidenceThreshold;

  /// Initialize the TensorFlow Lite service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _loadModel();
      await _loadLabels();
      _isInitialized = true;

      if (kDebugMode) {
        print('🤖 Enhanced TFLite Service initialized successfully');
        print('📊 Model input shape: ${_interpreter!.getInputTensor(0).shape}');
        print(
            '📊 Model output shape: ${_interpreter!.getOutputTensor(0).shape}');
        print('🏷️ Labels loaded: ${_labels.length}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to initialize TFLite Service: $e');
      }
      rethrow;
    }
  }

  /// Load the TensorFlow Lite model
  Future<void> _loadModel() async {
    try {
      final options = InterpreterOptions();

      // Optimize for mobile performance
      options.threads = 4;
      if (Platform.isAndroid) {
        options.addDelegate(XNNPackDelegate());
      }
      if (Platform.isIOS) {
        options.addDelegate(GpuDelegate());
      }

      _interpreter = await Interpreter.fromAsset(_modelPath, options: options);

      if (kDebugMode) {
        print('✅ TFLite model loaded successfully');
      }
    } catch (e) {
      throw Exception('Failed to load model: $e');
    }
  }

  /// Load labels from assets
  Future<void> _loadLabels() async {
    try {
      final labelsData = await rootBundle.loadString(_labelsPath);
      _labels = labelsData.trim().split('\n');

      if (kDebugMode) {
        print('✅ Labels loaded: ${_labels.length} classes');
      }
    } catch (e) {
      throw Exception('Failed to load labels: $e');
    }
  }

  /// Process camera image for sign language detection
  Future<EnhancedDetectionResult?> processImage(CameraImage cameraImage) async {
    if (!_isInitialized) {
      throw StateError('TFLite Service not initialized');
    }

    final stopwatch = Stopwatch()..start();

    try {
      // Convert and preprocess image
      final preprocessedImage = await _preprocessCameraImage(cameraImage);

      // Run inference
      final outputTensor = _runInference(preprocessedImage);

      // Process results
      final result = _processOutput(outputTensor);

      // Update performance metrics
      stopwatch.stop();
      _updatePerformanceMetrics(stopwatch.elapsedMilliseconds.toDouble());

      return result;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error processing image: $e');
      }
      return null;
    }
  }

  /// Preprocess camera image for model input
  Future<List<List<List<List<double>>>>> _preprocessCameraImage(
      CameraImage cameraImage) async {
    // Convert CameraImage to img.Image
    img.Image? image = _convertCameraImage(cameraImage);
    if (image == null) return [[]];

    // Resize to model input size
    image = img.copyResize(image, width: _inputSize, height: _inputSize);

    // Convert to normalized float array
    final input = List.generate(
      1, // batch size
      (b) => List.generate(
        _inputSize, // height
        (y) => List.generate(
          _inputSize, // width
          (x) => List.generate(
            _numChannels, // channels
            (c) {
              final pixel = image!.getPixel(x, y);
              double value;

              switch (c) {
                case 0: // Red
                  value = pixel.r.toDouble();
                  break;
                case 1: // Green
                  value = pixel.g.toDouble();
                  break;
                case 2: // Blue
                  value = pixel.b.toDouble();
                  break;
                default:
                  value = 0.0;
              }

              // Normalize pixel value
              return (value - _mean) / _std;
            },
          ),
        ),
      ),
    );

    return input;
  }

  /// Convert CameraImage to img.Image
  img.Image? _convertCameraImage(CameraImage cameraImage) {
    try {
      if (cameraImage.format.group == ImageFormatGroup.yuv420) {
        return _convertYUV420ToImage(cameraImage);
      } else if (cameraImage.format.group == ImageFormatGroup.bgra8888) {
        return _convertBGRA8888ToImage(cameraImage);
      } else if (cameraImage.format.group == ImageFormatGroup.nv21) {
        return _convertNV21ToImage(cameraImage);
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error converting camera image: $e');
      }
    }
    return null;
  }

  /// Convert YUV420 format to img.Image
  img.Image _convertYUV420ToImage(CameraImage cameraImage) {
    final width = cameraImage.width;
    final height = cameraImage.height;

    final yPlane = cameraImage.planes[0];
    final uPlane = cameraImage.planes[1];
    final vPlane = cameraImage.planes[2];

    final image = img.Image(width: width, height: height);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final yIndex = y * yPlane.bytesPerRow + x;
        final uvIndex = (y ~/ 2) * uPlane.bytesPerRow + (x ~/ 2);

        if (yIndex < yPlane.bytes.length &&
            uvIndex < uPlane.bytes.length &&
            uvIndex < vPlane.bytes.length) {
          final yValue = yPlane.bytes[yIndex];
          final uValue = uPlane.bytes[uvIndex];
          final vValue = vPlane.bytes[uvIndex];

          // YUV to RGB conversion
          final r = (yValue + 1.402 * (vValue - 128)).clamp(0, 255).toInt();
          final g =
              (yValue - 0.344136 * (uValue - 128) - 0.714136 * (vValue - 128))
                  .clamp(0, 255)
                  .toInt();
          final b = (yValue + 1.772 * (uValue - 128)).clamp(0, 255).toInt();

          image.setPixelRgb(x, y, r, g, b);
        }
      }
    }

    return image;
  }

  /// Convert BGRA8888 format to img.Image
  img.Image _convertBGRA8888ToImage(CameraImage cameraImage) {
    final width = cameraImage.width;
    final height = cameraImage.height;
    final bytes = cameraImage.planes[0].bytes;

    final image = img.Image(width: width, height: height);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final index = (y * width + x) * 4;
        if (index + 3 < bytes.length) {
          final b = bytes[index];
          final g = bytes[index + 1];
          final r = bytes[index + 2];
          image.setPixelRgb(x, y, r, g, b);
        }
      }
    }

    return image;
  }

  /// Convert NV21 format to img.Image
  img.Image _convertNV21ToImage(CameraImage cameraImage) {
    final width = cameraImage.width;
    final height = cameraImage.height;
    final yPlane = cameraImage.planes[0];
    final uvPlane = cameraImage.planes[1];

    final image = img.Image(width: width, height: height);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final yIndex = y * yPlane.bytesPerRow + x;
        final uvIndex = (y ~/ 2) * uvPlane.bytesPerRow + (x ~/ 2) * 2;

        if (yIndex < yPlane.bytes.length &&
            uvIndex + 1 < uvPlane.bytes.length) {
          final yValue = yPlane.bytes[yIndex];
          final vValue = uvPlane.bytes[uvIndex];
          final uValue = uvPlane.bytes[uvIndex + 1];

          // YUV to RGB conversion
          final r = (yValue + 1.402 * (vValue - 128)).clamp(0, 255).toInt();
          final g =
              (yValue - 0.344136 * (uValue - 128) - 0.714136 * (vValue - 128))
                  .clamp(0, 255)
                  .toInt();
          final b = (yValue + 1.772 * (uValue - 128)).clamp(0, 255).toInt();

          image.setPixelRgb(x, y, r, g, b);
        }
      }
    }

    return image;
  }

  /// Run model inference
  List<double> _runInference(List<List<List<List<double>>>> input) {
    // Prepare output tensor
    final output =
        List.filled(_labels.length, 0.0).reshape([1, _labels.length]);

    // Run inference
    _interpreter!.run(input, output);

    // Apply softmax to get probabilities
    final probabilities = _applySoftmax(output[0]);

    return probabilities;
  }

  /// Apply softmax activation
  List<double> _applySoftmax(List<double> logits) {
    final maxLogit = logits.reduce(math.max);
    final expLogits = logits.map((x) => math.exp(x - maxLogit)).toList();
    final sumExp = expLogits.reduce((a, b) => a + b);
    return expLogits.map((x) => x / sumExp).toList();
  }

  /// Process model output and return best result
  EnhancedDetectionResult? _processOutput(List<double> probabilities) {
    // Find top results
    final results = <MapEntry<int, double>>[];
    for (int i = 0; i < probabilities.length; i++) {
      if (probabilities[i] > _confidenceThreshold) {
        results.add(MapEntry(i, probabilities[i]));
      }
    }

    if (results.isEmpty) return null;

    // Sort by confidence
    results.sort((a, b) => b.value.compareTo(a.value));

    // Return best result
    final bestResult = results.first;
    return EnhancedDetectionResult(
      label: _labels[bestResult.key],
      confidence: bestResult.value,
      classIndex: bestResult.key,
      timestamp: DateTime.now(),
      allProbabilities: probabilities,
    );
  }

  /// Update performance metrics
  void _updatePerformanceMetrics(double inferenceTime) {
    _inferencesCount++;

    // Keep last 10 inference times for rolling average
    _recentInferenceTimes.add(inferenceTime);
    if (_recentInferenceTimes.length > 10) {
      _recentInferenceTimes.removeAt(0);
    }

    _averageInferenceTime = _recentInferenceTimes.reduce((a, b) => a + b) /
        _recentInferenceTimes.length;
  }

  /// Set confidence threshold
  void setConfidenceThreshold(double threshold) {
    _confidenceThreshold = threshold.clamp(0.0, 1.0);
    if (kDebugMode) {
      print(
          '🎯 Confidence threshold set to: ${(_confidenceThreshold * 100).toStringAsFixed(1)}%');
    }
  }

  /// Get performance metrics
  Map<String, dynamic> getPerformanceMetrics() {
    return {
      'inferencesCount': _inferencesCount,
      'averageInferenceTime': _averageInferenceTime,
      'confidenceThreshold': _confidenceThreshold,
      'isInitialized': _isInitialized,
      'labelsCount': _labels.length,
    };
  }

  /// Get all available labels
  List<String> get labels => List.unmodifiable(_labels);

  /// Get current confidence threshold
  double get confidenceThreshold => _confidenceThreshold;

  /// Check if service is initialized
  bool get isInitialized => _isInitialized;

  /// Dispose resources
  Future<void> dispose() async {
    if (_interpreter != null) {
      _interpreter!.close();
      _interpreter = null;
    }
    _isInitialized = false;

    if (kDebugMode) {
      print('🧹 Enhanced TFLite Service disposed');
    }
  }
}



