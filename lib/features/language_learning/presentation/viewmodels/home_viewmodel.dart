import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:tandakita/core/helper/image_classification_helper.dart';
import 'package:tandakita/core/services/gemini_service.dart';

enum HomeState {
  initial,
  initializing,
  modelLoading,
  cameraInitializing,
  ready,
  cameraActive,
  processing,
  error,
}

class HomeViewModel extends ChangeNotifier {
  // State management
  HomeState _state = HomeState.initial;
  String _errorMessage = '';
  String _statusMessage = '';

  // Camera related
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _showCamera = false;
  int _currentCameraIndex = 1; // 0 for front, 1 for back (default to back)

  // Model related
  ImageClassificationHelper? _imageClassificationHelper;
  bool _isModelLoaded = false;

  // Detection related
  String _currentPrediction = '';
  double _confidence = 0.0;
  bool _isProcessing = false;

  // Sentence accumulation related
  String _accumulatedSentence = '';
  String _pendingWord = '';
  double _pendingConfidence = 0.0;
  Timer? _wordTimer;
  static const Duration _wordDelay = Duration(seconds: 5);
  static const double _confidenceThreshold = 0.95;

  // Sign Language Interpreter related
  final GeminiService _geminiService = GeminiService();
  final List<String> _interpretationHistory = [];
  String _candidateInterpretation = '';
  String _overallResult = '';
  bool _isInterpreting = false;
  Timer? _captureTimer;
  static const Duration _captureInterval = Duration(seconds: 5);

  // Getters
  HomeState get state => _state;
  String get errorMessage => _errorMessage;
  String get statusMessage => _statusMessage;
  CameraController? get cameraController => _cameraController;
  bool get isCameraInitialized => _isCameraInitialized;
  bool get showCamera => _showCamera;
  bool get isModelLoaded => _isModelLoaded;
  String get currentPrediction => _currentPrediction;
  double get confidence => _confidence;
  bool get isProcessing => _isProcessing;
  bool get isReady => _state == HomeState.ready;
  String get accumulatedSentence => _accumulatedSentence;
  String get pendingWord => _pendingWord;
  double get pendingConfidence => _pendingConfidence;
  int get currentCameraIndex => _currentCameraIndex;

  // Sign Language Interpreter getters
  String get overallResult => _overallResult;
  String get candidateInterpretation => _candidateInterpretation;
  bool get isInterpreting => _isInterpreting;

  // Private methods
  void _setState(HomeState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _setState(HomeState.error);
  }

  void _setStatus(String status) {
    _statusMessage = status;
    notifyListeners();
  }

  // Initialization
  Future<void> initializeApp() async {
    _setState(HomeState.initializing);

    try {
      await _loadModel();
      await _initializeCamera();

      if (_isModelLoaded && _isCameraInitialized) {
        _setState(HomeState.ready);
      }
    } catch (e) {
      _setError('Failed to initialize app: $e');
    }
  }

  Future<void> _loadModel() async {
    _setState(HomeState.modelLoading);
    _setStatus('Loading model...');

    try {
      _imageClassificationHelper = ImageClassificationHelper();
      await _imageClassificationHelper!.initHelper();

      _isModelLoaded = true;
      _setStatus('Model loaded successfully');

      if (kDebugMode) {
        print('Model loaded successfully');
      }
    } catch (e) {
      _setError('Error loading model: $e');
      if (kDebugMode) {
        print('Error loading model: $e');
      }
    }
  }

  Future<void> _initializeCamera() async {
    _setState(HomeState.cameraInitializing);
    _setStatus('Initializing camera...');

    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        _setError('No cameras available');
        return;
      }

