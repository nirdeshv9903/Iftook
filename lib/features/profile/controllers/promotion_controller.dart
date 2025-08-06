import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iftook/core/services/api_service.dart';
import 'package:iftook/core/services/currency_service.dart';
import 'package:iftook/helpers/app_colors.dart';

class PromotionController extends GetxController {
  final isLoading = false.obs;
  final packages = <Map<String, dynamic>>[].obs;
  final activePromotion = Rxn<Map<String, dynamic>>();
  final promotionHistory = <Map<String, dynamic>>[].obs;
  final remainingTime = Rxn<Map<String, dynamic>>();
  final timer = Rx<Timer?>(null);
  final userCountry = Rxn<String>();

  @override
  void onInit() {
    super.onInit();
    fetchUserCountry();
    fetchPackages();
    fetchActivePromotion();
  }

  @override
  void onClose() {
    timer.value?.cancel();
    super.onClose();
  }

  // Fetch user's country
  Future<void> fetchUserCountry() async {
    try {
      final response = await ApiService.fetchMyProfile();
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        userCountry.value = data['user']['location']?['country'];
      }
    } catch (e) {
      print('Error fetching user country: $e');
    }
  }

  // Fetch available promotion packages
  Future<void> fetchPackages() async {
    try {
      isLoading(true);
      final response = await ApiService.getPromotionPackages();
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        packages.value = List<Map<String, dynamic>>.from(data['data']);
      } else {
        Get.snackbar(
          'Error',
          'Failed to fetch promotion packages',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('Error fetching packages: $e');
      Get.snackbar(
        'Error',
        'Failed to fetch promotion packages',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading(false);
    }
  }

  // Fetch user's active promotion
  Future<void> fetchActivePromotion() async {
    try {
      final response = await ApiService.getUserActivePromotion();
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['data'] != null) {
          activePromotion.value = Map<String, dynamic>.from(data['data']);
          _startTimer();
        } else {
          activePromotion.value = null;
          timer.value?.cancel();
        }
      }
    } catch (e) {
      print('Error fetching active promotion: $e');
    }
  }

  // Purchase promotion package
  Future<bool> purchasePromotion(String packageType) async {
    try {
      isLoading(true);
      
      // Check wallet balance first
      final walletResponse = await ApiService.fetchUSerWallet();
      if (walletResponse.statusCode == 200) {
        final walletData = jsonDecode(walletResponse.body);
        final balance = walletData['data']['balance'] ?? 0.0;
        
        // Get package price
        final package = packages.firstWhere(
          (pkg) => pkg['id'] == packageType,
          orElse: () => {'price': 0},
        );
        
        if (balance < package['price']) {
          Get.snackbar(
            'Insufficient Balance',
            'Please add money to your wallet to purchase this promotion',
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
            mainButton: TextButton(
              onPressed: () => Get.toNamed('/wallet'),
              child: const Text('Add Money', style: TextStyle(color: Colors.white)),
            ),
          );
          return false;
        }
      }

      final response = await ApiService.purchasePromotion(packageType);
      
      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        Get.snackbar(
          'Success',
          'Promotion purchased successfully!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        
        // Refresh active promotion
        await fetchActivePromotion();
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        Get.snackbar(
          'Error',
          errorData['message'] ?? 'Failed to purchase promotion',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      print('Error purchasing promotion: $e');
      Get.snackbar(
        'Error',
        'Failed to purchase promotion',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading(false);
    }
  }

  // Cancel active promotion
  Future<bool> cancelPromotion(String promotionId) async {
    try {
      final response = await ApiService.cancelPromotion(promotionId);
      
      if (response.statusCode == 200) {
        Get.snackbar(
          'Success',
          'Promotion cancelled successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        
        // Refresh active promotion
        await fetchActivePromotion();
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        Get.snackbar(
          'Error',
          errorData['message'] ?? 'Failed to cancel promotion',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      print('Error cancelling promotion: $e');
      Get.snackbar(
        'Error',
        'Failed to cancel promotion',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }
  }

  // Fetch promotion history
  Future<void> fetchPromotionHistory({int page = 1}) async {
    try {
      final response = await ApiService.getPromotionHistory(page: page);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (page == 1) {
          promotionHistory.value = List<Map<String, dynamic>>.from(data['data']['promotions']);
        } else {
          promotionHistory.addAll(List<Map<String, dynamic>>.from(data['data']['promotions']));
        }
      }
    } catch (e) {
      print('Error fetching promotion history: $e');
    }
  }

  // Start timer for active promotion
  void _startTimer() {
    timer.value?.cancel();
    
    if (activePromotion.value != null) {
      timer.value = Timer.periodic(const Duration(seconds: 1), (timer) {
        final now = DateTime.now();
        final endTime = DateTime.parse(activePromotion.value!['endTime']);
        final remaining = endTime.difference(now);
        
        if (remaining.isNegative) {
          // Promotion expired
          timer.cancel();
          activePromotion.value = null;
          Get.snackbar(
            'Promotion Expired',
            'Your promotion has expired',
            backgroundColor: Colors.orange,
            colorText: Colors.white,
          );
        } else {
          remainingTime.value = {
            'hours': remaining.inHours,
            'minutes': remaining.inMinutes % 60,
            'seconds': remaining.inSeconds % 60,
            'totalSeconds': remaining.inSeconds,
          };
        }
      });
    }
  }

  // Format remaining time
  String formatRemainingTime() {
    final time = remainingTime.value;
    if (time == null) return '';
    
    final hours = time['hours'];
    final minutes = time['minutes'];
    final seconds = time['seconds'];
    
    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  // Check if user has active promotion
  bool get hasActivePromotion => activePromotion.value != null;

  // Get promotion status color
  Color getPromotionStatusColor() {
    if (!hasActivePromotion) return Colors.grey;
    
    final time = remainingTime.value;
    if (time == null) return Colors.grey;
    
    final totalSeconds = time['totalSeconds'];
    if (totalSeconds > 3600) { // More than 1 hour
      return Colors.green;
    } else if (totalSeconds > 1800) { // More than 30 minutes
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  // Format promotion price based on user's country
  String formatPromotionPrice(double price) {
    return CurrencyService.formatPromotionPrice(price, userCountry.value);
  }
} 