import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hadir_in/controllers/enroll_controller.dart';
import 'package:hadir_in/widgets/theme_toggle.dart';

class EnrollPage extends StatelessWidget {
  EnrollPage({super.key});

  final EnrollController controller = Get.put(EnrollController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Enroll Page'),
        actions: [ThemeToggle()],
        actionsPadding: const EdgeInsets.all(16),
        forceMaterialTransparency: true,
      ),
      body: Obx(() {
        if (!controller.isCameraInitialized.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(controller.feedbackMessage.value),
              ],
            ),
          );
        }

        return Stack(
          children: [
            //camera preview
            Align(
              alignment: Alignment.center,
              child: CameraPreview(controller.cameraController),
            ),

            //feedback message
            Positioned(
              top: 20,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  controller.feedbackMessage.value,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),

            //border
            Align(
              alignment: Alignment.center,
              child: AspectRatio(
                aspectRatio: 3 / 4,
                child: Container(
                  margin: const EdgeInsets.all(54),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(140),
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                ),
              ),
            ),

            //capture button
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: FloatingActionButton.large(
                onPressed: controller.captureAndEnrollFace,
                shape: CircleBorder(),
                child: const Icon(Icons.camera),
              ),
            ),

            // overlay
            Obx(() {
              if (!controller.isProcessing.value) {
                return const SizedBox.shrink();
              }
              
              return Container(
                color: Colors.black.withAlpha(180),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(
                        controller.feedbackMessage.value,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyLarge?.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      }),
    );
  }
}
