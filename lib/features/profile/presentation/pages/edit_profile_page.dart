import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:tandakita/features/profile/presentation/viewmodel/profile_viewmodel.dart';
import 'package:tandakita/l10n/app_localizations.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  File? _image;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    _nameController.text = user?.displayName ?? '';
  }

  /// BottomSheet untuk pilih kamera/galeri
  Future<void> _pickImage(ProfileViewModel viewModel) async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Ambil dari Kamera'),
                onTap: () async {
                  Navigator.pop(sheetContext);

                  final img = await viewModel.pickImage(fromCamera: true);

                  if (img != null && mounted) {
                    setState(() => _image = img);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Pilih dari Galeri'),
                onTap: () async {
                  Navigator.pop(sheetContext);

                  final img = await viewModel.pickImage(fromCamera: false);

                  if (img != null && mounted) {
                    setState(() => _image = img);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// Simpan profil & kembali ke halaman sebelumnya
  Future<void> _saveProfile(ProfileViewModel viewModel) async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama tidak boleh kosong')),
      );
      return;
    }

    final updatedUser = await viewModel.updateProfile(
      name: _nameController.text.trim(),
      image: _image,
    );

    if (updatedUser != null && mounted) {
      Navigator.pop(context, updatedUser);
    } else if (viewModel.errorMessage != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(viewModel.errorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ChangeNotifierProvider(
      create: (_) => ProfileViewModel(),
      builder: (context, _) {
        final viewModel = context.watch<ProfileViewModel>();
        final user = viewModel.user;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(title: const Text('Edit Profil')),
          body: Stack(
            children: [
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  20 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => _pickImage(viewModel),
                      child: Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            height: MediaQuery.of(context).size.width * 0.8,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: Colors.grey[300],
                              image: DecorationImage(
                                fit: BoxFit.cover,
                                image: _image != null
                                    ? FileImage(_image!)
                                    : (user?.photoURL != null
                                        ? NetworkImage(user!.photoURL!)
                                        : const AssetImage(
                                                'assets/images/interpreter.png')
                                            as ImageProvider),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 8,
                            right: 8,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                              padding: const EdgeInsets.all(8),
                              child: const Icon(Icons.camera_alt,
                                  color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton.icon(
                      onPressed: viewModel.isLoading
                          ? null
                          : () => _saveProfile(viewModel),
                      icon: const Icon(Icons.save),
                      label: Text(l10n.save),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A2E47),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                  ],
                ),
              ),
              if (viewModel.isLoading)
                Container(
                  color: Colors.black45,
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
