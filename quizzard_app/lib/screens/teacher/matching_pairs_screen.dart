import 'package:flutter/material.dart';
import 'package:quizzard_app/services/teacher_service.dart';

class MatchingPairsScreen extends StatefulWidget {
  final int questionId;
  final String questionText;

  const MatchingPairsScreen({
    super.key,
    required this.questionId,
    required this.questionText,
  });

  @override
  State<MatchingPairsScreen> createState() => _MatchingPairsScreenState();
}

class _MatchingPairsScreenState extends State<MatchingPairsScreen> {
  List<dynamic> _pairs = [];
  bool _isSaving = false;

  final _leftSideController  = TextEditingController();
  final _rightSideController = TextEditingController();

  @override
  void dispose() {
    _leftSideController.dispose();
    _rightSideController.dispose();
    super.dispose();
  }

  Future<void> _addPair() async {
    if (_leftSideController.text.trim().isEmpty ||
        _rightSideController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Both left and right sides are required.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final result = await TeacherService.addMatchingPair(
      widget.questionId,
      {
        'left_side':  _leftSideController.text.trim(),
        'right_side': _rightSideController.text.trim(),
      },
    );

    setState(() => _isSaving = false);

    if (!mounted) return;

    if (result['success']) {
      _leftSideController.clear();
      _rightSideController.clear();
      setState(() => _pairs.add(result));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pair added successfully.'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to add pair.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deletePair(int id, String leftSide) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3E),
        title: const Text('Delete Pair',
            style: TextStyle(color: Colors.white)),
        content: Text('Are you sure you want to delete "$leftSide"?',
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

    final result = await TeacherService.deleteMatchingPair(id);

    if (!mounted) return;

    if (result['success']) {
      setState(() => _pairs.removeWhere((p) => p['id'] == id));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pair deleted successfully.'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to delete pair.'),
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
        title: const Text('Matching Pairs',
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
                    style: TextStyle(
                        color: Colors.white54, fontSize: 12)),
                const SizedBox(height: 4),
                Text(widget.questionText,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14)),
              ],
            ),
          ),

          Expanded(
            child: _pairs.isEmpty
                ? const Center(
                    child: Text('No pairs yet. Add one below.',
                        style: TextStyle(color: Colors.white54)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _pairs.length,
                    itemBuilder: (context, index) {
                      final pair = _pairs[index];
                      return GestureDetector(
                        onLongPress: () =>
                            _deletePair(pair['id'], pair['left_side']),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2A2A3E),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(pair['left_side'],
                                    style: const TextStyle(
                                        color: Colors.white)),
                              ),
                              const Icon(Icons.arrow_forward,
                                  color: Color(0xFF7C83FD), size: 18),
                              Expanded(
                                child: Text(
                                  pair['right_side'],
                                  style: const TextStyle(
                                      color: Colors.white),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                              const SizedBox(width: 8),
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

          // Add pair form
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
                const Text('Add New Pair',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _leftSideController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Left Side',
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
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.arrow_forward,
                          color: Color(0xFF7C83FD)),
                    ),
                    Expanded(
                      child: TextFormField(
                        controller: _rightSideController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Right Side',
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
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _isSaving ? null : _addPair,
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
                      : const Text('Add Pair',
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