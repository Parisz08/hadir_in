import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hadir_in/controllers/auth_controller.dart';
import 'package:hadir_in/core/routes.dart';
import 'package:hadir_in/utils/helper.dart';
import 'package:hadir_in/utils/validator.dart';
import 'package:hadir_in/widgets/theme_toggle.dart';

class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  final AuthController authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Login Page'),
        actions: [ThemeToggle()],
        actionsPadding: const EdgeInsets.all(16),
        forceMaterialTransparency: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: authController.loginFormKey,
            child: Column(
              children: [
                Text(
                  'Welcome Back!',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold
                  ),
                ),
                Text(
                  'Login to your account',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 50),
                TextFormField(
                  controller: authController.emailController,
                  validator: (value) => Validator.email(value),
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: 'Email',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  textInputAction: TextInputAction.next,
                  onTapOutside: Helper.onTapOutside,
                ),
                const SizedBox(height: 16),
                Obx(
                  () => TextFormField(
                    controller: authController.passwordController,
                    validator: (value) => Validator.password(value),
                    obscureText: authController.isPasswordHidden,
                    keyboardType: TextInputType.visiblePassword,
                    decoration: InputDecoration(
                      hintText: 'Password',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixIcon: IconButton(
                        onPressed: authController.togglePasswordVisibility,
                        icon: Icon(
                          authController.isPasswordHidden
                            ? Icons.visibility_off
                            : Icons.visibility,
                        ),
                      )
                    ),
                    textInputAction: TextInputAction.send,
                    onTapOutside: Helper.onTapOutside,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: authController.isLoading
                    ? null
                    : () {
                        authController.login();
                      },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: authController.isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Login'),
                ),
                const SizedBox(height: 20),
                RichText(
                  text: TextSpan(
                    text: 'Don\'t have an account? ',
                    style: Theme.of(context).textTheme.bodyMedium,
                    children: [
                      TextSpan(
                        text: 'Register',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            Get.toNamed(AppRouter.register);
                          }
                      ),
                    ],
                  ),
                ),
              ],
            )
          ),
        )
      ),
    );
  }
}