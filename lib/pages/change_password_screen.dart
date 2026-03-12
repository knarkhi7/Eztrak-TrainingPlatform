import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/color.dart';
import '../constants.dart';
import '../controllers/change_password_controller.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ChangePasswordController controller = Get.put(ChangePasswordController());
    
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(
          color: Colors.white,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                _buildLogo(),
                const SizedBox(height: 40),
                _buildChangePasswordForm(controller),
                const SizedBox(height: 20),
                _buildBackLink(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          height: 90,
          margin: const EdgeInsets.only(left: 20),
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/alogo.png'),
              fit: BoxFit.fill,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Change Password',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.black,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Enter your new password',
          style: TextStyle(
            fontSize: 16,
            color: Colors.black,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
      ],
    );
  }

  Widget _buildChangePasswordForm(ChangePasswordController controller) {
    return Obx(() => Form(
      key: controller.formKey,
      child: Column(
        children: [
          // Email Field (read-only, auto-filled)
          _buildEmailField(controller),
          const SizedBox(height: 16),
          
          // Password Field
          _buildPasswordField(
            controller: controller.passwordController,
            label: 'New Password',
            hint: 'Enter your new password',
            obscureText: controller.obscurePassword.value,
            onToggleVisibility: () => controller.togglePasswordVisibility(),
            validator: (value) => passwordValidator(value),
          ),
          const SizedBox(height: 16),
          
          // Confirm Password Field
          _buildPasswordField(
            controller: controller.confirmPasswordController,
            label: 'Confirm Password',
            hint: 'Confirm your new password',
            obscureText: controller.obscureConfirmPassword.value,
            onToggleVisibility: () => controller.toggleConfirmPasswordVisibility(),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please confirm your password';
              }
              if (value != controller.passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          
          // Error Message
          if (controller.errorMessage.value.isNotEmpty)
            _buildErrorMessage(controller.errorMessage.value),
          
          const SizedBox(height: 20),
          
          // Change Password Button
          _buildChangePasswordButton(controller),
        ],
      ),
    ));
  }

  Widget _buildEmailField(ChangePasswordController controller) {
    return TextFormField(
      controller: controller.emailController,
      keyboardType: TextInputType.emailAddress,
      readOnly: true,
      style: const TextStyle(
        color: Colors.black,
        fontSize: 16,
        fontFamily: 'BricolageGrotesque',
      ),
      decoration: InputDecoration(
        labelText: 'Email Address',
        hintText: 'Enter your email address',
        prefixIcon: const Icon(Icons.email_outlined, color: primary),
        filled: true,
        fillColor: primary.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: primary.withOpacity(0.3),
            width: 2,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: primary.withOpacity(0.3),
            width: 2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: primary,
            width: 2,
          ),
        ),
        labelStyle: const TextStyle(
          color: primary,
          fontFamily: 'BricolageGrotesque',
        ),
        hintStyle: TextStyle(
          color: primary.withOpacity(0.5),
          fontFamily: 'BricolageGrotesque',
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      style: const TextStyle(
        color: Colors.black,
        fontSize: 16,
        fontFamily: 'BricolageGrotesque',
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: const Icon(Icons.lock_outline, color: primary),
        suffixIcon: IconButton(
          icon: Icon(
            obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            color: primary,
          ),
          onPressed: onToggleVisibility,
        ),
        filled: true,
        fillColor: primary.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: primary.withOpacity(0.3),
            width: 2,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: primary.withOpacity(0.3),
            width: 2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
        labelStyle: const TextStyle(
          color: primary,
          fontFamily: 'BricolageGrotesque',
        ),
        hintStyle: TextStyle(
          color: primary.withOpacity(0.5),
          fontFamily: 'BricolageGrotesque',
        ),
      ),
    );
  }

  Widget _buildErrorMessage(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Colors.red,
          fontSize: 14,
          fontFamily: 'BricolageGrotesque',
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildChangePasswordButton(ChangePasswordController controller) {
    return Obx(() => SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: controller.isLoading.value ? null : () => _handleChangePassword(controller),
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: controller.isLoading.value
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Text(
                'Change Password',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
      ),
    ));
  }

  Widget _buildBackLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Back to Profile',
          style: TextStyle(
            color: primary,
            fontSize: 14,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
        TextButton(
          onPressed: () => Get.back(),
          child: const Text(
            'Go Back',
            style: TextStyle(
              color: primary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleChangePassword(ChangePasswordController controller) async {
    if (controller.formKey.currentState!.validate()) {
      bool success = await controller.changePassword();
      
      if (success) {
        // Navigate back to profile screen after successful change
        Future.delayed(const Duration(seconds: 2), () {
          Get.back();
        });
      }
    }
  }
}

