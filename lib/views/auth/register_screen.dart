import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/input_field.dart';
import '../../core/utils/validators.dart';
import '../../core/constants/app_constants.dart';

class RegisterScreen extends StatelessWidget {
  final AuthController _authController = Get.put(AuthController());
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final RxBool _obscurePassword = true.obs;
  final RxBool _obscureConfirmPassword = true.obs;

  RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register'),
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
              Icons.person_add_outlined,
              size: 80,
              color: Get.theme.colorScheme.primary,
            ),
            const SizedBox(height: 24),
            
            Text(
              'Create Account',
              style: Get.textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            
            Text(
              'Register to start using the questionnaire app',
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
              keyboardType: TextInputType.emailAddress,
              validator: Validators.validateEmail,
              prefixIcon: const Icon(Icons.email_outlined),
            ),
            const SizedBox(height: 16),
            
            InputField(
              controller: _phoneController,
              label: 'Phone Number',
              keyboardType: TextInputType.phone,
              validator: Validators.validatePhone,
              prefixIcon: const Icon(Icons.phone_outlined),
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
            const SizedBox(height: 16),
            
            InputField(
              label: 'Confirm Password',
              hint: 'Confirm your password',
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword.value,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: Obx(() => IconButton(
                icon: Icon(
                  _obscureConfirmPassword.value ? Icons.visibility_off : Icons.visibility,
                  color: Get.theme.colorScheme.onSurface.withOpacity(0.6),
                ),
                onPressed: () => _obscureConfirmPassword.toggle(),
              )),
              validator: (value) => Validators.validateConfirmPassword(
                value,
                _passwordController.text,
              ),
            ),
            const SizedBox(height: 32),
            
            PrimaryButton(
              text: 'Register',
              onPressed: _handleRegister,
              isLoading: _authController.isLoading,
            ),
            const SizedBox(height: 24),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Already have an account? ',
                  style: Get.textTheme.bodyMedium,
                ),
                GestureDetector(
                  onTap: () => Get.toNamed('/login'),
                  child: Text(
                    'Login',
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

  void _handleRegister() async {
    if (_formKey.currentState?.validate() ?? false) {
      final success = await _authController.register(
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
        confirmPassword: _confirmPasswordController.text,
      );
      
      if (success) {
        Get.toNamed('/login');
      }
    }
  }
}
