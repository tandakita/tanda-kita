import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../services/tts_service.dart';

class TtsSettingsWidget extends StatefulWidget {
  const TtsSettingsWidget({super.key});

  @override
  State<TtsSettingsWidget> createState() => _TtsSettingsWidgetState();
}

class _TtsSettingsWidgetState extends State<TtsSettingsWidget> {
  final TtsService _ttsService = TtsService();

  double _speechRate = 0.5;
  double _volume = 1.0;
  double _pitch = 1.0;
  String _selectedLanguage = "id-ID";

  List<String> _languages = ["id-ID", "en-US", "en-GB"];
  List<Map<String, String>> _voices = [];
  List<Map<String, String>> get voices => _voices;

  @override
  void initState() {
    super.initState();
    _loadVoices();
  }

  Future<void> _loadVoices() async {
    final languages = await _ttsService.getLanguages();
    final voices = await _ttsService.getVoices();

    setState(() {
      _languages = languages.cast<String>();
      _voices = voices.map((voice) => Map<String, String>.from(voice)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Text-to-Speech Settings',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Language Selection
        Row(
          children: [
            Text('${l10n.language}: '),
            const SizedBox(width: 8),
            DropdownButton<String>(
              value: _selectedLanguage,
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedLanguage = newValue;
                  });
                  _ttsService.setLanguage(newValue);
                }
              },
              items: _languages.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Speech Rate
        Row(
          children: [
            Text('${l10n.speechRate}: '),
            Expanded(
              child: Slider(
                value: _speechRate,
                min: 0.1,
                max: 1.0,
                divisions: 9,
                label: _speechRate.toStringAsFixed(1),
                onChanged: (double value) {
                  setState(() {
                    _speechRate = value;
                  });
                  _ttsService.setSpeechRate(value);
                },
              ),
            ),
          ],
        ),

        // Volume
        Row(
          children: [
            Text('${l10n.volume}: '),
            Expanded(
              child: Slider(
                value: _volume,
                min: 0.0,
                max: 1.0,
                divisions: 10,
                label: _volume.toStringAsFixed(1),
                onChanged: (double value) {
                  setState(() {
                    _volume = value;
                  });
                  _ttsService.setVolume(value);
                },
              ),
            ),
          ],
        ),

        // Pitch
        Row(
          children: [
            Text('${l10n.pitch}: '),
            Expanded(
              child: Slider(
                value: _pitch,
                min: 0.5,
                max: 2.0,
                divisions: 15,
                label: _pitch.toStringAsFixed(1),
                onChanged: (double value) {
                  setState(() {
                    _pitch = value;
                  });
                  _ttsService.setPitch(value);
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Test Speech Button
        Center(
          child: ElevatedButton(
            onPressed: () {
              _ttsService.speak(l10n.testSpeech);
            },
            child: Text(l10n.testSpeech),
          ),
        ),
      ],
    );
  }
}
