
import 'package:flutter/material.dart';
import 'python_easy.dart';
import 'python_medium.dart';
import 'python_hard.dart';
import 'python_quiz.dart';

class PythonCourse extends StatelessWidget {
  const PythonCourse({super.key});

  static const Color primaryColor = Color(0xFF008000);

  Widget stageCard(
    BuildContext context,
    String title,
    String subtitle,
    String imagePath,
    Widget page,
  ) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => page),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 10,
        ),
        height: 100,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF006400),
              Color(0xFF03C03C),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
              const Spacer(),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white,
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
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: const Text(
          'PYTHON CONCEPTS',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            stageCard(
              context,
              'Stage 1',
              'Easy',
              'assets/images/python_easy.png',
              const PythonEasy(),
            ),
            stageCard(
              context,
              'Stage 2',
              'Medium',
              'assets/images/python_medium.png',
              const PythonMedium(),
            ),
            stageCard(
              context,
              'Stage 3',
              'Hard',
              'assets/images/python_hard.png',
              const PythonHard(),
            ),
            stageCard(
              context,
              'Final Quiz',
              'Test Your Knowledge',
              'assets/images/python_quiz.png',
              const PythonFinalQuiz(),
            ),
          ],
        ),
      ),
    );
  }
}
