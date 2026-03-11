import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/register_screen.dart';
import '../views/home/home_screen.dart';
import '../views/questionnaire/questionnaire_screen.dart';
import '../views/profile/profile_screen.dart';
import '../views/splash/splash_screen.dart';
import '../controllers/auth_controller.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String questionnaire = '/questionnaire';
  static const String profile = '/profile';

  static List<GetPage> pages = [
    GetPage(
      name: splash,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: login,
      page: () => LoginScreen(),
    ),
    GetPage(
      name: register,
      page: () => RegisterScreen(),
    ),
    GetPage(
      name: home,
      page: () => HomeScreen(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: questionnaire,
      page: () => QuestionnaireScreen(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: profile,
      page: () => ProfileScreen(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    try {
      final authController = Get.find<AuthController>();
      
      if (!authController.isLoggedIn) {
        return const RouteSettings(name: AppRoutes.login);
      }
    } catch (e) {
      // AuthController not found, redirect to login
      return const RouteSettings(name: AppRoutes.login);
    }
    
    return null;
  }
}
