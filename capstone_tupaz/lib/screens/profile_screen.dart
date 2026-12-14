import 'package:flutter/material.dart';
import 'package:capstone_tupaz/screens/login_screen.dart';
import 'package:capstone_tupaz/services/auth_service.dart';
import 'package:capstone_tupaz/services/review_service.dart';
import 'package:capstone_tupaz/services/target_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _signOut(BuildContext context) {
    AuthService.logout();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: colorScheme.primaryContainer,
                  child: Text(
                    _initials(user.name),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.email,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Chip(
                        label: Text(user.roleLabel),
                        visualDensity: VisualDensity.compact,
                        avatar: Icon(
                          user.isAdmin
                              ? Icons.admin_panel_settings_outlined
                              : Icons.person_outline,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              if (user.idNumber.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('ID Number'),
                  subtitle: Text(user.idNumber),
                ),
              if (user.department.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.school_outlined),
                  title: const Text('Department / Program'),
                  subtitle: Text(user.department),
                ),
              if (!user.isAdmin)
                ListTile(
                  leading: const Icon(Icons.rate_review_outlined),
                  title: const Text('Evaluations Submitted (This Session)'),
                  trailing: Text(
                    '${ReviewService.myIds.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ListTile(
                leading: const Icon(Icons.list_alt_outlined),
                title: const Text('Available Teachers & Events'),
                trailing: Text(
                  '${TargetService.targets.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Anonymity Status'),
                subtitle: Text(
                  user.isAnonymous
                      ? 'Submitting feedback anonymously'
                      : 'Signed in; submitted ratings remain anonymous',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => _signOut(context),
          icon: const Icon(Icons.logout),
          label: const Text('Sign Out / Switch Account'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ],
    );
  }
}