      _cameraController = CameraController(
        _cameras[_currentCameraIndex], // Use the selected camera
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      _isCameraInitialized = true;
      _setStatus('Ready for detection');

      if (kDebugMode) {
        print('Camera initialized successfully');
      }
    } catch (e) {
      _setError('Error initializing camera: $e');
      if (kDebugMode) {
        print('Error initializing camera: $e');
      }
    }
  }

  // Camera control
  void toggleCamera() {
    if (!_isCameraInitialized || _cameraController == null) return;

    _showCamera = !_showCamera;

    if (_showCamera) {
      _setState(HomeState.cameraActive);
      _cameraController!.startImageStream(_processCameraImage);
    } else {
      _setState(HomeState.ready);
      _cameraController!.stopImageStream();
      // Clear prediction and cancel pending word when stopping camera
      _currentPrediction = '';
      _confidence = 0.0;
      _cancelPendingWord();
    }

    notifyListeners();
  }

  // Switch between front and back camera
  Future<void> switchCamera() async {
    if (_cameras.length < 2 || !_isCameraInitialized) return;

    try {
      // Stop current camera stream if running
      bool wasStreaming = _showCamera;
      if (wasStreaming) {
        await _cameraController?.stopImageStream();
      }

      // Dispose current controller
      await _cameraController?.dispose();

      // Switch camera index
      _currentCameraIndex = (_currentCameraIndex + 1) % _cameras.length;

      // Initialize new camera
      _cameraController = CameraController(
        _cameras[_currentCameraIndex],
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      // Resume streaming if it was active
      if (wasStreaming) {
        _cameraController!.startImageStream(_processCameraImage);
      }

      notifyListeners();

      if (kDebugMode) {
        print(
            'Switched to camera: ${_currentCameraIndex == 0 ? 'Front' : 'Back'}');
      }
    } catch (e) {
      _setError('Error switching camera: $e');
      if (kDebugMode) {
        print('Error switching camera: $e');
      }
    }
  }

  // Image processing using ImageClassificationHelper
  void _processCameraImage(CameraImage cameraImage) async {
    if (!_isModelLoaded ||
        _isProcessing ||
        _imageClassificationHelper == null) {
      return;
    }

    _isProcessing = true;
    notifyListeners();

    try {
      // Use ImageClassificationHelper for inference
      Map<String, double>? classification =
          await _imageClassificationHelper!.inferenceCameraFrame(cameraImage);

      if (classification.isNotEmpty) {
        // Get the prediction with highest confidence
        final sortedResults = (classification.entries.toList()
          ..sort((a, b) =>
              b.value.compareTo(a.value))); // Sort in descending order

        final bestResult = sortedResults.first;
        final resultParts = bestResult.key.split(' ');

        String detectedWord = '';
        double detectedConfidence = 0.0;

        // Extract label and confidence
        if (resultParts.length > 1) {
          detectedWord = resultParts[1]; // Get the label part
          detectedConfidence = bestResult.value;
        } else {
          detectedWord = bestResult.key;
          detectedConfidence = bestResult.value;
        }

        // Update current prediction (always show for immediate feedback)
        if (detectedConfidence > 0.5) {
          _currentPrediction = detectedWord;
          _confidence = detectedConfidence;

          // Handle word accumulation for high confidence detections
          _handleWordAccumulation(detectedWord, detectedConfidence);
        } else {
          _currentPrediction = '';
          _confidence = 0.0;
          _cancelPendingWord(); // Cancel if confidence drops
        }
      } else {
        _currentPrediction = '';
        _confidence = 0.0;
        _cancelPendingWord();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error processing image: $e');
      }
      _currentPrediction = '';
      _confidence = 0.0;
      _cancelPendingWord();
    }

    _isProcessing = false;
    notifyListeners();
  }

  // Handle word accumulation with timing logic
  void _handleWordAccumulation(String word, double confidence) {
    // Only process words with confidence >= 95%
    if (confidence < _confidenceThreshold) {
      return;
    }

    // If this is a new word or confidence changed significantly
    if (_pendingWord != word ||
        (_pendingConfidence - confidence).abs() > 0.05) {
      _cancelPendingWord(); // Cancel previous timer

      _pendingWord = word;
      _pendingConfidence = confidence;

      // Start new timer for 5 seconds
      _wordTimer = Timer(_wordDelay, () {
        _appendWordToSentence(word);
      });

      notifyListeners();
    }
  }

  // Append word to accumulated sentence
  void _appendWordToSentence(String word) {
    // Check if this word is the same as the last word in the sentence
    if (_accumulatedSentence.isNotEmpty) {
      final words = _accumulatedSentence.split(' ');
      if (words.isNotEmpty && words.last.toLowerCase() == word.toLowerCase()) {
        // Don't append if it's the same as the last word
        _pendingWord = '';
        _pendingConfidence = 0.0;
        _wordTimer = null;
        notifyListeners();
        return;
      }
    }

    // Append the word to the sentence
    if (_accumulatedSentence.isEmpty) {
      _accumulatedSentence = word;
    } else {
      _accumulatedSentence += ' $word';
    }

    // Clear pending word after adding
    _pendingWord = '';
    _pendingConfidence = 0.0;
    _wordTimer = null;

    notifyListeners();
  }

  // Cancel pending word addition
  void _cancelPendingWord() {
    _wordTimer?.cancel();
    _wordTimer = null;
    _pendingWord = '';
    _pendingConfidence = 0.0;
  }

  // Clear accumulated sentence
  void clearSentence() {
    _accumulatedSentence = '';
    _cancelPendingWord();
    notifyListeners();
  }

  // Sign Language Interpreter methods
  Future<void> processImage(XFile image) async {
    if (_isProcessing) return;

    _isProcessing = true;
    notifyListeners();

    try {
      final result = await _geminiService.interpretSignLanguage(image);
      if (result.isNotEmpty) {
        // Add the candidate to history
        _interpretationHistory.add(result);

        // Update overall result by joining all history
        _overallResult = _interpretationHistory.join(' ');

        // Set the candidate as the latest result
        _candidateInterpretation = result;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error processing image: $e');
      }
      _setError('Error processing image: $e');
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  void _startCapturing() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      if (kDebugMode) {
        print('Camera controller not initialized');
      }
      return;
    }

    if (_captureTimer != null && _captureTimer!.isActive) {
      if (kDebugMode) {
        print('Capture timer already running');
      }
      return;
    }

    // Capture immediately when starting
    _captureImage();

    // Then capture every 5 seconds
    _captureTimer = Timer.periodic(_captureInterval, (timer) {
      _captureImage();
    });
  }

  void _stopCapturing() {
    _captureTimer?.cancel();
    _captureTimer = null;
  }

  Future<void> _captureImage() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    if (_isProcessing) return;

    try {
      final xFile = await _cameraController!.takePicture();
      await processImage(xFile);
    } catch (e) {
      if (kDebugMode) {
        print('Error capturing image: $e');
      }
    }
  }

  void toggleInterpreting() {
    _isInterpreting = !_isInterpreting;

    if (_isInterpreting) {
      _interpretationHistory.clear();
      _overallResult = '';
      _candidateInterpretation = '';
      _startCapturing();
    } else {
      _stopCapturing();
      if (_interpretationHistory.isNotEmpty) {
        _generateSummary();
      }
    }

    notifyListeners();
  }

  Future<void> _generateSummary() async {
    if (_interpretationHistory.isEmpty) return;

    try {
      final summary =
          await _geminiService.generateSummary(_interpretationHistory);
      if (kDebugMode) {
        print('Summary generated: $summary');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error generating summary: $e');
      }
    }
  }

  // Reset and cleanup
  void resetState() {
    _state = HomeState.initial;
    _errorMessage = '';
    _statusMessage = '';
    _showCamera = false;
    _currentPrediction = '';
    _confidence = 0.0;
    _isProcessing = false;
    _accumulatedSentence = '';
    _cancelPendingWord();

    // Reset interpreter state
    _isInterpreting = false;
    _interpretationHistory.clear();
    _overallResult = '';
    _candidateInterpretation = '';
    _stopCapturing();

    notifyListeners();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _imageClassificationHelper?.close();
    _cancelPendingWord();
    _stopCapturing();
    super.dispose();
  }
}
