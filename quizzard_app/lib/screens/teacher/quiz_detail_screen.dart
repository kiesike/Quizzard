import 'package:flutter/material.dart';
import 'package:quizzard_app/services/teacher_service.dart';
import 'package:quizzard_app/screens/teacher/quiz_form_screen.dart';
import 'package:quizzard_app/screens/teacher/question_form_screen.dart';
import 'package:quizzard_app/screens/teacher/quiz_results_screen.dart';

class QuizDetailScreen extends StatefulWidget {
  final int quizId;
  const QuizDetailScreen({super.key, required this.quizId});

  @override
  State<QuizDetailScreen> createState() => _QuizDetailScreenState();
}

class _QuizDetailScreenState extends State<QuizDetailScreen> {
  Map<String, dynamic>? _quiz;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await TeacherService.getQuizDetail(widget.quizId);

    setState(() {
      _isLoading = false;
      if (result['success']) {
        _quiz = result;
      } else {
        _errorMessage = result['message'] ?? 'Failed to load quiz.';
      }
    });
  }

  Future<void> _togglePublish() async {
    if (_quiz == null) return;
    final isPublished = _quiz!['is_published'] == true;

    final result = isPublished
        ? await TeacherService.unpublishQuiz(widget.quizId)
        : await TeacherService.publishQuiz(widget.quizId);

    if (!mounted) return;

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isPublished
              ? 'Quiz unpublished successfully.'
              : 'Quiz published successfully.'),
          backgroundColor: Colors.green,
        ),
      );
      _loadQuiz();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to update quiz status.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteQuestion(int questionId, String questionText) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3E),
        title: const Text('Delete Question',
            style: TextStyle(color: Colors.white)),
        content: Text('Are you sure you want to delete this question?',
            style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final result = await TeacherService.deleteQuestion(questionId);

    if (!mounted) return;

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Question deleted successfully.'),
          backgroundColor: Colors.green,
        ),
      );
      _loadQuiz();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to delete question.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _questionTypeLabel(String type) {
    switch (type) {
      case 'multiple_choice':
        return 'Multiple Choice';
      case 'true_or_false':
        return 'True or False';
      case 'identification':
        return 'Identification';
      case 'matching_type':
        return 'Matching Type';
      default:
        return type;
    }
  }

  Color _questionTypeColor(String type) {
    switch (type) {
      case 'multiple_choice':
        return Colors.blue;
      case 'true_or_false':
        return Colors.green;
      case 'identification':
        return Colors.orange;
      case 'matching_type':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text('Quiz Detail',
            style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_quiz != null)
            IconButton(
              icon: const Icon(Icons.bar_chart, color: Colors.white),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      QuizResultsScreen(quizId: widget.quizId),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadQuiz,
          ),
        ],
      ),
      floatingActionButton: _quiz != null
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF7C83FD),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        QuestionFormScreen(quizId: widget.quizId),
                  ),
                );
                if (result == true) _loadQuiz();
              },
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF7C83FD)),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline,
                color: Colors.redAccent, size: 48),
            const SizedBox(height: 16),
            Text(_errorMessage!,
                style: const TextStyle(color: Colors.redAccent)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadQuiz,
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C83FD)),
              child: const Text('Retry',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    final quiz = _quiz!;
    final questions = quiz['questions'] as List? ?? [];
    final isPublished = quiz['is_published'] == true;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quiz info card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A3E),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        quiz['title'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isPublished
                            ? Colors.green.withOpacity(0.2)
                            : Colors.orange.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isPublished ? 'Published' : 'Draft',
                        style: TextStyle(
                          color: isPublished ? Colors.green : Colors.orange,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (quiz['description'] != null &&
                    quiz['description'].toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    quiz['description'],
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 14),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.score,
                        color: Colors.white54, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'Passing Score: ${quiz['passing_score']}%',
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 13),
                    ),
                    const SizedBox(width: 16),
                    const Icon(Icons.question_answer,
                        color: Colors.white54, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${questions.length} Questions',
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => QuizFormScreen(quiz: quiz),
                            ),
                          );
                          if (result == true) _loadQuiz();
                        },
                        icon: const Icon(Icons.edit, size: 16),
                        label: const Text('Edit'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7C83FD),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _togglePublish,
                        icon: Icon(
                          isPublished ? Icons.unpublished : Icons.publish,
                          size: 16,
                        ),
                        label: Text(isPublished ? 'Unpublish' : 'Publish'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isPublished
                              ? Colors.orange
                              : Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Questions section
          const Text(
            'Questions',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          if (questions.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.help_outline,
                        color: Colors.white54, size: 48),
                    SizedBox(height: 12),
                    Text('No questions yet.',
                        style: TextStyle(
                            color: Colors.white54, fontSize: 16)),
                    SizedBox(height: 8),
                    Text('Tap + to add a question.',
                        style: TextStyle(
                            color: Colors.white38, fontSize: 14)),
                  ],
                ),
              ),
            )
          else
            ...questions.asMap().entries.map((entry) {
              final index = entry.key;
              final question = entry.value;
              final type = question['question_type'] ?? '';

              return GestureDetector(
                onLongPress: () =>
                    _deleteQuestion(question['id'], question['question_text']),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A3E),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C83FD).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Color(0xFF7C83FD),
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              question['question_text'],
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 14),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _questionTypeColor(type)
                                    .withOpacity(0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                _questionTypeLabel(type),
                                style: TextStyle(
                                  color: _questionTypeColor(type),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Text(
                        'Long press\nto delete',
                        style: TextStyle(
                            color: Colors.white38, fontSize: 10),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}