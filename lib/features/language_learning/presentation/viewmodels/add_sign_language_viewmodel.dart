import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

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

  // Getters
  AddSignLanguageState get state => _state;
  String get description => _description;
  File? get selectedGifFile => _selectedGifFile;
  String get selectedFileName => _selectedFileName;
  String get errorMessage => _errorMessage;
  bool get isLoading => _state == AddSignLanguageState.loadingFilePicker || 
                       _state == AddSignLanguageState.saving;
  bool get hasSelectedFile => _selectedGifFile != null;
  bool get isValid => _description.trim().isNotEmpty && _selectedGifFile != null;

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

  // Select GIF file from gallery/file manager
  Future<void> selectGifFile() async {
    _setState(AddSignLanguageState.loadingFilePicker);
    
    try {
      final ImagePicker picker = ImagePicker();
      
      // Show dialog to choose source
      final XFile? selectedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
      );

      if (selectedFile != null) {
        // Check if the file is a GIF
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
        // User cancelled the picker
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

  // Save sign language word
  Future<void> saveSignLanguageWord() async {
    if (!isValid) return;
    
    _setState(AddSignLanguageState.saving);
    
    try {
      // TODO: Implement actual save logic here
      // This could involve:
      // 1. Copying the GIF file to app's asset directory
      // 2. Saving the word data to local storage/database
      // 3. Updating the practice screen data
      
      await Future.delayed(const Duration(seconds: 2)); // Simulate save operation
      
      _setState(AddSignLanguageState.saved);
      
      if (kDebugMode) {
        print('Sign language word saved: $_description');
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