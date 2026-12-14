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

                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Student Feedback Form',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Rate a teacher or event. '
                            'Your response is anonymous.',
                            style: TextStyle(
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

                Row(
                  children: [
                    tabButton('Evaluate', 0),
                    const SizedBox(width: 8),
                    tabButton('Results', 1),
                    const SizedBox(width: 8),
                    tabButton('Profile', 2),
                    if (AuthService.currentUser.isAdmin) ...[
                      const SizedBox(width: 8),
                      tabButton('Admin', 3),
                    ],
                  ],
                ),

                const SizedBox(height: 16),

                if (tab == 0)
                  EvaluateScreen(
                    onSubmitted: () => setState(() => tab = 1),
                  )
                else if (tab == 1)
                  const ResultsScreen()
                else if (tab == 2)
                  const ProfileScreen()
                else
                  const AdminScreen(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}