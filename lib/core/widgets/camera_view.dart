import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

class CameraView extends StatefulWidget {
  final Function(XFile) onImageCaptured;
  final bool isProcessing;
  final bool isInterpreting;

  const CameraView({
    super.key,
    required this.onImageCaptured,
    required this.isProcessing,
    required this.isInterpreting,
  });

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  CameraController? _controller;
  bool _isCameraInitialized = false;
  Timer? _captureTimer;
  static const Duration _captureInterval = Duration(seconds: 5);

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  @override
  void didUpdateWidget(CameraView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isInterpreting != oldWidget.isInterpreting) {
      if (widget.isInterpreting) {
        _startCapturing();
      } else {
        _stopCapturing();
      }
    }
  }

  void _startCapturing() {
    if (_controller == null || !_controller!.value.isInitialized) {
      debugPrint('Camera controller not initialized');
      return;
    }

    if (_captureTimer != null && _captureTimer!.isActive) {
      debugPrint('Capture timer already running');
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
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (widget.isProcessing) return;

    try {
      final xFile = await _controller!.takePicture();
      widget.onImageCaptured(xFile);
    } catch (e) {
      debugPrint('Error capturing image: $e');
    }
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      debugPrint('No cameras available');
      return;
    }

    _controller = CameraController(
      cameras[1],
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
        if (widget.isInterpreting) {
          _startCapturing();
        }
      }
    } catch (e) {
      debugPrint('Camera initialization error: $e');
    }
  }

  @override
  void dispose() {
    _stopCapturing();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CameraPreview(_controller!),
        ),
        if (!widget.isInterpreting)
          Container(
            color: Colors.black54,
            child: const Center(
              child: Text(
                'Press start to begin interpretation',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
      ],
    );
  }
}
