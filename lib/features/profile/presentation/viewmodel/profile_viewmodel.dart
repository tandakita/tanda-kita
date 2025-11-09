import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;

class ProfileViewModel extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  User? get user => _auth.currentUser;
  String? errorMessage;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Pilih gambar dari galeri atau kamera
  Future<File?> pickImage({required bool fromCamera}) async {
    try {
      final picked = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 80,
      );
      if (picked != null) return File(picked.path);
    } catch (e) {
      errorMessage = 'Gagal memilih gambar: $e';
      notifyListeners();
    }
    return null;
  }

  /// Update nama dan foto profil user
  Future<User?> updateProfile({required String name, File? image}) async {
    final user = _auth.currentUser;
    if (user == null) return null;

    _setLoading(true);
    try {
      String? photoUrl = user.photoURL;

      // Upload gambar ke Firebase Storage
      if (image != null) {
        final fileName = path.basename(image.path);
        final ref =
            _storage.ref().child('profile_photos/${user.uid}/$fileName');
        await ref.putFile(image);
        photoUrl = await ref.getDownloadURL();
      }

      // Update displayName & photoURL di Firebase Auth
      await user.updateDisplayName(name);
      if (photoUrl != null) await user.updatePhotoURL(photoUrl);

      // Reload user agar currentUser terupdate
      await user.reload();

      return _auth.currentUser;
    } catch (e) {
      errorMessage = 'Gagal memperbarui profil: $e';
      notifyListeners();
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Logout user
  Future<void> logout() async {
    _setLoading(true);
    try {
      await _auth.signOut();
      await _googleSignIn.signOut();
    } catch (e) {
      errorMessage = 'Gagal logout: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
}
