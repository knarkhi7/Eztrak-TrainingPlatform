import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:eztrak_training_platform/api/api_service.dart';
import 'package:eztrak_training_platform/api/models/request_models.dart';
import 'package:eztrak_training_platform/utils/preference_manager.dart';

class ChangePasswordController extends GetxController {
  final ApiService _apiService = ApiService();
  
  // Observable variables
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool obscurePassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;
  
  // Form key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  
  // Form controllers
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _loadUserEmail();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  /// Load user email from stored preferences
  Future<void> _loadUserEmail() async {
    try {
      // Try to get email from user detail first
      final userDetail = await PreferenceManager.getUserDetail();
      if (userDetail?.email != null) {
        emailController.text = userDetail!.email!;
        return;
      }
      
      // Fallback to stored email
      final email = await PreferenceManager.getEmail();
      if (email != null) {
        emailController.text = email;
      }
    } catch (e) {
      print('Error loading user email: $e');
    }
  }

  /// Toggle password visibility
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  /// Toggle confirm password visibility
  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  /// Clear error message
  void clearError() {
    errorMessage.value = '';
  }

  /// Change password
  Future<bool> changePassword() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Validate passwords match
      if (passwordController.text != confirmPasswordController.text) {
        errorMessage.value = 'Passwords do not match';
        isLoading.value = false;
        return false;
      }

      final request = ResetPasswordRequest(
        password: passwordController.text,
        confirmPassword: confirmPasswordController.text,
        email: emailController.text.trim(),
      );

      final response = await _apiService.resetPassword(request);

      if (response.success) {
        isLoading.value = false;
        
        Get.snackbar(
          'Success',
          'Password changed successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        
        return true;
      } else {
        // Handle error response
        String errorMsg = 'Failed to change password. Please try again.';
        
        if (response.error != null) {
          errorMsg = response.error!;
          
          // Try to parse error from response if it's in a specific format
          // The API might return errors in format: {errors: {field: [messages]}}
          if (response.error!.contains('errors') || response.error!.contains('error')) {
            // You can add more specific error parsing here if needed
            errorMsg = 'Password change failed. Please check your input and try again.';
          }
        }
        
        errorMessage.value = errorMsg;
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      errorMessage.value = 'An error occurred. Please try again.';
      isLoading.value = false;
      return false;
    }
  }
}

