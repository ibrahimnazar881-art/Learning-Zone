import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:learning_zone/admin_theme.dart';
import 'package:learning_zone/student_profile_service.dart';

class ManageStudents extends StatefulWidget {
  const ManageStudents({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<ManageStudents> createState() => _ManageStudentsState();
}

class _ManageStudentsState extends State<ManageStudents> {
  String _searchQuery = '';

  Future<void> _showStudentDetails(
    BuildContext context,
    Map<String, dynamic> student,
  ) {
    final name = StudentProfileService.resolveDisplayName(
          authenticationName: student['displayName']?.toString(),
          email: student['email']?.toString(),
          profile: student,
        ) ??
        'Student';
    final email = student['email']?.toString() ?? 'No email available';

    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Student details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: $name'),
            const SizedBox(height: 10),
            Text('Email: $email'),
            const SizedBox(height: 10),
            Text('Role: ${student['role'] ?? 'student'}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteStudent(
    BuildContext context,
    String documentId,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete student?'),
        content: const Text(
          'This removes the student profile document from Firestore. '
          'It does not delete the Firebase Authentication account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade700,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(documentId)
          .delete();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student profile deleted.')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to delete student: $error')),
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
              title: const Text('Manage Students'),
              backgroundColor: AdminPalette.primary,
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
                hintText: 'Search by student name or email',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: AdminPalette.surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AdminPalette.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AdminPalette.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AdminPalette.primaryLight,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where('role', isEqualTo: 'student')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _StudentsMessage(
                    icon: Icons.error_outline_rounded,
                    message: 'Unable to load students: ${snapshot.error}',
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AdminPalette.primary,
                    ),
                  );
                }

                final students = snapshot.data!.docs.where((document) {
                  final data = document.data();
                  final name = StudentProfileService.resolveDisplayName(
                        authenticationName: data['displayName']?.toString(),
                        email: data['email']?.toString(),
                        profile: data,
                      ) ??
                      '';
                  final email = data['email']?.toString() ?? '';
                  return name.toLowerCase().contains(_searchQuery) ||
                      email.toLowerCase().contains(_searchQuery);
                }).toList();

                if (students.isEmpty) {
                  return _StudentsMessage(
                    icon: Icons.people_outline_rounded,
                    message: _searchQuery.isEmpty
                        ? 'No students have registered yet.'
                        : 'No students match your search.',
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 440,
                    mainAxisExtent: 144,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final studentDoc = students[index];
                    final student = studentDoc.data();
                    final name = StudentProfileService.resolveDisplayName(
                          authenticationName:
                              student['displayName']?.toString(),
                          email: student['email']?.toString(),
                          profile: student,
                        ) ??
                        'Student';
                    final email =
                        student['email']?.toString() ?? 'No email available';

                    return Card(
                      margin: EdgeInsets.zero,
                      elevation: 0,
                      color: AdminPalette.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(
                          color: AdminPalette.border,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _showStudentDetails(context, student),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 25,
                                backgroundColor: AdminPalette.paleGreen,
                                child: Text(
                                  name.characters.first.toUpperCase(),
                                  style: const TextStyle(
                                    color: AdminPalette.primary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 17,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AdminPalette.text,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      email,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AdminPalette.muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 7),
                                    const Text(
                                      'Student account',
                                      style: TextStyle(
                                        color: AdminPalette.primaryLight,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete student profile',
                                onPressed: () => _deleteStudent(
                                  context,
                                  studentDoc.id,
                                ),
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.red.shade600,
                                ),
                              ),
                            ],
                          ),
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
    );
  }
}

class _StudentsMessage extends StatelessWidget {
  const _StudentsMessage({required this.icon, required this.message});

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
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AdminPalette.muted),
            ),
          ],
        ),
      ),
    );
  }
}
