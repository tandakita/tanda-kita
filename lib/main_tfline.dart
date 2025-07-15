import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

List<CameraDescription> cameras = [];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    cameras = await availableCameras();
  } catch (e) {
    print('Error getting cameras: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sign Language Detection',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
      ),
      home: const SignLanguageDetectionApp(),
    );
  }
}

class SignLanguageDetectionApp extends StatefulWidget {
  const SignLanguageDetectionApp({super.key});

  @override
  State<SignLanguageDetectionApp> createState() => _SignLanguageDetectionAppState();
}

class _SignLanguageDetectionAppState extends State<SignLanguageDetectionApp> {
  CameraController? _cameraController;
  Interpreter? _interpreter;
  List<String> _labels = [];
  String _currentPrediction = '';
  double _confidence = 0.0;
  bool _isModelLoaded = false;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  String _status = 'Initializing...';

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await _loadModel();
    await _loadLabels();
    await _initializeCamera();
  }

  Future<void> _loadModel() async {
    try {
      setState(() {
        _status = 'Loading model...';
      });

      _interpreter = await Interpreter.fromAsset('model_unquant.tflite');
      
      setState(() {
        _isModelLoaded = true;
        _status = 'Model loaded successfully';
      });
      
      print('Model loaded successfully');
    } catch (e) {
      setState(() {
        _status = 'Error loading model: $e';
      });
      print('Error loading model: $e');
    }
  }

  Future<void> _loadLabels() async {
    try {
      final labelData = await rootBundle.loadString('assets/labels.txt');
      _labels = labelData.split('\n')
          .where((line) => line.trim().isNotEmpty)
          .map((line) => line.split(' ').last)
          .toList();
      
      print('Labels loaded: ${_labels.length} labels');
    } catch (e) {
      print('Error loading labels: $e');
    }
  }

  Future<void> _initializeCamera() async {
    if (cameras.isEmpty) {
      setState(() {
        _status = 'No cameras available';
      });
      return;
    }

    try {
      setState(() {
        _status = 'Initializing camera...';
      });

      _cameraController = CameraController(
        cameras[0],
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      
      setState(() {
        _isCameraInitialized = true;
        _status = 'Ready for detection';
      });

      // Start image stream for real-time processing
      _cameraController!.startImageStream(_processCameraImage);
      
    } catch (e) {
      setState(() {
        _status = 'Error initializing camera: $e';
      });
      print('Error initializing camera: $e');
    }
  }

  void _processCameraImage(CameraImage cameraImage) async {
    if (!_isModelLoaded || _isProcessing || _interpreter == null) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      // Convert CameraImage to the format expected by the model
      var inputImage = _preprocessImage(cameraImage);
      
      // Run inference
      var output = Float32List(26); // 26 letters A-Z
      _interpreter!.run(inputImage, output);
      
      // Find the prediction with highest confidence
      double maxConfidence = 0.0;
      int maxIndex = 0;
      
      for (int i = 0; i < output.length; i++) {
        if (output[i] > maxConfidence) {
          maxConfidence = output[i];
          maxIndex = i;
        }
      }
      
      // Update UI with prediction
      if (maxConfidence > 0.5 && maxIndex < _labels.length) { // Only show if confidence > 50%
        setState(() {
          _currentPrediction = _labels[maxIndex];
          _confidence = maxConfidence;
        });
      } else {
        setState(() {
          _currentPrediction = '';
          _confidence = 0.0;
        });
      }
      
    } catch (e) {
      print('Error processing image: $e');
    }

    setState(() {
      _isProcessing = false;
    });
  }

  Float32List _preprocessImage(CameraImage cameraImage) {
    // Convert CameraImage to RGB
    final int width = cameraImage.width;
    final int height = cameraImage.height;
    
    // Create a simple grayscale conversion for the model
    // Note: This is a simplified preprocessing - you may need to adjust based on your model's requirements
    
    // Assuming the model expects 224x224 input (common for image classification)
    const int modelInputSize = 224;
    var input = Float32List(modelInputSize * modelInputSize * 3); // RGB
    
    // Simple resize and normalize (you might need more sophisticated preprocessing)
    final int resizeStep = (width * height) ~/ (modelInputSize * modelInputSize);
    
    int inputIndex = 0;
    for (int i = 0; i < cameraImage.planes[0].bytes.length; i += resizeStep) {
      if (inputIndex >= input.length) break;
      
      final pixelValue = cameraImage.planes[0].bytes[i] / 255.0; // Normalize to 0-1
      
      // Set RGB values (grayscale)
      if (inputIndex + 2 < input.length) {
        input[inputIndex] = pixelValue;     // R
        input[inputIndex + 1] = pixelValue; // G
        input[inputIndex + 2] = pixelValue; // B
        inputIndex += 3;
      }
    }
    
    return input;
  }

  void _toggleCamera() {
    if (_cameraController != null) {
      if (_cameraController!.value.isStreamingImages) {
        _cameraController!.stopImageStream();
      } else {
        _cameraController!.startImageStream(_processCameraImage);
      }
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _interpreter?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'Sign Language Detection',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue.shade800,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Status bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Text(
              _status,
              style: TextStyle(
                fontSize: 14,
                color: Colors.blue.shade800,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          
          // Camera preview
          Expanded(
            flex: 3,
            child: SizedBox(
              width: double.infinity,
              child: _isCameraInitialized && _cameraController != null
                  ? ClipRect(
                      child: OverflowBox(
                        alignment: Alignment.center,
                        child: FittedBox(
                          fit: BoxFit.fitWidth,
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width,
                            height: MediaQuery.of(context).size.width / _cameraController!.value.aspectRatio,
                            child: CameraPreview(_cameraController!),
                          ),
                        ),
                      ),
                    )
                  : Container(
                      color: Colors.grey.shade300,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.camera_alt,
                              size: 80,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Camera not available',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
          
          // Prediction display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            color: Colors.white,
            child: Column(
              children: [
                // Current prediction
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _currentPrediction.isNotEmpty 
                        ? Colors.green.shade50 
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: _currentPrediction.isNotEmpty 
                          ? Colors.green 
                          : Colors.grey.shade300,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Detected Sign',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _currentPrediction.isNotEmpty ? _currentPrediction : '--',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: _currentPrediction.isNotEmpty 
                              ? Colors.green.shade700 
                              : Colors.grey.shade400,
                        ),
                      ),
                      if (_currentPrediction.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Confidence: ${(_confidence * 100).toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Instructions
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.blue.shade700,
                        size: 24,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Position your hand clearly in front of the camera to detect sign language letters A-Z',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      
      // Control buttons
      floatingActionButton: _isCameraInitialized
          ? FloatingActionButton(
              onPressed: _toggleCamera,
              backgroundColor: Colors.blue.shade700,
              child: Icon(
                _cameraController?.value.isStreamingImages == true
                    ? Icons.pause
                    : Icons.play_arrow,
                color: Colors.white,
              ),
            )
          : null,
    );
  }
}
