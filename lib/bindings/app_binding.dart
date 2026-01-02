import 'package:get/get.dart';
import 'package:hadir_in/services/cloudinary_service.dart';
import 'package:hadir_in/services/face_recognition_service.dart';
import 'package:hadir_in/services/permission_service.dart';
import 'package:hadir_in/services/user_service.dart';

class AppBinding extends Bindings{
  @override
  void dependencies() {
    Get.put(UserService(), permanent: true);
    Get.put(PermissionService(), permanent: true);
    Get.put(FaceRecognitionService(), permanent: true);
    Get.put(CloudinaryService(), permanent: true);
  }
}