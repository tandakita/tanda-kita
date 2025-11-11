import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

enum AddSignLanguageState {
  initial,
  loadingFilePicker,
  fileSelected,
  saving,
  saved,
  error,
}

class AddSignLanguageViewModel extends ChangeNotifier {
  AddSignLanguageState _state = AddSignLanguageState.initial;
  String _subtitle = '';
  final String _title = '';
  File? _selectedGifFile;
  String _selectedFileName = '';
  String _errorMessage = '';

  // Firestore collection name
  final String _collectionName = 'sign_language_words';

  // Getters
  AddSignLanguageState get state => _state;
  String get subtitle => _subtitle;
  String get title => _title;
  File? get selectedGifFile => _selectedGifFile;
  String get selectedFileName => _selectedFileName;
  String get errorMessage => _errorMessage;

  bool get isLoading =>
      _state == AddSignLanguageState.loadingFilePicker ||
      _state == AddSignLanguageState.saving;

  bool get hasSelectedFile => _selectedGifFile != null;

  bool get isValid => _subtitle.trim().isNotEmpty && _selectedGifFile != null;

  // ===== PRIVATE METHODS =====
  void _setState(AddSignLanguageState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _setState(AddSignLanguageState.error);
  }

  // ===== DESCRIPTION =====
  void updateDescription(String description) {
    _subtitle = description;
    notifyListeners();
  }

  // ===== FILE PICKER =====
  Future<void> selectGifFile() async {
    _setState(AddSignLanguageState.loadingFilePicker);

    try {
      final ImagePicker picker = ImagePicker();
      final XFile? selectedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
      );

      if (selectedFile != null) {
        if (selectedFile.name.toLowerCase().endsWith('.gif')) {
          _selectedGifFile = File(selectedFile.path);
          _selectedFileName = selectedFile.name;
          _setState(AddSignLanguageState.fileSelected);

          if (kDebugMode) {
            print('✅ Selected GIF file: $_selectedFileName');
          }
        } else {
          _setError('Please select a GIF file only');
        }
      } else {
        _setState(AddSignLanguageState.initial);
      }
    } catch (e) {
      _setError('Failed to select file: $e');
      if (kDebugMode) print('❌ Error selecting file: $e');
    }
  }

  // ===== REMOVE FILE =====
  void removeSelectedFile() {
    _selectedGifFile = null;
    _selectedFileName = '';
    _setState(AddSignLanguageState.initial);
  }

  // ===== SAVE TO FIREBASE =====
  Future<void> saveSignLanguageWord() async {
    if (!isValid) {
      _setError('Description or GIF file missing.');
      return;
    }

    _setState(AddSignLanguageState.saving);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _setError('User not logged in.');
        return;
      }

      // Upload GIF to Firebase Storage
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.gif';
      final storageRef =
          FirebaseStorage.instance.ref().child('sign_language_gifs/$fileName');

      final uploadTask = storageRef.putFile(_selectedGifFile!);
      final snapshot = await uploadTask.whenComplete(() {});
      final gifUrl = await snapshot.ref.getDownloadURL();

      // Save metadata to Firestore
      await FirebaseFirestore.instance.collection(_collectionName).add({
        'title': _title.trim(),
        'subtitle': _subtitle.trim(),
        'gifUrl': gifUrl,
        'createdBy': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _setState(AddSignLanguageState.saved);

      if (kDebugMode) {
        print('✅ Sign language saved: $_subtitle');
        print('🌐 GIF URL: $gifUrl');
      }
    } catch (e) {
      _setError('Failed to save sign language word: $e');
      if (kDebugMode) print('❌ Error saving: $e');
    }
  }

  // ===== RESET =====
  void resetState() {
    _state = AddSignLanguageState.initial;
    _subtitle = '';
    _selectedGifFile = null;
    _selectedFileName = '';
    _errorMessage = '';
    notifyListeners();
  }
}
