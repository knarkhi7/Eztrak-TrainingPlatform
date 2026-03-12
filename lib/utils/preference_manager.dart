import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../api/models/response_models.dart';

class PreferenceManager {
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _userCodeKey = 'user_code';
  static const String _isFirstTimeKey = 'is_first_time';
  
  // User data keys
  static const String _userDetailKey = 'user_detail';
  static const String _tokenKey = 'auth_token';
  static const String _emailKey = 'user_email';
  static const String _expiryKey = 'token_expiry';
  static const String _userIdKey = 'user_id';
  static const String _userRoleKey = 'user_role';
  static const String _userNameKey = 'user_name';
  static const String _fullNameKey = 'full_name';
  static const String _isApprovedKey = 'is_approved';
  static const String _canAddLogsKey = 'can_add_logs';
  static const String _disableNotificationsKey = 'disable_notifications';
  static const String _activeStatusKey = 'active_status';
  static const String _contractorKey = 'contractor';
  static const String _companyKey = 'company';
  static const String _associationsKey = 'associations';
  static const String _accessCodeKey = 'access_code';
  static const String _formattedAccessCodeKey = 'formatted_access_code';
  static const String _changePasswordKey = 'change_password';
  static const String _formattedCanAddLogsKey = 'formatted_can_add_logs';
  static const String _formattedDisableNotificationsKey = 'formatted_disable_notifications';
  static const String _formattedStatusKey = 'formatted_status';
  static const String _userEmailKey = 'user_email_field';
  static const String _userNameFieldKey = 'user_name_field';
  static const String _savedEmailKey = 'saved_email';
  static const String _savedPasswordKey = 'saved_password';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Login state management
  static Future<bool> isLoggedIn() async {
    await _ensureInitialized();
    return _prefs!.getBool(_isLoggedInKey) ?? false;
  }

  static Future<void> setLoggedIn(bool value) async {
    await _ensureInitialized();
    await _prefs!.setBool(_isLoggedInKey, value);
  }

  // User code management
  static Future<String?> getUserCode() async {
    await _ensureInitialized();
    return _prefs!.getString(_userCodeKey);
  }

  static Future<void> setUserCode(String code) async {
    await _ensureInitialized();
    await _prefs!.setString(_userCodeKey, code);
  }

  // First time user management
  static Future<bool> isFirstTime() async {
    await _ensureInitialized();
    return _prefs!.getBool(_isFirstTimeKey) ?? true;
  }

  static Future<void> setFirstTime(bool value) async {
    await _ensureInitialized();
    await _prefs!.setBool(_isFirstTimeKey, value);
  }

  // Logout functionality
  static Future<void> logout() async {
    await _ensureInitialized();
    await _prefs!.remove(_isLoggedInKey);
    await _prefs!.remove(_userCodeKey);
    await _prefs!.remove(_userDetailKey);
    await _prefs!.remove(_tokenKey);
    await _prefs!.remove(_emailKey);
    await _prefs!.remove(_expiryKey);
    await _prefs!.remove(_userIdKey);
    await _prefs!.remove(_userRoleKey);
    await _prefs!.remove(_userNameKey);
    await _prefs!.remove(_fullNameKey);
    await _prefs!.remove(_isApprovedKey);
    await _prefs!.remove(_canAddLogsKey);
    await _prefs!.remove(_disableNotificationsKey);
    await _prefs!.remove(_activeStatusKey);
    await _prefs!.remove(_contractorKey);
    await _prefs!.remove(_companyKey);
    await _prefs!.remove(_associationsKey);
    await _prefs!.remove(_accessCodeKey);
    await _prefs!.remove(_formattedAccessCodeKey);
    await _prefs!.remove(_changePasswordKey);
    await _prefs!.remove(_formattedCanAddLogsKey);
    await _prefs!.remove(_formattedDisableNotificationsKey);
    await _prefs!.remove(_formattedStatusKey);
    await _prefs!.remove(_userEmailKey);
    await _prefs!.remove(_userNameFieldKey);
    // Keep _isFirstTimeKey to remember it's not first time anymore
  }

