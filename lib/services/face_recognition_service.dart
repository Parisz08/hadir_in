import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_ml_model_downloader/firebase_ml_model_downloader.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:hadir_in/core/constant.dart';
import 'package:hadir_in/utils/helper.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class FaceRecognitionService extends GetxService {
  Interpreter? _interpreter;
  static const int _inputSize = 112;

  @override
  void onInit() {
    super.onInit();
    _loadModel();
  }

  @override
  void onClose() {
    _interpreter?.close();
    super.onClose();
  }

  Future<File?> downloadModel(String modelName) async {
    final model = await FirebaseModelDownloader.instance.getModel(
      modelName,
      FirebaseModelDownloadType.localModelUpdateInBackground,
      FirebaseModelDownloadConditions(
        iosAllowsCellularAccess: false,
        iosAllowsBackgroundDownloading: true,
        androidChargingRequired: false,
        androidWifiRequired: false,
        androidDeviceIdleRequired: false,
      ),
    );

    return model.file;
  }

  Future<void> _loadModel() async {
    try {
      File? modelFile = await downloadModel(Constant.modelName);

      if (modelFile != null) {
        _interpreter = Interpreter.fromFile(modelFile);
        log('TFLite model loaded successfully.');
      }
    } catch (e) {
      log('Failed to load TFLite model: $e');
      Helper.showError('Failed to load TFLite model.');
    }
  }

  Float32List _preprocessImage(File imageFile, Face face) {
    //read image & decode
    final Uint8List bytes = imageFile.readAsBytesSync();
    final img.Image? originalImage = img.decodeImage(bytes);

    if (originalImage == null) {
      throw Exception('Failde to decode image');
    }

    //Bounding Box
    final Rect boundingBox = face.boundingBox;

    //Crop
    final img.Image croppedImage = img.copyCrop(
      originalImage,
      x: boundingBox.left.toInt(),
      y: boundingBox.top.toInt(),
      width: boundingBox.width.toInt(),
      height: boundingBox.height.toInt(),
    );

    //Resize input model size
    final img.Image resizedImage = img.copyResize(
      croppedImage,
      width: _inputSize,
      height: _inputSize,
    );

    //normalize 0-255 to -1 to 1
    final Float32List imageAsList = Float32List(
      1 * _inputSize * _inputSize * 3,
    );
    int pixelIndex = 0;

    for (int y = 0; y < _inputSize; y++) {
      for (int x = 0; x < _inputSize; x++) {
        final img.Pixel pixel = resizedImage.getPixel(x, y);
        imageAsList[pixelIndex++] = (pixel.r - 127.5) / 128;
        imageAsList[pixelIndex++] = (pixel.g - 127.5) / 128;
        imageAsList[pixelIndex++] = (pixel.b - 127.5) / 128;
      }
    }

    return imageAsList;
  }

  List<double> getEmbedding(File imageFile, Face face) {
    if (_interpreter == null) {
      log('Interpreter not loaded');
      return [];
    }

    //1. preprocess image
    final Float32List inputList = _preprocessImage(imageFile, face);

    //reshape
    final input = inputList.reshape([1, _inputSize, _inputSize, 3]);
    //input buffer
    final output = List.filled(1 * 192, 0.0).reshape([1, 192]);

    //run inference
    try {
      _interpreter!.run(input, output);
    } catch (e) {
      log('Error running TFLite Model $e');
      Helper.showError('Error running TFLite Model.');
      return [];
    }

    //3. type conversion / type casting
    final List<dynamic> outputList = output[0] as List<dynamic>;
    final List<double> embeddingList = [];

    for (var i in outputList) {
      embeddingList.add((i as num).toDouble());
    }

    return embeddingList;
  }
}
