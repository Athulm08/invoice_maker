import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../apps/constants.dart';
import '../../apps/routes.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _roleCtrl = TextEditingController();
  final _currentPwdCtrl = TextEditingController();
  final _newPwdCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      _nameCtrl.text = user.fullName;
      _phoneCtrl.text = user.phone;
      _roleCtrl.text = user.role;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _roleCtrl.dispose();
    _currentPwdCtrl.dispose();
    _newPwdCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('User Profile')),
        body: EmptyStateView(
          icon: Icons.person_outline,
          title: 'Not signed in',
          message: 'Sign in or create a local account to manage your user profile and password.',
          actionLabel: 'Sign In',
          onAction: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
          secondaryLabel: 'Register',
          onSecondary: () => Navigator.pushNamed(context, AppRoutes.register),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile'),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.logout, size: 18, color: AppConstants.errorColor),
            label: const Text('Logout', style: TextStyle(color: AppConstants.errorColor)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'Account Information',
            subtitle: user.email,
            child: Column(
              children: [
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _roleCtrl,
                  decoration: const InputDecoration(labelText: 'Role / Designation'),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final err = await auth.updateProfile(
                        fullName: _nameCtrl.text,
                        phone: _phoneCtrl.text,
                        role: _roleCtrl.text,
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(err ?? 'Profile updated.')),
                      );
                    },
                    child: const Text('Save Profile'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Change Password',
            child: Column(
              children: [
                TextField(
                  controller: _currentPwdCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Current Password'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _newPwdCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'New Password (min 6 chars)'),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () async {
                      final err = await auth.changePassword(
                        currentPassword: _currentPwdCtrl.text,
                        newPassword: _newPwdCtrl.text,
                      );
                      if (!context.mounted) return;
                      if (err == null) {
                        _currentPwdCtrl.clear();
                        _newPwdCtrl.clear();
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(err ?? 'Password updated.')),
                      );
                    },
                    child: const Text('Update Password'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
