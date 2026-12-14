import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:learning_zone/admin_theme.dart';

class StudentResults extends StatefulWidget {
  const StudentResults({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<StudentResults> createState() => _StudentResultsState();
}

class _StudentResultsState extends State<StudentResults> {
  String _searchQuery = '';

  Future<void> _deleteResult(
    BuildContext context,
    DocumentSnapshot<Map<String, dynamic>> result,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete result?'),
        content: const Text('This student result will be permanently removed.'),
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
      await result.reference.delete();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Result deleted.')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to delete result: $error')),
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
              title: const Text('Student Results'),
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
                hintText: 'Search student or quiz',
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
              stream: FirebaseFirestore.instance
                  .collection('student_results')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _ResultsMessage(
                    icon: Icons.error_outline_rounded,
                    message: 'Unable to load results: ${snapshot.error}',
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AdminPalette.primary,
                    ),
                  );
                }

                final allResults = snapshot.data!.docs;
                final results = allResults.where((doc) {
                  final data = doc.data();
                  final student =
                      (data['studentName'] ?? '').toString().toLowerCase();
                  final email =
                      (data['studentEmail'] ?? '').toString().toLowerCase();
                  final quiz =
                      (data['quizTitle'] ?? '').toString().toLowerCase();
                  return student.contains(_searchQuery) ||
                      email.contains(_searchQuery) ||
                      quiz.contains(_searchQuery);
                }).toList();
                final average = _averagePercentage(allResults);

                if (allResults.isEmpty) {
                  return const _ResultsMessage(
                    icon: Icons.bar_chart_rounded,
                    message: 'No student results are available yet.',
                  );
                }
                if (results.isEmpty) {
                  return const _ResultsMessage(
                    icon: Icons.search_off_rounded,
                    message: 'No results match your search.',
                  );
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1050),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _ResultMetric(
                                    label: 'Results',
                                    value: '${allResults.length}',
                                    icon: Icons.assignment_turned_in_outlined,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _ResultMetric(
                                    label: 'Average score',
                                    value: '${average.toStringAsFixed(1)}%',
                                    icon: Icons.insights_rounded,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            ...results.map((result) {
                              final data = result.data();
                              final studentName =
                                  data['studentName']?.toString() ??
                                      'Unknown Student';
                              final studentEmail =
                                  data['studentEmail']?.toString();
                              final quizTitle =
                                  data['quizTitle']?.toString() ?? 'Quiz';
                              final score =
                                  (data['score'] as num?)?.toInt() ?? 0;
                              final total =
                                  (data['total'] as num?)?.toInt() ?? 0;
                              final percentage = total > 0
                                  ? (score / total).clamp(0.0, 1.0)
                                  : 0.0;
                              final timestamp = data['timestamp'];
                              final date = timestamp is Timestamp
                                  ? DateFormat('dd MMM yyyy, hh:mm a')
                                      .format(timestamp.toDate())
                                  : 'Date unavailable';

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                elevation: 0,
                                color: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(17),
                                  side: const BorderSide(
                                    color: AdminPalette.border,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(17),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const CircleAvatar(
                                            backgroundColor:
                                                AdminPalette.paleGreen,
                                            child: Icon(
                                              Icons.person_rounded,
                                              color: AdminPalette.primary,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  studentName,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: AdminPalette.text,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                if (studentEmail != null &&
                                                    studentEmail.isNotEmpty)
                                                  Text(
                                                    studentEmail,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      color: AdminPalette.muted,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                Text(
                                                  quizTitle,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: AdminPalette.muted,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'Delete result',
                                            onPressed: () =>
                                                _deleteResult(context, result),
                                            icon: Icon(
                                              Icons.delete_outline_rounded,
                                              color: Colors.red.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 18),
                                      Row(
                                        children: [
                                          const Text(
                                            'Score',
                                            style: TextStyle(
                                              color: AdminPalette.muted,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            '$score / $total',
                                            style: const TextStyle(
                                              color: AdminPalette.primary,
                                              fontSize: 17,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 9),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: LinearProgressIndicator(
                                          value: percentage,
                                          minHeight: 8,
                                          color: AdminPalette.accent,
                                          backgroundColor:
                                              AdminPalette.paleGreen,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Text(
                                            '${(percentage * 100).toStringAsFixed(1)}%',
                                            style: const TextStyle(
                                              color: AdminPalette.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            date,
                                            style: const TextStyle(
                                              color: AdminPalette.muted,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  double _averagePercentage(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> results,
  ) {
    if (results.isEmpty) return 0;
    var totalPercentage = 0.0;
    var validResults = 0;
    for (final result in results) {
      final data = result.data();
      final score = (data['score'] as num?)?.toDouble();
      final total = (data['total'] as num?)?.toDouble();
      if (score == null || total == null || total <= 0) continue;
      totalPercentage += (score / total).clamp(0.0, 1.0) * 100;
      validResults++;
    }
    return validResults == 0 ? 0 : totalPercentage / validResults;
  }
}

class _ResultMetric extends StatelessWidget {
  const _ResultMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AdminPalette.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AdminPalette.primaryLight),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: AdminPalette.text,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: AdminPalette.muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultsMessage extends StatelessWidget {
  const _ResultsMessage({required this.icon, required this.message});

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
