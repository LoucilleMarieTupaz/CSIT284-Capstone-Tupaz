import 'package:flutter/material.dart';
import 'package:capstone_tupaz/screens/admin_screen.dart';
import 'package:capstone_tupaz/screens/evaluate_screen.dart';
import 'package:capstone_tupaz/screens/profile_screen.dart';
import 'package:capstone_tupaz/screens/results_screen.dart';
import 'package:capstone_tupaz/services/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;

  Widget tabButton(String label, int index) {
    return Expanded(
      child: tab == index
          ? FilledButton(
              onPressed: () => setState(() => tab = index),
              child: Text(label),
            )
          : OutlinedButton(
              onPressed: () => setState(() => tab = index),
              child: Text(label),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = AuthService.currentUser.isAdmin;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/logo1.png',
                      width: 75,
                      height: 75,
                      fit: BoxFit.contain,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Student Feedback Form',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isAdmin
                                ? 'Manage teachers, events, and submitted feedback.'
                                : 'Rate a teacher or event. Your response is anonymous.',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                if (isAdmin) ...[
                  Row(
                    children: [
                      tabButton('Admin', 0),
                      const SizedBox(width: 8),
                      tabButton('Profile', 1),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (tab == 0) const AdminScreen() else const ProfileScreen(),
                ] else ...[
                  Row(
                    children: [
                      tabButton('Evaluate', 0),
                      const SizedBox(width: 8),
                      tabButton('Results', 1),
                      const SizedBox(width: 8),
                      tabButton('Profile', 2),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (tab == 0)
                    EvaluateScreen(
                      onSubmitted: () => setState(() => tab = 1),
                    )
                  else if (tab == 1)
                    const ResultsScreen()
                  else
                    const ProfileScreen(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}