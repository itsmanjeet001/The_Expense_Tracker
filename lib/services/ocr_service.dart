import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

/// Simple OCR service using Google ML Kit text recognizer.
class OcrService {
  final TextRecognizer _recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  final ImagePicker _picker = ImagePicker();

  /// Pick an image from camera or gallery.
  Future<File?> pickImage({bool fromCamera = true}) async {
    final XFile? picked = await _picker.pickImage(source: fromCamera ? ImageSource.camera : ImageSource.gallery);
    if (picked == null) return null;
    return File(picked.path);
  }

  /// Extract text from a local image file.
  Future<String> extractTextFromFile(File file) async {
    final inputImage = InputImage.fromFile(file);
    final RecognizedText recognizedText = await _recognizer.processImage(inputImage);
    final buffer = StringBuffer();
    for (final block in recognizedText.blocks) {
      for (final line in block.lines) {
        buffer.writeln(line.text);
      }
    }
    return buffer.toString();
  }

  void dispose() {
    _recognizer.close();
  }
}
