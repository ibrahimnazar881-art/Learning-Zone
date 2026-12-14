import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:learning_zone/admin_theme.dart';

class ManageCourses extends StatelessWidget {
  const ManageCourses({super.key, this.embedded = false});

  final bool embedded;

  static const Color primaryColor = AdminPalette.primary;

  // Add and Edit Course Dialog
  Future<bool?> courseDialog(
    BuildContext context,
    TextEditingController titleController,
    TextEditingController descriptionController,
    TextEditingController imageController,
    String dialogTitle,
  ) {
    final formKey = GlobalKey<FormState>();

    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(dialogTitle),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Course Title',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter course title';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: imageController,
                    decoration: const InputDecoration(
                      labelText: 'Image Asset Path',
                      hintText: 'assets/images/flutter.jpg',
                    ),
                  ),
                ],
              ),
            ),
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
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // Add New Course
  Future<void> addCourse(BuildContext context) async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final imageController = TextEditingController();

    try {
      final result = await courseDialog(
        context,
        titleController,
        descriptionController,
        imageController,
        'Add New Course',
      );

      if (result != true) return;

      final docRef = FirebaseFirestore.instance.collection('courses').doc();

      await docRef.set({
        'courseId': docRef.id,
        'title': titleController.text.trim(),
        'description': descriptionController.text.trim(),
        'image': imageController.text.trim(),
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Course added successfully!'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      titleController.dispose();
      descriptionController.dispose();
      imageController.dispose();
    }
  }

  // Edit Course
  Future<void> editCourse(
    BuildContext context,
    DocumentSnapshot doc,
  ) async {
    final data = doc.data() as Map<String, dynamic>;

    final titleController = TextEditingController(
      text: data['title'] ?? '',
    );

    final descriptionController = TextEditingController(
      text: data['description'] ?? '',
    );

    final imageController = TextEditingController(
      text: data['image'] ?? '',
    );

    try {
      final result = await courseDialog(
        context,
        titleController,
        descriptionController,
        imageController,
        'Edit Course',
      );

      if (result != true) return;

      await doc.reference.update({
        'title': titleController.text.trim(),
        'description': descriptionController.text.trim(),
        'image': imageController.text.trim(),
      });

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Course updated successfully!'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      titleController.dispose();
      descriptionController.dispose();
      imageController.dispose();
    }
  }

  // Delete Course
  Future<void> deleteCourse(
    BuildContext context,
    DocumentSnapshot doc,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Course'),
          content: const Text(
            'Are you sure you want to delete this course?',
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
        );
      },
    );

    if (confirm != true) return;

    try {
      await doc.reference.delete();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Course deleted successfully!'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  // Activate / Deactivate Course
  Future<void> toggleCourse(
    BuildContext context,
    DocumentSnapshot doc,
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
                ? 'Course activated successfully!'
                : 'Course deactivated successfully!',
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminPalette.background,
      appBar: embedded
          ? null
          : AppBar(
              title: const Text('Manage Courses'),
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        onPressed: () => addCourse(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Course'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('courses').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _CourseMessage(
              icon: Icons.error_outline_rounded,
              message: 'Unable to load courses: ${snapshot.error}',
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: primaryColor),
            );
          }

          final courses = snapshot.data!.docs;
          if (courses.isEmpty) {
            return const _CourseMessage(
              icon: Icons.menu_book_outlined,
              message: 'No courses yet. Add your first course to get started.',
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 390,
              mainAxisExtent: 355,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final doc = courses[index];
              final data = doc.data();
              final title = data['title']?.toString() ?? 'Untitled Course';
              final description =
                  data['description']?.toString() ?? 'No description';
              final isActive = data['isActive'] == true;
              final fallback = _fallbackCourseAsset(title);
              final savedImage = data['image']?.toString().trim();

              return Card(
                margin: EdgeInsets.zero,
                elevation: 0,
                clipBehavior: Clip.antiAlias,
                color: AdminPalette.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: AdminPalette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 150,
                      width: double.infinity,
                      child: _courseImage(
                        savedImage?.isNotEmpty == true ? savedImage! : fallback,
                        fallback,
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 13, 16, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AdminPalette.text,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AdminPalette.muted,
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                _CourseStatus(isActive: isActive),
                                const Spacer(),
                                Text(
                                  isActive ? 'Active' : 'Inactive',
                                  style: const TextStyle(
                                    color: AdminPalette.muted,
                                    fontSize: 11,
                                  ),
                                ),
                                Switch(
                                  value: isActive,
                                  activeThumbColor: AdminPalette.accent,
                                  onChanged: (value) =>
                                      toggleCourse(context, doc, value),
                                ),
                              ],
                            ),
                            const Divider(height: 1),
                            Row(
                              children: [
                                Expanded(
                                  child: TextButton.icon(
                                    onPressed: () => editCourse(context, doc),
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 18,
                                    ),
                                    label: const Text('Edit'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AdminPalette.primary,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Delete course',
                                  onPressed: () => deleteCourse(context, doc),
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
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _fallbackCourseAsset(String title) {
    final normalized = title.toLowerCase();
    if (normalized.contains('python')) {
      return 'assets/images/python_explore_banner.png';
    }
    if (normalized.contains('dart')) return 'assets/images/dart.jpg';
    if (normalized.contains('chart')) {
      return 'assets/images/flutter_charts.jpg';
    }
    if (normalized.contains('state')) {
      return 'assets/images/state_management.jpg';
    }
    return 'assets/images/flutter.jpg';
  }

  Widget _courseImage(String path, String fallback) {
    return Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        if (path == fallback) {
          return Container(
            color: AdminPalette.paleGreen,
            child: const Center(
              child: Icon(
                Icons.menu_book_rounded,
                color: AdminPalette.primary,
                size: 42,
              ),
            ),
          );
        }
        return Image.asset(
          fallback,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: AdminPalette.paleGreen,
            child: const Center(
              child: Icon(
                Icons.menu_book_rounded,
                color: AdminPalette.primary,
                size: 42,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CourseStatus extends StatelessWidget {
  const _CourseStatus({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AdminPalette.accent : AdminPalette.muted;
    return Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _CourseMessage extends StatelessWidget {
  const _CourseMessage({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: AdminPalette.primaryLight),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