  // Clear all data
  static Future<void> clearAll() async {
    await _ensureInitialized();
    await _prefs!.clear();
  }

  // ==================== USER DATA GETTERS AND SETTERS ====================

  // User Detail (Complete object)
  static Future<UserDetail?> getUserDetail() async {
    await _ensureInitialized();
    final userDetailJson = _prefs!.getString(_userDetailKey);
    if (userDetailJson != null) {
      try {
        return UserDetail.fromJson(json.decode(userDetailJson));
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  static Future<void> setUserDetail(UserDetail userDetail) async {
    await _ensureInitialized();
    await _prefs!.setString(_userDetailKey, json.encode(userDetail.toJson()));
  }

  // Auth Token
  static Future<String?> getToken() async {
    await _ensureInitialized();
    return _prefs!.getString(_tokenKey);
  }

  static Future<void> setToken(String token) async {
    await _ensureInitialized();
    await _prefs!.setString(_tokenKey, token);
  }

  // Email
  static Future<String?> getEmail() async {
    await _ensureInitialized();
    return _prefs!.getString(_emailKey);
  }

  static Future<void> setEmail(String email) async {
    await _ensureInitialized();
    await _prefs!.setString(_emailKey, email);
  }

  // Token Expiry
  static Future<String?> getTokenExpiry() async {
    await _ensureInitialized();
    return _prefs!.getString(_expiryKey);
  }

  static Future<void> setTokenExpiry(String expiry) async {
    await _ensureInitialized();
    await _prefs!.setString(_expiryKey, expiry);
  }

  // User ID
  static Future<int?> getUserId() async {
    await _ensureInitialized();
    return _prefs!.getInt(_userIdKey);
  }

  static Future<void> setUserId(int userId) async {
    await _ensureInitialized();
    await _prefs!.setInt(_userIdKey, userId);
  }

  // User Role
  static Future<String?> getUserRole() async {
    await _ensureInitialized();
    return _prefs!.getString(_userRoleKey);
  }

  static Future<void> setUserRole(String role) async {
    await _ensureInitialized();
    await _prefs!.setString(_userRoleKey, role);
  }

  // User Name
  static Future<String?> getUserName() async {
    await _ensureInitialized();
    return _prefs!.getString(_userNameKey);
  }

  static Future<void> setUserName(String userName) async {
    await _ensureInitialized();
    await _prefs!.setString(_userNameKey, userName);
  }

  // Full Name
  static Future<String?> getFullName() async {
    await _ensureInitialized();
    return _prefs!.getString(_fullNameKey);
  }

  static Future<void> setFullName(String fullName) async {
    await _ensureInitialized();
    await _prefs!.setString(_fullNameKey, fullName);
  }

  // Is Approved
  static Future<bool?> getIsApproved() async {
    await _ensureInitialized();
    return _prefs!.getBool(_isApprovedKey);
  }

  static Future<void> setIsApproved(bool isApproved) async {
    await _ensureInitialized();
    await _prefs!.setBool(_isApprovedKey, isApproved);
  }

  // Can Add Logs
  static Future<bool?> getCanAddLogs() async {
    await _ensureInitialized();
    return _prefs!.getBool(_canAddLogsKey);
  }

  static Future<void> setCanAddLogs(bool canAddLogs) async {
    await _ensureInitialized();
    await _prefs!.setBool(_canAddLogsKey, canAddLogs);
  }

  // Disable Notifications
  static Future<bool?> getDisableNotifications() async {
    await _ensureInitialized();
    return _prefs!.getBool(_disableNotificationsKey);
  }

  static Future<void> setDisableNotifications(bool disableNotifications) async {
    await _ensureInitialized();
    await _prefs!.setBool(_disableNotificationsKey, disableNotifications);
  }

  // Active Status
  static Future<String?> getActiveStatus() async {
    await _ensureInitialized();
    return _prefs!.getString(_activeStatusKey);
  }

  static Future<void> setActiveStatus(String activeStatus) async {
    await _ensureInitialized();
    await _prefs!.setString(_activeStatusKey, activeStatus);
  }

  // Contractor
  static Future<Contractor?> getContractor() async {
    await _ensureInitialized();
    final contractorJson = _prefs!.getString(_contractorKey);
    if (contractorJson != null) {
      try {
        return Contractor.fromJson(json.decode(contractorJson));
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  static Future<void> setContractor(Contractor contractor) async {
    await _ensureInitialized();
    await _prefs!.setString(_contractorKey, json.encode(contractor.toJson()));
  }

  // Company
  static Future<Company?> getCompany() async {
    await _ensureInitialized();
    final companyJson = _prefs!.getString(_companyKey);
    if (companyJson != null) {
      try {
        return Company.fromJson(json.decode(companyJson));
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  static Future<void> setCompany(Company company) async {
    await _ensureInitialized();
    await _prefs!.setString(_companyKey, json.encode(company.toJson()));
  }

  // Associations
  static Future<List<Association>?> getAssociations() async {
    await _ensureInitialized();
    final associationsJson = _prefs!.getString(_associationsKey);
    if (associationsJson != null) {
      try {
        final List<dynamic> associationsList = json.decode(associationsJson);
        return associationsList.map((item) => Association.fromJson(item)).toList();
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  static Future<void> setAssociations(List<Association> associations) async {
    await _ensureInitialized();
    final associationsJson = json.encode(associations.map((item) => item.toJson()).toList());
    await _prefs!.setString(_associationsKey, associationsJson);
  }

  // Access Code
  static Future<String?> getAccessCode() async {
    await _ensureInitialized();
    return _prefs!.getString(_accessCodeKey);
  }

  static Future<void> setAccessCode(String accessCode) async {
    await _ensureInitialized();
    await _prefs!.setString(_accessCodeKey, accessCode);
  }

  // Formatted Access Code
  static Future<String?> getFormattedAccessCode() async {
    await _ensureInitialized();
    return _prefs!.getString(_formattedAccessCodeKey);
  }

  static Future<void> setFormattedAccessCode(String formattedAccessCode) async {
    await _ensureInitialized();
    await _prefs!.setString(_formattedAccessCodeKey, formattedAccessCode);
  }

  // Change Password
  static Future<bool?> getChangePassword() async {
    await _ensureInitialized();
    return _prefs!.getBool(_changePasswordKey);
  }

  static Future<void> setChangePassword(bool changePassword) async {
    await _ensureInitialized();
    await _prefs!.setBool(_changePasswordKey, changePassword);
  }

  // Formatted Can Add Logs
  static Future<String?> getFormattedCanAddLogs() async {
    await _ensureInitialized();
    return _prefs!.getString(_formattedCanAddLogsKey);
  }

  static Future<void> setFormattedCanAddLogs(String formattedCanAddLogs) async {
    await _ensureInitialized();
    await _prefs!.setString(_formattedCanAddLogsKey, formattedCanAddLogs);
  }

  // Formatted Disable Notifications
  static Future<String?> getFormattedDisableNotifications() async {
    await _ensureInitialized();
    return _prefs!.getString(_formattedDisableNotificationsKey);
  }

  static Future<void> setFormattedDisableNotifications(String formattedDisableNotifications) async {
    await _ensureInitialized();
    await _prefs!.setString(_formattedDisableNotificationsKey, formattedDisableNotifications);
  }

  // Formatted Status
  static Future<String?> getFormattedStatus() async {
    await _ensureInitialized();
    return _prefs!.getString(_formattedStatusKey);
  }

  static Future<void> setFormattedStatus(String formattedStatus) async {
    await _ensureInitialized();
    await _prefs!.setString(_formattedStatusKey, formattedStatus);
  }

  // User Email Field
  static Future<String?> getUserEmailField() async {
    await _ensureInitialized();
    return _prefs!.getString(_userEmailKey);
  }

  static Future<void> setUserEmailField(String userEmail) async {
    await _ensureInitialized();
    await _prefs!.setString(_userEmailKey, userEmail);
  }

  // User Name Field
  static Future<String?> getUserNameField() async {
    await _ensureInitialized();
    return _prefs!.getString(_userNameFieldKey);
  }

  static Future<void> setUserNameField(String userName) async {
    await _ensureInitialized();
    await _prefs!.setString(_userNameFieldKey, userName);
  }

  // ==================== BULK USER DATA SETTER ====================

  /// Save complete login data from API response
  static Future<void> saveLoginData(LoginData loginData) async {
    await _ensureInitialized();

    // Save token
    if (loginData.token != null && loginData.token!.isNotEmpty) {
      await setToken(loginData.token!);
    }

    // Save email — API may return null at top level; fall back to username
    final email = loginData.email ?? loginData.userDetail?.username ?? loginData.userDetail?.userName;
    if (email != null && email.isNotEmpty) await setEmail(email);

    // Save token expiry
    if (loginData.expiry != null) await setTokenExpiry(loginData.expiry!);

    // Save user detail
    if (loginData.userDetail != null) {
      final u = loginData.userDetail!;

      // Persist the full object for later retrieval
      await setUserDetail(u);

      // Individual fields — use null-safe guards so missing fields are skipped
      if (u.id != null) await setUserId(u.id!);

      // Display name: prefer name, fall back to select2Text or firstName
      final displayName = u.name?.trim().isNotEmpty == true
          ? u.name!
          : (u.select2Text?.trim().isNotEmpty == true ? u.select2Text! : u.firstName ?? '');
      if (displayName.isNotEmpty) await setUserName(displayName);

      // Full name from select2Text
      if (u.select2Text != null && u.select2Text!.isNotEmpty) await setFullName(u.select2Text!);

      // Username / email field (login identifier)
      final usernameField = u.userName ?? u.username;
      if (usernameField != null && usernameField.isNotEmpty) await setUserNameField(usernameField);

      // Optional fields — only write if present in this API response
      if (u.role != null) await setUserRole(u.role!);
      if (u.isApproved != null) await setIsApproved(u.isApproved!);
      if (u.canAddLogs != null) await setCanAddLogs(u.canAddLogs!);
      if (u.disableNotifications != null) await setDisableNotifications(u.disableNotifications!);
      if (u.changePassword != null) await setChangePassword(u.changePassword!);
      if (u.accessCode != null) await setAccessCode(u.accessCode!);
      if (u.formattedAccessCode != null) await setFormattedAccessCode(u.formattedAccessCode!);
      if (u.formattedCanAddLogs != null) await setFormattedCanAddLogs(u.formattedCanAddLogs!);
      if (u.formattedDisableNotifications != null) await setFormattedDisableNotifications(u.formattedDisableNotifications!);
      if (u.formattedStatus != null) await setFormattedStatus(u.formattedStatus!);
      if (u.activeStatus != null) await setActiveStatus(u.activeStatus!);
      if (u.contractor != null) await setContractor(u.contractor!);
      if (u.company != null) await setCompany(u.company!);
      if (u.associations != null) await setAssociations(u.associations!);
    }
  }

  // Saved credentials for Remember Me
  static Future<String?> getSavedEmail() async {
    await _ensureInitialized();
    return _prefs!.getString(_savedEmailKey);
  }

  static Future<void> saveEmail(String email) async {
    await _ensureInitialized();
    await _prefs!.setString(_savedEmailKey, email);
  }

  static Future<String?> getSavedPassword() async {
    await _ensureInitialized();
    return _prefs!.getString(_savedPasswordKey);
  }

  static Future<void> savePassword(String password) async {
    await _ensureInitialized();
    await _prefs!.setString(_savedPasswordKey, password);
  }

  static Future<void> clearSavedCredentials() async {
    await _ensureInitialized();
    await _prefs!.remove(_savedEmailKey);
    await _prefs!.remove(_savedPasswordKey);
  }

  static Future<void> _ensureInitialized() async {
    if (_prefs == null) {
      await init();
    }
  }
}
