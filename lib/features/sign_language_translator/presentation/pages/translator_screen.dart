import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:camera/camera.dart';
import '../bloc/translator_bloc.dart';
import '../widgets/sentence_display_widget.dart';
import '../widgets/translation_controls_widget.dart';
import '../../../../core/services/tts_service.dart';
import '../../data/services/tensorflow_integration_service.dart';
import '../../injection_container.dart' as di;

class TranslatorScreen extends StatefulWidget {
  const TranslatorScreen({super.key});

  @override
  State<TranslatorScreen> createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends State<TranslatorScreen> {
  late CameraController _cameraController;
  final TtsService _ttsService = TtsService();
  late TensorFlowIntegrationService _tensorFlowService;
  bool _isCameraInitialized = false;
  bool isDetecting = false;
  String currentPrediction = '';
  double currentConfidence = 0.0;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _tensorFlowService = di.sl<TensorFlowIntegrationService>();
    _initializeCamera();
    _ttsService.initialize();
    _tensorFlowService.initialize();

    // Initialize the translator
    context.read<TranslatorBloc>().add(TranslatorInitialized());
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw Exception('No cameras available');
      }

      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController.initialize();
      setState(() {
        _isCameraInitialized = true;
      });

      // Start processing camera frames
      _cameraController.startImageStream(_processCameraImage);
    } catch (e) {
      log('Error initializing camera: $e');
    }
  }

  void _processCameraImage(CameraImage image) {
    if (_isPaused) return;

    // This is where you would process the camera image with your TensorFlow model
    // For now, this is a placeholder that would connect to your existing detection logic

    // Example integration with your existing detection code:
    // 1. Convert CameraImage to the format your model expects
    // 2. Run inference
    // 3. Get prediction and confidence
    // 4. Call the BLoC with the result

    // Placeholder - replace with actual detection logic
    _processImageWithTensorFlow(image);
  }

  Future<void> _processImageWithTensorFlow(CameraImage image) async {
    try {
      // Use the TensorFlow integration service
      final detectedSign = await _tensorFlowService.processCameraImage(image);

      if (detectedSign != null) {
        // Update UI state
        setState(() {
          currentPrediction = detectedSign.letter;
          currentConfidence = detectedSign.confidence;
          isDetecting = true;
        });
        if (!mounted) return;

        // Send to BLoC
        context.read<TranslatorBloc>().add(
              SignDetected(
                letter: detectedSign.letter,
                confidence: detectedSign.confidence,
                duration: detectedSign.duration,
              ),
            );
      } else {
        setState(() {
          currentPrediction = '';
          currentConfidence = 0.0;
          isDetecting = false;
        });
      }
    } catch (e) {
      log('Error processing image: $e');
    }
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });

    if (_isPaused) {
      _cameraController.stopImageStream();
    } else {
      _cameraController.startImageStream(_processCameraImage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(l10n.signLanguageTranslator),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              _showSettingsDialog();
            },
          ),
        ],
      ),
      body: BlocBuilder<TranslatorBloc, TranslatorState>(
        builder: (context, state) {
          if (state is TranslatorLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is TranslatorError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 64, color: Colors.red[400]),
                  const SizedBox(height: 16),
                  Text(
                    l10n.errorMessage(state.message),
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context
                          .read<TranslatorBloc>()
                          .add(TranslatorInitialized());
                    },
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }

          if (state is TranslatorLoaded) {
            return Column(
              children: [
                // Camera preview
                Expanded(
                  flex: 8,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _isCameraInitialized
                        ?
                        // CameraPreviewWidget(
                        //         controller: _cameraController,
                        //         currentPrediction: _currentPrediction,
                        //         confidence: _currentConfidence,
                        //         isDetecting: _isDetecting,
                        //         status: _isPaused ? l10n.paused : null,
                        //       )
                        Container()
                        : Container(
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            ),
                          ),
                  ),
                ),

                // Sentence display
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SentenceDisplayWidget(
                      sentence: state.currentSentence,
                      currentWord: state.currentWord,
                      lastDetectedSign: state.lastDetectedSign,
                      wordSuggestions: state.wordSuggestions,
                      onSpeakSentence: () =>
                          _ttsService.speak(state.currentSentence.fullText),
                      onSuggestionSelected: (suggestion) {
                        context.read<TranslatorBloc>().add(
                              WordSuggestionSelected(suggestion),
                            );
                      },
                    ),
                  ),
                ),

                // Controls
                TranslationControlsWidget(
                  onWordComplete: () {
                    context.read<TranslatorBloc>().add(const WordCompleted());
                  },
                  onRemoveWord: () {
                    context.read<TranslatorBloc>().add(const WordRemoved());
                  },
                  onClearSentence: () {
                    context.read<TranslatorBloc>().add(const SentenceCleared());
                  },
                  onSaveSentence: () {
                    context.read<TranslatorBloc>().add(const SentenceSaved());
                  },
                  onPause: _togglePause,
                  onResume: _togglePause,
                  isPaused: _isPaused,
                  canCompleteWord: state.currentWord != null &&
                      state.currentWord!.isNotEmpty,
                  canRemoveWord: state.currentSentence.words.isNotEmpty,
                  canSaveSentence: state.currentSentence.fullText.isNotEmpty,
                ),
              ],
            );
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  void _showSettingsDialog() {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settings),
        content: const SingleChildScrollView(
          child: TranslationControlsWidget(
            onWordComplete: null,
            onRemoveWord: null,
            onClearSentence: null,
            onSaveSentence: null,
            onPause: null,
            onResume: null,
            isPaused: false,
            canCompleteWord: false,
            canRemoveWord: false,
            canSaveSentence: false,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _cameraController.dispose();
    _tensorFlowService.dispose();
    super.dispose();
  }
}
