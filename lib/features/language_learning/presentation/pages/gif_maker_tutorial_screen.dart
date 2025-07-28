import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class GifMakerTutorialScreen extends StatelessWidget {
  const GifMakerTutorialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(l10n.howToCreateGif),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildItem(l10n.gifTutorialStep1, 'assets/add_gif/add_gif1.png'),
              _buildItem(l10n.gifTutorialStep2, 'assets/add_gif/add_gif2.png'),
              _buildItem(l10n.gifTutorialStep3, 'assets/add_gif/add_gif3.png'),
              _buildItem(l10n.gifTutorialStep4, 'assets/add_gif/add_gif4.png'),
              _buildItem(l10n.gifTutorialStep5, 'assets/add_gif/add_gif5.png'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(String title, String imagePath) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Image.asset(imagePath),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
