# Sign Language Detection Flutter App

A real-time sign language detection app built with Flutter that uses TensorFlow Lite to recognize American Sign Language (ASL) letters A-Z through camera input.

## Features

- ✅ Real-time camera-based sign language detection
- ✅ Recognition of ASL letters A-Z
- ✅ Live confidence scoring
- ✅ Modern Material Design UI
- ✅ Cross-platform support (Android, iOS)
- ✅ Pause/resume detection functionality

## Project Structure

```
lib/
├── main.dart                 # Main app with camera and TensorFlow Lite integration
assets/
├── model_unquant.tflite     # Your TensorFlow Lite model
├── labels.txt               # Label file (A-Z letters)
└── README.md                # Asset directory information
```

## Dependencies

- `flutter`: Flutter SDK
- `camera`: Camera functionality
- `tflite_flutter`: TensorFlow Lite integration
- `image`: Image processing utilities

## Getting Started

### Prerequisites

1. Flutter SDK (>=2.19.6)
2. Android Studio / VS Code with Flutter extensions
3. Physical device with camera (recommended for testing)

### Installation

1. **Clone/navigate to the project directory**
   ```bash
   cd tandakita
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## Model Information

### Current Model Details
- **File**: `model_unquant.tflite`
- **Type**: Image classification model
- **Classes**: 26 (A-Z letters)
- **Input**: Camera feed (processed to model requirements)
- **Output**: Confidence scores for each letter

### Label Format
The `labels.txt` file contains:
```
0 A
1 B
2 C
...
25 Z
```

## Image Preprocessing

The app includes basic image preprocessing, but you may need to adjust it based on your model's specific requirements:

### Current Preprocessing (in `_preprocessImage` method):
1. Converts camera image to RGB format
2. Resizes to 224x224 (common size for image classification)
3. Normalizes pixel values to 0-1 range
4. Converts to grayscale

### Potential Adjustments Needed:
Depending on how your model was trained, you might need to modify:

1. **Input Size**: Change `modelInputSize` if your model expects different dimensions
2. **Color Format**: Adjust RGB vs grayscale based on model training
3. **Normalization**: Some models expect values in different ranges (e.g., -1 to 1)
4. **Image Cropping**: Add hand detection/cropping for better accuracy

### Example Modifications:

```dart
// For models expecting different input size
const int modelInputSize = 128; // Change from 224

// For models expecting different normalization
final pixelValue = (cameraImage.planes[0].bytes[i] - 127.5) / 127.5; // -1 to 1 range

// For RGB models (3 channels)
input[inputIndex] = pixelValue;     // R
input[inputIndex + 1] = pixelValue; // G  
input[inputIndex + 2] = pixelValue; // B

// For grayscale models (1 channel)
input[inputIndex] = pixelValue;     // Single channel
```

## Camera Permissions

### Android
Already configured in `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-feature android:name="android.hardware.camera" android:required="true" />
```

### iOS
Already configured in `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>This app needs camera access to detect sign language gestures</string>
```

## Usage Instructions

1. **Launch the app** - The camera will initialize automatically
2. **Position your hand** - Hold your hand clearly in front of the camera
3. **Make ASL gestures** - Form letters A-Z with your hand
4. **View results** - The detected letter and confidence score will appear
5. **Pause/Resume** - Use the floating action button to pause/resume detection

## Performance Tips

1. **Good Lighting**: Ensure adequate lighting for better detection
2. **Clear Background**: Use a plain background behind your hand
3. **Proper Distance**: Keep your hand at an appropriate distance from camera
4. **Steady Gestures**: Hold gestures steady for a moment for better recognition

## Troubleshooting

### Common Issues

**Camera not working:**
- Ensure permissions are granted
- Test on a physical device (camera doesn't work on simulators)
- Restart the app if camera fails to initialize

**Poor detection accuracy:**
- Check if your model preprocessing matches the training data
- Ensure good lighting conditions
- Try adjusting the confidence threshold in code

**App crashes on model loading:**
- Verify the model file is in the assets folder
- Check that the model is compatible with tflite_flutter
- Ensure the labels.txt format matches the expected format

### Model Preprocessing Debugging

If detection isn't working well, you may need to adjust preprocessing:

1. **Check model input shape**:
   ```dart
   print('Input shape: ${_interpreter!.getInputTensor(0).shape}');
   ```

2. **Verify expected input format**:
   - Check if model was trained on RGB or grayscale
   - Verify normalization range used during training
   - Confirm expected input dimensions

3. **Test with static images first** before using camera stream

## Development Notes

### Code Structure
- `main.dart`: Contains the complete app logic
- Camera handling: `_initializeCamera()`, `_processCameraImage()`
- Model operations: `_loadModel()`, `_preprocessImage()`
- UI updates: Real-time prediction display

### Key Methods
- `_processCameraImage()`: Processes each camera frame
- `_preprocessImage()`: Converts camera input to model format
- `_loadModel()`: Loads the TensorFlow Lite model
- `_loadLabels()`: Loads the label mapping

## Future Enhancements

Potential improvements for the app:

1. **Hand Detection**: Add hand detection before sign recognition
2. **Multiple Hands**: Support for two-handed signs
3. **Word Recognition**: Chain letters to form words
4. **Training Data Collection**: Add ability to collect training samples
5. **Model Switching**: Support for multiple models
6. **Gesture History**: Show history of detected gestures

## Model Training

If you want to train your own model:

1. Collect images of ASL letters with various:
   - Hand positions and orientations
   - Lighting conditions
   - Backgrounds
   - People with different hand sizes/skin tones

2. Preprocess consistently with the app's preprocessing
3. Train using TensorFlow/Keras
4. Convert to TensorFlow Lite format
5. Test the preprocessing pipeline matches training

## Resources

- [TensorFlow Lite Documentation](https://www.tensorflow.org/lite)
- [ASL Alphabet Reference](https://www.nidcd.nih.gov/health/american-sign-language)
- [Flutter Camera Plugin](https://pub.dev/packages/camera)
- [tflite_flutter Plugin](https://pub.dev/packages/tflite_flutter)

## License

This project is open source and available under the [MIT License](LICENSE).
