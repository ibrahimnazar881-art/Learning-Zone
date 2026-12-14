import 'dart:async';
import 'package:flutter/material.dart';
import 'package:learning_zone/dart_course/dart_course.dart';
import 'package:learning_zone/statemanagement_course/state_course.dart';
import 'package:learning_zone/flutter_charts/chart_course.dart';
import 'package:learning_zone/flutter_course/flutter_course.dart';
import 'package:learning_zone/python_course/python_course.dart';

class Explore extends StatefulWidget {
  final VoidCallback? onOpenProfile;

  const Explore({super.key, this.onOpenProfile});

  @override
  State<Explore> createState() => _ExploreState();
}

class _ExploreState extends State<Explore> {
  static const Color primaryColor = Color(0xFF008000);
  static const Color backgroundColor = Color(0xFFF5F7F5);

  final PageController _pageController = PageController();
  final List<String> _images = const [
    'assets/sc1.png',
    'assets/sc2.png',
    'assets/sc3.png',
  ];

  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_pageController.hasClients) return;

      final nextPage = (_currentPage + 1) % _images.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Widget _courseTile({
    required String? image,
    BoxFit imageFit = BoxFit.cover,
    required String label,
    required IconData icon,
    required Widget destination,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => destination),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: image != null
                    ? Image.asset(image, fit: imageFit)
                    : Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFE7F5E9), Color(0xFFCDEBD2)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Icon(
                          icon,
                          color: primaryColor,
                          size: 46,
                        ),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(11, 10, 8, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF174D24),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: primaryColor,
                      size: 19,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            const CircleAvatar(
              radius: 20,
              backgroundImage: AssetImage('assets/pic7.png'),
            ),
            const SizedBox(width: 10),
            const Text(
              'EXPLORE',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Open profile',
            onPressed: widget.onOpenProfile,
            icon: const CircleAvatar(
              radius: 19,
              backgroundImage: AssetImage('assets/profile.png'),
            ),
          ),
        ],
      ),
      backgroundColor: backgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Explore Learning',
              style: TextStyle(
                color: primaryColor,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Discover courses and find your next skill.',
              style: TextStyle(color: Colors.black54, fontSize: 15),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x16000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final carouselHeight =
                      (constraints.maxWidth * 0.52).clamp(150.0, 220.0);
                  return SizedBox(
                    height: carouselHeight,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: _images.length,
                        itemBuilder: (context, index) => Image.asset(
                          _images[index],
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                        onPageChanged: (index) {
                          if (_currentPage != index) {
                            setState(() {
                              _currentPage = index;
                            });
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_images.length, (index) {
                final isCurrent = index == _currentPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: isCurrent ? 20 : 7,
                  height: 7,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: isCurrent ? primaryColor : Colors.green.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            const Text(
              'Choose a Course',
              style: TextStyle(
                color: primaryColor,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 700 ? 3 : 2;
                final courses = [
                  _courseTile(
                    image: 'assets/exdart.png',
                    label: 'Dart',
                    icon: Icons.code_rounded,
                    destination: DartCourse(),
                  ),
                  _courseTile(
                    image: 'assets/exflutter.png',
                    label: 'Flutter',
                    icon: Icons.phone_android_rounded,
                    destination: const FlutterCourse(),
                  ),
                  _courseTile(
                    image: 'assets/exflutterch.png',
                    label: 'Flutter Charts',
                    icon: Icons.bar_chart_rounded,
                    destination: FlutterChartCourse(),
                  ),
                  _courseTile(
                    image: 'assets/exstate.png',
                    label: 'State Management',
                    icon: Icons.tune_rounded,
                    destination: StateManagementCourse(),
                  ),
                  _courseTile(
                    image: 'assets/images/python_explore_banner.png',
                    imageFit: BoxFit.cover,
                    label: 'Python',
                    icon: Icons.terminal_rounded,
                    destination: const PythonCourse(),
                  ),
                ];
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: courses.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: columns == 2 ? 0.95 : 1.15,
                  ),
                  itemBuilder: (context, index) => courses[index],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
