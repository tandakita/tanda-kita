# Assets Directory

This directory is where you should place your TensorFlow Lite model files.

## Adding Your Model

1. Copy your `.tflite` model file to this directory
2. Update the model filename in `lib/main.dart` if needed
3. Uncomment the model loading code in the app

## Example Models

You can download example models from:
- [TensorFlow Hub](https://tfhub.dev/s?deployment-format=lite)
- [TensorFlow Lite Model Gallery](https://www.tensorflow.org/lite/examples)

## File Structure

```
assets/
├── README.md                 # This file
├── your_model.tflite        # Your TensorFlow Lite model
├── labels.txt               # Labels file (if needed)
└── other_assets/            # Any other model assets
```

## Common Model Files

- `*.tflite` - TensorFlow Lite model files
- `*.txt` - Label files or other text resources
- `*.json` - Configuration files
- `*.bin` - Binary data files (if needed) 