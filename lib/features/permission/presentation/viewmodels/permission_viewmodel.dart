import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

enum PermissionState {
  initial,
  loading,
  success,
  denied,
  error,
}

class PermissionViewModel extends ChangeNotifier {
  PermissionState _state = PermissionState.initial;
  String _errorMessage = '';
  bool _cameraGranted = false;
  bool _microphoneGranted = false;
  final List<String> _deniedPermissions = [];

  // Getters
  PermissionState get state => _state;
  String get errorMessage => _errorMessage;
  bool get cameraGranted => _cameraGranted;
  bool get microphoneGranted => _microphoneGranted;
  List<String> get deniedPermissions => _deniedPermissions;
  bool get isLoading => _state == PermissionState.loading;
  bool get allPermissionsGranted => _cameraGranted && _microphoneGranted;

  // Private setter for state
  void _setState(PermissionState newState) {
    _state = newState;
    notifyListeners();
  }

  Future<void> requestPermissions() async {
    _setState(PermissionState.loading);

    try {
      // Request camera and microphone permissions
      Map<Permission, PermissionStatus> permissions = await [
        Permission.camera,
        Permission.microphone,
      ].request();

      // Check permission results
      _cameraGranted =
          permissions[Permission.camera] == PermissionStatus.granted;
      _microphoneGranted =
          permissions[Permission.microphone] == PermissionStatus.granted;

      // Update denied permissions list
      _deniedPermissions.clear();
      if (!_cameraGranted) _deniedPermissions.add('camera');
      if (!_microphoneGranted) _deniedPermissions.add('microphone');

      if (_cameraGranted && _microphoneGranted) {
        _setState(PermissionState.success);
      } else {
        _setState(PermissionState.denied);
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat meminta izin: ${e.toString()}';
      _setState(PermissionState.error);
    }
  }

  Future<void> checkCurrentPermissions() async {
    try {
      final cameraStatus = await Permission.camera.status;
      final microphoneStatus = await Permission.microphone.status;

      _cameraGranted = cameraStatus == PermissionStatus.granted;
      _microphoneGranted = microphoneStatus == PermissionStatus.granted;

      if (_cameraGranted && _microphoneGranted) {
        _setState(PermissionState.success);
      } else {
        _setState(PermissionState.initial);
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat memeriksa izin: ${e.toString()}';
      _setState(PermissionState.error);
    }
  }

  void resetState() {
    _state = PermissionState.initial;
    _errorMessage = '';
    _cameraGranted = false;
    _microphoneGranted = false;
    _deniedPermissions.clear();
    notifyListeners();
  }

  Future<void> openSettings() async {
    await openAppSettings();
  }
}
