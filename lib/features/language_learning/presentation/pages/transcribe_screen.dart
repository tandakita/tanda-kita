import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:tandakita/features/language_learning/presentation/viewmodels/transcribe_viewmodel.dart';

class TranscribeScreen extends StatefulWidget {
  const TranscribeScreen({super.key});

  @override
  State<TranscribeScreen> createState() => _TranscribeScreenState();
}

class _TranscribeScreenState extends State<TranscribeScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize the viewmodel after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TranscribeViewModel>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
        title: Text(
          l10n.transcribe,
          style: const TextStyle(color: Colors.black),
        ),
        leading: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
      body: Consumer<TranscribeViewModel>(
        builder: (context, viewModel, child) {
          // Show loading indicator during initialization
          if (viewModel.isInitializing) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Show error state
          if (viewModel.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    viewModel.errorMessage,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.red[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => viewModel.initialize(),
                    child: Text(l10n.tryAgain),
                  ),
                ],
              ),
            );
          }

          return Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Language indicator
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green[100],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green[300]!),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🇮🇩', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Text(
                      'Bahasa Indonesia',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.green[700],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (viewModel.isListening)
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.red[50],
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.red[200]!),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Listening continuously...',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.red[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Expanded(
                          child: Center(
                            child: viewModel.transcribedText.isEmpty
                                ? Text(
                                    viewModel.isListening
                                        ? 'Speak now in Indonesian...'
                                        : l10n.clickRecordToStart,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey[700],
                                    ),
                                    textAlign: TextAlign.center,
                                  )
                                : SingleChildScrollView(
                                    child: Text(
                                      viewModel.transcribedText,
                                      style: const TextStyle(fontSize: 18),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButtonWidget(
                      iconData: Icons.delete,
                      label: l10n.delete,
                      isEnabled: viewModel.hasText,
                      onTap: () => viewModel.stopAndClearText(),
                    ),
                    IconButtonWidget(
                      iconData:
                          viewModel.isSpeaking ? Icons.stop : Icons.volume_up,
                      label: viewModel.isSpeaking ? l10n.stop : l10n.playAudio,
                      isEnabled: viewModel.canSpeak,
                      onTap: () => viewModel.toggleSpeaking(),
                    ),
                    IconButtonWidget(
                      iconData: viewModel.isListening ? Icons.stop : Icons.mic,
                      label: viewModel.isListening ? l10n.stop : l10n.record,
                      isEnabled: viewModel.canRecord,
                      isPrimary: true,
                      onTap: () => viewModel.toggleRecording(),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class IconButtonWidget extends StatelessWidget {
  final IconData iconData;
  final String label;
  final VoidCallback onTap;
  final bool isEnabled;
  final bool isPrimary;

  const IconButtonWidget({
    super.key,
    required this.iconData,
    required this.label,
    required this.onTap,
    this.isEnabled = true,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: isPrimary
                  ? (isEnabled ? Colors.red : Colors.grey[400])
                  : (isEnabled ? Colors.blue : Colors.grey[400]),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Icon(
              iconData,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isEnabled ? Colors.black : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
