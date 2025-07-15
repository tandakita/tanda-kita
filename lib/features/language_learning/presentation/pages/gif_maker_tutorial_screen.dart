import 'package:flutter/material.dart';

class GifMakerTutorialScreen extends StatelessWidget {
  const GifMakerTutorialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Cara Membuat Gif'),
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
              _buildItem('1. Download Gif Maker di Playstore', 'assets/add_gif/add_gif1.png'),
              _buildItem('2. Buka Aplikasi Gif Maker', 'assets/add_gif/add_gif2.png'),
              _buildItem('3. Tambahkan File video yang ingin dibuat Gif', 'assets/add_gif/add_gif3.png'),
              _buildItem('4. Silahkan edit durasi video Gifnya', 'assets/add_gif/add_gif4.png'),
              _buildItem('5. Simpan video Gif', 'assets/add_gif/add_gif5.png'),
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
