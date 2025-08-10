import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

enum TranscribeState {
  initial,
  initializing,
  ready,
  listening,
  speaking,
  error,
}

class TranscribeViewModel extends ChangeNotifier {
  // Speech and TTS instances
  late stt.SpeechToText _speech;
  late FlutterTts _flutterTts;

  // State management
  TranscribeState _state = TranscribeState.initial;
  String _errorMessage = '';

  // Speech recognition related
  bool _isListening = false;
  bool _speechAvailable = false;
  String? _indonesianLocaleId;
  bool _shouldContinueListening = false;
  bool _manualStop = false;
  
  // Default Indonesian locale variants to try (in order of preference)
  static const List<String> _preferredIndonesianLocales = [
    'id-ID', 'id_ID', 'id', 'in-ID', 'in_ID'
  ];

  // Text-to-speech related
  bool _isSpeaking = false;
  bool _ttsInitialized = false;

  // Text content
  String _transcribedText = '';

  // Getters
  TranscribeState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;
  String get transcribedText => _transcribedText;
  bool get isReady => _state == TranscribeState.ready;
  bool get isInitializing => _state == TranscribeState.initializing;
  bool get hasError => _state == TranscribeState.error;
  bool get hasText => _transcribedText.isNotEmpty;
  bool get canSpeak => _ttsInitialized && _transcribedText.isNotEmpty;
  bool get canRecord => _speechAvailable && !_isSpeaking;
  String? get currentSpeechLocale => _indonesianLocaleId;
  bool get isIndonesianLanguageSet => _indonesianLocaleId != null;
  String get speechLanguageStatus => _indonesianLocaleId ?? 'System Default';

  // Private helper methods
  void _setState(TranscribeState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _setState(TranscribeState.error);
    if (kDebugMode) {
      print('TranscribeViewModel Error: $error');
    }
  }

  void _clearError() {
    _errorMessage = '';
  }

  void _updateListeningState(bool listening) {
    _isListening = listening;
    if (listening) {
      _setState(TranscribeState.listening);
    } else if (_state == TranscribeState.listening) {
      _setState(TranscribeState.ready);
    }
  }

  void _updateSpeakingState(bool speaking) {
    _isSpeaking = speaking;
    if (speaking) {
      _setState(TranscribeState.speaking);
    } else if (_state == TranscribeState.speaking) {
      _setState(TranscribeState.ready);
    }
  }

  // Initialization
  Future<void> initialize() async {
    _setState(TranscribeState.initializing);
    _clearError();

    try {
      await _initializeSpeech();
      await _initializeTts();

      if (_speechAvailable && _ttsInitialized) {
        _setState(TranscribeState.ready);
      } else {
        _setError('Failed to initialize speech services');
      }
    } catch (e) {
      _setError('Initialization failed: ${e.toString()}');
    }
  }

  Future<void> _initializeSpeech() async {
    try {
      _speech = stt.SpeechToText();
      _speechAvailable = await _speech.initialize(
        onError: (error) {
          if (kDebugMode) {
            print('Speech error: ${error.errorMsg}');
          }
          // Only show error and stop if it's a critical error
          if (error.permanent || _manualStop) {
            _setError('Speech recognition error: ${error.errorMsg}');
            _updateListeningState(false);
          }
        },
        onStatus: (status) {
          if (kDebugMode) {
            print('Speech status: $status');
          }
          
          // Auto-restart listening if it stops unexpectedly
          if (status == 'notListening' && _shouldContinueListening && !_manualStop) {
            if (kDebugMode) {
              print('🔄 Auto-restarting speech recognition...');
            }
            // Delay restart slightly to avoid rapid restarts
            Future.delayed(const Duration(milliseconds: 500), () {
              if (_shouldContinueListening && !_manualStop) {
                _restartListening();
              }
            });
          }
        },
      );

      if (!_speechAvailable) {
        throw Exception('Speech recognition not available');
      }

      // Set Indonesian as default language for voice recognition
      await _setIndonesianAsDefault();

      if (kDebugMode) {
        print('Speech recognition initialized successfully');
      }
    } catch (e) {
      _speechAvailable = false;
      throw Exception('Speech initialization failed: ${e.toString()}');
    }
  }

