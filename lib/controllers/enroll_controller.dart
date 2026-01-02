import 'dart:developer';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:hadir_in/services/cloudinary_service.dart';
import 'package:hadir_in/services/face_recognition_service.dart';
import 'package:hadir_in/services/user_service.dart';
import 'package:hadir_in/utils/helper.dart';

class EnrollController extends GetxController {
  //camera
  late final CameraController cameraController;
  late List<CameraDescription> _cameras;
  CameraDescription? _frontCamera;

  //ML kit Face detector
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(performanceMode: FaceDetectorMode.accurate),
  );

  //observables
  RxBool isCameraInitialized = false.obs;
  RxString feedbackMessage = 'loading...'.obs;
  RxBool isProcessing = false.obs;

  //Services
  final FaceRecognitionService _faceRecognitionService =
      Get.find<FaceRecognitionService>();
  final CloudinaryService _cloudinaryService = Get.find<CloudinaryService>();
  final UserService _userService = Get.find<UserService>();

  @override
  void onInit() {
    super.onInit();
    _initCamera();
  }

  @override
  void onClose() {
    super.onClose();
    cameraController.dispose();
  }

  void _initCamera() async {
    try {
      _cameras = await availableCameras();
      _frontCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => _cameras.first,
      );

      cameraController = CameraController(
        _frontCamera!,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await cameraController.initialize();
      isCameraInitialized.value = true;
      feedbackMessage('Please position your face within the frame.');
    } catch (e) {
      log('Error initializing camera: $e');
      feedbackMessage.value = 'Error initializing camera.';
    }
  }

  Future<void> captureAndEnrollFace() async {
    //1. check camera intialized
    if (!isCameraInitialized.value) return;

    isProcessing(true);
    feedbackMessage('Processing...');
    try {
      //2. capture image
      final XFile imageXFile = await cameraController.takePicture();
      final File imageFile = File(imageXFile.path);

      //3.detect Face - make sure 1 face detected
      final InputImage inputImage = InputImage.fromFilePath(imageFile.path);
      final List<Face> faces = await _faceDetector.processImage(inputImage);

      if (faces.isEmpty) {
        feedbackMessage('No face detected. Please try again.');
        throw Exception('No face detected. please try again.');
      }

      if (faces.length > 1) {
        throw Exception('Multiple faces detected. please try again.');
      }

      final Face face = faces.first;

      //4. get embedding
      feedbackMessage('Getting Embedding...');
      final List<double> embedding = _faceRecognitionService.getEmbedding(
        imageFile,
        face,
      );

      if (embedding.isEmpty) {
        throw Exception('Failed to get embedding. please try again.');
      }

      //5. Upload to Cloudinary
      final String imageUrl = await _cloudinaryService.uploadImage(imageFile);

      //6. Save Embedding & URL Image to user Doc
      feedbackMessage('Saving to Cloudinary...');
      await _userService.saveEmbedding(embedding, imageUrl);

    } catch (e) {
      Helper.showError(e.toString().replaceAll('Exception, ', ''));
    } finally {
      isProcessing(false);
      feedbackMessage('Please position your face within the frame.');
    }
  }
}
