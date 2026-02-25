import 'package:flutter/material.dart';
import 'package:quizzard_app/services/teacher_service.dart';

class QuizFormScreen extends StatefulWidget {
  final Map<String, dynamic>? quiz;
  const QuizFormScreen({super.key, this.quiz});

  @override
  State<QuizFormScreen> createState() => _QuizFormScreenState();
}

class _QuizFormScreenState extends State<QuizFormScreen> {
  final _formKey             = GlobalKey<FormState>();
  final _titleController       = TextEditingController();
  final _descriptionController = TextEditingController();
  final _passingScoreController = TextEditingController();
  bool _isLoading = false;

  bool get _isEditing => widget.quiz != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _titleController.text        = widget.quiz!['title'];
      _descriptionController.text  = widget.quiz!['description'] ?? '';
      _passingScoreController.text = widget.quiz!['passing_score'].toString();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _passingScoreController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final data = {
      'title':         _titleController.text.trim(),
      'description':   _descriptionController.text.trim(),
      'passing_score': int.tryParse(_passingScoreController.text.trim()) ?? 60,
    };

    Map<String, dynamic> result;

    if (_isEditing) {
      result = await TeacherService.updateQuiz(widget.quiz!['id'], data);
    } else {
      result = await TeacherService.createQuiz(data);
    }

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing
              ? 'Quiz updated successfully.'
              : 'Quiz created successfully.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to save quiz.'),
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
        title: Text(
          _isEditing ? 'Edit Quiz' : 'New Quiz',
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title field
              TextFormField(
                controller: _titleController,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration('Title', Icons.title),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Title is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description field
              TextFormField(
                controller: _descriptionController,
                style: const TextStyle(color: Colors.white),
                maxLines: 4,
                decoration:
                    _inputDecoration('Description (optional)', Icons.description),
              ),
              const SizedBox(height: 16),

              // Passing score field
              TextFormField(
                controller: _passingScoreController,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number,
                decoration:
                    _inputDecoration('Passing Score (1-100)', Icons.score),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Passing score is required';
                  }
                  final score = int.tryParse(value);
                  if (score == null || score < 1 || score > 100) {
                    return 'Passing score must be between 1 and 100';
                  }
                  return null;
                },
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
                    : Text(
                        _isEditing ? 'Update Quiz' : 'Create Quiz',
                        style: const TextStyle(
                            fontSize: 16, color: Colors.white),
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