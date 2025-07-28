import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:tandakita/core/widgets/tts_button.dart';

class TranscribeScreen extends StatefulWidget {
  const TranscribeScreen({Key? key}) : super(key: key);

  @override
  State<TranscribeScreen> createState() => _TranscribeScreenState();
}

class _TranscribeScreenState extends State<TranscribeScreen> {
  late stt.SpeechToText _speech;
  late FlutterTts _flutterTts;
  bool _isListening = false;
  bool _isSpeaking = false;
  String _transcribedText = '';

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _flutterTts = FlutterTts();
    _initializeTts();
  }

  void _initializeTts() async {
    await _flutterTts.setLanguage("id-ID"); // Indonesian
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    _flutterTts.setStartHandler(() {
      setState(() {
        _isSpeaking = true;
      });
    });

    _flutterTts.setCompletionHandler(() {
      setState(() {
        _isSpeaking = false;
      });
    });

    _flutterTts.setErrorHandler((msg) {
      setState(() {
        _isSpeaking = false;
      });
    });
  }

  void _startListening() async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() => _isListening = true);
      _speech.listen(
        onResult: (result) {
          setState(() {
            _transcribedText = result.recognizedWords;
          });
        },
      );
    }
  }

  void _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
  }

  void _toggleRecording() {
    if (_isListening) {
      _stopListening();
    } else {
      _startListening();
    }
  }

  void _clearText() {
    setState(() {
      _transcribedText = '';
    });
  }

  void _speakText() async {
    if (_transcribedText.isNotEmpty) {
      await _flutterTts.speak(_transcribedText);
    }
  }

  void _stopSpeaking() async {
    await _flutterTts.stop();
  }

  void _toggleSpeaking() {
    if (_isSpeaking) {
      _stopSpeaking();
    } else {
      _speakText();
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
        title: Text(
          l10n.transcribe,
          style: const TextStyle(color: Colors.black),
        ),
        leading: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
        actions: [
          TtsButton(text: _transcribedText)
        ],
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: _transcribedText.isEmpty
                    ? Text(
                        l10n.clickRecordToStart,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[700],
                        ),
                        textAlign: TextAlign.center,
                      )
                    : SingleChildScrollView(
                        child: Text(
                          _transcribedText,
                          style: const TextStyle(fontSize: 18),
                          textAlign: TextAlign.center,
                        ),
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButtonWidget(
                  iconData: Icons.delete,
                  label: l10n.delete,
                  onTap: _clearText,
                ),
                IconButtonWidget(
                  iconData: _isSpeaking ? Icons.stop : Icons.volume_up,
                  label: _isSpeaking ? l10n.stop : l10n.playAudio,
                  isEnabled: _transcribedText.isNotEmpty,
                  onTap: _toggleSpeaking,
                ),
                IconButtonWidget(
                  iconData: _isListening ? Icons.stop : Icons.mic,
                  label: _isListening ? l10n.stop : l10n.record,
                  isPrimary: true,
                  onTap: _toggleRecording,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class IconButtonWidget extends StatelessWidget {
  final IconData iconData;
  final String label;
  final VoidCallback onTap;
  final bool isEnabled;
  final bool isPrimary;

  const IconButtonWidget({
    Key? key,
    required this.iconData,
    required this.label,
    required this.onTap,
    this.isEnabled = true,
    this.isPrimary = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: isPrimary 
                ? (isEnabled ? Colors.red : Colors.grey[400])
                : (isEnabled ? Colors.blue : Colors.grey[400]),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Icon(
              iconData,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isEnabled ? Colors.black : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
