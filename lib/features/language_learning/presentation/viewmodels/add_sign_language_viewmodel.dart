import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
  String _description = '';
  File? _selectedGifFile;
  String _selectedFileName = '';
  String _errorMessage = '';

  // Firestore collection name
  final String _collectionName = 'sign_language_words';

  // Getters
  AddSignLanguageState get state => _state;
  String get description => _description;
  File? get selectedGifFile => _selectedGifFile;
  String get selectedFileName => _selectedFileName;
  String get errorMessage => _errorMessage;
  bool get isLoading =>
      _state == AddSignLanguageState.loadingFilePicker ||
      _state == AddSignLanguageState.saving;
  bool get hasSelectedFile => _selectedGifFile != null;
  bool get isValid =>
      _description.trim().isNotEmpty && _selectedGifFile != null;

  // Private methods
  void _setState(AddSignLanguageState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _setState(AddSignLanguageState.error);
  }

  // Update description
  void updateDescription(String description) {
    _description = description;
    notifyListeners();
  }

  // Select GIF file from gallery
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
            print('Selected GIF file: $_selectedFileName');
          }
        } else {
          _setError('Please select a GIF file only');
        }
      } else {
        _setState(AddSignLanguageState.initial);
      }
    } catch (e) {
      _setError('Failed to select file: $e');
      if (kDebugMode) {
        print('Error selecting file: $e');
      }
    }
  }

  // Remove selected file
  void removeSelectedFile() {
    _selectedGifFile = null;
    _selectedFileName = '';
    _setState(AddSignLanguageState.initial);
  }

  // Save GIF to Firebase Storage and metadata to Firestore
  Future<void> saveSignLanguageWord() async {
    if (!isValid) return;

    _setState(AddSignLanguageState.saving);

    try {
      // Upload GIF to Firebase Storage
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('sign_language_gifs')
          .child('${DateTime.now().millisecondsSinceEpoch}.gif');

      final uploadTask = storageRef.putFile(_selectedGifFile!);

      final snapshot = await uploadTask.whenComplete(() {});
      final gifUrl = await snapshot.ref.getDownloadURL();

      // Save metadata to Firestore
      await FirebaseFirestore.instance.collection(_collectionName).add({
        'description': _description.trim(),
        'gifUrl': gifUrl,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _setState(AddSignLanguageState.saved);

      if (kDebugMode) {
        print('Sign language word saved: $_description with URL: $gifUrl');
      }
    } catch (e) {
      _setError('Failed to save sign language word: $e');
      if (kDebugMode) {
        print('Error saving: $e');
      }
    }
  }

  // Reset state
  void resetState() {
    _state = AddSignLanguageState.initial;
    _description = '';
    _selectedGifFile = null;
    _selectedFileName = '';
    _errorMessage = '';
    notifyListeners();
  }
}
