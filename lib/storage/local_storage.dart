import 'package:shared_preferences/shared_preferences.dart';
import '../../models/user_model.dart';

class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  static const String _keyUserLoggedIn = 'user_logged_in';
  static const String _keyUserUid = 'user_uid';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserDisplayName = 'user_display_name';
  static const String _keyUserPhoneNumber = 'user_phone_number';
  static const String _keyRememberMe = 'remember_me';
  static const String _keyUserPassword = 'user_password'; // Only if remember me is true
  static const String _keyLastLoginTime = 'last_login_time';

  late SharedPreferences _prefs;

  // Initialize SharedPreferences
  Future<void> init() async {
    print('📦 LocalStorage: Initializing SharedPreferences');
    _prefs = await SharedPreferences.getInstance();
    print('📦 LocalStorage: Initialized successfully');
  }

  // Save user data after login/signup
  Future<void> saveUserData(UserModel user, {bool rememberMe = false}) async {
    print('📦 LocalStorage: ===== SAVING USER DATA =====');
    print('📦 LocalStorage: Email: ${user.email}');
    print('📦 LocalStorage: Display Name: ${user.displayName}');
    print('📦 LocalStorage: Phone: ${user.phoneNumber}');
    print('📦 LocalStorage: Remember Me: $rememberMe');


    await _prefs.setBool(_keyUserLoggedIn, true);
    await _prefs.setString(_keyUserUid, user.uid);
    await _prefs.setString(_keyUserEmail, user.email ?? '');
    await _prefs.setString(_keyUserDisplayName, user.displayName ?? '');
    await _prefs.setString(_keyUserPhoneNumber, user.phoneNumber ?? '');
    await _prefs.setString(_keyLastLoginTime, DateTime.now().toIso8601String());
    await _prefs.setBool(_keyRememberMe, rememberMe);

    final savedEmail = _prefs.getString(_keyUserEmail);
    final savedName = _prefs.getString(_keyUserDisplayName);
    final savedPhone = _prefs.getString(_keyUserPhoneNumber);

    print('📦 LocalStorage: ✅ VERIFICATION - Saved data:');
    print('  - Email: $savedEmail');
    print('  - Name: $savedName');
    print('  - Phone: $savedPhone');

    print('📦 LocalStorage: User data saved successfully');
    print('  - UID: ${user.uid}');
    print('  - Email: ${user.email}');
    print('  - Remember Me: $rememberMe');
  }

  // Save password if remember me is checked
  Future<void> savePassword(String password) async {
    bool rememberMe = _prefs.getBool(_keyRememberMe) ?? false;
    if (rememberMe) {
      print('📦 LocalStorage: Saving password (remember me enabled)');
      await _prefs.setString(_keyUserPassword, password);
    }
  }

  // Get saved user data
  // Get saved user data
  Future<UserModel?> getUserData() async {
    print('📦 LocalStorage: ===== GETTING USER DATA =====');

    bool isLoggedIn = _prefs.getBool(_keyUserLoggedIn) ?? false;
    print('📦 LocalStorage: isLoggedIn: $isLoggedIn');

    if (!isLoggedIn) {
      print('📦 LocalStorage: No logged in user found');
      return null;
    }

    String? uid = _prefs.getString(_keyUserUid);
    String? email = _prefs.getString(_keyUserEmail);
    String? displayName = _prefs.getString(_keyUserDisplayName);
    String? phoneNumber = _prefs.getString(_keyUserPhoneNumber);

    print('📦 LocalStorage: Retrieved from storage:');
    print('  - UID: $uid');
    print('  - Email: $email');
    print('  - Name: $displayName');
    print('  - Phone: $phoneNumber');

    if (uid == null || email == null) {
      print('📦 LocalStorage: Incomplete user data found');
      return null;
    }

    final user = UserModel(
      uid: uid,
      email: email,
      displayName: displayName ?? '',
      phoneNumber: phoneNumber ?? '',
      createdAt: DateTime.now(),
    );

    print('📦 LocalStorage: Returning UserModel:');
    print('  - Email: ${user.email}');
    print('  - Name: ${user.displayName}');
    print('  - Phone: ${user.phoneNumber}');

    return user;
  }

  // Get saved credentials for auto-fill
  Map<String, String?> getSavedCredentials() {
    String? email = _prefs.getString(_keyUserEmail);
    String? password = _prefs.getString(_keyUserPassword);
    bool rememberMe = _prefs.getBool(_keyRememberMe) ?? false;

    print('📦 LocalStorage: Getting saved credentials');
    print('  - Email: ${email ?? 'not saved'}');
    print('  - Password: ${password != null ? 'saved' : 'not saved'}');
    print('  - Remember Me: $rememberMe');

    return {
      'email': rememberMe ? email : null,  // ✅ Returns String? which is correct
      'password': rememberMe ? password : null,  // ✅ Returns String? which is correct
    };
  }

  // Check if user is logged in
  bool isLoggedIn() {
    bool loggedIn = _prefs.getBool(_keyUserLoggedIn) ?? false;
    print('📦 LocalStorage: User logged in status: $loggedIn');
    return loggedIn;
  }

  // Clear user data on logout
  Future<void> clearUserData() async {
    print('📦 LocalStorage: Clearing user data');

    bool rememberMe = _prefs.getBool(_keyRememberMe) ?? false;

    // Clear all user data
    await _prefs.remove(_keyUserLoggedIn);
    await _prefs.remove(_keyUserUid);
    await _prefs.remove(_keyUserEmail);
    await _prefs.remove(_keyUserDisplayName);
    await _prefs.remove(_keyUserPhoneNumber);
    await _prefs.remove(_keyLastLoginTime);

    // Clear password only if remember me is false
    if (!rememberMe) {
      await _prefs.remove(_keyUserPassword);
      await _prefs.remove(_keyRememberMe);
    }

    print('📦 LocalStorage: User data cleared');
  }

  // Clear all data (for complete logout)
  Future<void> clearAllData() async {
    print('📦 LocalStorage: Clearing ALL data');
    await _prefs.clear();
  }

  // Get last login time
  DateTime? getLastLoginTime() {
    String? timeString = _prefs.getString(_keyLastLoginTime);
    if (timeString != null) {
      return DateTime.parse(timeString);
    }
    return null;
  }

  // Update user profile locally
  Future<void> updateUserProfile({
    String? displayName,
    String? phoneNumber,
  }) async {
    print('📦 LocalStorage: Updating user profile');

    if (displayName != null) {
      await _prefs.setString(_keyUserDisplayName, displayName);
      print('  - Updated display name: $displayName');
    }

    if (phoneNumber != null) {
      await _prefs.setString(_keyUserPhoneNumber, phoneNumber);
      print('  - Updated phone number: $phoneNumber');
    }
  }
}