import 'package:firebase_auth/firebase_auth.dart';
import '../../models/user_model.dart';
import '../service/api_service.dart';
import '../storage/local_storage.dart';

class AuthRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final LocalStorageService _storage = LocalStorageService();

  // Stream of user changes
  Stream<User?> get user {
    print('📡 AuthRepository: Setting up auth state change stream');
    return _firebaseAuth.authStateChanges();
  }

  // Get current user
  User? get currentUser {
    final user = _firebaseAuth.currentUser;
    print('👤 AuthRepository: Getting current user: ${user?.email ?? 'null'}');
    return user;
  }

  // Sign Up with Email & Password
  Future<UserModel?> signUp({
    required String email,
    required String password,
    required String displayName,
    required String phoneNumber,
  }) async {
    print('📝 AuthRepository: ===== SIGN UP STARTED =====');
    print('📝 AuthRepository: Email: $email');
    print('📝 AuthRepository: Display Name: $displayName');
    print('📝 AuthRepository: Phone Number: $phoneNumber');

    try {
      // 1. Create user in Firebase Auth
      print('📝 AuthRepository: Step 1 - Creating user in Firebase Auth...');
      UserCredential result = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      print('✅ AuthRepository: User created in Auth successfully');
      print('✅ AuthRepository: User UID: ${result.user!.uid}');

      // 2. Update display name
      print('📝 AuthRepository: Step 2 - Updating display name...');
      await result.user?.updateDisplayName(displayName);
      await result.user?.reload();
      print('✅ AuthRepository: Display name updated to: $displayName');

      // 3. Create user model
      UserModel userModel = UserModel(
        uid: result.user!.uid,
        email: email,
        displayName: displayName,
        phoneNumber: phoneNumber,
        createdAt: DateTime.now(),
      );

      // 4. Save to MySQL (instead of Firestore)
      print('📝 AuthRepository: Step 3 - Saving user to MySQL...');
      bool saved = await ApiService.saveUserAfterSignup(userModel);
      await saveUserToLocal(userModel, rememberMe: false);

      if (saved) {
        print('✅ AuthRepository: User saved to MySQL successfully');
      } else {
        print('⚠️ AuthRepository: Failed to save to MySQL, but Firebase Auth successful');
      }

      print('✅ AuthRepository: ===== SIGN UP COMPLETED SUCCESSFULLY =====');
      return userModel;

    } on FirebaseAuthException catch (e) {
      print('❌ AuthRepository: ===== FIREBASE AUTH EXCEPTION =====');
      print('❌ AuthRepository: Error Code: ${e.code}');
      print('❌ AuthRepository: Error Message: ${e.message}');
      throw _handleAuthException(e);

    } catch (e, stackTrace) {
      print('❌ AuthRepository: ===== UNEXPECTED EXCEPTION =====');
      print('❌ AuthRepository: Error: $e');
      print('❌ AuthRepository: Stack Trace: $stackTrace');
      throw Exception('Sign up failed: $e');
    }
  }

  Future<UserModel?> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    print('📝 AuthRepository: ===== SIGN IN STARTED =====');

    try {
      await _storage.init();

      // 1. Sign in with Firebase Auth
      print('📝 AuthRepository: Step 1 - Signing in with Firebase Auth...');
      UserCredential result = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      print('✅ AuthRepository: Firebase Auth sign in successful');

      // 🔥 TEMPORARY FIX: Skip MySQL sync for now
      print('⚠️ AuthRepository: SKIPPING MySQL sync for testing');

      // Create UserModel directly from Firebase
      UserModel userModel = UserModel(
        uid: result.user!.uid,
        email: result.user!.email!,
        displayName: result.user!.displayName ?? '',
        phoneNumber: '',
        createdAt: DateTime.now(),
      );

      // Save to local storage
      print('📝 AuthRepository: Saving to local storage...');
      await _storage.saveUserData(userModel, rememberMe: rememberMe);

      if (rememberMe) {
        await _storage.savePassword(password);
      }

      print('✅ AuthRepository: ===== SIGN IN COMPLETED SUCCESSFULLY =====');
      return userModel;

    } catch (e) {
      print('❌ AuthRepository: Sign in failed: $e');
      rethrow;
    }
  }

  // // Sign In with Email & Password
  // Future<UserModel?> signIn({
  //   required String email,
  //   required String password,
  //   required bool rememberMe,
  // }) async {
  //   print('📝 AuthRepository: ===== SIGN IN STARTED =====');
  //   print('📝 AuthRepository: Email: $email, Remember Me: $rememberMe');
  //
  //   try {
  //     // 🔥 IMPORTANT: Initialize storage first
  //     await _storage.init();
  //
  //     // 1. Sign in with Firebase Auth
  //     print('📝 AuthRepository: Step 1 - Signing in with Firebase Auth...');
  //     UserCredential result = await _firebaseAuth.signInWithEmailAndPassword(
  //       email: email,
  //       password: password,
  //     );
  //     print('✅ AuthRepository: Firebase Auth sign in successful');
  //     print('✅ AuthRepository: User UID: ${result.user!.uid}');
  //
  //     // 2. Sync with MySQL
  //     print('📝 AuthRepository: Step 2 - Syncing with MySQL...');
  //     UserModel? userModel = await ApiService.syncUserAfterLogin();
  //
  //     if (userModel != null) {
  //       print('✅ AuthRepository: User data synced from MySQL');
  //       print('  - Name: ${userModel.displayName}');
  //       print('  - Email: ${userModel.email}');
  //       print('  - Phone: ${userModel.phoneNumber}');
  //     } else {
  //       print('⚠️ AuthRepository: User not found in MySQL, creating from Firebase...');
  //       userModel = UserModel(
  //         uid: result.user!.uid,
  //         email: result.user!.email!,
  //         displayName: result.user!.displayName ?? '',
  //         phoneNumber: '',
  //         createdAt: DateTime.now(),
  //       );
  //       await ApiService.saveUserAfterSignup(userModel);
  //     }
  //
  //     // 🔥 FIX: Save to local storage ONCE with clear verification
  //     print('📝 AuthRepository: 🔥 ATTEMPTING TO SAVE TO LOCAL STORAGE 🔥');
  //     await _storage.saveUserData(userModel, rememberMe: rememberMe);
  //
  //     // Verify the save worked
  //     final bool isLoggedIn = _storage.isLoggedIn();
  //     print('📝 AuthRepository: 🔥 VERIFICATION - isLoggedIn after save: $isLoggedIn');
  //
  //     if (rememberMe) {
  //       await _storage.savePassword(password);
  //       print('✅ AuthRepository: Password saved locally');
  //     }
  //
  //     // Double-check by trying to get the data back
  //     final savedUser = await _storage.getUserData();
  //     print('📝 AuthRepository: 🔥 VERIFICATION - Retrieved user after save: ${savedUser?.email}');
  //
  //     print('✅ AuthRepository: ===== SIGN IN COMPLETED SUCCESSFULLY =====');
  //     return userModel;
  //
  //   } on FirebaseAuthException catch (e) {
  //     print('❌ AuthRepository: ===== FIREBASE AUTH EXCEPTION =====');
  //     throw _handleAuthException(e);
  //   } catch (e, stackTrace) {
  //     print('❌ AuthRepository: ===== UNEXPECTED EXCEPTION =====');
  //     print('❌ AuthRepository: Error: $e');
  //     print('❌ AuthRepository: Stack Trace: $stackTrace');
  //     throw Exception('Sign in failed: $e');
  //   }
  // }

  // Sign Out
  Future<void> signOut() async {
    print('📝 AuthRepository: ===== SIGN OUT STARTED =====');
    final currentUserEmail = _firebaseAuth.currentUser?.email;
    print('📝 AuthRepository: Current user: $currentUserEmail');

    try {
      print('📝 AuthRepository: Signing out...');
      await _firebaseAuth.signOut();
      await clearLocalUserData();
      print('✅ AuthRepository: Sign out successful');
      print('✅ AuthRepository: ===== SIGN OUT COMPLETED =====');
    } catch (e, stackTrace) {
      print('❌ AuthRepository: Sign out error: $e');
      print('❌ AuthRepository: Stack Trace: $stackTrace');
      rethrow;
    }
  }

  // Optional: Get user data from MySQL
  Future<UserModel?> getUserData(String uid) async {
    print('📝 AuthRepository: Getting user data from MySQL: $uid');
    try {
      return await ApiService.getUserProfile(uid);
    } catch (e) {
      print('❌ AuthRepository: Error getting user data: $e');
      return null;
    }
  }


  // Add these new methods to AuthRepository class

  /// Check if user is logged in (for splash screen)
  Future<bool> isUserLoggedIn() async {
    print('📝 AuthRepository: Checking if user is logged in locally');
    try {
      return await _storage.isLoggedIn();
    } catch (e) {
      print('❌ AuthRepository: Error checking login status: $e');
      return false;
    }
  }

  /// Get saved credentials for auto-fill
  Map<String, String?> getSavedCredentials() {
    print('📝 AuthRepository: Getting saved credentials');
    try {
      return _storage.getSavedCredentials();
    } catch (e) {
      print('❌ AuthRepository: Error getting credentials: $e');
      return {'email': null, 'password': null};
    }
  }

  /// Save user data to local storage after login/signup
  Future<void> saveUserToLocal(UserModel user, {bool rememberMe = false}) async {
    print('📝 AuthRepository: Saving user to local storage');
    try {
      await _storage.saveUserData(user, rememberMe: rememberMe);
      print('✅ AuthRepository: User saved to local storage');
    } catch (e) {
      print('❌ AuthRepository: Error saving to local storage: $e');
    }
  }

  /// Save password if remember me is checked
  Future<void> savePasswordLocally(String password) async {
    print('📝 AuthRepository: Saving password locally');
    try {
      await _storage.savePassword(password);
    } catch (e) {
      print('❌ AuthRepository: Error saving password: $e');
    }
  }

  /// Clear user data on logout
  Future<void> clearLocalUserData() async {
    print('📝 AuthRepository: Clearing local user data');
    try {
      await _storage.clearUserData();
    } catch (e) {
      print('❌ AuthRepository: Error clearing data: $e');
    }
  }

  // Handle Firebase Auth Exceptions
  String _handleAuthException(FirebaseAuthException e) {
    print('📝 AuthRepository: Handling FirebaseAuthException: ${e.code}');

    String message;
    switch (e.code) {
      case 'weak-password':
        message = 'The password provided is too weak.';
        break;
      case 'email-already-in-use':
        message = 'An account already exists with this email.';
        break;
      case 'user-not-found':
        message = 'No user found with this email.';
        break;
      case 'wrong-password':
        message = 'Wrong password provided.';
        break;
      case 'invalid-email':
        message = 'The email address is badly formatted.';
        break;
      case 'user-disabled':
        message = 'This user has been disabled.';
        break;
      case 'too-many-requests':
        message = 'Too many failed login attempts. Try again later.';
        break;
      case 'network-request-failed':
        message = 'Network error. Check your internet connection.';
        break;
      default:
        message = 'Authentication failed: ${e.message}';
    }

    return message;
  }
}