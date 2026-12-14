import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:learning_zone/admin_theme.dart';
import 'manage_quiz_questions.dart';

class ManageQuizzes extends StatefulWidget {
  const ManageQuizzes({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<ManageQuizzes> createState() => _ManageQuizzesState();
}

class _ManageQuizzesState extends State<ManageQuizzes> {
  static const Color primaryColor = AdminPalette.primary;
  String _searchQuery = '';

  // Open Quiz Questions Screen
  void openQuizQuestions(
    BuildContext context,
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ManageQuizQuestions(
          quizId: doc.id,
          quizTitle: (data['title'] ?? 'Untitled Quiz').toString(),
        ),
      ),
    );
  }

  // Show Add / Edit Quiz Dialog
  Future<Map<String, dynamic>?> showQuizForm(
    BuildContext context, {
    String title = '',
    String description = '',
    int totalQuestions = 0,
    bool isEdit = false,
  }) {
    return showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return QuizFormDialog(
          title: title,
          description: description,
          totalQuestions: totalQuestions,
          isEdit: isEdit,
        );
      },
    );
  }

  // Add Quiz
  Future<void> addQuiz(BuildContext context) async {
    final result = await showQuizForm(context);

    if (result == null || !context.mounted) return;

    try {
      await FirebaseFirestore.instance.collection('quizzes').add({
        'title': result['title'],
        'description': result['description'],
        'totalQuestions': result['totalQuestions'],
        'isActive': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quiz added successfully!')),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding quiz: $e')),
      );
    }
  }

  // Edit Quiz
  Future<void> editQuiz(
    BuildContext context,
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    final data = doc.data() ?? {};

    final result = await showQuizForm(
      context,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      totalQuestions: (data['totalQuestions'] as num?)?.toInt() ?? 0,
      isEdit: true,
    );

    if (result == null || !context.mounted) return;

    try {
      await doc.reference.update({
        'title': result['title'],
        'description': result['description'],
        'totalQuestions': result['totalQuestions'],
      });

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quiz updated successfully!')),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating quiz: $e')),
      );
    }
  }

  // Activate / Deactivate Quiz
  Future<void> toggleQuiz(
    BuildContext context,
    DocumentSnapshot<Map<String, dynamic>> doc,
    bool value,
  ) async {
    try {
      await doc.reference.update({
        'isActive': value,
      });

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value
                ? 'Quiz activated successfully!'
                : 'Quiz deactivated successfully!',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  // Delete Quiz
  Future<void> deleteQuiz(
    BuildContext context,
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Quiz'),
          content: const Text(
            'Are you sure you want to delete this quiz?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !context.mounted) return;

    try {
      await doc.reference.delete();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quiz deleted successfully!')),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminPalette.background,
      appBar: widget.embedded
          ? null
          : AppBar(
              title: const Text('Manage Quizzes'),
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
            child: TextField(
              onChanged: (value) =>
                  setState(() => _searchQuery = value.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search quizzes',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AdminPalette.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AdminPalette.border),
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream:
                  FirebaseFirestore.instance.collection('quizzes').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Unable to load quizzes: ${snapshot.error}'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: primaryColor),
                  );
                }

                final quizzes = snapshot.data!.docs.where((doc) {
                  final data = doc.data();
                  final title = (data['title'] ?? '').toString().toLowerCase();
                  final description =
                      (data['description'] ?? '').toString().toLowerCase();
                  return title.contains(_searchQuery) ||
                      description.contains(_searchQuery);
                }).toList();

                if (quizzes.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _searchQuery.isEmpty
                            ? 'No quizzes yet. Add your first quiz.'
                            : 'No quizzes match your search.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AdminPalette.muted),
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 100),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 560,
                    mainAxisExtent: 270,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: quizzes.length,
                  itemBuilder: (context, index) {
                    final doc = quizzes[index];
                    final data = doc.data();
                    final title = data['title']?.toString() ?? 'Untitled Quiz';
                    final description =
                        data['description']?.toString() ?? 'No description';
                    final totalQuestions =
                        (data['totalQuestions'] as num?)?.toInt() ?? 0;
                    final isActive = data['isActive'] == true;
                    final statusColor =
                        isActive ? AdminPalette.accent : AdminPalette.muted;

                    return Card(
                      margin: EdgeInsets.zero,
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: const BorderSide(color: AdminPalette.border),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AdminPalette.paleGreen,
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: const Icon(
                                    Icons.quiz_rounded,
                                    color: primaryColor,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AdminPalette.text,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    isActive ? 'Active' : 'Inactive',
                                    style: TextStyle(
                                      color: statusColor,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AdminPalette.muted,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(
                                  Icons.format_list_numbered_rounded,
                                  size: 17,
                                  color: AdminPalette.primaryLight,
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  '$totalQuestions questions',
                                  style: const TextStyle(
                                    color: AdminPalette.text,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                                const Spacer(),
                                Switch(
                                  value: isActive,
                                  activeThumbColor: AdminPalette.accent,
                                  onChanged: (value) =>
                                      toggleQuiz(context, doc, value),
                                ),
                              ],
                            ),
                            const Spacer(),
                            const Divider(height: 1),
                            Row(
                              children: [
                                Expanded(
                                  child: TextButton.icon(
                                    onPressed: () =>
                                        openQuizQuestions(context, doc),
                                    icon: const Icon(
                                      Icons.help_outline_rounded,
                                      size: 18,
                                    ),
                                    label: const Text('Questions'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AdminPalette.primary,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Edit quiz',
                                  onPressed: () => editQuiz(context, doc),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: AdminPalette.primary,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Delete quiz',
                                  onPressed: () => deleteQuiz(context, doc),
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.red.shade600,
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
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => addQuiz(context),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Quiz'),
      ),
    );
  }
}

// Separate Stateful Dialog for Add / Edit Quiz
class QuizFormDialog extends StatefulWidget {
  final String title;
  final String description;
  final int totalQuestions;
  final bool isEdit;

  const QuizFormDialog({
    super.key,
    required this.title,
    required this.description,
    required this.totalQuestions,
    required this.isEdit,
  });

  @override
  State<QuizFormDialog> createState() => _QuizFormDialogState();
}

class _QuizFormDialogState extends State<QuizFormDialog> {
  static const Color primaryColor = Color(0xFF006400);

  final formKey = GlobalKey<FormState>();

  late final TextEditingController titleController;
  late final TextEditingController descriptionController;
  late final TextEditingController questionsController;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.title);
    descriptionController = TextEditingController(text: widget.description);
    questionsController = TextEditingController(
      text: widget.totalQuestions.toString(),
    );
  }

  void saveQuiz() {
    if (!formKey.currentState!.validate()) return;

    final questions = int.tryParse(questionsController.text.trim());

    if (questions == null) return;

    Navigator.of(context).pop({
      'title': titleController.text.trim(),
      'description': descriptionController.text.trim(),
      'totalQuestions': questions,
    });
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    questionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.isEdit ? 'Edit Quiz' : 'Add New Quiz',
      ),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Quiz Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter quiz title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: questionsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Total Questions',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final number = int.tryParse(value ?? '');

                  if (number == null || number < 0) {
                    return 'Enter a valid number';
                  }

                  return null;
                },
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
          onPressed: saveQuiz,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
          ),
          child: Text(
            widget.isEdit ? 'Update' : 'Add Quiz',
          ),
        ),
      ],
    );
  }
}
