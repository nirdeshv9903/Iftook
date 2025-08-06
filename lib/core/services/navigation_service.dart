import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iftook/features/auth/presentation/screens/login_screen.dart';
import 'package:iftook/features/home/presentation/screens/home_screen.dart';

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static void navigateToLogin() {
    try {
      // Try GetX navigation first
      Get.offAll(() => const LoginScreen());
    } catch (e) {
      // Fallback to traditional navigation
      navigatorKey.currentState
          ?.pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  static void navigateToHome() {
    try {
      Get.offAll(() => const HomeScreen());
    } catch (e) {
      navigatorKey.currentState
          ?.pushNamedAndRemoveUntil('/home', (route) => false);
    }
  }

  static void goBack() {
    try {
      Get.back();
    } catch (e) {
      navigatorKey.currentState?.pop();
    }
  }
}
