import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/input_field.dart';
import '../../core/utils/validators.dart';
import '../../core/constants/app_constants.dart';

class LoginScreen extends StatelessWidget {
  final AuthController _authController = Get.find<AuthController>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final RxBool _obscurePassword = true.obs;

  LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
        automaticallyImplyLeading: false,
      ),
      body: Obx(() => _authController.isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody()),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 40),
            // Logo or Title
            Icon(
              Icons.quiz_outlined,
              size: 80,
              color: Get.theme.colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'Welcome Back!',
              style: Get.textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Login to continue to the questionnaire app',
              style: Get.textTheme.bodyMedium?.copyWith(
                color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            
            // Error Message
            Obx(() => _authController.errorMessage.isNotEmpty
                ? Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Get.theme.colorScheme.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Get.theme.colorScheme.error.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Get.theme.colorScheme.error,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _authController.errorMessage,
                            style: Get.textTheme.bodySmall?.copyWith(
                              color: Get.theme.colorScheme.error,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: _authController.clearError,
                          icon: const Icon(Icons.close, size: 16),
                          color: Get.theme.colorScheme.error,
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink()),

            InputField(
              controller: _emailController,
              label: 'Email',
              hint: 'Enter your email',
              keyboardType: TextInputType.emailAddress,
              validator: Validators.validateEmail,
              prefixIcon: const Icon(Icons.email_outlined),
            ),
            const SizedBox(height: 16),
            
            InputField(
              label: 'Password',
              hint: 'Enter your password',
              controller: _passwordController,
              obscureText: _obscurePassword.value,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: Obx(() => IconButton(
                icon: Icon(
                  _obscurePassword.value ? Icons.visibility_off : Icons.visibility,
                  color: Get.theme.colorScheme.onSurface.withOpacity(0.6),
                ),
                onPressed: () => _obscurePassword.toggle(),
              )),
              validator: Validators.validatePassword,
            ),
            const SizedBox(height: 32),
            
            PrimaryButton(
              text: 'Login',
              onPressed: _handleLogin,
              isLoading: _authController.isLoading,
            ),
            const SizedBox(height: 24),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Don\'t have an account? ',
                  style: Get.textTheme.bodyMedium,
                ),
                GestureDetector(
                  onTap: () => Get.toNamed('/register'),
                  child: Text(
                    'Register',
                    style: Get.textTheme.bodyMedium?.copyWith(
                      color: Get.theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleLogin() async {
    if (_formKey.currentState?.validate() ?? false) {
      final success = await _authController.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      
      if (success) {
        Get.offAllNamed('/home');
      }
    }
  }
}
