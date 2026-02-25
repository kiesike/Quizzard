import 'package:flutter/material.dart';
import 'package:quizzard_app/services/teacher_service.dart';

class ChoicesScreen extends StatefulWidget {
  final int questionId;
  final String questionText;
  final String questionType;

  const ChoicesScreen({
    super.key,
    required this.questionId,
    required this.questionText,
    required this.questionType,
  });

  @override
  State<ChoicesScreen> createState() => _ChoicesScreenState();
}

class _ChoicesScreenState extends State<ChoicesScreen> {
  List<dynamic> _choices = [];
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  final _choiceTextController = TextEditingController();
  bool _isCorrect = false;

  @override
  void initState() {
    super.initState();
    _loadChoices();
  }

  @override
  void dispose() {
    _choiceTextController.dispose();
    super.dispose();
  }

  Future<void> _loadChoices() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result =
        await TeacherService.getQuizDetail(widget.questionId);

    // We load choices by getting question detail from quiz detail
    // Instead, we just show the choices we already have locally
    // and reload after add/delete
    setState(() {
      _isLoading = false;
    });
  }

  // Future<void> _addChoice() async {
  //   if (_choiceTextController.text.trim().isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('Choice text is required.'),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //     return;
  //   }

  //   setState(() => _isSaving = true);

  //   final result = await TeacherService.addChoice(
  //     widget.questionId,
  //     {
  //       'choice_text': _choiceTextController.text.trim(),
  //       'is_correct':  _isCorrect,
  //     },
  //   );

  //   setState(() => _isSaving = false);

  //   if (!mounted) return;

  //   if (result['success']) {
  //     _choiceTextController.clear();
  //     setState(() {
  //       _isCorrect = false;
  //       _choices.add(result);
  //     });
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('Choice added successfully.'),
  //         backgroundColor: Colors.green,
  //       ),
  //     );
  //   } else {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text(result['message'] ?? 'Failed to add choice.'),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //   }
  // }

  Future<void> _addChoice() async {
    if (_choiceTextController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Choice text is required.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Prevent adding more than one correct answer for multiple choice
    if (_isCorrect && widget.questionType == 'multiple_choice') {
      final alreadyHasCorrect =
          _choices.any((c) => c['is_correct'] == true || c['is_correct'] == 1);
      if (alreadyHasCorrect) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Only one correct answer is allowed for multiple choice questions.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    setState(() => _isSaving = true);

    final result = await TeacherService.addChoice(
      widget.questionId,
      {
        'choice_text': _choiceTextController.text.trim(),
        'is_correct':  _isCorrect,
      },
    );

    setState(() => _isSaving = false);

    if (!mounted) return;

    if (result['success']) {
      _choiceTextController.clear();
      setState(() {
        _isCorrect = false;
        _choices.add(result);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Choice added successfully.'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to add choice.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteChoice(int id, String text) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3E),
        title: const Text('Delete Choice',
            style: TextStyle(color: Colors.white)),
        content: Text('Are you sure you want to delete "$text"?',
            style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style:
                ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final result = await TeacherService.deleteChoice(id);

    if (!mounted) return;

    if (result['success']) {
      setState(() => _choices.removeWhere((c) => c['id'] == id));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Choice deleted successfully.'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to delete choice.'),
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
        title: const Text('Add Choices',
            style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Done',
                style: TextStyle(color: Color(0xFF7C83FD))),
          ),
        ],
      ),
      body: Column(
        children: [
          // Question text header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF2A2A3E),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Question:',
                    style:
                        TextStyle(color: Colors.white54, fontSize: 12)),
                const SizedBox(height: 4),
                Text(widget.questionText,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14)),
              ],
            ),
          ),

          Expanded(
            child: _choices.isEmpty
                ? const Center(
                    child: Text('No choices yet. Add one below.',
                        style: TextStyle(color: Colors.white54)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _choices.length,
                    itemBuilder: (context, index) {
                      final choice = _choices[index];
                      final isCorrect = choice['is_correct'] == true ||
                          choice['is_correct'] == 1;
                      return GestureDetector(
                        onLongPress: () =>
                            _deleteChoice(choice['id'], choice['choice_text']),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2A2A3E),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isCorrect
                                  ? Colors.green.withOpacity(0.5)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isCorrect
                                    ? Icons.check_circle
                                    : Icons.cancel,
                                color: isCorrect
                                    ? Colors.green
                                    : Colors.red,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(choice['choice_text'],
                                    style: const TextStyle(
                                        color: Colors.white)),
                              ),
                              const Text('Long press\nto delete',
                                  style: TextStyle(
                                      color: Colors.white38,
                                      fontSize: 10),
                                  textAlign: TextAlign.center),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Add choice form
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFF2A2A3E),
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Add New Choice',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _choiceTextController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Choice Text',
                    labelStyle:
                        const TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: const Color(0xFF1E1E2E),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                          color: Color(0xFF7C83FD)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Switch(
                      value: _isCorrect,
                      activeColor: Colors.green,
                      onChanged: (value) =>
                          setState(() => _isCorrect = value),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isCorrect ? 'Correct Answer' : 'Wrong Answer',
                      style: TextStyle(
                        color:
                            _isCorrect ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _isSaving ? null : _addChoice,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C83FD),
                    padding:
                        const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(
                          color: Colors.white)
                      : const Text('Add Choice',
                          style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}