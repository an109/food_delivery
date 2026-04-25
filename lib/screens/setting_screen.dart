import 'package:ecommerceapp/ui_helper/responsive_extension.dart';
import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  bool _locationServices = true;
  String _selectedLanguage = 'English';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Settings',
          style: context.headlineSmall,
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: context.responsiveIconSize(),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        physics: context.scrollPhysics,
        children: [
          // Account Settings
          _buildSectionHeader(context, 'Account'),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _buildSwitchTile(
                  context,
                  icon: Icons.notifications_outlined,
                  title: 'Push Notifications',
                  subtitle: 'Receive order updates and offers',
                  value: _notificationsEnabled,
                  onChanged: (value) {
                    setState(() {
                      _notificationsEnabled = value;
                    });
                  },
                ),
                _buildDivider(context),
                _buildTile(
                  context,
                  icon: Icons.language,
                  title: 'Language',
                  subtitle: _selectedLanguage,
                  onTap: () {
                    _showLanguageDialog();
                  },
                ),
                _buildDivider(context),
                _buildTile(
                  context,
                  icon: Icons.location_on_outlined,
                  title: 'Location',
                  subtitle: 'Set your default delivery location',
                  onTap: () {
                    // Navigate to location settings
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: context.rh(2)),

          // Preferences
          _buildSectionHeader(context, 'Preferences'),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _buildSwitchTile(
                  context,
                  icon: Icons.dark_mode_outlined,
                  title: 'Dark Mode',
                  subtitle: 'Switch to dark theme',
                  value: _darkModeEnabled,
                  onChanged: (value) {
                    setState(() {
                      _darkModeEnabled = value;
                    });
                  },
                ),
                _buildDivider(context),
                _buildSwitchTile(
                  context,
                  icon: Icons.location_searching,
                  title: 'Location Services',
                  subtitle: 'Allow app to access your location',
                  value: _locationServices,
                  onChanged: (value) {
                    setState(() {
                      _locationServices = value;
                    });
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: context.rh(2)),

          // App Settings
          _buildSectionHeader(context, 'App Settings'),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _buildTile(
                  context,
                  icon: Icons.storage,
                  title: 'Clear Cache',
                  subtitle: 'Free up storage space',
                  onTap: () {
                    _showClearCacheDialog(context);
                  },
                ),
                _buildDivider(context),
                _buildTile(
                  context,
                  icon: Icons.info_outline,
                  title: 'App Version',
                  subtitle: 'Version 1.0.0',
                  onTap: () {},
                  showArrow: false,
                ),
                _buildDivider(context),
                _buildTile(
                  context,
                  icon: Icons.policy,
                  title: 'Terms & Conditions',
                  subtitle: 'Read our terms and conditions',
                  onTap: () {
                    // Navigate to terms screen
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: context.rh(2)),

          // Delete Account
          Container(
            margin: context.responsivePadding,
            child: TextButton(
              onPressed: _showDeleteAccountDialog,
              child: Text(
                'Delete Account',
                style: context.bodyMedium.copyWith(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(height: context.rh(2)),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: EdgeInsets.all(context.rw(4)),
      child: Text(
        title,
        style: context.titleSmall.copyWith(
          color: Colors.grey.shade700,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTile(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        required VoidCallback onTap,
        bool showArrow = true,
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
          size: context.responsiveIconSize(baseSize: 20),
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
      trailing: showArrow
          ? Icon(
        Icons.arrow_forward_ios,
        size: context.responsiveIconSize(baseSize: 16),
        color: Colors.grey.shade400,
      )
          : null,
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        required bool value,
        required ValueChanged<bool> onChanged,
      }) {
    return SwitchListTile(
      secondary: Container(
        padding: EdgeInsets.all(context.rw(2)),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(context.borderRadius),
        ),
        child: Icon(
          icon,
          color: Colors.orange.shade700,
          size: context.responsiveIconSize(baseSize: 20),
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
      value: value,
      onChanged: onChanged,
      activeColor: Colors.orange.shade700,
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: context.rw(18)),
      child: Divider(color: Colors.grey.shade200),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Select Language',
            style: context.titleLarge,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text('English'),
                onTap: () {
                  setState(() {
                    _selectedLanguage = 'English';
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: Text('Spanish'),
                onTap: () {
                  setState(() {
                    _selectedLanguage = 'Spanish';
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: Text('French'),
                onTap: () {
                  setState(() {
                    _selectedLanguage = 'French';
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Clear Cache',
            style: context.titleLarge,
          ),
          content: Text(
            'Are you sure you want to clear the app cache? This will free up storage space.',
            style: context.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Cache cleared successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade700,
              ),
              child: Text(
                'Clear',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Delete Account',
            style: context.titleLarge,
          ),
          content: Text(
            'Are you sure you want to delete your account? This action cannot be undone.',
            style: context.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // Delete account logic
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Account deleted successfully'),
                    backgroundColor: Colors.red,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: Text(
                'Delete',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}