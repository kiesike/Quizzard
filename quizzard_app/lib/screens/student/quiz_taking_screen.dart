import 'package:flutter/material.dart';
import 'package:quizzard_app/services/student_service.dart';
import 'package:quizzard_app/screens/student/quiz_result_screen.dart';

class QuizTakingScreen extends StatefulWidget {
  final int attemptId;
  final int quizId;

  const QuizTakingScreen({
    super.key,
    required this.attemptId,
    required this.quizId,
  });

  @override
  State<QuizTakingScreen> createState() => _QuizTakingScreenState();
}

class _QuizTakingScreenState extends State<QuizTakingScreen> {
  List<dynamic> _questions = [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  int _currentIndex = 0;

  // Stores answers: { question_id: answer }
  final Map<int, dynamic> _answers = {};

  // For matching type: tracks current left selection
  int? _selectedLeftIndex;
  // For matching type: stores matched pairs per question
  final Map<int, List<Map<String, String>>> _matchedPairs = {};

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

    final result = await StudentService.getQuizDetail(widget.quizId);

    setState(() {
      _isLoading = false;
      if (result['success']) {
        _questions = result['questions'] ?? [];
      } else {
        _errorMessage = result['message'] ?? 'Failed to load quiz.';
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedLeftIndex = null;
      });
    }
  }

  bool _isCurrentAnswered() {
    final question = _questions[_currentIndex];
    final id = question['id'];
    final type = question['question_type'];

    if (type == 'matching_type') {
      final pairs = _matchedPairs[id] ?? [];
      final leftSides = question['left_sides'] as List? ?? [];
      return pairs.length == leftSides.length;
    }

    return _answers.containsKey(id);
  }

  Future<void> _submitQuiz() async {
    // Build answers list
    final List<Map<String, dynamic>> answers = [];

    for (final question in _questions) {
      final id = question['id'];
      final type = question['question_type'];

      if (type == 'matching_type') {
        final pairs = _matchedPairs[id] ?? [];
        answers.add({
          'question_id': id,
          'answer': pairs,
        });
      } else {
        answers.add({
          'question_id': id,
          'answer': _answers[id]?.toString() ?? '',
        });
      }
    }

    setState(() => _isSubmitting = true);

    final result =
        await StudentService.submitQuiz(widget.attemptId, answers);

    setState(() => _isSubmitting = false);

    if (!mounted) return;

    if (result['success']) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => QuizResultScreen(result: result),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(result['message'] ?? 'Failed to submit quiz.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF1E1E2E),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF7C83FD)),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: const Color(0xFF1E1E2E),
        body: Center(
          child: Text(_errorMessage!,
              style: const TextStyle(color: Colors.redAccent)),
        ),
      );
    }

    if (_questions.isEmpty) {
      return const Scaffold(
        backgroundColor: Color(0xFF1E1E2E),
        body: Center(
          child: Text('No questions found.',
              style: TextStyle(color: Colors.white54)),
        ),
      );
    }

