
import 'package:flutter/material.dart';
import 'package:learning_zone/student_dashboard.dart';
import 'profile_page.dart';
import 'explore.dart';

class Navigation extends StatefulWidget {
  const Navigation({super.key});

  @override
  State<Navigation> createState() => _NavigationState();
}

class _NavigationState extends State<Navigation> {
  int myindex = 0;
  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();
    pages = [
      StudentDashboard(onOpenProfile: _showProfile),
      Explore(onOpenProfile: _showProfile),
      Profile(onBack: _showHome),
    ];
  }

  void _showHome() {
    setState(() {
      myindex = 0;
    });
  }

  void _showProfile() {
    setState(() {
      myindex = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: IndexedStack(
        index: myindex,
        children: List.generate(pages.length, (index) {
          final isSelected = myindex == index;
          return IgnorePointer(
            ignoring: !isSelected,
            child: ExcludeSemantics(
              excluding: !isSelected,
              child: AnimatedSlide(
                offset: isSelected ? Offset.zero : const Offset(0, 0.015),
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: isSelected ? 1 : 0,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  child: pages[index],
                ),
              ),
            ),
          );
        }),
      ),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        currentIndex: myindex,
        elevation: 12,
        iconSize: 22,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
        selectedIconTheme: const IconThemeData(size: 23),
        unselectedIconTheme: const IconThemeData(size: 22),
        showSelectedLabels: true,
        showUnselectedLabels: true,

        onTap: (index) {
          setState(() {
            myindex = index;
          });
        },

        selectedItemColor: const Color(0xFF087A35),
        unselectedItemColor: const Color(0xFF819087),

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
