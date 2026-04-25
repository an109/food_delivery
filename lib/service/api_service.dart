import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/user_model.dart';

class ApiService {
  // For Android emulator: 10.0.2.2
  // For real device: use your computer's IP (e.g., http://192.168.1.5)
  static const String baseUrl = 'http://192.168.1.10/ecommerce_api';
  // static const String baseUrl = 'http://10.0.2.2/ecommerce_api';

  // Save user after signup
  static Future<bool> saveUserAfterSignup(UserModel user) async {
    print('📡 API: Saving user to MySQL after signup');
    print('📡 API: UID: ${user.uid}, Email: ${user.email}');

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/signup'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'firebase_uid': user.uid,
          'email': user.email,
          'display_name': user.displayName,
          'phone_number': user.phoneNumber,
        }),
      );

      print('📡 API: Response status: ${response.statusCode}');
      print('📡 API: Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('❌ API Error: $e');
      return false;
    }
  }

  // Sync user after login
  static Future<UserModel?> syncUserAfterLogin() async {
    print('📡 API: Syncing user with MySQL after login');

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print('❌ API: No user logged in');
        return null;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'firebase_uid': user.uid,
          'email': user.email,
          'display_name': user.displayName ?? '',
        }),
      );

      print('📡 API: Response status: ${response.statusCode}');
      print('📡 API: Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          // Convert MySQL data to UserModel
          return UserModel(
            uid: data['user']['firebase_uid'],
            email: data['user']['email'],
            displayName: data['user']['display_name'] ?? '',
            phoneNumber: data['user']['phone_number'] ?? '',
            createdAt: DateTime.now(),
          );
        }
      }
      return null;
    } catch (e) {
      print('❌ API Error: $e');
      return null;
    }
  }

  // Get user profile
  static Future<UserModel?> getUserProfile(String firebaseUid) async {
    print('📡 API: Getting user profile from MySQL');

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/profile?uid=$firebaseUid'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return UserModel(
            uid: data['user']['firebase_uid'],
            email: data['user']['email'],
            displayName: data['user']['display_name'] ?? '',
            phoneNumber: data['user']['phone_number'] ?? '',
            createdAt: DateTime.parse(data['user']['created_at']),
          );
        }
      }
      return null;
    } catch (e) {
      print('❌ API Error: $e');
      return null;
    }
  }
}