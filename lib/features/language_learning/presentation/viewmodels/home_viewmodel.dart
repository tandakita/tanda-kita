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
  // -------------------- App / UI state --------------------
  HomeState _state = HomeState.initial;
  String _errorMessage = '';
  String _statusMessage = '';

  // -------------------- Camera --------------------
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _showCamera = false;
  int _currentCameraIndex = 1; // 0 front, 1 back

  // -------------------- Model (TFLite) --------------------
  ImageClassificationHelper? _imageClassificationHelper;
  bool _isModelLoaded = false;
  bool _isClassifying = false; // separate processing flag for classification

  // -------------------- Detection / Sentence building --------------------
  String _currentPrediction = '';
  double _confidence = 0.0;

  String _accumulatedSentence = '';
  String _pendingWord = '';
  double _pendingConfidence = 0.0;
  Timer? _wordTimer;
  static const Duration _wordDelay = Duration(seconds: 5);
  static const double _confidenceThreshold = 0.95;

  // -------------------- Interpreter (Gemini) --------------------
  final GeminiService _geminiService = GeminiService();
  final List<String> _interpretationHistory = [];
  String _candidateInterpretation = '';
  String _overallResult = '';
  bool _isInterpreting = false;

  // Interpreter processing state & cooldown/backoff
  bool _isInterpretingProcessing = false; // separate flag
  Timer? _captureTimer;
  static final Duration _captureInterval =
      Duration(seconds: 20); // safer default
  DateTime _lastGeminiCall = DateTime.fromMillisecondsSinceEpoch(0);
  static const Duration _geminiCooldown = Duration(seconds: 20);

  // backoff on errors (seconds)
  int _geminiBackoffSeconds = 0; // 0 = no backoff
  static const int _geminiBackoffMax = 300; // max 5 minutes

  // -------------------- Getters --------------------
  HomeState get state => _state;
  String get errorMessage => _errorMessage;
  String get statusMessage => _statusMessage;
  CameraController? get cameraController => _cameraController;
  bool get isCameraInitialized => _isCameraInitialized;
  bool get showCamera => _showCamera;
  bool get isModelLoaded => _isModelLoaded;
  String get currentPrediction => _currentPrediction;
  double get confidence => _confidence;
  bool get isProcessing => _isClassifying || _isInterpretingProcessing;
  bool get isReady => _state == HomeState.ready;
  String get accumulatedSentence => _accumulatedSentence;
  String get pendingWord => _pendingWord;
  double get pendingConfidence => _pendingConfidence;
  int get currentCameraIndex => _currentCameraIndex;
  String get overallResult => _overallResult;
  String get candidateInterpretation => _candidateInterpretation;
  bool get isInterpreting => _isInterpreting;

  // -------------------- Private helpers --------------------
  void _setState(HomeState newState) {
    if (_state != newState) {
      _state = newState;
      notifyListeners();
    }
  }

  void _setError(String error) {
    _errorMessage = error;
    _setState(HomeState.error);
  }

  void _setStatus(String status) {
    _statusMessage = status;
    notifyListeners();
  }

  // -------------------- Initialization --------------------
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

      if (kDebugMode) print('Model loaded successfully');
    } catch (e) {
      _setError('Error loading model: $e');
      if (kDebugMode) print('Error loading model: $e');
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
        _cameras[_currentCameraIndex],
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      _isCameraInitialized = true;
      _setStatus('Ready for detection');

      if (kDebugMode) print('Camera initialized successfully');
    } catch (e) {
      _setError('Error initializing camera: $e');
      if (kDebugMode) print('Error initializing camera: $e');
    }
  }

  // -------------------- Camera control --------------------
  void toggleCamera() {
    if (!_isCameraInitialized || _cameraController == null) return;

    _showCamera = !_showCamera;

    if (_showCamera) {
      _setState(HomeState.cameraActive);
      _cameraController!.startImageStream(_processCameraImage);
    } else {
      _setState(HomeState.ready);
      _cameraController!.stopImageStream();
      // Reset transient UI values
      _currentPrediction = '';
      _confidence = 0.0;
      _cancelPendingWord();
    }

    notifyListeners();
  }

  Future<void> switchCamera() async {
    if (_cameras.length < 2 || !_isCameraInitialized) return;

    try {
      final wasStreaming = _showCamera;

      if (wasStreaming) await _cameraController?.stopImageStream();

      await _cameraController?.dispose();

      _currentCameraIndex = (_currentCameraIndex + 1) % _cameras.length;

      _cameraController = CameraController(
        _cameras[_currentCameraIndex],
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      if (wasStreaming) {
        _cameraController!.startImageStream(_processCameraImage);
      }

      notifyListeners();

      if (kDebugMode)
        print(
            'Switched to camera: ${_currentCameraIndex == 0 ? 'Front' : 'Back'}');
    } catch (e) {
      _setError('Error switching camera: $e');
      if (kDebugMode) print('Error switching camera: $e');
    }
  }

  // -------------------- Image classification (stream) --------------------
  void _processCameraImage(CameraImage cameraImage) async {
    if (!_isModelLoaded || _imageClassificationHelper == null) return;

    if (_isClassifying) return;
    _isClassifying = true;

    try {
      final classification =
          await _imageClassificationHelper!.inferenceCameraFrame(cameraImage);

      if (classification.isNotEmpty) {
        final sorted = (classification.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value)));
        final best = sorted.first;

        final parts = best.key.split(' ');
        String detectedWord;
        if (parts.length > 1) {
          detectedWord = parts[1];
        } else {
          detectedWord = best.key;
        }

        final detectedConfidence = best.value;

        // Only update UI when something meaningful changed
        final shouldUpdateUI = detectedConfidence > 0.5 &&
            (detectedWord != _currentPrediction ||
                (detectedConfidence - _confidence).abs() > 0.01);

        if (shouldUpdateUI) {
          _currentPrediction = detectedWord;
          _confidence = detectedConfidence;
          notifyListeners();
        }

        if (detectedConfidence > _confidenceThreshold) {
          _handleWordAccumulation(detectedWord, detectedConfidence);
        } else {
          // low confidence -> cancel pending
          _cancelPendingWord();
        }
      } else {
        // no result
        if (_currentPrediction.isNotEmpty) {
          _currentPrediction = '';
          _confidence = 0.0;
          notifyListeners();
        }
        _cancelPendingWord();
      }
    } catch (e) {
      if (kDebugMode) print('Error processing camera image: $e');
      _currentPrediction = '';
      _confidence = 0.0;
      _cancelPendingWord();
      notifyListeners();
    } finally {
      _isClassifying = false;
    }
  }

  // -------------------- Word accumulation --------------------
  void _handleWordAccumulation(String word, double confidence) {
    if (confidence < _confidenceThreshold) return;

    // if new word or confidence changed significantly
    if (_pendingWord != word ||
        (_pendingConfidence - confidence).abs() > 0.05) {
      _cancelPendingWord();

      _pendingWord = word;
      _pendingConfidence = confidence;

      _wordTimer = Timer(_wordDelay, () => _appendWordToSentence(word));
      notifyListeners();
    }
  }

  void _appendWordToSentence(String word) {
    if (_accumulatedSentence.isNotEmpty) {
      final words = _accumulatedSentence.split(' ');
      if (words.isNotEmpty && words.last.toLowerCase() == word.toLowerCase()) {
        // duplicate, ignore
        _clearPendingWordFields();
        notifyListeners();
        return;
      }
    }

    _accumulatedSentence =
        _accumulatedSentence.isEmpty ? word : '$_accumulatedSentence $word';
    _clearPendingWordFields();
    notifyListeners();
  }

  void _clearPendingWordFields() {
    _pendingWord = '';
    _pendingConfidence = 0.0;
    _wordTimer?.cancel();
    _wordTimer = null;
  }

  void _cancelPendingWord() {
    _clearPendingWordFields();
  }

  void clearSentence() {
    _accumulatedSentence = '';
    _cancelPendingWord();
    notifyListeners();
  }

  // -------------------- Interpreter (capture + Gemini) --------------------
  Future<void> processImage(XFile image) async {
    // Prevent parallel Gemini calls
    if (_isInterpretingProcessing) return;

    // Respect cooldown + backoff
    final now = DateTime.now();
    final sinceLast = now.difference(_lastGeminiCall);
    if (sinceLast < _geminiCooldown) {
      if (kDebugMode) print('Skipping Gemini call: cooldown active');
      return;
    }

    if (_geminiBackoffSeconds > 0) {
      if (kDebugMode)
        print(
            'Skipping Gemini call: backoff active for $_geminiBackoffSeconds seconds');
      return;
    }

    _isInterpretingProcessing = true;
    notifyListeners();

    try {
      _lastGeminiCall = DateTime.now();
      final result = await _geminiService.interpretSignLanguage(image);

      if (result.isNotEmpty) {
        _interpretationHistory.add(result);
        _overallResult = _interpretationHistory.join(' ');
        _candidateInterpretation = result;
        notifyListeners();
      }

      // success -> reset backoff
      _geminiBackoffSeconds = 0;
    } catch (e) {
      if (kDebugMode) print('Error interpreting image: $e');

      // Basic detection of quota/rate-limit in exception message
      final msg = e.toString().toLowerCase();
      if (msg.contains('quota') ||
          msg.contains('rate') ||
          msg.contains('limit')) {
        // increase backoff exponentially (start with 30s)
        _geminiBackoffSeconds =
            (_geminiBackoffSeconds == 0) ? 30 : (_geminiBackoffSeconds * 2);
        if (_geminiBackoffSeconds > _geminiBackoffMax)
          _geminiBackoffSeconds = _geminiBackoffMax;

        // schedule clearing backoff after _geminiBackoffSeconds
        Timer(Duration(seconds: _geminiBackoffSeconds), () {
          _geminiBackoffSeconds = 0;
          if (kDebugMode) print('Gemini backoff cleared');
        });

        // pause capturing while backoff active
        _stopCapturing();
      } else {
        _setError('Error processing image: $e');
      }
    } finally {
      _isInterpretingProcessing = false;
      notifyListeners();
    }
  }

  void _startCapturing() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      if (kDebugMode) print('Camera controller not initialized');
      return;
    }

    if (_captureTimer != null && _captureTimer!.isActive) {
      if (kDebugMode) print('Capture timer already running');
      return;
    }

    // capture immediately (but respects cooldown/backoff inside processImage)
    _captureImage();

    // periodic capture
    _captureTimer = Timer.periodic(_captureInterval, (_) => _captureImage());
    if (kDebugMode)
      print(
          'Started capture timer with interval: ${_captureInterval.inSeconds}s');
  }

  void _stopCapturing() {
    _captureTimer?.cancel();
    _captureTimer = null;
    if (kDebugMode) print('Stopped capture timer');
  }

  Future<void> _captureImage() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized)
      return;

    // if Gemini busy or in cooldown/backoff, processImage will early return
    try {
      // takePicture is heavier but kept for accuracy; protected by cooldown & backoff
      final xFile = await _cameraController!.takePicture();
      await processImage(xFile);
    } catch (e) {
      if (kDebugMode) print('Error capturing image: $e');
    }
  }

  void toggleInterpreting() {
    _isInterpreting = !_isInterpreting;

    if (_isInterpreting) {
      _onStartInterpreting();
    } else {
      _onStopInterpreting();
    }

    notifyListeners();
  }

  void _onStartInterpreting() {
    _resetInterpretationState();
    _lastGeminiCall = DateTime.fromMillisecondsSinceEpoch(0);
    _geminiBackoffSeconds = 0;
    _startCapturing();
  }

  void _onStopInterpreting() {
    _stopCapturing();
    if (_interpretationHistory.isNotEmpty) {
      _generateSummary();
    }
  }

  void _resetInterpretationState() {
    _interpretationHistory.clear();
    _overallResult = '';
    _candidateInterpretation = '';
    notifyListeners();
  }

  Future<void> _generateSummary() async {
    if (_interpretationHistory.isEmpty) return;

    try {
      final summary =
          await _geminiService.generateSummary(_interpretationHistory);
      if (kDebugMode) print('Summary generated: $summary');
    } catch (e) {
      if (kDebugMode) print('Error generating summary: $e');
    }
  }

  // -------------------- Reset & cleanup --------------------
  void resetState() {
    _state = HomeState.initial;
    _errorMessage = '';
    _statusMessage = '';
    _showCamera = false;
    _currentPrediction = '';
    _confidence = 0.0;
    _isClassifying = false;
    _accumulatedSentence = '';
    _cancelPendingWord();

    // Interpreter state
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
