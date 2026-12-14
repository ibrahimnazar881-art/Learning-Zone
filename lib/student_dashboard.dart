import 'package:learning_zone/Quiz/quiz_page.dart';
import 'package:learning_zone/flutter_course/flutter_course.dart';
import 'package:learning_zone/statemanagement_course/state_course.dart';
import 'package:learning_zone/flutter_charts/chart_course.dart';
import 'package:learning_zone/dart_course/dart_course.dart';
import 'package:learning_zone/python_course/python_course.dart';
import 'package:learning_zone/student_profile_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

const Map<String, String> _courseImagePaths = {
  'Python': 'assets/images/python.png',
  'Dart': 'assets/images/dart.jpg',
  'Flutter': 'assets/images/flutter.jpg',
  'Flutter Charts': 'assets/images/flutter_charts.jpg',
  'State Management': 'assets/images/state_management.jpg',
};

const Map<String, String> _courseDescriptionFallbacks = {
  'Python': 'Learn programming fundamentals and build problem-solving skills.',
  'Dart': 'Build a strong foundation in Dart programming.',
  'Flutter': 'Learn layouts, widgets, and app interface development.',
  'Flutter Charts': 'Create charts and turn data into clear visualizations.',
  'State Management': 'Understand Provider, Bloc, and Riverpod patterns.',
};

class StudentDashboard extends StatefulWidget {
  final VoidCallback? onOpenProfile;

  const StudentDashboard({super.key, this.onOpenProfile});

  @override
  State<StudentDashboard> createState() =>
      _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  static const Color primaryColor = Color(0xFF008000);


  bool isLoadingQuiz = false;

Future<void> startDailyQuiz() async {
  if (isLoadingQuiz) return;

  setState(() {
    isLoadingQuiz = true;
  });

  try {
    final snapshot = await FirebaseFirestore.instance
        .collection('quizzes')
        .where('isActive', isEqualTo: true)
        .limit(1)
        .get();

    if (!mounted) return;

    if (snapshot.docs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No active quiz available!'),
        ),
      );
      return;
    }

    final doc = snapshot.docs.first;
    final data = doc.data();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuizPage(
          quizId: doc.id,
          quizTitle: data['title'] ?? 'Daily Quiz',
        ),
      ),
    );

  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error loading quiz: $e')),
    );
  } finally {
    if (mounted) {
      setState(() {
        isLoadingQuiz = false;
      });
    }
  }
}

  Stream<QuerySnapshot<Map<String, dynamic>>> get coursesStream {
  return FirebaseFirestore.instance
      .collection('courses')
      .where('isActive', isEqualTo: true)
      .snapshots();
}

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.of(context).popUntil(
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),

      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: const Text(
          'HOME',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: const Padding(
          padding: EdgeInsets.all(8),
          child: CircleAvatar(
            backgroundColor: Colors.white24,
            child: Icon(
              Icons.school,
              color: Colors.white,
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),

      body: homePage(),

    );
  }

  Widget _welcomeGreeting() {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder(
      stream: user == null ? null : StudentProfileService.watch(user),
      builder: (context, snapshot) {
        final name = StudentProfileService.displayName(
          user,
          profile: snapshot.data?.data(),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome back,',
              style: TextStyle(color: Colors.black54, fontSize: 14),
            ),
            Text(
              name ?? 'Learner',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: primaryColor,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (user?.email != null)
              Text(
                user!.email!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 12,
                ),
              ),
            if (snapshot.hasError)
              const Text(
                'Unable to load saved profile name.',
                style: TextStyle(color: Colors.deepOrange, fontSize: 12),
              ),
          ],
        );
      },
    );
  }

