
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:eztrak_training_platform/api/api_service.dart';
import 'package:eztrak_training_platform/api/api_manager.dart';
import 'package:eztrak_training_platform/api/models/request_models.dart';
import 'package:eztrak_training_platform/api/models/response_models.dart';
import 'package:eztrak_training_platform/utils/preference_manager.dart';



class LoginController extends GetxController {
  final ApiService _apiService = ApiService();

  // Observable variables
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isLoggedIn = false.obs;
  final Rx<UserDetail?> userDetail = Rx<UserDetail?>(null);
  final RxString authToken = ''.obs;

  // Tab state: 0 = PIN, 1 = Email/Password
  final RxInt selectedTab = 0.obs;

  // PIN form controllers
  final List<TextEditingController> pinControllers = List.generate(
    4,
    (index) => TextEditingController(),
  );
  final List<FocusNode> focusNodes = List.generate(
    4,
    (index) => FocusNode(),
  );

  // Email/Password form controllers
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final RxBool rememberMe = false.obs;
  final RxBool obscurePassword = true.obs;

  @override
  void onInit() {
    super.onInit();
    _checkLoginStatus();
    _loadSavedCredentials();
  }

  @override
  void onClose() {
    for (var controller in pinControllers) {
      controller.dispose();
    }
    for (var focusNode in focusNodes) {
      focusNode.dispose();
    }
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  Future<void> _checkLoginStatus() async {
    try {
      final isLoggedInStatus = await PreferenceManager.isLoggedIn();
      final token = await PreferenceManager.getToken();
      final user = await PreferenceManager.getUserDetail();

      isLoggedIn.value = isLoggedInStatus && token != null;
      authToken.value = token ?? '';
      userDetail.value = user;
    } catch (e) {
      print('Error checking login status: $e');
    }
  }

  Future<void> _loadSavedCredentials() async {
    try {
      // Pre-fill credentials in debug mode
      assert(() {
        emailController.text = 'admin@eztrak.com';
        passwordController.text = 'LAC@1234';
        return true;
      }());

      final savedEmail = await PreferenceManager.getSavedEmail();
      final savedPassword = await PreferenceManager.getSavedPassword();
      if (savedEmail != null && savedEmail.isNotEmpty) {
        emailController.text = savedEmail;
        rememberMe.value = true;
      }
      if (savedPassword != null && savedPassword.isNotEmpty) {
        passwordController.text = savedPassword;
      }
    } catch (e) {
      print('Error loading saved credentials: $e');
    }
  }

  void switchTab(int index) {
    selectedTab.value = index;
    clearError();
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  /// Login using pincode
  Future<bool> loginWithPincode(String pincode, String deviceId) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final request = LoginUsingPincodeRequest(pincode: pincode);
      final response = await _apiService.loginUsingPincode(request);

      if (response.success && response.data != null) {
        final loginData = response.data!.data;
        if (loginData == null) {
          errorMessage.value = 'Invalid response from server.';
          isLoading.value = false;
          return false;
        }

        await _persistLoginData(loginData);
        await PreferenceManager.setUserCode(pincode);

        isLoading.value = false;
        return true;
      } else {
        errorMessage.value = response.error ?? 'Login failed. Please try again.';
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      errorMessage.value = 'An error occurred. Please try again.';
      isLoading.value = false;
      return false;
    }
  }

  /// Login using email and password
  Future<bool> loginWithEmailPassword(String email, String password, bool remember) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final request = LoginWithPasswordRequest(
        email: email,
        password: password,
        rememberMe: remember,
      );
      final response = await _apiService.loginWithPassword(request);

      if (response.success && response.data != null) {
        final loginData = response.data!.data;
        if (loginData == null) {
          errorMessage.value = 'Invalid response from server.';
          isLoading.value = false;
          return false;
        }

        await _persistLoginData(loginData);

        if (remember) {
          await PreferenceManager.saveEmail(email);
          await PreferenceManager.savePassword(password);
        } else {
          await PreferenceManager.clearSavedCredentials();
        }

        isLoading.value = false;
        return true;
      } else {
        errorMessage.value = response.error ?? 'Login failed. Please try again.';
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      errorMessage.value = 'An error occurred. Please try again.';
      isLoading.value = false;
      return false;
    }
  }

