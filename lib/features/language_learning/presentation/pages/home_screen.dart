import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'package:tandakita/features/language_learning/presentation/pages/practice_screen.dart';
import 'package:tandakita/features/language_learning/presentation/pages/transcribe_screen.dart';
import 'package:tandakita/features/language_learning/presentation/viewmodels/home_viewmodel.dart';
import 'package:tandakita/core/widgets/interpretation_result.dart';
import 'package:tandakita/features/profile/presentation/pages/profile_screen.dart';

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
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfilePage(),
                      ),
                    );
                  },
                  child: Icon(
                    Icons.account_circle,
                    size: 30,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Container(
        color: Colors.grey[100],
        child: Consumer<HomeViewModel>(
          builder: (context, homeViewModel, child) {
            return Column(
              children: [
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        children: [
                          // Camera preview
                          if (homeViewModel.isCameraInitialized &&
                              homeViewModel.cameraController != null)
                            SizedBox(
                              width: double.infinity,
                              height: double.infinity,
                              child: CameraPreview(
                                  homeViewModel.cameraController!),
                            )
                          else
                            Container(
                              color: Colors.grey[300],
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.camera_alt,
                                      size: 80,
                                      color: Colors.grey[600],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      homeViewModel.statusMessage.isNotEmpty
                                          ? homeViewModel.statusMessage
                                          : homeViewModel
                                                  .errorMessage.isNotEmpty
                                              ? homeViewModel.errorMessage
                                              : 'Initializing camera...',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: homeViewModel.state ==
                                                HomeState.error
                                            ? Colors.red
                                            : Colors.grey[600],
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          // Camera switch button
                          if (homeViewModel.isCameraInitialized)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.7),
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
                          // Overlay when not interpreting
                          if (!homeViewModel.isInterpreting)
                            Container(
                              color: Colors.black54,
                              child: const Center(
                                child: Text(
                                  'Press start to begin interpretation',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 16),
                                ),
                              ),
                            ),
                        ],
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
                      overallResult: homeViewModel.overallResult,
                      candidateInterpretation:
                          homeViewModel.candidateInterpretation,
                      isProcessing: homeViewModel.isProcessing,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: Consumer<HomeViewModel>(
        builder: (context, homeViewModel, child) {
          return FloatingActionButton.extended(
            onPressed:
                homeViewModel.isReady ? homeViewModel.toggleInterpreting : null,
            icon: Icon(
              homeViewModel.isInterpreting
                  ? Icons.stop_circle
                  : Icons.play_circle_fill,
              size: 28,
            ),
            label: Text(
              homeViewModel.isInterpreting ? 'Stop' : 'Start',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: homeViewModel.isInterpreting
                ? Colors.red[400]
                : Colors.blue[600],
            elevation: 4,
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
                MaterialPageRoute(
                    builder: (context) => const PracticeScreen()));
          }
        },
      ),
    );
  }
}
