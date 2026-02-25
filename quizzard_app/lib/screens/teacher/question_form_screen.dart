import 'package:flutter/material.dart';
import 'package:quizzard_app/services/teacher_service.dart';
import 'package:quizzard_app/screens/teacher/choices_screen.dart';
import 'package:quizzard_app/screens/teacher/matching_pairs_screen.dart';

class QuestionFormScreen extends StatefulWidget {
  final int quizId;
  final Map<String, dynamic>? question;
  const QuestionFormScreen({super.key, required this.quizId, this.question});

  @override
  State<QuestionFormScreen> createState() => _QuestionFormScreenState();
}

class _QuestionFormScreenState extends State<QuestionFormScreen> {
  final _formKey                 = GlobalKey<FormState>();
  final _questionTextController  = TextEditingController();
  final _correctAnswerController = TextEditingController();
  String _selectedType = 'multiple_choice';
  bool _isLoading = false;

  final List<Map<String, String>> _questionTypes = [
    {'value': 'multiple_choice',  'label': 'Multiple Choice'},
    {'value': 'true_or_false',    'label': 'True or False'},
    {'value': 'identification',   'label': 'Identification'},
    {'value': 'matching_type',    'label': 'Matching Type'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.question != null) {
      _questionTextController.text  = widget.question!['question_text'];
      _selectedType                 = widget.question!['question_type'];
      _correctAnswerController.text = widget.question!['correct_answer'] ?? '';
    }
  }

  @override
  void dispose() {
    _questionTextController.dispose();
    _correctAnswerController.dispose();
    super.dispose();
  }

  // Future<void> _save() async {
  //   if (!_formKey.currentState!.validate()) return;

  //   setState(() => _isLoading = true);

  //   final data = {
  //     'question_text': _questionTextController.text.trim(),
  //     'question_type': _selectedType,
  //     if (_selectedType == 'identification')
  //       'correct_answer': _correctAnswerController.text.trim(),
  //   };

  //   final result = await TeacherService.addQuestion(widget.quizId, data);

  //   setState(() => _isLoading = false);

  //   if (!mounted) return;

  //   if (result['success']) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('Question added successfully.'),
  //         backgroundColor: Colors.green,
  //       ),
  //     );

  //     // Navigate to choices or matching pairs screen based on type
  //     if (_selectedType == 'multiple_choice' ||
  //         _selectedType == 'true_or_false') {
  //       Navigator.pushReplacement(
  //         context,
  //         MaterialPageRoute(
  //           builder: (_) => ChoicesScreen(
  //             questionId: result['id'],
  //             questionText: result['question_text'],
  //             questionType: _selectedType,
  //           ),
  //         ),
  //       );
  //     } else if (_selectedType == 'matching_type') {
  //       Navigator.pushReplacement(
  //         context,
  //         MaterialPageRoute(
  //           builder: (_) => MatchingPairsScreen(
  //             questionId: result['id'],
  //             questionText: result['question_text'],
  //           ),
  //         ),
  //       );
  //     } else {
  //       Navigator.pop(context, true);
  //     }
  //   } else {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text(result['message'] ?? 'Failed to save question.'),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //   }
  // }
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final data = {
      'question_text': _questionTextController.text.trim(),
      'question_type': _selectedType,
      if (_selectedType == 'identification')
        'correct_answer': _correctAnswerController.text.trim(),
    };

    final result = await TeacherService.addQuestion(widget.quizId, data);

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Question added successfully.'),
          backgroundColor: Colors.green,
        ),
      );

      if (_selectedType == 'multiple_choice') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ChoicesScreen(
              questionId: result['id'],
              questionText: result['question_text'],
              questionType: _selectedType,
            ),
          ),
        );
      } else if (_selectedType == 'true_or_false') {
        // Show dialog to pick correct answer
        final correctAnswer = await showDialog<String>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF2A2A3E),
            title: const Text(
              'Which is the correct answer?',
              style: TextStyle(color: Colors.white),
            ),
            content: const Text(
              'Select the correct answer for this True or False question.',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(context, 'True'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green),
                child: const Text('True',
                    style: TextStyle(color: Colors.white)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, 'False'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red),
                child: const Text('False',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );

        if (!mounted) return;

        if (correctAnswer != null) {
          // Automatically create both True and False choices
          await TeacherService.addChoice(result['id'], {
            'choice_text': 'True',
            'is_correct':  correctAnswer == 'True',
          });
          await TeacherService.addChoice(result['id'], {
            'choice_text': 'False',
            'is_correct':  correctAnswer == 'False',
          });

          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('True/False choices created automatically.'),
              backgroundColor: Colors.green,
            ),
          );
        }

        Navigator.pop(context, true);
      } else if (_selectedType == 'matching_type') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => MatchingPairsScreen(
              questionId: result['id'],
              questionText: result['question_text'],
            ),
          ),
        );
      } else {
        Navigator.pop(context, true);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to save question.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text('Add Question',
            style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Question text field
              TextFormField(
                controller: _questionTextController,
                style: const TextStyle(color: Colors.white),
                maxLines: 3,
                decoration: _inputDecoration(
                    'Question Text', Icons.help_outline),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Question text is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Question type dropdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A3E),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedType,
                    dropdownColor: const Color(0xFF2A2A3E),
                    style: const TextStyle(color: Colors.white),
                    icon: const Icon(Icons.arrow_drop_down,
                        color: Colors.white54),
                    items: _questionTypes.map((type) {
                      return DropdownMenuItem<String>(
                        value: type['value'],
                        child: Text(type['label']!),
                      );
                    }).toList(),
                    onChanged: (value) =>
                        setState(() => _selectedType = value!),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Correct answer field (identification only)
              if (_selectedType == 'identification') ...[
                TextFormField(
                  controller: _correctAnswerController,
                  style: const TextStyle(color: Colors.white),
                  decoration:
                      _inputDecoration('Correct Answer', Icons.check_circle),
                  validator: (value) {
                    if (_selectedType == 'identification' &&
                        (value == null || value.isEmpty)) {
                      return 'Correct answer is required for identification questions';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
              ],

              // Info message
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C83FD).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: const Color(0xFF7C83FD).withOpacity(0.3)),
                ),
                child: Text(
                  _selectedType == 'multiple_choice'
                      ? 'After saving, you will be taken to add choices.'
                      : _selectedType == 'true_or_false'
                          ? 'After saving, you will be asked which answer is correct (True or False).'
                          : _selectedType == 'matching_type'
                              ? 'After saving, you will be taken to add matching pairs.'
                              : 'The correct answer will be compared case-insensitively.',
                  style: const TextStyle(
                      color: Color(0xFF7C83FD), fontSize: 13),
                ),
              ),
              const SizedBox(height: 24),

              // Save button
              ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C83FD),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Save Question',
                        style:
                            TextStyle(fontSize: 16, color: Colors.white),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white54),
      prefixIcon: Icon(icon, color: Colors.white54),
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
      errorStyle: const TextStyle(color: Colors.redAccent),
    );
  }
}