  Future<void> _setIndonesianAsDefault() async {
    try {
      final locales = await _speech.locales();
      
      if (kDebugMode) {
        print('Available locales: ${locales.map((l) => '${l.localeId} - ${l.name}').toList()}');
      }

      // First, try to find exact matches from our preferred list
      for (String preferredLocale in _preferredIndonesianLocales) {
        final exactMatches = locales.where(
          (l) => l.localeId.toLowerCase() == preferredLocale.toLowerCase()
        );
        
        if (exactMatches.isNotEmpty) {
          _indonesianLocaleId = exactMatches.first.localeId;
          if (kDebugMode) {
            print('✅ Found exact Indonesian locale: $_indonesianLocaleId - ${exactMatches.first.name}');
          }
          return;
        }
      }

      // If no exact match, look for any Indonesian locales
      final indonesianLocales = locales.where((l) => 
        l.localeId.toLowerCase().startsWith('id') || 
        l.localeId.toLowerCase().startsWith('in') ||
        l.name.toLowerCase().contains('indonesia') ||
        l.name.toLowerCase().contains('bahasa')
      ).toList();
      
      if (indonesianLocales.isNotEmpty) {
        _indonesianLocaleId = indonesianLocales.first.localeId;
        if (kDebugMode) {
          print('✅ Found Indonesian locale: $_indonesianLocaleId - ${indonesianLocales.first.name}');
          print('All Indonesian locales: ${indonesianLocales.map((l) => '${l.localeId} - ${l.name}').toList()}');
        }
      } else {
        // Force set to id-ID as fallback (will use system default if not available)
        _indonesianLocaleId = 'id-ID';
        if (kDebugMode) {
          print('⚠️ No Indonesian locales found on device. Using fallback: $_indonesianLocaleId');
          print('💡 Make sure Indonesian language is installed in your device settings.');
        }
      }
    } catch (e) {
      _indonesianLocaleId = 'id-ID'; // Fallback
      if (kDebugMode) {
        print('Error setting Indonesian locale: $e');
        print('Using fallback locale: $_indonesianLocaleId');
      }
    }
  }

  Future<void> _initializeTts() async {
    try {
      _flutterTts = FlutterTts();

      // Configure TTS settings
      await _flutterTts.setLanguage("id-ID"); // Indonesian
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      // Set up TTS handlers
      _flutterTts.setStartHandler(() {
        _updateSpeakingState(true);
      });

      _flutterTts.setCompletionHandler(() {
        _updateSpeakingState(false);
      });

      _flutterTts.setErrorHandler((msg) {
        _setError('TTS error: $msg');
        _updateSpeakingState(false);
      });

      _ttsInitialized = true;

      if (kDebugMode) {
        print('TTS initialized successfully');
      }
    } catch (e) {
      _ttsInitialized = false;
      throw Exception('TTS initialization failed: ${e.toString()}');
    }
  }

  // Speech recognition controls
  Future<void> startListening() async {
    if (!_speechAvailable || _isListening || _isSpeaking) {
      return;
    }

    _manualStop = false;
    _shouldContinueListening = true;
    await _performListening();
  }

  Future<void> _performListening() async {
    if (!_speechAvailable || _manualStop) {
      return;
    }

    try {
      _clearError();
      _updateListeningState(true);

      if (kDebugMode) {
        print('🎤 Starting continuous speech recognition...');
      }

      await _speech.listen(
        onResult: (result) {
          _transcribedText = result.recognizedWords;
          notifyListeners();
          
          if (kDebugMode && result.finalResult) {
            print('📝 Final result: ${result.recognizedWords}');
          }
        },
        listenFor: const Duration(minutes: 10), // Much longer duration
        pauseFor: const Duration(seconds: 10), // Longer pause tolerance
        partialResults: true,
        localeId: _indonesianLocaleId,
        cancelOnError: false, // Don't stop on errors
        listenMode: stt.ListenMode.confirmation, // Keep listening mode
      );
    } catch (e) {
      if (!_manualStop) {
        _setError('Failed to start listening: ${e.toString()}');
        _updateListeningState(false);
      }
    }
  }

  Future<void> _restartListening() async {
    if (_manualStop || !_shouldContinueListening) {
      return;
    }

    try {
      if (_speech.isListening) {
        await _speech.stop();
      }
      
      // Small delay before restarting
      await Future.delayed(const Duration(milliseconds: 100));
      
      if (_shouldContinueListening && !_manualStop) {
        await _performListening();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error restarting speech recognition: $e');
      }
    }
  }

  Future<void> stopListening() async {
    if (!_isListening) return;

    _manualStop = true;
    _shouldContinueListening = false;

    if (kDebugMode) {
      print('🛑 Manually stopping speech recognition...');
    }

    try {
      await _speech.stop();
      _updateListeningState(false);
    } catch (e) {
      _setError('Failed to stop listening: ${e.toString()}');
      _updateListeningState(false);
    }
  }

  Future<void> toggleRecording() async {
    if (_isListening) {
      await stopListening();
    } else {
      await startListening();
    }
  }

