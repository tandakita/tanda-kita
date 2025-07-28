import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'package:tandakita/features/language_learning/presentation/pages/practice_screen.dart';
import 'package:tandakita/features/language_learning/presentation/pages/transcribe_screen.dart';
import 'package:tandakita/features/language_learning/presentation/viewmodels/home_viewmodel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize the viewmodel after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeViewModel>().initializeApp();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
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
      ),
      body: Consumer<HomeViewModel>(
        builder: (context, homeViewModel, child) {
          return ListView(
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
                            child: Stack(
                              children: [
                                // Camera preview or placeholder - maintaining original sizing
                                homeViewModel.isCameraInitialized && 
                                       homeViewModel.cameraController != null && 
                                       homeViewModel.showCamera
                                    ? ClipRect(
                                        child: OverflowBox(
                                          alignment: Alignment.center,
                                          child: FittedBox(
                                            fit: BoxFit.fitWidth,
                                            child: Container(
                                              width: 350,
                                              height: 460,
                                              child: Column(
                                                children: [
                                                  Expanded(
                                                    child: CameraPreview(homeViewModel.cameraController!),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    : Container(
                                        color: Colors.grey.shade100,
                                        child: Center(
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                homeViewModel.isCameraInitialized 
                                                    ? Icons.person 
                                                    : Icons.camera_alt,
                                                size: 80,
                                                color: homeViewModel.isCameraInitialized 
                                                    ? Colors.blue.shade300 
                                                    : Colors.grey,
                                              ),
                                              const SizedBox(height: 16),
                                              Text(
                                                homeViewModel.isCameraInitialized 
                                                    ? l10n.clickPlayToRecord
                                                    : homeViewModel.statusMessage.isNotEmpty 
                                                        ? homeViewModel.statusMessage
                                                        : homeViewModel.errorMessage,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  color: homeViewModel.isCameraInitialized 
                                                      ? Colors.blue.shade600 
                                                      : homeViewModel.state == HomeState.error
                                                          ? Colors.red
                                                          : Colors.grey,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                // Camera switch button - always visible when camera is initialized
                                if (homeViewModel.isCameraInitialized)
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.7),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: IconButton(
                                        icon: const Icon(
                                          Icons.flip_camera_ios,
                                          color: Colors.white,
                                          size: 24,
                                        ),
                                        onPressed: () => homeViewModel.switchCamera(),
                                        tooltip: homeViewModel.currentCameraIndex == 0 
                                            ? 'Switch to Back Camera' 
                                            : 'Switch to Front Camera',
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Accumulated sentence display
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 100),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: Colors.blue.shade300,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Accumulated Sentence',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.blue.shade700,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (homeViewModel.accumulatedSentence.isNotEmpty)
                                    GestureDetector(
                                      onTap: () => homeViewModel.clearSentence(),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade100,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Clear',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.red.shade700,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                homeViewModel.accumulatedSentence.isNotEmpty
                                    ? homeViewModel.accumulatedSentence
                                    : 'No words detected yet (95%+ confidence required)',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: homeViewModel.accumulatedSentence.isNotEmpty
                                      ? Colors.blue.shade800
                                      : Colors.grey.shade500,
                                  fontStyle: homeViewModel.accumulatedSentence.isEmpty
                                      ? FontStyle.italic
                                      : FontStyle.normal,
                                ),
                              ),
                              if (homeViewModel.pendingWord.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade100,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Pending: "${homeViewModel.pendingWord}" (${(homeViewModel.pendingConfidence * 100).toStringAsFixed(1)}%)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.orange.shade700,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: (homeViewModel.isReady || homeViewModel.showCamera) ? homeViewModel.toggleCamera : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: homeViewModel.showCamera ? Colors.red : Colors.black,
                          minimumSize: const Size(200, 50),
                          disabledBackgroundColor: Colors.grey,
                        ),
                        child: Text(
                          homeViewModel.showCamera ? l10n.stop : l10n.play,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: l10n.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.transcribe),
            label: l10n.transcribe,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.school),
            label: l10n.practice,
          ),
        ],
        selectedItemColor: Colors.blue,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TranscribeScreen()),
            );
          } else if (index == 2) {
            Navigator.push(
              context, 
              MaterialPageRoute(builder: (context) => const PracticeScreen())
            );
          }
        },
      ),
    );
  }
}
