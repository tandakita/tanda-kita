import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tandakita/features/language_learning/presentation/pages/gif_maker_tutorial_screen.dart';
import 'package:tandakita/features/language_learning/presentation/viewmodels/add_sign_language_viewmodel.dart';

class AddSignLanguageWordScreen extends StatefulWidget {
  const AddSignLanguageWordScreen({super.key});

  @override
  State<AddSignLanguageWordScreen> createState() => _AddSignLanguageWordScreenState();
}

class _AddSignLanguageWordScreenState extends State<AddSignLanguageWordScreen> {
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Reset viewmodel state when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AddSignLanguageViewModel>().resetState();
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.addSignLanguage,
          style: const TextStyle(color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: Consumer<AddSignLanguageViewModel>(
        builder: (context, viewModel, child) {
          // Listen to state changes for navigation
          if (viewModel.state == AddSignLanguageState.saved) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Sign language word saved successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.pop(context);
            });
          }

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                
                // GIF Upload Area
                GestureDetector(
                  onTap: viewModel.isLoading ? null : () => viewModel.selectGifFile(),
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: viewModel.hasSelectedFile 
                            ? Colors.green.shade300 
                            : Colors.grey.shade300,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: viewModel.hasSelectedFile 
                        ? _buildSelectedGifDisplay(viewModel)
                        : _buildGifPlaceholder(l10n, viewModel),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // How to create GIF link
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const GifMakerTutorialScreen(),
                        ),
                      );
                    },
                    child: Text(
                      l10n.howToCreateGif,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Description Input
                Container(
                  height: 55,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _descriptionController.text.trim().isNotEmpty 
                          ? Colors.green.shade300 
                          : Colors.grey.shade300,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: TextField(
                        controller: _descriptionController,
                        decoration: InputDecoration(
                          hintText: l10n.enterWordDescription,
                          border: InputBorder.none,
                        ),
                        onChanged: (value) {
                          viewModel.updateDescription(value);
                          setState(() {}); // Update border color
                        },
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Error message
                if (viewModel.state == AddSignLanguageState.error)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade300),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red.shade600),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            viewModel.errorMessage,
                            style: TextStyle(color: Colors.red.shade600),
                          ),
                        ),
                      ],
                    ),
                  ),
                
                const Spacer(),
                
                // Save Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: viewModel.isValid && !viewModel.isLoading
                        ? () => viewModel.saveSignLanguageWord()
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: viewModel.isValid 
                          ? const Color(0xFF1A3A59) 
                          : Colors.grey.shade400,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: viewModel.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            l10n.save,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSelectedGifDisplay(AddSignLanguageViewModel viewModel) {
    return Stack(
      children: [
        // GIF Display
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Image.file(
              viewModel.selectedGifFile!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade200,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 40,
                        color: Colors.red.shade400,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Failed to load GIF',
                        style: TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        
        // Remove button
        Positioned(
          top: 8,
          right: 8,
          child: GestureDetector(
            onTap: () => viewModel.removeSelectedFile(),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.8),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(4),
              child: const Icon(
                Icons.close,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
        
        // File name overlay
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.7),
                ],
              ),
            ),
            padding: const EdgeInsets.all(8),
            child: Text(
              viewModel.selectedFileName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGifPlaceholder(AppLocalizations l10n, AddSignLanguageViewModel viewModel) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (viewModel.isLoading)
          Column(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Selecting file...',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          )
        else ...[
          Icon(
            Icons.gif_box,
            size: 60,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 10),
          Text(
            l10n.uploadGif,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => viewModel.selectGifFile(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              l10n.selectGifFile,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ],
    );
  }
}