  // Text-to-speech controls
  Future<void> speakText() async {
    if (!_ttsInitialized || _transcribedText.isEmpty || _isSpeaking) {
      return;
    }

    try {
      _clearError();
      await _flutterTts.speak(_transcribedText);
    } catch (e) {
      _setError('Failed to speak text: ${e.toString()}');
      _updateSpeakingState(false);
    }
  }

  Future<void> stopSpeaking() async {
    if (!_isSpeaking) return;

    try {
      await _flutterTts.stop();
      _updateSpeakingState(false);
    } catch (e) {
      _setError('Failed to stop speaking: ${e.toString()}');
      _updateSpeakingState(false);
    }
  }

  Future<void> toggleSpeaking() async {
    if (_isSpeaking) {
      await stopSpeaking();
    } else {
      await speakText();
    }
  }

  // Text management
  void clearText() {
    _transcribedText = '';
    notifyListeners();
  }

  // Stop listening and clear text
  Future<void> stopAndClearText() async {
    await stopListening();
    clearText();
  }

  void updateTranscribedText(String text) {
    _transcribedText = text;
    notifyListeners();
  }

  // Language configuration
  Future<void> setTtsLanguage(String languageCode) async {
    if (!_ttsInitialized) return;

    try {
      await _flutterTts.setLanguage(languageCode);
      if (kDebugMode) {
        print('TTS language set to: $languageCode');
      }
    } catch (e) {
      _setError('Failed to set TTS language: ${e.toString()}');
    }
  }

  // Get available speech locales
  Future<List<stt.LocaleName>> getAvailableSpeechLocales() async {
    if (!_speechAvailable) return [];
    return await _speech.locales();
  }

  // Set speech recognition locale
  void setSpeechLocale(String? localeId) {
    _indonesianLocaleId = localeId;
    if (kDebugMode) {
      print('Speech locale set to: $localeId');
    }
  }

  // Force Indonesian language for speech recognition
  Future<void> forceIndonesianLanguage() async {
    if (!_speechAvailable) {
      _setError('Speech recognition not available');
      return;
    }

    try {
      await _setIndonesianAsDefault();
      if (kDebugMode) {
        print('🇮🇩 Indonesian language forced as default for speech recognition');
        print('Current speech locale: $_indonesianLocaleId');
      }
    } catch (e) {
      _setError('Failed to set Indonesian language: ${e.toString()}');
    }
  }

  // Cleanup
  @override
  void dispose() {
    _cleanup();
    super.dispose();
  }

  Future<void> _cleanup() async {
    _manualStop = true;
    _shouldContinueListening = false;
    
    try {
      if (_isListening) {
        await _speech.stop();
      }
      if (_isSpeaking) {
        await _flutterTts.stop();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Cleanup error: $e');
      }
    }
  }

  // Debug information
  Future<void> showAvailableLocales() async {
    if (!_speechAvailable) {
      _setError('Speech recognition not available');
      return;
    }
    
    try {
      final locales = await _speech.locales();
      final localeInfo = locales.map((l) => '${l.localeId} - ${l.name}').join('\n');
      
      if (kDebugMode) {
        print('=== Speech Recognition Language Status ===');
        print('🇮🇩 Indonesian is set as DEFAULT language for voice recognition');
        print('Current Indonesian locale: $_indonesianLocaleId');
        print('Language status: ${speechLanguageStatus}');
        print('Indonesian language configured: ${isIndonesianLanguageSet ? "✅ YES" : "❌ NO"}');
        print('\n=== Available Speech Locales ===');
        print(localeInfo);
        
        // Highlight Indonesian locales
        final indonesianLocales = locales.where((l) => 
          l.localeId.toLowerCase().startsWith('id') || 
          l.localeId.toLowerCase().startsWith('in') ||
          l.name.toLowerCase().contains('indonesia') ||
          l.name.toLowerCase().contains('bahasa')
        ).toList();
        
        if (indonesianLocales.isNotEmpty) {
          print('\n🇮🇩 Indonesian locales available:');
          for (final locale in indonesianLocales) {
            final isActive = locale.localeId == _indonesianLocaleId ? "✅ ACTIVE" : "";
            print('  • ${locale.localeId} - ${locale.name} $isActive');
          }
        }
      }
    } catch (e) {
      _setError('Failed to get locales: ${e.toString()}');
    }
  }

  // Reset state
  void resetState() {
    _manualStop = true;
    _shouldContinueListening = false;
    _state = TranscribeState.initial;
    _errorMessage = '';
    _isListening = false;
    _isSpeaking = false;
    _transcribedText = '';
    _speechAvailable = false;
    _ttsInitialized = false;
    _indonesianLocaleId = null;
    notifyListeners();
  }
}