import 'package:get/get.dart';
import 'package:hadir_in/bindings/auth_binding.dart';
import 'package:hadir_in/pages/attendance_page.dart';
import 'package:hadir_in/pages/enroll_page.dart';
import 'package:hadir_in/pages/home_page.dart';
import 'package:hadir_in/pages/login_page.dart';
import 'package:hadir_in/pages/register_page.dart';
import 'package:hadir_in/pages/request_camera_page.dart';
import 'package:hadir_in/pages/root_pages.dart';

class AppRouter {
  static const String root = '/';
  static const String home = '/home';
  static const String login = '/login';
  static const String register = '/register';
  static const String requestCamera = '/request_camera';
  static const String enroll = '/enroll';
  static const String attendance = '/attendance';

  static const String initialRoute = root;

  static final List<GetPage> routes = [
    GetPage(
      name: root,
      page: () => RootPage(),
    ),
    GetPage(
      name: home,
      page: () => HomePage(),
    ),
    GetPage(
      name: login,
      page: () => LoginPage(), binding: AuthBinding(),
    ),
    GetPage(
      name: register,
      page: () => RegisterPage(), binding: AuthBinding(),
    ),
    GetPage(
      name: requestCamera,
      page: () {
        final String nextRoute = Get.arguments as String;
        return RequestCameraPage(nextRoute: nextRoute);
      },
    ),
    GetPage(
      name: enroll,
      page: () => EnrollPage(),
    ),
    GetPage(
      name: attendance,
      page: () => AttendancePage(),
    ),
  ];
}
