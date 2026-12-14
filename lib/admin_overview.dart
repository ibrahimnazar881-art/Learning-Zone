import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:learning_zone/admin_theme.dart';
import 'package:learning_zone/student_profile_service.dart';

class AdminOverview extends StatelessWidget {
  const AdminOverview({
    super.key,
    required this.displayName,
    required this.email,
    required this.onNavigate,
  });

  final String displayName;
  final String email;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'student')
          .snapshots(),
      builder: (context, studentSnapshot) {
        if (studentSnapshot.hasError) {
          return _DashboardMessage(
            icon: Icons.error_outline,
            title: 'Unable to load students',
            message: studentSnapshot.error.toString(),
          );
        }
        if (!studentSnapshot.hasData) return const _DashboardLoading();

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('courses').snapshots(),
          builder: (context, courseSnapshot) {
            if (courseSnapshot.hasError) {
              return _DashboardMessage(
                icon: Icons.error_outline,
                title: 'Unable to load courses',
                message: courseSnapshot.error.toString(),
              );
            }
            if (!courseSnapshot.hasData) return const _DashboardLoading();

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream:
                  FirebaseFirestore.instance.collection('quizzes').snapshots(),
              builder: (context, quizSnapshot) {
                if (quizSnapshot.hasError) {
                  return _DashboardMessage(
                    icon: Icons.error_outline,
                    title: 'Unable to load quizzes',
                    message: quizSnapshot.error.toString(),
                  );
                }
                if (!quizSnapshot.hasData) return const _DashboardLoading();

                return _buildDashboard(
                  context,
                  studentSnapshot.data!.docs,
                  courseSnapshot.data!.docs,
                  quizSnapshot.data!.docs,
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> studentDocs,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> courseDocs,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> quizDocs,
  ) {
    final students = _newestFirst(studentDocs);
    final courses = _newestFirst(courseDocs);
    final activeCourses =
        courseDocs.where((doc) => doc.data()['isActive'] == true).length;
    final activeQuizzes =
        quizDocs.where((doc) => doc.data()['isActive'] == true).length;
    final width = MediaQuery.sizeOf(context).width;

    return SingleChildScrollView(
      padding: EdgeInsets.all(width < 600 ? 16 : 26),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _WelcomeCard(displayName: displayName, email: email),
              const SizedBox(height: 22),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 1120
                      ? 4
                      : constraints.maxWidth >= 640
                          ? 2
                          : 1;
                  final gap = 14.0;
                  final cardWidth =
                      (constraints.maxWidth - (gap * (columns - 1))) / columns;
                  final metrics = [
                    _MetricData(
                      label: 'Total students',
                      value: studentDocs.length,
                      icon: Icons.people_alt_rounded,
                      color: const Color(0xFF2D8A5E),
                    ),
                    _MetricData(
                      label: 'Total courses',
                      value: courseDocs.length,
                      icon: Icons.menu_book_rounded,
                      color: const Color(0xFF3D84B7),
                    ),
                    _MetricData(
                      label: 'Total quizzes',
                      value: quizDocs.length,
                      icon: Icons.quiz_rounded,
                      color: const Color(0xFF8A6BC1),
                    ),
                    _MetricData(
                      label: 'Active courses',
                      value: activeCourses,
                      icon: Icons.check_circle_rounded,
                      color: const Color(0xFFE0943B),
                    ),
                  ];

                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: metrics
                        .map(
                          (metric) => SizedBox(
                            width: cardWidth,
                            child: _MetricCard(data: metric),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 26),
              _SectionHeading(
                title: 'Quick actions',
                subtitle: 'Go directly to the tools you use most.',
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _QuickAction(
                    label: 'Manage students',
                    icon: Icons.people_alt_outlined,
                    onTap: () => onNavigate(1),
                  ),
                  _QuickAction(
                    label: 'Manage courses',
                    icon: Icons.menu_book_outlined,
                    onTap: () => onNavigate(2),
                  ),
                  _QuickAction(
                    label: 'Manage quizzes',
                    icon: Icons.quiz_outlined,
                    onTap: () => onNavigate(3),
                  ),
                  _QuickAction(
                    label: 'View results',
                    icon: Icons.bar_chart_rounded,
                    onTap: () => onNavigate(4),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              LayoutBuilder(
                builder: (context, constraints) {
                  final charts = [
                    _BreakdownCard(
                      title: 'Course availability',
                      subtitle: 'Active and inactive courses',
                      activeLabel: 'Active',
                      active: activeCourses,
                      inactiveLabel: 'Inactive',
                      inactive: courseDocs.length - activeCourses,
                      total: courseDocs.length,
                      color: AdminPalette.accent,
                    ),
                    _BreakdownCard(
                      title: 'Quiz availability',
                      subtitle: 'Published and unpublished quizzes',
                      activeLabel: 'Active',
                      active: activeQuizzes,
                      inactiveLabel: 'Inactive',
                      inactive: quizDocs.length - activeQuizzes,
                      total: quizDocs.length,
                      color: const Color(0xFF8A6BC1),
                    ),
                  ];

                  if (constraints.maxWidth < 760) {
                    return Column(
                      children: [
                        charts[0],
                        const SizedBox(height: 14),
                        charts[1],
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: charts[0]),
                      const SizedBox(width: 14),
                      Expanded(child: charts[1]),
                    ],
                  );
                },
              ),
              const SizedBox(height: 26),
              LayoutBuilder(
                builder: (context, constraints) {
                  final recentStudents = _RecentStudents(
                    students: students.take(5).toList(),
                    onViewAll: () => onNavigate(1),
                  );
                  final recentCourses = _RecentCourses(
                    courses: courses.take(5).toList(),
                    onViewAll: () => onNavigate(2),
                  );

                  if (constraints.maxWidth < 760) {
                    return Column(
                      children: [
                        recentStudents,
                        const SizedBox(height: 14),
                        recentCourses,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: recentStudents),
                      const SizedBox(width: 14),
                      Expanded(child: recentCourses),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _newestFirst(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
  ) {
    final sorted = [...documents];
    sorted.sort((a, b) => _createdAt(b).compareTo(_createdAt(a)));
    return sorted;
  }

  int _createdAt(QueryDocumentSnapshot<Map<String, dynamic>> document) {
    final value = document.data()['createdAt'];
    if (value is Timestamp) return value.millisecondsSinceEpoch;
    if (value is DateTime) return value.millisecondsSinceEpoch;
    return 0;
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.displayName, required this.email});

  final String displayName;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [AdminPalette.primary, AdminPalette.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AdminPalette.primary.withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 520;
          final welcome = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back,',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.82),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Here is what is happening in Learning Zone today.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontSize: 14,
                ),
              ),
            ],
          );
          final mark = Container(
            width: compact ? 48 : 68,
            height: compact ? 48 : 68,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.auto_graph_rounded,
              color: Colors.white,
              size: 34,
            ),
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [mark, const SizedBox(height: 18), welcome],
            );
          }
          return Row(
            children: [
              Expanded(child: welcome),
              const SizedBox(width: 24),
              mark,
            ],
          );
        },
      ),
    );
  }
}

class _MetricData {
  const _MetricData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.data});

  final _MetricData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AdminPalette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AdminPalette.border),
        boxShadow: [
          BoxShadow(
            color: AdminPalette.primary.withValues(alpha: 0.045),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(data.icon, color: data.color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    '${data.value}',
                    key: ValueKey(data.value),
                    style: const TextStyle(
                      color: AdminPalette.text,
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AdminPalette.muted,
                    fontSize: 13,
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

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AdminPalette.text,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(color: AdminPalette.muted, fontSize: 13),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AdminPalette.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            border: Border.all(color: AdminPalette.border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 19, color: AdminPalette.primaryLight),
              const SizedBox(width: 9),
              Text(
                label,
                style: const TextStyle(
                  color: AdminPalette.text,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({
    required this.title,
    required this.subtitle,
    required this.activeLabel,
    required this.active,
    required this.inactiveLabel,
    required this.inactive,
    required this.total,
    required this.color,
  });

  final String title;
  final String subtitle;
  final String activeLabel;
  final int active;
  final String inactiveLabel;
  final int inactive;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AdminPalette.text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(color: AdminPalette.muted, fontSize: 12),
          ),
          const SizedBox(height: 19),
          _BreakdownRow(
            label: activeLabel,
            value: active,
            total: total,
            color: color,
          ),
          const SizedBox(height: 14),
          _BreakdownRow(
            label: inactiveLabel,
            value: inactive,
            total: total,
            color: const Color(0xFFA8B3AC),
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.value,
    required this.total,
    required this.color,
  });

  final String label;
  final int value;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 68,
          child: Text(
            label,
            style: const TextStyle(color: AdminPalette.muted, fontSize: 13),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : value / total,
              minHeight: 9,
              color: color,
              backgroundColor: AdminPalette.background,
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 30,
          child: Text(
            '$value',
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: AdminPalette.text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _RecentStudents extends StatelessWidget {
  const _RecentStudents({
    required this.students,
    required this.onViewAll,
  });

  final List<QueryDocumentSnapshot<Map<String, dynamic>>> students;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelHeader(
            title: 'Recent students',
            onViewAll: onViewAll,
          ),
          const SizedBox(height: 12),
          if (students.isEmpty)
            const _EmptyPanelMessage(
                message: 'No students have registered yet.')
          else
            ...students.map((student) {
              final data = student.data();
              final name = StudentProfileService.resolveDisplayName(
                    authenticationName: data['displayName']?.toString(),
                    email: data['email']?.toString(),
                    profile: data,
                  ) ??
                  'Student';
              final email = data['email']?.toString() ?? 'No email available';
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 19,
                      backgroundColor: AdminPalette.paleGreen,
                      child: Text(
                        name.characters.first.toUpperCase(),
                        style: const TextStyle(
                          color: AdminPalette.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AdminPalette.text,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AdminPalette.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _RecentCourses extends StatelessWidget {
  const _RecentCourses({
    required this.courses,
    required this.onViewAll,
  });

  final List<QueryDocumentSnapshot<Map<String, dynamic>>> courses;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelHeader(
            title: 'Recent courses',
            onViewAll: onViewAll,
          ),
          const SizedBox(height: 12),
          if (courses.isEmpty)
            const _EmptyPanelMessage(message: 'No courses have been added yet.')
          else
            ...courses.map((course) {
              final data = course.data();
              final title = data['title']?.toString().trim();
              final name =
                  title == null || title.isEmpty ? 'Untitled course' : title;
              final assetPath = _courseAsset(data, name);
              final isActive = data['isActive'] == true;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        assetPath,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 44,
                          height: 44,
                          color: AdminPalette.paleGreen,
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: AdminPalette.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AdminPalette.text,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StatusPill(isActive: isActive),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  String _courseAsset(Map<String, dynamic> data, String title) {
    final savedAsset = data['image']?.toString().trim();
    if (savedAsset != null && savedAsset.isNotEmpty) return savedAsset;
    final normalized = title.toLowerCase();
    if (normalized.contains('python')) return 'assets/images/python.png';
    if (normalized.contains('dart')) return 'assets/images/dart.jpg';
    if (normalized.contains('chart')) {
      return 'assets/images/flutter_charts.jpg';
    }
    if (normalized.contains('state')) {
      return 'assets/images/state_management.jpg';
    }
    return 'assets/images/flutter.jpg';
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AdminPalette.accent : AdminPalette.muted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({required this.title, required this.onViewAll});

  final String title;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AdminPalette.text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        TextButton(
          onPressed: onViewAll,
          style: TextButton.styleFrom(
            foregroundColor: AdminPalette.primaryLight,
            visualDensity: VisualDensity.compact,
          ),
          child: const Text('View all'),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AdminPalette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AdminPalette.border),
        boxShadow: [
          BoxShadow(
            color: AdminPalette.primary.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _EmptyPanelMessage extends StatelessWidget {
  const _EmptyPanelMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AdminPalette.muted, fontSize: 13),
        ),
      ),
    );
  }
}

class _DashboardLoading extends StatelessWidget {
  const _DashboardLoading();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(48),
        child: CircularProgressIndicator(color: AdminPalette.primary),
      ),
    );
  }
}

class _DashboardMessage extends StatelessWidget {
  const _DashboardMessage({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 38, color: Colors.red.shade700),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: AdminPalette.text,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            SelectableText(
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
