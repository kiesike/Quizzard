import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizzard_app/providers/auth_provider.dart';
import 'package:quizzard_app/screens/auth/login_screen.dart';
import 'package:quizzard_app/screens/admin/admin_dashboard.dart';
import 'package:quizzard_app/screens/teacher/teacher_dashboard.dart';
import 'package:quizzard_app/screens/student/student_dashboard.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: const QuizzardApp(),
    ),
  );
}

class QuizzardApp extends StatelessWidget {
  const QuizzardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quizzard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C83FD),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final auth = context.read<AuthProvider>();
    await auth.initialize();

    if (!mounted) return;

    if (auth.isLoggedIn) {
      final role = auth.role;
      if (role == 'admin') {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const AdminDashboard()));
      } else if (role == 'teacher') {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const TeacherDashboard()));
      } else if (role == 'student') {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const StudentDashboard()));
      } else {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const LoginScreen()));
      }
    } else {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF1E1E2E),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.quiz, size: 80, color: Color(0xFF7C83FD)),
            SizedBox(height: 16),
            Text(
              'Quizzard',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 24),
            CircularProgressIndicator(color: Color(0xFF7C83FD)),
          ],
        ),
      ),
    );
  }
}