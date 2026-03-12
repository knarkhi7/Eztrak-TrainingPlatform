import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import 'package:eztrak_training_platform/controllers/login_controller.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';

class LoginScreen extends StatelessWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final LoginController controller =
        Get.isRegistered<LoginController>()
            ? Get.find<LoginController>()
            : Get.put(LoginController(), permanent: true);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ListView(
            children: [
              const SizedBox(height: 40),
              _buildHeader(),
              const SizedBox(height: 32),
              _buildTabBar(controller),
              const SizedBox(height: 28),
              Obx(() => controller.selectedTab.value == 0
                  ? _buildPinSection(controller)
                  : _buildEmailPasswordSection(controller)),
              const SizedBox(height: 16),
              Obx(() => controller.errorMessage.value.isNotEmpty
                  ? _buildErrorMessage(controller.errorMessage.value)
                  : const SizedBox.shrink()),
              const SizedBox(height: 20),
              _buildLoginButton(controller),
              const SizedBox(height: 16),
              _buildForgotPasswordLink(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          height: 90,
          margin: const EdgeInsets.only(left: 20),
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/logo.png'),
              fit: BoxFit.fill,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Welcome Back',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.black,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Sign in to continue',
          style: TextStyle(
            fontSize: 15,
            color: lightTextColor,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar(LoginController controller) {
    return Obx(() {
      final selected = controller.selectedTab.value;
      return Container(
       
        decoration: BoxDecoration(
          color: primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            _buildTab(
              label: 'PIN Code',
              icon: Icons.pin_outlined,
              isSelected: selected == 0,
              onTap: () => controller.switchTab(0),
            ),
            _buildTab(
              label: 'Email & Password',
              icon: Icons.email_outlined,
              isSelected: selected == 1,
              onTap: () => controller.switchTab(1),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTab({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? primary : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: isSelected
                ? [BoxShadow(color: primary.withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 2))]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.white : lightTextColor,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? Colors.white : lightTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── PIN Section ────────────────────────────────────────────────────────────

  Widget _buildPinSection(LoginController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Enter your 4-digit PIN',
          style: TextStyle(
            fontSize: 14,
            color: lightTextColor,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
        const SizedBox(height: 16),
        _buildPinInputFields(controller),
      ],
    );
  }

  Widget _buildPinInputFields(LoginController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        return Container(
          margin: EdgeInsets.only(right: index < 3 ? 16 : 0),
          width: 64,
          height: 64,
          child: TextFormField(
            obscureText: true,
            controller: controller.pinControllers[index],
            focusNode: controller.focusNodes[index],
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            maxLength: 1,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: primary,
              fontFamily: 'BricolageGrotesque',
            ),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: primary.withOpacity(0.08),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: primary.withOpacity(0.3), width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: primary.withOpacity(0.3), width: 2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: primary, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.red, width: 2),
              ),
            ),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (value) => controller.handlePinInput(index, value),
            onTap: () => controller.clearError(),
          ),
        );
      }),
    );
  }

  // ─── Email / Password Section ────────────────────────────────────────────────

  Widget _buildEmailPasswordSection(LoginController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInputLabel('Email'),
        const SizedBox(height: 8),
        _buildEmailField(controller),
        const SizedBox(height: 16),
        _buildInputLabel('Password'),
        const SizedBox(height: 8),
        _buildPasswordField(controller),
        const SizedBox(height: 12),
        _buildRememberMe(controller),
      ],
    );
  }

  Widget _buildInputLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: bodyTextColor,
        fontFamily: 'BricolageGrotesque',
      ),
    );
  }

  Widget _buildEmailField(LoginController controller) {
    return TextFormField(
      controller: controller.emailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      onTap: () => controller.clearError(),
      style: const TextStyle(
        fontSize: 15,
        color: mainTextColor,
        fontFamily: 'BricolageGrotesque',
      ),
      decoration: InputDecoration(
        hintText: 'Enter your email',
        hintStyle: const TextStyle(
          color: lightTextColor,
          fontSize: 14,
          fontFamily: 'BricolageGrotesque',
        ),
        prefixIcon: const Icon(Icons.email_outlined, color: primary, size: 20),
        filled: true,
        fillColor: primary.withOpacity(0.05),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary.withOpacity(0.3), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary.withOpacity(0.3), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildPasswordField(LoginController controller) {
    return Obx(() => TextFormField(
          controller: controller.passwordController,
          obscureText: controller.obscurePassword.value,
          textInputAction: TextInputAction.done,
          onTap: () => controller.clearError(),
          style: const TextStyle(
            fontSize: 15,
            color: mainTextColor,
            fontFamily: 'BricolageGrotesque',
          ),
          decoration: InputDecoration(
            hintText: 'Enter your password',
            hintStyle: const TextStyle(
              color: lightTextColor,
              fontSize: 14,
              fontFamily: 'BricolageGrotesque',
            ),
            prefixIcon: const Icon(Icons.lock_outline, color: primary, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                controller.obscurePassword.value
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: lightTextColor,
                size: 20,
              ),
              onPressed: controller.togglePasswordVisibility,
            ),
            filled: true,
            fillColor: primary.withOpacity(0.05),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primary.withOpacity(0.3), width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primary.withOpacity(0.3), width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: primary, width: 1.5),
            ),
          ),
        ));
  }

  Widget _buildRememberMe(LoginController controller) {
    return Obx(() => GestureDetector(
          onTap: () => controller.rememberMe.value = !controller.rememberMe.value,
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: controller.rememberMe.value ? primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: controller.rememberMe.value ? primary : lightTextColor,
                    width: 1.5,
                  ),
                ),
                child: controller.rememberMe.value
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 10),
              const Text(
                'Remember me',
                style: TextStyle(
                  fontSize: 14,
                  color: bodyTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ],
          ),
        ));
  }

  // ─── Shared Widgets ──────────────────────────────────────────────────────────

  Widget _buildErrorMessage(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 13,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton(LoginController controller) {
    return Obx(() => SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: controller.isLoading.value
                ? null
                : () => _handleLogin(controller),
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: primary.withOpacity(0.6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: controller.isLoading.value
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : const Text(
                    'Login',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
          ),
        ));
  }

  Widget _buildForgotPasswordLink() {
    return Center(
      child: TextButton(
        onPressed: () => Get.toNamed('/forgot-password'),
        child: const Text(
          'Forgot Password?',
          style: TextStyle(
            color: primary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
      ),
    );
  }

  // ─── Login Handlers ──────────────────────────────────────────────────────────

  Future<void> _handleLogin(LoginController controller) async {
    if (controller.selectedTab.value == 0) {
      await _handlePinLogin(controller);
    } else {
      await _handleEmailPasswordLogin(controller);
    }
  }

  Future<void> _handlePinLogin(LoginController controller) async {
    if (!controller.validatePincode()) {
      controller.errorMessage.value = 'Please enter a 4-digit PIN code';
      return;
    }

    final String deviceId = await _getDeviceId();
    final String pincode = controller.getEnteredPincode();

    final bool success = await controller.loginWithPincode(pincode, deviceId);

    if (success) {
      controller.navigateToMainScreen();
    } else {
      for (var pinController in controller.pinControllers) {
        pinController.clear();
      }
      controller.focusNodes[0].requestFocus();
    }
  }

  Future<void> _handleEmailPasswordLogin(LoginController controller) async {
    if (!controller.validateEmailPassword()) return;

    final bool success = await controller.loginWithEmailPassword(
      controller.emailController.text.trim(),
      controller.passwordController.text,
      controller.rememberMe.value,
    );

    if (success) {
      controller.navigateToMainScreen();
    }
  }

  Future<String> _getDeviceId() async {
    try {
      final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        return androidInfo.id;
      } else if (Platform.isIOS) {
        final IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        return iosInfo.identifierForVendor ?? 'ios_device';
      } else {
        return 'unknown_device';
      }
    } catch (e) {
      return 'device_error';
    }
  }
}
