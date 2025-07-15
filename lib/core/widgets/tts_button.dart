import 'package:flutter/material.dart';
import '../services/tts_service.dart';

class TtsButton extends StatefulWidget {
  final String text;
  final IconData? icon;
  final String? tooltip;
  final Color? color;
  final double? iconSize;
  final bool enabled;

  const TtsButton({
    Key? key,
    required this.text,
    this.icon = Icons.volume_up,
    this.tooltip = 'Play speech',
    this.color,
    this.iconSize = 24.0,
    this.enabled = true,
  }) : super(key: key);

  @override
  State<TtsButton> createState() => _TtsButtonState();
}

class _TtsButtonState extends State<TtsButton> {
  final TtsService _ttsService = TtsService();
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _initializeTts();
  }

  Future<void> _initializeTts() async {
    await _ttsService.initialize();
  }

  void _toggleSpeech() async {
    if (_isPlaying) {
      await _ttsService.stop();
      setState(() {
        _isPlaying = false;
      });
    } else {
      setState(() {
        _isPlaying = true;
      });
      await _ttsService.speak(widget.text);
      setState(() {
        _isPlaying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        _isPlaying ? Icons.stop : widget.icon,
        color: widget.color ?? Theme.of(context).primaryColor,
        size: widget.iconSize,
      ),
      onPressed: widget.enabled && widget.text.isNotEmpty ? _toggleSpeech : null,
      tooltip: _isPlaying ? 'Stop speech' : widget.tooltip,
    );
  }

  @override
  void dispose() {
    _ttsService.stop();
    super.dispose();
  }
} 