    final question = _questions[_currentIndex];
    final isLastQuestion = _currentIndex == _questions.length - 1;
    final isAnswered = _isCurrentAnswered();

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E2E),
        automaticallyImplyLeading: false,
        title: Text(
          'Question ${_currentIndex + 1} of ${_questions.length}',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: (_currentIndex + 1) / _questions.length,
            backgroundColor: const Color(0xFF2A2A3E),
            valueColor:
                const AlwaysStoppedAnimation<Color>(Color(0xFF7C83FD)),
            minHeight: 6,
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Question text
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A3E),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      question['question_text'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Answer input based on question type
                  _buildAnswerInput(question),
                ],
              ),
            ),
          ),

          // Bottom navigation
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF2A2A3E),
            child: isLastQuestion
                ? ElevatedButton(
                    onPressed:
                        (_isSubmitting || !isAnswered) ? null : _submitQuiz,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSubmitting
                        ? const CircularProgressIndicator(
                            color: Colors.white)
                        : const Text(
                            'Submit Quiz',
                            style: TextStyle(
                                fontSize: 16, color: Colors.white),
                          ),
                  )
                : ElevatedButton(
                    onPressed: isAnswered ? _nextQuestion : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C83FD),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Next Question',
                      style:
                          TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerInput(Map<String, dynamic> question) {
    final type = question['question_type'];
    final id = question['id'];

    switch (type) {
      case 'multiple_choice':
        return _buildMultipleChoice(question, id);
      case 'true_or_false':
        return _buildTrueFalse(question, id);
      case 'identification':
        return _buildIdentification(question, id);
      case 'matching_type':
        return _buildMatchingType(question, id);
      default:
        return const SizedBox();
    }
  }

  Widget _buildMultipleChoice(Map<String, dynamic> question, int id) {
    final choices = question['choices'] as List? ?? [];
    return Column(
      children: choices.map((choice) {
        final isSelected = _answers[id] == choice['id'];
        return GestureDetector(
          onTap: () => setState(() => _answers[id] = choice['id']),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF7C83FD).withOpacity(0.2)
                  : const Color(0xFF2A2A3E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF7C83FD)
                    : Colors.transparent,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: isSelected
                      ? const Color(0xFF7C83FD)
                      : Colors.white54,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    choice['choice_text'],
                    style: TextStyle(
                      color:
                          isSelected ? Colors.white : Colors.white70,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTrueFalse(Map<String, dynamic> question, int id) {
    final choices = question['choices'] as List? ?? [];
    return Row(
      children: choices.map((choice) {
        final isSelected = _answers[id] == choice['id'];
        final isTrue = choice['choice_text'].toString().toLowerCase() == 'true';
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _answers[id] = choice['id']),
            child: Container(
              margin: EdgeInsets.only(
                right: isTrue ? 8 : 0,
                left: isTrue ? 0 : 8,
              ),
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: isSelected
                    ? (isTrue
                        ? Colors.green.withOpacity(0.3)
                        : Colors.red.withOpacity(0.3))
                    : const Color(0xFF2A2A3E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? (isTrue ? Colors.green : Colors.red)
                      : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    isTrue ? Icons.check_circle : Icons.cancel,
                    color: isSelected
                        ? (isTrue ? Colors.green : Colors.red)
                        : Colors.white54,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    choice['choice_text'],
                    style: TextStyle(
                      color: isSelected
                          ? (isTrue ? Colors.green : Colors.red)
                          : Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildIdentification(Map<String, dynamic> question, int id) {
    return TextFormField(
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: 'Your Answer',
        labelStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: const Color(0xFF2A2A3E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF7C83FD)),
        ),
      ),
      onChanged: (value) => setState(() => _answers[id] = value),
    );
  }

  Widget _buildMatchingType(Map<String, dynamic> question, int id) {
    final leftSides =
        (question['left_sides'] as List?)?.cast<String>() ?? [];
    final rightSides =
        (question['right_sides'] as List?)?.cast<String>() ?? [];
    final matched = _matchedPairs[id] ?? [];
    final matchedLefts = matched.map((p) => p['left_side']).toSet();
    final matchedRights = matched.map((p) => p['right_side']).toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tap a left item then tap a right item to match them.',
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left column
            Expanded(
              child: Column(
                children: leftSides.asMap().entries.map((entry) {
                  final index = entry.key;
                  final left = entry.value;
                  final isMatched = matchedLefts.contains(left);
                  final isSelected = _selectedLeftIndex == index;
                  return GestureDetector(
                    onTap: isMatched
                        ? null
                        : () => setState(
                            () => _selectedLeftIndex = index),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isMatched
                            ? Colors.green.withOpacity(0.2)
                            : isSelected
                                ? const Color(0xFF7C83FD)
                                    .withOpacity(0.3)
                                : const Color(0xFF2A2A3E),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isMatched
                              ? Colors.green
                              : isSelected
                                  ? const Color(0xFF7C83FD)
                                  : Colors.transparent,
                        ),
                      ),
                      child: Text(
                        left,
                        style: TextStyle(
                          color: isMatched
                              ? Colors.green
                              : Colors.white,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(width: 12),
            // Right column
            Expanded(
              child: Column(
                children: rightSides.map((right) {
                  final isMatched = matchedRights.contains(right);
                  return GestureDetector(
                    onTap: isMatched || _selectedLeftIndex == null
                        ? null
                        : () {
                            setState(() {
                              final left =
                                  leftSides[_selectedLeftIndex!];
                              _matchedPairs[id] = [
                                ...(_matchedPairs[id] ?? []),
                                {
                                  'left_side': left,
                                  'right_side': right,
                                },
                              ];
                              _selectedLeftIndex = null;
                            });
                          },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isMatched
                            ? Colors.green.withOpacity(0.2)
                            : _selectedLeftIndex != null
                                ? Colors.orange.withOpacity(0.1)
                                : const Color(0xFF2A2A3E),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isMatched
                              ? Colors.green
                              : Colors.transparent,
                        ),
                      ),
                      child: Text(
                        right,
                        style: TextStyle(
                          color: isMatched
                              ? Colors.green
                              : Colors.white,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),

        // Matched pairs display
        if (matched.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'Matched Pairs:',
            style: TextStyle(
                color: Colors.white54,
                fontSize: 13,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...matched.map((pair) => GestureDetector(
                onTap: () {
                  setState(() {
                    _matchedPairs[id] = (_matchedPairs[id] ?? [])
                        .where((p) =>
                            p['left_side'] != pair['left_side'])
                        .toList();
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: Colors.green.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(pair['left_side'] ?? '',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 13)),
                      const Icon(Icons.arrow_forward,
                          color: Colors.green, size: 16),
                      Text(pair['right_side'] ?? '',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 13)),
                      const Icon(Icons.close,
                          color: Colors.red, size: 16),
                    ],
                  ),
                ),
              )),
          const Text(
            'Tap a matched pair to unmatch it.',
            style: TextStyle(color: Colors.white38, fontSize: 11),
          ),
        ],
      ],
    );
  }
}