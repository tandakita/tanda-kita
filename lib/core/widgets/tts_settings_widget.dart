import 'package:flutter/material.dart';
import '../services/tts_service.dart';

class TtsSettingsWidget extends StatefulWidget {
  const TtsSettingsWidget({Key? key}) : super(key: key);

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
            const Text('Language: '),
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
            const Text('Speech Rate: '),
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
            const Text('Volume: '),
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
            const Text('Pitch: '),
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

        // Test Button
        ElevatedButton(
          onPressed: () {
            _ttsService.speak("Ini adalah tes suara untuk aplikasi tanda kita");
          },
          child: const Text('Test Speech'),
        ),
      ],
    );
  }
} 