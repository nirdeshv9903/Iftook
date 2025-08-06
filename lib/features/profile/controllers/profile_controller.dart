import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iftook/core/services/api_service.dart';
import 'package:iftook/core/services/shared_prefs.dart';
import 'package:iftook/features/auth/presentation/screens/login_screen.dart';
import 'package:iftook/features/profile/data/models/user.dart';

class ProfileController extends GetxController {
  // Observable variables for profile data
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var user = User().obs; // Observable User object

  // Add observable userCountry for global currency display
  var userCountry = 'India'.obs;

  // Observable earnings toggles
  var chatEnabled = true.obs;
  var voiceEnabled = true.obs;
  var videoEnabled = true.obs;
  var liveEnabled = true.obs;
  var instaTalkEnabled = true.obs;
  var subscriptionEnabled = true.obs;

  @override
  void onInit() {
    fetchProfile();
    super.onInit();
  }

  // Fetch profile data from the API
  Future<void> fetchProfile() async {
    try {
      isLoading(true); // Start loading
      errorMessage(''); // Clear any previous errors

      print('🔄 [ProfileController] Fetching profile...');
      final response = await ApiService.fetchMyProfile();

      print('🔄 [ProfileController] Profile response status: ${response.statusCode}');
      print('🔄 [ProfileController] Profile response body: ${response.body}');

      if (response.statusCode == 200) {
        // Parse the response and update the User object
        final data = jsonDecode(response.body);
        print('🔄 [ProfileController] Parsed profile data: $data');
        
        user.value = User.fromJson(data['user']);
        // Update userCountry from profile - ensure it's properly set
        final country = data['user']['location']?['country'] ?? 'India';
        userCountry.value = country.toString();
        print('🔄 [ProfileController] Set user country to: ${userCountry.value}');
        print('🔄 [ProfileController] User earnings from model: ${user.value.earnings}');
        
        // Initialize toggles from user model
        chatEnabled.value = user.value.chatEnabled ?? true;
        voiceEnabled.value = user.value.voiceEnabled ?? true;
        videoEnabled.value = user.value.videoEnabled ?? true;
        liveEnabled.value = user.value.liveEnabled ?? true;
        instaTalkEnabled.value = user.value.instaTalkEnabled ?? true;
        subscriptionEnabled.value = user.value.subscriptionEnabled ?? true;
        
        print('🔄 [ProfileController] Toggle values after loading:');
        print('  - chatEnabled: ${chatEnabled.value}');
        print('  - voiceEnabled: ${voiceEnabled.value}');
        print('  - videoEnabled: ${videoEnabled.value}');
        print('  - liveEnabled: ${liveEnabled.value}');
        print('  - instaTalkEnabled: ${instaTalkEnabled.value}');
        print('  - subscriptionEnabled: ${subscriptionEnabled.value}');
      } else {
        throw Exception('Failed to load profile: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [ProfileController] Error fetching profile: $e');
      errorMessage('Error fetching profile: $e');
      Get.snackbar('Error', 'Failed to load profile data',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading(false); // Stop loading
    }
  }

  // Fetch only wallet balance (lightweight operation)
  Future<void> fetchWalletBalance() async {
    try {
      final response = await ApiService.fetchUSerWallet();
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['data'] != null && data['data']['balance'] != null) {
          final currentUser = user.value;
          currentUser.walletBalance =
              (data['data']['balance'] as num).toDouble();
          user.value = currentUser;
          print('💰 Wallet balance updated: ${currentUser.walletBalance}');
        }
      }
    } catch (e) {
      print('Error fetching wallet balance: $e');
    }
  }

  // Logout the user
  void logout() {
    SharedPrefs
        .clearUserSharedPreferences(); // Clear user data from SharedPreferences
    Get.offAll(() => LoginScreen()); // Navigate to the login screen
  }

  // Update earnings settings (toggles)
  Future<void> updateEarningsSettings() async {
    try {
      isLoading(true);
      final earningsSettings = {
        'chatEnabled': chatEnabled.value,
        'voiceEnabled': voiceEnabled.value,
        'videoEnabled': videoEnabled.value,
        'liveEnabled': liveEnabled.value,
        'instaTalkEnabled': instaTalkEnabled.value,
        'subscriptionEnabled': subscriptionEnabled.value,
      };
      
      print('🔄 [ProfileController] Sending earnings settings: $earningsSettings');
      
      final response = await ApiService.updateEarningsSettings(earningsSettings);
      
      print('🔄 [ProfileController] API response status: ${response.statusCode}');
      print('🔄 [ProfileController] API response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('🔄 [ProfileController] Parsed response data: $responseData');
        
        // Update the user model with the new earningsEnabled data
        if (responseData['earningsEnabled'] != null) {
          final earningsEnabled = Map<String, bool>.from(responseData['earningsEnabled']);
          print('🔄 [ProfileController] Received earningsEnabled: $earningsEnabled');
          
          // Update toggle values
          chatEnabled.value = earningsEnabled['chat'] ?? true;
          voiceEnabled.value = earningsEnabled['voice'] ?? true;
          videoEnabled.value = earningsEnabled['video'] ?? true;
          liveEnabled.value = earningsEnabled['live'] ?? true;
          instaTalkEnabled.value = earningsEnabled['instaTalk'] ?? true;
          subscriptionEnabled.value = earningsEnabled['subscription'] ?? true;
          
          print('🔄 [ProfileController] Updated toggle values:');
          print('  - chatEnabled: ${chatEnabled.value}');
          print('  - voiceEnabled: ${voiceEnabled.value}');
          print('  - videoEnabled: ${videoEnabled.value}');
          print('  - liveEnabled: ${liveEnabled.value}');
          print('  - instaTalkEnabled: ${instaTalkEnabled.value}');
          print('  - subscriptionEnabled: ${subscriptionEnabled.value}');
        }
        
        Get.snackbar('Success', 'Earnings settings updated', backgroundColor: Colors.green, colorText: Colors.white);
      } else {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to update earnings settings');
      }
    } catch (e) {
      print('❌ [ProfileController] Error in updateEarningsSettings: $e');
      Get.snackbar('Error', e.toString(), backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }
}