  /// Persist login data to local storage and update in-memory state
  Future<void> _persistLoginData(LoginData loginData) async {
    final token = loginData.token ?? '';

    // Save token to ApiManager so all subsequent requests are authenticated
    await ApiManager().setAuthToken(token);

    // Persist all login data to SharedPreferences
    await PreferenceManager.saveLoginData(loginData);
    await PreferenceManager.setLoggedIn(true);
    await PreferenceManager.setFirstTime(false);

    // Update in-memory observables
    isLoggedIn.value = true;
    authToken.value = token;
    userDetail.value = loginData.userDetail;
  }

  /// Logout user
  Future<void> logout() async {
    try {
      await PreferenceManager.logout();
      await ApiManager().clearAuthToken();

      isLoggedIn.value = false;
      authToken.value = '';
      userDetail.value = null;
      errorMessage.value = '';

      for (var controller in pinControllers) {
        controller.clear();
      }

      Get.offAllNamed('/login');
    } catch (e) {
      print('Error during logout: $e');
      Get.offAllNamed('/login');
    }
  }

  /// Delete account
  Future<bool> deleteAccount() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _apiService.deleteAccount();

      if (response.success) {
        await logout();
        return true;
      } else {
        errorMessage.value = response.error ?? 'Failed to delete account. Please try again.';
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      errorMessage.value = 'An error occurred while deleting account. Please try again.';
      isLoading.value = false;
      return false;
    }
  }

  void clearError() {
    errorMessage.value = '';
  }

  void navigateToMainScreen() {
    Get.offAllNamed('/main');
  }

  void navigateToWelcomeScreen() {
    Get.offAllNamed('/login');
  }

  void navigateToLoginScreen() {
    Get.offAllNamed('/login');
  }

  void handlePinInput(int index, String value) {
    if (value.isNotEmpty) {
      if (index < 3) {
        focusNodes[index + 1].requestFocus();
      } else {
        focusNodes[index].unfocus();
      }
    } else {
      if (index > 0) {
        focusNodes[index - 1].requestFocus();
      }
    }
    clearError();
  }

  String getEnteredPincode() {
    return pinControllers.map((controller) => controller.text).join();
  }

  bool validatePincode() {
    final pincode = getEnteredPincode();
    return pincode.length == 4;
  }

  bool validateEmailPassword() {
    if (emailController.text.trim().isEmpty) {
      errorMessage.value = 'Please enter your email';
      return false;
    }
    if (!GetUtils.isEmail(emailController.text.trim())) {
      errorMessage.value = 'Please enter a valid email';
      return false;
    }
    if (passwordController.text.isEmpty) {
      errorMessage.value = 'Please enter your password';
      return false;
    }
    return true;
  }

  String? get userRole => userDetail.value?.role;
  String? get userName => userDetail.value?.name ?? userDetail.value?.fullName;
  int? get userId => userDetail.value?.id;
  bool get canAddLogs => userDetail.value?.canAddLogs ?? false;
  bool get isApproved => userDetail.value?.isApproved ?? false;
  bool get disableNotifications => userDetail.value?.disableNotifications ?? false;
  String? get activeStatus => userDetail.value?.activeStatus;
  String? get accessCode => userDetail.value?.accessCode;
  String? get formattedAccessCode => userDetail.value?.formattedAccessCode;
  List<Association>? get associations => userDetail.value?.associations;

  List<Department>? get departments {
    final associations = userDetail.value?.associations;
    if (associations != null) {
      return associations.map((assoc) => assoc.department).where((dept) => dept != null).cast<Department>().toList();
    }
    return null;
  }

  List<Unit>? get units {
    final associations = userDetail.value?.associations;
    if (associations != null) {
      return associations.map((assoc) => assoc.unit).where((unit) => unit != null).cast<Unit>().toList();
    }
    return null;
  }
}
