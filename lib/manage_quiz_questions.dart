import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageQuizQuestions extends StatelessWidget {
  final String quizId;
  final String quizTitle;

  const ManageQuizQuestions({
    super.key,
    required this.quizId,
    required this.quizTitle,
  });

  static const Color primaryColor = Color(0xFF006400);

  // Questions Collection
  CollectionReference<Map<String, dynamic>>
      get questionsCollection {
    return FirebaseFirestore.instance
        .collection('quizzes')
        .doc(quizId)
        .collection('questions');
  }

  // Show Add / Edit Question Dialog
  Future<Map<String, dynamic>?> showQuestionForm(
    BuildContext context, {
    String question = '',
    List<String>? options,
    String correctAnswer = '',
    String explanation = '',
  }) {
    return showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return QuestionFormDialog(
          question: question,
          options: options ?? [],
          correctAnswer: correctAnswer,
          explanation: explanation,
          isEdit: question.isNotEmpty,
        );
      },
    );
  }

  // Update Total Questions Count
  Future<void> updateQuizQuestionCount() async {
    final countSnapshot =
        await questionsCollection.count().get();

    await FirebaseFirestore.instance
        .collection('quizzes')
        .doc(quizId)
        .update({
      'totalQuestions': countSnapshot.count ?? 0,
    });
  }

  // Add Question
  Future<void> addQuestion(BuildContext context) async {
    final result = await showQuestionForm(context);

    if (result == null || !context.mounted) return;

    try {
      await questionsCollection.add({
        'question': result['question'],
        'options': result['options'],
        'correctAnswer': result['correctAnswer'],
        'explanation': result['explanation'],
        'createdAt': FieldValue.serverTimestamp(),
      });

      await updateQuizQuestionCount();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Question added successfully!'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding question: $e')),
      );
    }
  }

  // Edit Question
  Future<void> editQuestion(
    BuildContext context,
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    final data = doc.data() ?? {};

    final rawOptions = data['options'];

    final options = rawOptions is List
        ? rawOptions.map((item) => item.toString()).toList()
        : <String>[];

    final result = await showQuestionForm(
      context,
      question: data['question'] ?? '',
      options: options,
      correctAnswer: data['correctAnswer'] ?? '',
      explanation: data['explanation'] ?? '',
    );

    if (result == null || !context.mounted) return;

    try {
      await doc.reference.update({
        'question': result['question'],
        'options': result['options'],
        'correctAnswer': result['correctAnswer'],
        'explanation': result['explanation'],
      });

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Question updated successfully!'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating question: $e')),
      );
    }
  }

  // Delete Question
  Future<void> deleteQuestion(
    BuildContext context,
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Question'),
        content: const Text(
          'Are you sure you want to delete this question?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    try {
      await doc.reference.delete();

      await updateQuizQuestionCount();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Question deleted successfully!'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting question: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F2),

      appBar: AppBar(
        title: const Text(
          'Manage Questions',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
      ),

      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: questionsCollection.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final questions = snapshot.data?.docs ?? [];

          if (questions.isEmpty) {
            return const Center(
              child: Text(
                'No questions found. Add your first question!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: questions.length,
            itemBuilder: (context, index) {
              final doc = questions[index];
              final data = doc.data();

              final question =
                  data['question'] ?? 'No question';

              final rawOptions = data['options'];

              final options = rawOptions is List
                  ? rawOptions
                      .map((item) => item.toString())
                      .toList()
                  : <String>[];

              final correctAnswer =
                  data['correctAnswer'] ?? '';

              final explanation =
                  data['explanation'] ?? '';

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor:
                                const Color(0xFFE0F2E1),
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              question.toString(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      ...options.map((option) {
                        final isCorrect =
                            option == correctAnswer;

                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: 7,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isCorrect
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                color: isCorrect
                                    ? Colors.green
                                    : Colors.grey,
                                size: 19,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(option),
                              ),
                            ],
                          ),
                        );
                      }),

                      const Divider(),

                      Text(
                        'Correct Answer: $correctAnswer',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      if (explanation.toString().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Explanation: $explanation',
                          style: const TextStyle(
                            color: Colors.black87,
                          ),
                        ),
                      ],

                      const Divider(),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.end,
                        children: [
                          IconButton(
                            onPressed: () {
                              editQuestion(context, doc);
                            },
                            icon: const Icon(
                              Icons.edit,
                              color: primaryColor,
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              deleteQuestion(context, doc);
                            },
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => addQuestion(context),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Question'),
      ),
    );
  }
}


// Separate Stateful Dialog
// Controllers are disposed only when the dialog widget is removed.

class QuestionFormDialog extends StatefulWidget {
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String explanation;
  final bool isEdit;

  const QuestionFormDialog({
    super.key,
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    required this.isEdit,
  });

  @override
  State<QuestionFormDialog> createState() =>
      _QuestionFormDialogState();
}


class _QuestionFormDialogState
    extends State<QuestionFormDialog> {

  static const Color primaryColor = Color(0xFF006400);

  final formKey = GlobalKey<FormState>();

  late final TextEditingController questionController;
  late final TextEditingController explanationController;

  late final List<TextEditingController> optionControllers;

  String? selectedAnswer;

  @override
  void initState() {
    super.initState();

    questionController =
        TextEditingController(text: widget.question);

    explanationController =
        TextEditingController(text: widget.explanation);

    optionControllers = List.generate(
      4,
      (index) => TextEditingController(
        text: index < widget.options.length
            ? widget.options[index]
            : '',
      ),
    );

    selectedAnswer = widget.correctAnswer.isNotEmpty
        ? widget.correctAnswer
        : null;
  }

  // Save Question
  void saveQuestion() {
    if (!formKey.currentState!.validate()) return;

    final finalOptions = optionControllers
        .map((controller) => controller.text.trim())
        .toList();

    if (finalOptions.toSet().length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'All four options must be different.',
          ),
        ),
      );
      return;
    }

    if (selectedAnswer == null ||
        !finalOptions.contains(selectedAnswer)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select the correct answer.'),
        ),
      );
      return;
    }

    Navigator.of(context).pop({
      'question': questionController.text.trim(),
      'options': finalOptions,
      'correctAnswer': selectedAnswer,
      'explanation': explanationController.text.trim(),
    });
  }

  @override
  void dispose() {
    questionController.dispose();
    explanationController.dispose();

    for (final controller in optionControllers) {
      controller.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validAnswers = optionControllers
        .map((controller) => controller.text.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList();

    return AlertDialog(
      title: Text(
        widget.isEdit ? 'Edit Question' : 'Add New Question',
      ),

      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: questionController,
                decoration: const InputDecoration(
                  labelText: 'Question',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter question';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              ...List.generate(4, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: optionControllers[index],
                    decoration: InputDecoration(
                      labelText: 'Option ${index + 1}',
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) {
                      setState(() {
                        if (!validAnswers.contains(selectedAnswer)) {
                          selectedAnswer = null;
                        }
                      });
                    },
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter option';
                      }
                      return null;
                    },
                  ),
                );
              }),

              DropdownButtonFormField<String>(
                initialValue: validAnswers.contains(selectedAnswer)
                    ? selectedAnswer
                    : null,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Correct Answer',
                  border: OutlineInputBorder(),
                ),
                items: validAnswers.map((answer) {
                  return DropdownMenuItem<String>(
                    value: answer,
                    child: Text(
                      answer,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedAnswer = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Select correct answer';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: explanationController,
                decoration: const InputDecoration(
                  labelText: 'Explanation',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),

        ElevatedButton(
          onPressed: saveQuestion,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
          ),
          child: Text(
            widget.isEdit ? 'Update' : 'Save',
          ),
        ),
      ],
    );
  }
}
