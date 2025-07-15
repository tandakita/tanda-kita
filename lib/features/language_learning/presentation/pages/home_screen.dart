import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tandakita/features/language_learning/presentation/pages/camera.dart';
import 'package:tandakita/features/language_learning/presentation/pages/practice_screen.dart';
import 'package:tandakita/features/language_learning/presentation/pages/transcribe_screen.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  CameraController? _cameraController;
  Interpreter? _interpreter;
  List<String> _labels = [];
  List<CameraDescription> cameras = [];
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

      final options = InterpreterOptions()
        ..threads = 4
        ..useNnApiForAndroid = false;
      _interpreter = await Interpreter.fromAsset('assets/model_unquant.tflite', options: options);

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
      _labels = labelData.split('\n').where((line) => line.trim().isNotEmpty).map((line) => line.split(' ').last).toList();

      print('Labels loaded: ${_labels.length} labels');
    } catch (e) {
      print('Error loading labels: $e');
    }
  }

  Future<void> _initializeCamera() async {
    cameras = await availableCameras();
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
        cameras[1],
        ResolutionPreset.high,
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

      // Reshape input to match model's expected format [1, height, width, channels]
      final inputBuffer = [inputImage];

      // Create output tensor
      var output = List.filled(1 * 26, 0.0).reshape([1, 26]);

      // Run inference
      _interpreter!.run(inputBuffer, output);

      // Extract the output values from the output tensor
      var outputValues = output[0];

      // Find the prediction with highest confidence
      double maxConfidence = 0.0;
      int maxIndex = 0;

      for (int i = 0; i < outputValues.length; i++) {
        if (outputValues[i] > maxConfidence) {
          maxConfidence = outputValues[i];
          maxIndex = i;
        }
      }

      // Update UI with prediction
      if (maxConfidence > 0.5 && maxIndex < _labels.length) {
        // Only show if confidence > 50%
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
    // Convert CameraImage to format expected by the model
    final int width = cameraImage.width;
    final int height = cameraImage.height;

    // Assuming the model expects 224x224 input (common for image classification)
    const int modelInputSize = 224;

    // Create input tensor with shape [1, height, width, channels]
    // The model expects a 4D tensor with batch size 1
    var input = Float32List(1 * modelInputSize * modelInputSize * 3);

    // Simple resize and normalize
    final int pixelCount = width * height;

    int inputIndex = 0;
    for (int y = 0; y < modelInputSize; y++) {
      for (int x = 0; x < modelInputSize; x++) {
        // Map the resized coordinates back to original image
        final int origIndex = ((y * width) ~/ modelInputSize) * width + ((x * width) ~/ modelInputSize);

        if (origIndex < pixelCount && inputIndex + 2 < input.length) {
          // YUV to RGB conversion - simplified
          final yValue = cameraImage.planes[0].bytes[origIndex] / 255.0;

          // Set RGB values (grayscale for simplicity, but you can do proper YUV to RGB conversion)
          input[inputIndex] = yValue; // R
          input[inputIndex + 1] = yValue; // G
          input[inputIndex + 2] = yValue; // B
          inputIndex += 3;
        }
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Column(
              children: [
                Icon(
                  Icons.account_circle,
                  size: 30,
                  color: Colors.black,
                ),
              ],
            ),
          ),
        ],
        // leading: MenuBar(children: []),
      ),
      body: ListView(
        shrinkWrap: true,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Container(
                height: 500,
                padding: const EdgeInsets.all(16.0),
                margin: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.0),
                  color: Colors.grey[200],
                ),
                child: Column(
                  children: [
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
                                    child: Container(
                                      width: 240,
                                      height: 460,
                                      child: CameraScreen(onClassificationUpdate: (String value) {
                                        setState(() {
                                          _currentPrediction = value.split(' ')[0];
                                          _confidence = double.parse(value.split(' ')[1]);
                                        });
                                      }),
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
                                      Text(
                                        _status,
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
                    const SizedBox(height: 10),
                    const Text(
                      'Klik Play untuk merekam dan menerjemahkan gerakan',
                      style: TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                height: 225,
                child:
                    // Prediction display
                    Container(
                  width: double.infinity,
                  height: 350,
                  padding: const EdgeInsets.all(24),
                  color: Colors.white,
                  child: Column(
                    children: [
                      // Current prediction
                      Container(
                        height: 155,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: _currentPrediction.isNotEmpty ? Colors.green.shade50 : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: _currentPrediction.isNotEmpty ? Colors.green : Colors.grey.shade300,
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
                                color: _currentPrediction.isNotEmpty ? Colors.green.shade700 : Colors.grey.shade400,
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

                      // // Instructions
                      // Container(
                      //   padding: const EdgeInsets.all(16),
                      //   decoration: BoxDecoration(
                      //     color: Colors.blue.shade50,
                      //     borderRadius: BorderRadius.circular(10),
                      //   ),
                      //   child: Column(
                      //     children: [
                      //       Icon(
                      //         Icons.info_outline,
                      //         color: Colors.blue.shade700,
                      //         size: 24,
                      //       ),
                      //       const SizedBox(height: 8),
                      //       Text(
                      //         'Position your hand clearly in front of the camera to detect sign language letters A-Z',
                      //         style: TextStyle(
                      //           fontSize: 14,
                      //           color: Colors.blue.shade700,
                      //           fontWeight: FontWeight.w500,
                      //         ),
                      //         textAlign: TextAlign.center,
                      //       ),
                      //     ],
                      //   ),
                      // ),
                    ],
                  ),
                ),
                // const Icon(Icons.volume_off, size: 40, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _toggleCamera();
                    },
                    child: const Text('Play'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      minimumSize: const Size(200, 50),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.transcribe),
            label: 'Transcribe',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school),
            label: 'Practice',
          ),
        ],
        selectedItemColor: Colors.blue,
        onTap: (index) {
          if (index == 1) {
            // Index 1 corresponds to the Transcribe item
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TranscribeScreen()),
            );

            // Navigator.push(
            //   context,
            //   MaterialPageRoute(builder: (context) => const CameraScreen()),
            // );
          } else if (index == 2) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => PracticeScreen()));
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _interpreter?.close();
    super.dispose();
  }
}
