import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:tandakita/core/services/gemini_service.dart';
import 'package:tandakita/core/widgets/camera_view.dart';
import 'package:tandakita/core/widgets/interpretation_result.dart';

class SignLanguageInterpreterScreen extends StatefulWidget {
  const SignLanguageInterpreterScreen({super.key});

  @override
  State<SignLanguageInterpreterScreen> createState() =>
      _SignLanguageInterpreterScreenState();
}

class _SignLanguageInterpreterScreenState
    extends State<SignLanguageInterpreterScreen> {
  final GeminiService _geminiService = GeminiService();
  final List<String> _interpretationHistory = [];
  String _candidateInterpretation = '';
  String _overallResult = '';
  bool _isProcessing = false;
  bool _isInterpreting = false;

  Future<void> processImage(XFile image) async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final result = await _geminiService.interpretSignLanguage(image);

      if (!mounted) return; // pastikan widget masih aktif

      setState(() {
        if (result.isNotEmpty) {
          _interpretationHistory.add(result);
          _overallResult = _interpretationHistory.join(' ');
          _candidateInterpretation = result;
        }
      });
    } catch (e) {
      debugPrint('Error processing image: $e');

      if (!mounted) return; // pastikan widget masih aktif

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error processing image')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<void> _generateSummary() async {
    if (_interpretationHistory.isEmpty) return;

    try {
      final summary =
          await _geminiService.generateSummary(_interpretationHistory);
      debugPrint('Summary generated: $summary');
    } catch (e) {
      debugPrint('Error generating summary: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error generating summary')),
      );
    }
  }

  void _toggleInterpreting() {
    setState(() {
      _isInterpreting = !_isInterpreting;
      if (_isInterpreting) {
        _interpretationHistory.clear();
        _overallResult = '';
        _candidateInterpretation = '';
      } else if (_interpretationHistory.isNotEmpty) {
        _generateSummary();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sign Language Interpreter',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 2,
      ),
      body: Container(
        color: Colors.grey[100],
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: CameraView(
                    onImageCaptured: processImage,
                    isProcessing: _isProcessing,
                    isInterpreting: _isInterpreting,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.1),
                      spreadRadius: 1,
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: InterpretationResult(
                  overallResult: _overallResult,
                  candidateInterpretation: _candidateInterpretation,
                  isProcessing: _isProcessing,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _toggleInterpreting,
        icon: Icon(
          _isInterpreting ? Icons.stop_circle : Icons.play_circle_fill,
          size: 28,
        ),
        label: Text(
          _isInterpreting ? 'Stop' : 'Start',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: _isInterpreting ? Colors.red[400] : Colors.blue[600],
        elevation: 4,
      ),
    );
  }
}