Widget coursesList() {
  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: coursesStream,
    builder: (context, snapshot) {

      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(
          child: CircularProgressIndicator(
            color: primaryColor,
          ),
        );
      }

      if (snapshot.hasError) {
        return const Center(
          child: Text('Error loading courses'),
        );
      }

      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
        return const Center(
          child: Text('No courses available yet.'),
        );
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 740 ? 2 : 1;
          final cardWidth = columns == 1
              ? constraints.maxWidth
              : (constraints.maxWidth - 12) / columns;

          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: snapshot.data!.docs.map((doc) {
              final data = doc.data();
              final title = data['title']?.toString() ?? 'Untitled Course';
              final description = data['description']?.toString().trim() ?? '';

              IconData courseIcon = Icons.menu_book;
              if (title == 'Dart') {
                courseIcon = Icons.code;
              } else if (title == 'Flutter') {
                courseIcon = Icons.phone_android;
              } else if (title == 'Python') {
                courseIcon = Icons.terminal;
              } else if (title == 'State Management') {
                courseIcon = Icons.settings;
              } else if (title == 'Flutter Charts') {
                courseIcon = Icons.bar_chart;
              }

              return SizedBox(
                width: cardWidth,
                child: courseCard(context, {
                  'title': title,
                  'description': description.isEmpty
                      ? _courseDescriptionFallbacks[title] ?? ''
                      : description,
                  'image': _courseImagePaths[title],
                  'icon': courseIcon,
                }),
              );
            }).toList(),
          );
        },
      );
    },
  );
}
  Widget homePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: _welcomeGreeting()),
                const SizedBox(width: 12),
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2F2E5),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.auto_stories_rounded,
                    color: primaryColor,
                    size: 25,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Color(0xFF005B20), Color(0xFF13A64B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x26006400),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'YOUR LEARNING JOURNEY',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Learn. Practice. Grow.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Explore courses and make progress every day.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12),
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Color(0x33FFFFFF),
                    child: Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 29,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompact = constraints.maxWidth < 540;
                    final quizImage = ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: SizedBox(
                        width: 68,
                        height: 68,
                        child: Image.asset(
                          'assets/quiz.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                    final quizSummary = Row(
                      children: [
                        quizImage,
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daily Quiz',
                                style: TextStyle(
                                  color: primaryColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Test your knowledge and track your progress.',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 13,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                    final startButton = SizedBox(
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: isLoadingQuiz ? null : startDailyQuiz,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        icon: isLoadingQuiz
                            ? const SizedBox(
                                width: 17,
                                height: 17,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.play_arrow_rounded,
                                size: 20,
                              ),
                        label: Text(isLoadingQuiz ? 'Loading' : 'Start Quiz'),
                      ),
                    );

                    if (isCompact) {
                      return Column(
                        children: [
                          quizSummary,
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: startButton,
                          ),
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: quizSummary),
                        const SizedBox(width: 12),
                        startButton,
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Available Courses',
              style: TextStyle(
                color: primaryColor,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            coursesList(),
          ],
        ),
      ),
      ),
    );
  }

Widget coursesPage() {
  return ListView(
    padding: const EdgeInsets.all(15),
    children: [
      const Text(
        'All Courses',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: primaryColor,
        ),
      ),
      const SizedBox(height: 15),
      coursesList(),
    ],
  );
}
  Widget profilePage(String email) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircleAvatar(
            radius: 50,
            backgroundColor: Color(0xFFDDF0DD),
            child: Icon(
              Icons.person,
              size: 60,
              color: primaryColor,
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            'Student Profile',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(email),

          const SizedBox(height: 25),

          ElevatedButton.icon(
            onPressed: logout,
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

Widget courseCard(BuildContext context, Map<String, dynamic> course) {
  final title = course['title'] as String? ?? 'Untitled Course';
  final description = course['description'] as String? ?? '';
  final imagePath = course['image'] as String?;
  final courseIcon = course['icon'] as IconData? ?? Icons.menu_book;
  final cardRadius = BorderRadius.circular(18);

  return Material(
    color: Colors.transparent,
    borderRadius: cardRadius,
    child: InkWell(
      borderRadius: cardRadius,
      onTap: () {
        if (title == 'Dart') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DartCourse()),
          );
        } else if (title == 'Python') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const PythonCourse(),
            ),
          );
        } else if (title == 'Flutter') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const FlutterCourse(),
            ),
          );
        } else if (title == 'State Management') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StateManagementCourse(),
            ),
          );
        } else if (title == 'Flutter Charts') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => FlutterChartCourse(),
            ),
          );
        }
      },
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF006400), Color(0xFF00A843)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: cardRadius,
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F003D16),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: const Color(0xF5FFFFFF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: imagePath != null
                    ? Image.asset(imagePath, fit: BoxFit.contain)
                    : Icon(
                        courseIcon,
                        color: const Color(0xFF087A35),
                        size: 38,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFE7F5E9),
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Color(0x26FFFFFF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
