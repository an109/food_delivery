import 'package:ecommerceapp/screens/payment_method_screen.dart';
import 'package:ecommerceapp/screens/setting_screen.dart';
import 'package:ecommerceapp/screens/sign_up_screen.dart';
import 'package:ecommerceapp/ui_helper/responsive_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/auth/auth_state.dart';
import '../models/user_model.dart';
import '../storage/local_storage.dart';
import 'address_screen.dart';
import 'edit_profile_Screen.dart';
import 'favourite_screen.dart';
import 'login_screen.dart';
import 'order_history_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? _user;
  bool _isLoading = true;
  File? _profileImage; // Add this for temporary profile image
  final ImagePicker _imagePicker = ImagePicker(); // Add image picker

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    print('📱 ProfileScreen: Loading user data from local storage');
    try {
      final user = await LocalStorageService().getUserData();
      setState(() {
        _user = user;
        _isLoading = false;
      });
      print('📱 ProfileScreen: User data loaded: ${user?.email}');
    } catch (e) {
      print('❌ ProfileScreen: Error loading user data: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _onRefresh() async {
    setState(() {
      _isLoading = true;
    });

    await _loadUserData();

    await Future.delayed(const Duration(milliseconds: 500)); // smooth UX
  }

  // Add method to pick image from gallery
  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _profileImage = File(image.path);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profile picture updated!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('❌ Error picking image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking image'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    print('📱 ProfileScreen: Building with BLoC');

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Profile',
          style: context.headlineSmall,
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.settings_outlined,
              size: context.responsiveIconSize(),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          print('📱 ProfileScreen: Listener received state: $state');

          if (state is Unauthenticated) {
            print('✅ ProfileScreen: Successfully logged out');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Logged out successfully'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 2),
              ),
            );
            // Navigation is handled by the BlocListener in LoginScreen/SignupScreen
          } else if (state is AuthError) {
            print('❌ ProfileScreen: Logout error: ${state.message}');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Logout failed: ${state.message}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            print('📱 ProfileScreen: BLoC state: $state');

            if (state is Authenticated) {
              print('✅ ProfileScreen: User is authenticated');

              return _buildProfileContent(context);
            } else {
              print('❌ ProfileScreen: User is NOT authenticated');
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              });

              return const SizedBox();
            }
          },
        ),
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.orange.shade700),
            SizedBox(height: context.rh(2)),
            Text(
              'Loading profile...',
              style: context.bodyMedium,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: Colors.orange.shade700,
      child: SingleChildScrollView(
        physics: context.scrollPhysics,
        child: Column(
          children: [
            // Profile Header
            Container(
              width: double.infinity,
              padding: context.responsivePadding,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(context.borderRadius * 2),
                  bottomRight: Radius.circular(context.borderRadius * 2),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Profile Image and Info
                  Row(
                    children: [
                      // Profile Picture - MODIFIED: Made it tappable
                      GestureDetector(
                        onTap: _pickImageFromGallery, // Add tap handler
                        child: Stack(
                          children: [
                            Container(
                              width: context.rw(20),
                              height: context.rw(20),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.orange.shade700,
                                  width: 3,
                                ),
                                image: DecorationImage(
                                  // MODIFIED: Use _profileImage if available
                                  image: _profileImage != null
                                      ? FileImage(_profileImage!) as ImageProvider
                                      : const NetworkImage(
                                    'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=500',
                                  ),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: EdgeInsets.all(context.rw(1)),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade700,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                                child: Icon(
                                  Icons.camera_alt,
                                  size: context.responsiveIconSize(baseSize: 16),
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: context.rw(4)),
                      // User Info - NOW WITH REAL DATA
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _user?.displayName ?? 'User Name',
                              style: context.headlineSmall,
                            ),
                            SizedBox(height: context.rh(0.5)),
                            Text(
                              _user?.email ?? 'email@example.com',
                              style: context.bodyMedium.copyWith(
                                color: Colors.grey.shade600,
                              ),
                            ),
                            SizedBox(height: context.rh(0.5)),
                            Text(
                              _user?.phoneNumber ?? '+1 234 567 8900',
                              style: context.bodyMedium.copyWith(
                                color: Colors.grey.shade600,
                              ),
                            ),
                            SizedBox(height: context.rh(1)),
                            // Edit Profile Button
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.orange.shade700,
                                  side: BorderSide(color: Colors.orange.shade700),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(context.borderRadius),
                                  ),
                                ),
                                child: Text(
                                  'Edit Profile',
                                  style: context.bodyMedium.copyWith(
                                    color: Colors.orange.shade700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: context.rh(2)),

                  // Stats Row (you can also make these dynamic if you have real data)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(context, '25', 'Orders'),
                      _buildStatItem(context, '5', 'Favorites'),
                      _buildStatItem(context, '12', 'Rewards'),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: context.rh(2)),

            // Menu Items (keep as is)
            Container(
              padding: context.responsivePadding,
              color: Colors.white,
              child: Column(
                children: [
                  _buildMenuItem(
                    context,
                    icon: Icons.shopping_bag_outlined,
                    title: 'My Orders',
                    subtitle: 'View your order history',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const OrderHistoryScreen()),
                      );
                    },
                  ),
                  _buildDivider(context),
                  _buildMenuItem(
                    context,
                    icon: Icons.favorite_outline,
                    title: 'Favorites',
                    subtitle: 'Your saved items',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const FavoritesScreen()),
                      );
                    },
                  ),
                  _buildDivider(context),
                  _buildMenuItem(
                    context,
                    icon: Icons.location_on_outlined,
                    title: 'Saved Addresses',
                    subtitle: 'Manage your delivery addresses',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AddressScreen()),
                      );
                    },
                  ),
                  _buildDivider(context),
                  _buildMenuItem(
                    context,
                    icon: Icons.payment_outlined,
                    title: 'Payment Methods',
                    subtitle: 'Add or remove payment options',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const PaymentMethodsScreen()),
                      );
                    },
                  ),

                ],
              ),
            ),
            SizedBox(height: context.rh(2)),

            // Logout Button
            Container(
              width: double.infinity,
              padding: context.responsivePadding,
              child: ElevatedButton(
                onPressed: _showLogoutDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade50,
                  foregroundColor: Colors.red,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.borderRadius),
                  ),
                  padding: EdgeInsets.symmetric(vertical: context.rh(1.5)),
                ),
                child: Text(
                  'Logout',
                  style: context.titleMedium.copyWith(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(height: context.rh(2)),
          ],
        ),
      ),
    );
  }


  Widget _buildStatItem(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: context.headlineSmall.copyWith(
            color: Colors.orange.shade700,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: context.rh(0.5)),
        Text(
          label,
          style: context.bodySmall.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        required VoidCallback onTap,
      }) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(context.rw(2)),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(context.borderRadius),
        ),
        child: Icon(
          icon,
          color: Colors.orange.shade700,
          size: context.responsiveIconSize(baseSize: 24),
        ),
      ),
      title: Text(
        title,
        style: context.titleSmall,
      ),
      subtitle: Text(
        subtitle,
        style: context.bodySmall.copyWith(
          color: Colors.grey.shade600,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: context.responsiveIconSize(baseSize: 16),
        color: Colors.grey.shade400,
      ),
      onTap: onTap,
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.rw(2)),
      child: Divider(color: Colors.grey.shade200),
    );
  }

  void _showLogoutDialog() {
    print('📱 ProfileScreen: Showing logout dialog');

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Logout',
            style: context.titleLarge,
          ),
          content: Text(
            'Are you sure you want to logout?',
            style: context.bodyMedium,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.borderRadius),
          ),
          actions: [
            TextButton(
              onPressed: () {
                print('📱 ProfileScreen: Logout cancelled');
                Navigator.pop(context);
              },
              child: Text(
                'Cancel',
                style: context.bodyMedium.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                print('📱 ProfileScreen: Logout confirmed - dispatching SignOutRequested event');
                Navigator.pop(context); // Close dialog

                // 🔥 THIS IS THE KEY CHANGE - Dispatch BLoC event
                context.read<AuthBloc>().add(SignOutRequested());

                // Show snackbar
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Logging out...'),
                    backgroundColor: Colors.orange,
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.borderRadius),
                ),
              ),
              child: Text(
                'Logout',
                style: context.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}