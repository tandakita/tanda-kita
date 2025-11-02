import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tandakita/features/sign_language_translator/data/services/enhanced_tflite_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class EnhancedTFLiteScreen extends StatefulWidget {
  const EnhancedTFLiteScreen({super.key});

  @override
  State<EnhancedTFLiteScreen> createState() => _EnhancedTFLiteScreenState();
}

class _EnhancedTFLiteScreenState extends State<EnhancedTFLiteScreen>
    with TickerProviderStateMixin {
  // Camera related
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  String _errorMessage = '';

  // TFLite service
  final _tfliteService = EnhancedTFLiteService();

  // Detection results
  EnhancedDetectionResult? _currentDetection;
  List<EnhancedDetectionResult> _detectionHistory = [];

  // Performance tracking
  int _frameCount = 0;
  int _lastFpsUpdate = DateTime.now().millisecondsSinceEpoch;
  double _fps = 0.0;

  // UI state
  bool _showConfidenceSettings = false;
  bool _showPerformanceDetails = false;

  // Animation controllers
  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeSystem();
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 0.9,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    ));

    _pulseController.repeat(reverse: true);
  }

  Future<void> _initializeSystem() async {
    try {
      // Initialize TFLite service first
      setState(() {
        _errorMessage = 'Menginisialisasi model AI...';
      });

      await _tfliteService.initialize();

      // Then initialize camera
      setState(() {
        _errorMessage = 'Menginisialisasi kamera...';
      });

      await _initializeCamera();
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal menginisialisasi sistem: $e';
      });
    }
  }

  Future<void> _initializeCamera() async {
    try {
      // Request camera permission
      final cameraPermission = await Permission.camera.request();
      if (cameraPermission != PermissionStatus.granted) {
        setState(() {
          _errorMessage = 'Izin kamera diperlukan untuk deteksi bahasa isyarat';
        });
        return;
      }

      // Get available cameras
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() {
          _errorMessage = 'Tidak ada kamera yang tersedia';
        });
        return;
      }

      // Initialize camera controller
      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );

      await _cameraController!.initialize();

      // Start image stream for real-time processing
      _cameraController!.startImageStream(_processImage);

      setState(() {
        _isCameraInitialized = true;
        _errorMessage = '';
      });

      _fadeController.forward();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('🎯 Sistem siap! Mulai tunjukkan bahasa isyarat'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal menginisialisasi kamera: $e';
      });
    }
  }

  Future<void> _processImage(CameraImage cameraImage) async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      // Process image with enhanced TFLite service
      final result = await _tfliteService.processImage(cameraImage);

      // Update FPS
      _updateFPS();

      // Update state with results
      if (mounted && result != null) {
        setState(() {
          _currentDetection = result;
          _updateDetectionHistory(result);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error pemrosesan: $e';
        });
      }
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  void _updateFPS() {
    _frameCount++;
    final now = DateTime.now().millisecondsSinceEpoch;

    if (now - _lastFpsUpdate >= 1000) {
      _fps = _frameCount * 1000.0 / (now - _lastFpsUpdate);
      _frameCount = 0;
      _lastFpsUpdate = now;
    }
  }

  void _updateDetectionHistory(EnhancedDetectionResult result) {
    if (result.isValid) {
      // Only add if different from last detection or high confidence
      if (_detectionHistory.isEmpty ||
          _detectionHistory.last.label != result.label ||
          result.confidence > 0.8) {
        _detectionHistory.add(result);

        // Keep only last 10 detections
        if (_detectionHistory.length > 10) {
          _detectionHistory.removeAt(0);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          '🤖 Deteksi Bahasa Isyarat',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        actions: [
          // Performance indicator
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            margin: EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: _fps > 20
                  ? Colors.green
                  : _fps > 10
                      ? Colors.orange
                      : Colors.red,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${_fps.toStringAsFixed(1)} FPS',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Settings button
          IconButton(
            icon: Icon(Icons.settings, color: Colors.white),
            onPressed: _showSettingsDialog,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_errorMessage.isNotEmpty && !_isCameraInitialized) {
      return _buildErrorWidget();
    }

    if (!_isCameraInitialized) {
      return _buildLoadingWidget();
    }

    return Stack(
      children: [
        // Camera preview
        Positioned.fill(
          child: _buildCameraPreview(),
        ),

        // Detection overlay
        if (_currentDetection != null)
          Positioned.fill(
            child: _buildDetectionOverlay(),
          ),

        // Main results display
        Positioned(
          left: 16,
          right: 16,
          bottom: 200,
          child: _buildMainResultsCard(),
        ),

        // Detection history
        Positioned(
          left: 16,
          right: 16,
          bottom: 100,
          child: _buildDetectionHistory(),
        ),

        // Controls
        Positioned(
          left: 16,
          right: 16,
          bottom: 32,
          child: _buildControls(),
        ),
      ],
    );
  }

  Widget _buildCameraPreview() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: CameraPreview(_cameraController!),
      ),
    );
  }

  Widget _buildDetectionOverlay() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: _currentDetection!.isConfident
                  ? Colors.green.withOpacity(0.8)
                  : Colors.orange.withOpacity(0.6),
              width: 3 * _pulseAnimation.value,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
        );
      },
    );
  }

  Widget _buildMainResultsCard() {
    return Card(
      color: Colors.black.withOpacity(0.8),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _pulseAnimation.value,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: _currentDetection?.isValid == true
                              ? Colors.green
                              : Colors.grey,
                          shape: BoxShape.circle,
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentDetection?.label ?? 'Tidak ada deteksi',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_currentDetection != null) ...[
                        SizedBox(height: 4),
                        Text(
                          'Akurasi: ${(_currentDetection!.confidence * 100).toStringAsFixed(1)}%',
                          style: TextStyle(
                            color: _currentDetection!.isConfident
                                ? Colors.green[300]
                                : Colors.orange[300],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (_currentDetection?.isConfident == true)
                  Icon(
                    Icons.verified,
                    color: Colors.green,
                    size: 24,
                  ),
              ],
            ),
            if (_showPerformanceDetails) ...[
              Divider(color: Colors.white30),
              _buildPerformanceDetails(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceDetails() {
    final metrics = _tfliteService.getPerformanceMetrics();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Detail Performa:',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Inference: ${metrics['averageInferenceTime']?.toStringAsFixed(1) ?? 0}ms',
          style: TextStyle(color: Colors.white70, fontSize: 11),
        ),
        Text(
          'Total deteksi: ${metrics['inferencesCount'] ?? 0}',
          style: TextStyle(color: Colors.white70, fontSize: 11),
        ),
        Text(
          'Threshold: ${((metrics['confidenceThreshold'] ?? 0.5) * 100).toStringAsFixed(0)}%',
          style: TextStyle(color: Colors.white70, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildDetectionHistory() {
    if (_detectionHistory.isEmpty) {
      return SizedBox();
    }

    return Card(
      color: Colors.blue.withOpacity(0.8),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Riwayat Deteksi:',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _detectionHistory.reversed
                  .take(5)
                  .map(
                    (detection) => Chip(
                      label: Text(
                        detection.label,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                      backgroundColor: detection.isConfident
                          ? Colors.green.withOpacity(0.7)
                          : Colors.orange.withOpacity(0.7),
                      side: BorderSide.none,
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildControlButton(
          icon: Icons.flip_camera_ios,
          label: 'Balik',
          onPressed: _flipCamera,
        ),
        _buildControlButton(
          icon: Icons.tune,
          label: 'Threshold',
          onPressed: () => _showThresholdDialog(),
        ),
        _buildControlButton(
          icon: Icons.analytics,
          label: 'Performa',
          onPressed: () => setState(() {
            _showPerformanceDetails = !_showPerformanceDetails;
          }),
        ),
        _buildControlButton(
          icon: Icons.refresh,
          label: 'Reset',
          onPressed: _resetDetection,
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(icon, color: Colors.white),
            onPressed: onPressed,
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.deepPurple),
          ),
          SizedBox(height: 24),
          Text(
            _errorMessage.isNotEmpty
                ? _errorMessage
                : 'Menginisialisasi sistem...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 64,
            ),
            SizedBox(height: 16),
            Text(
              'Terjadi Kesalahan',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              _errorMessage,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: _initializeSystem,
              child: Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  void _flipCamera() async {
    if (_cameraController != null) {
      final cameras = await availableCameras();
      final currentCamera = _cameraController!.description;

      CameraDescription? newCamera;
      if (currentCamera.lensDirection == CameraLensDirection.front) {
        newCamera = cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.back,
          orElse: () => currentCamera,
        );
      } else {
        newCamera = cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.front,
          orElse: () => currentCamera,
        );
      }

      if (newCamera.name != currentCamera.name) {
        await _cameraController!.dispose();
        _cameraController = CameraController(
          newCamera,
          ResolutionPreset.medium,
          enableAudio: false,
          imageFormatGroup: ImageFormatGroup.nv21,
        );

        await _cameraController!.initialize();
        _cameraController!.startImageStream(_processImage);
        setState(() {});
      }
    }
  }

  void _resetDetection() {
    setState(() {
      _detectionHistory.clear();
      _currentDetection = null;
    });
  }

  void _showThresholdDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black87,
        title: Text(
          'Atur Threshold Confidence',
          style: TextStyle(color: Colors.white),
        ),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            double currentThreshold = _tfliteService.confidenceThreshold;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Threshold saat ini: ${(currentThreshold * 100).toStringAsFixed(0)}%',
                  style: TextStyle(color: Colors.white70),
                ),
                SizedBox(height: 16),
                Slider(
                  value: currentThreshold,
                  min: 0.1,
                  max: 0.9,
                  divisions: 8,
                  label: '${(currentThreshold * 100).toStringAsFixed(0)}%',
                  onChanged: (value) {
                    setDialogState(() {
                      currentThreshold = value;
                    });
                    _tfliteService.setConfidenceThreshold(value);
                  },
                ),
                SizedBox(height: 8),
                Text(
                  'Threshold rendah = lebih sensitif\nThreshold tinggi = lebih akurat',
                  style: TextStyle(color: Colors.white60, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black87,
        title: Text(
          'Pengaturan Deteksi',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.speed, color: Colors.white),
              title: Text(
                'Kecepatan Deteksi',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                '${_fps.toStringAsFixed(1)} FPS',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            ListTile(
              leading: Icon(Icons.model_training, color: Colors.white),
              title: Text(
                'Model Loaded',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                '${_tfliteService.labels.length} kelas bahasa isyarat',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            ListTile(
              leading: Icon(Icons.analytics, color: Colors.white),
              title: Text(
                'Total Deteksi',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                '${_tfliteService.getPerformanceMetrics()['inferencesCount']} deteksi',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    _cameraController?.dispose();
    _tfliteService.dispose();
    super.dispose();
  }
}



