import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizzard_app/providers/auth_provider.dart';
import 'package:quizzard_app/screens/auth/login_screen.dart';
import 'package:quizzard_app/screens/student/available_quizzes_screen.dart';
import 'package:quizzard_app/screens/student/my_attempts_screen.dart';
import 'package:quizzard_app/screens/student/announcements_screen.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text('Student Dashboard',
            style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, ${auth.user?['name'] ?? 'Student'}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ready to take a quiz?',
              style: TextStyle(color: Colors.white54),
            ),
            const SizedBox(height: 32),
            _DashboardCard(
              icon: Icons.quiz,
              title: 'Available Quizzes',
              subtitle: 'Browse and take published quizzes',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const AvailableQuizzesScreen()),
              ),
            ),
            const SizedBox(height: 16),
            _DashboardCard(
              icon: Icons.history,
              title: 'My Results',
              subtitle: 'View your past quiz attempts',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const MyAttemptsScreen()),
              ),
            ),
            const SizedBox(height: 16),
            _DashboardCard(
              icon: Icons.announcement,
              title: 'Announcements',
              subtitle: 'View announcements from admin',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const AnnouncementsScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A3E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF7C83FD).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF7C83FD), size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                color: Colors.white54, size: 16),
          ],
        ),
      ),
    );
  }
}