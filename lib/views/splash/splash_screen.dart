import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  Future<void> _checkAuthentication() async {
    // Wait for a moment to show splash screen and let auth state settle
    await Future.delayed(const Duration(seconds: 3));
    
    try {
      final authController = Get.find<AuthController>();
      
      print('🚀 Splash screen checking authentication...');
      
      if (authController.isLoggedIn) {
        print('✅ User is logged in, navigating to home');
        Get.offAllNamed(AppRoutes.home);
      } else {
        print('❌ User not logged in, navigating to login');
        Get.offAllNamed(AppRoutes.login);
      }
    } catch (e) {
      print('❌ Error in splash screen auth check: $e');
      // If AuthController is not found, initialize it and check login status
      final authController = Get.put(AuthController());
      
      if (authController.isLoggedIn) {
        print('✅ User is logged in (after init), navigating to home');
        Get.offAllNamed(AppRoutes.home);
      } else {
        print('❌ User not logged in (after init), navigating to login');
        Get.offAllNamed(AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Get.theme.colorScheme.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App Logo/Icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                Icons.quiz_outlined,
                size: 60,
                color: Get.theme.colorScheme.primary,
              ),
            ),
            
            const SizedBox(height: 32),
            
            // App Name
            Text(
              'Questionnaire App',
              style: Get.textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 8),
            
            Text(
              'Complete surveys, share opinions',
              style: Get.textTheme.bodyMedium?.copyWith(
                color: Colors.white.withOpacity(0.9),
              ),
            ),
            
            const SizedBox(height: 48),
            
            // Loading Indicator
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.white.withOpacity(0.8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
