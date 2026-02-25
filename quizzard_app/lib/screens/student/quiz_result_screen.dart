import 'package:flutter/material.dart';
import 'package:quizzard_app/screens/student/attempt_detail_screen.dart';
import 'package:quizzard_app/screens/student/student_dashboard.dart';

class QuizResultScreen extends StatelessWidget {
  final Map<String, dynamic> result;
  const QuizResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final score          = result['score'] ?? 0;
    final total          = result['total_questions'] ?? 0;
    final percentage     = result['percentage'] ?? 0;
    final isPassed       = result['is_passed'] == true;
    final passingScore   = result['passing_score'] ?? 0;
    final attemptId      = result['attempt_id'];

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E2E),
        automaticallyImplyLeading: false,
        title: const Text('Quiz Result',
            style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Pass or fail banner
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isPassed
                    ? Colors.green.withOpacity(0.15)
                    : Colors.red.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isPassed
                      ? Colors.green.withOpacity(0.5)
                      : Colors.red.withOpacity(0.5),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    isPassed ? Icons.emoji_events : Icons.sentiment_dissatisfied,
                    color: isPassed ? Colors.green : Colors.red,
                    size: 72,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isPassed ? 'Congratulations!' : 'Better Luck Next Time',
                    style: TextStyle(
                      color: isPassed ? Colors.green : Colors.red,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isPassed ? 'You passed the quiz!' : 'You did not pass the quiz.',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 15),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Score details
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A3E),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _ScoreRow(
                    label: 'Score',
                    value: '$score / $total',
                    color: Colors.white,
                  ),
                  const Divider(color: Colors.white24, height: 24),
                  _ScoreRow(
                    label: 'Percentage',
                    value: '$percentage%',
                    color: isPassed ? Colors.green : Colors.red,
                  ),
                  const Divider(color: Colors.white24, height: 24),
                  _ScoreRow(
                    label: 'Passing Score',
                    value: '$passingScore%',
                    color: Colors.white,
                  ),
                  const Divider(color: Colors.white24, height: 24),
                  _ScoreRow(
                    label: 'Result',
                    value: isPassed ? 'PASSED' : 'FAILED',
                    color: isPassed ? Colors.green : Colors.red,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // View detailed results button
            if (attemptId != null)
              ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AttemptDetailScreen(attemptId: attemptId),
                  ),
                ),
                icon: const Icon(Icons.list_alt, color: Colors.white),
                label: const Text('View Detailed Results',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C83FD),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            const SizedBox(height: 12),

            // Go to dashboard button
            OutlinedButton.icon(
              onPressed: () => Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                    builder: (_) => const StudentDashboard()),
                (route) => false,
              ),
              icon: const Icon(Icons.home, color: Color(0xFF7C83FD)),
              label: const Text('Go to Dashboard',
                  style: TextStyle(
                      color: Color(0xFF7C83FD), fontSize: 16)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF7C83FD)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ScoreRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                color: Colors.white54, fontSize: 15)),
        Text(value,
            style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.bold)),
      ],
    );
  }
}