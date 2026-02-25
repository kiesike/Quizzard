import 'package:flutter/material.dart';
import 'package:quizzard_app/services/student_service.dart';
import 'package:quizzard_app/screens/student/quiz_taking_screen.dart';

class QuizDetailScreen extends StatefulWidget {
  final Map<String, dynamic> quiz;
  const QuizDetailScreen({super.key, required this.quiz});

  @override
  State<QuizDetailScreen> createState() => _QuizDetailScreenState();
}

class _QuizDetailScreenState extends State<QuizDetailScreen> {
  bool _isStarting = false;

  Future<void> _startQuiz() async {
    setState(() => _isStarting = true);

    final result = await StudentService.startQuiz(widget.quiz['id']);

    setState(() => _isStarting = false);

    if (!mounted) return;

    if (result['success']) {
      final quizDetail =
          await StudentService.getQuizDetail(widget.quiz['id']);

      if (!mounted) return;

      if (quizDetail['success']) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => QuizTakingScreen(
              attemptId: result['id'] as int,
              quizId: widget.quiz['id'] as int,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                quizDetail['message'] ?? 'Failed to load quiz questions.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to start quiz.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final quiz = widget.quiz;

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text('Quiz Detail',
            style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Quiz info card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A3E),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quiz['title'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.person_outline,
                          color: Colors.white54, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        quiz['teacher_name'] ?? 'Unknown Teacher',
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 14),
                      ),
                    ],
                  ),
                  if (quiz['description'] != null &&
                      quiz['description'].toString().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      quiz['description'],
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 14),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatItem(
                        icon: Icons.question_answer_outlined,
                        label: 'Questions',
                        value: '${quiz['question_count'] ?? 0}',
                      ),
                      _StatItem(
                        icon: Icons.score,
                        label: 'Passing Score',
                        value: '${quiz['passing_score']}%',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Instructions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF7C83FD).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: const Color(0xFF7C83FD).withOpacity(0.3)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Instructions',
                    style: TextStyle(
                      color: Color(0xFF7C83FD),
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Answer all questions to complete the quiz.\n'
                    '• You cannot go back once you answer a question.\n'
                    '• Your score will be shown after submission.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Start button
            ElevatedButton(
              onPressed: _isStarting ? null : _startQuiz,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C83FD),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isStarting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Start Quiz',
                      style:
                          TextStyle(fontSize: 18, color: Colors.white),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF7C83FD), size: 28),
        const SizedBox(height: 8),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label,
            style:
                const TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    );
  }
}