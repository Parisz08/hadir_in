import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hadir_in/services/user_service.dart';
import 'package:hadir_in/widgets/theme_toggle.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final UserService userService = Get.find<UserService>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Home Page'),
          actions: [
            ThemeToggle(),
            IconButton(onPressed: userService.logout, icon: Icon(Icons.logout),)
          ],
        ),
      body: Center(
        child: Text('Home Page')),
    );
  }
}