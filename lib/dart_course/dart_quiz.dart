import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DartFinalQuiz extends StatefulWidget {
  const DartFinalQuiz({super.key});

  @override
  State<DartFinalQuiz> createState() => _DartFinalQuizState();
}

class _DartFinalQuizState extends State<DartFinalQuiz> {
  int _currentQuestionIndex = 0;
  int _score = 0;
  List<bool?> _userAnswers = List.filled(15, null);
  List<int?> _selectedAnswers = List.filled(15, null);
  bool _quizCompleted = false;
  bool _resultSaved = false;

  final List<Map<String, dynamic>> _quizQuestions = [
    {
      'question': 'What is Dart primarily used for?',
      'options': [
        'Web development only',
        'Mobile apps with Flutter',
        'Backend services only',
        'Game development'
      ],
      'correctAnswer': 1,
      'difficulty': 'Easy',
      'explanation': 'Dart is the primary language for Flutter, which is used for building cross-platform mobile, web, and desktop applications.'
    },
    {
      'question': 'What is the entry point of a Dart application?',
      'options': [
        'init()',
        'start()',
        'main()',
        'runApp()'
      ],
      'correctAnswer': 2,
      'difficulty': 'Easy',
      'explanation': 'Every Dart program starts execution from the main() function.'
    },
    {
      'question': 'Which keyword is used for compile-time constants?',
      'options': [
        'final',
        'static',
        'const',
        'var'
      ],
      'correctAnswer': 2,
      'difficulty': 'Easy',
      'explanation': 'const is used for compile-time constants, while final is for runtime constants.'
    },
    {
      'question': 'What are Named Parameters in Dart?',
      'options': [
        'Parameters with default values only',
        'Parameters passed by name in curly braces {}',
        'Parameters that must always be provided',
        'Parameters that are optional by default'
      ],
      'correctAnswer': 1,
      'difficulty': 'Medium',
      'explanation': 'Named parameters are enclosed in curly braces {} and can be passed in any order by name.'
    },
    {
      'question': 'What is a Higher-Order Function?',
      'options': [
        'A function with many parameters',
        'A function that returns a high value',
        'A function that takes another function as parameter or returns a function',
        'A function defined at the top level'
      ],
      'correctAnswer': 2,
      'difficulty': 'Medium',
      'explanation': 'Higher-order functions either accept functions as parameters, return functions, or both.'
    },
    {
      'question': 'What does the "late" keyword do?',
      'options': [
        'Makes a variable lazy initialized',
        'Delays function execution',
        'Slows down variable access',
        'Makes a variable nullable'
      ],
      'correctAnswer': 0,
      'difficulty': 'Medium',
      'explanation': 'late variables are initialized only when they are first accessed (lazy initialization).'
    },
    {
      'question': 'What are Mixins in Dart?',
      'options': [
        'A type of inheritance',
        'A way to reuse code across multiple class hierarchies',
        'A special kind of abstract class',
        'A method for creating singletons'
      ],
      'correctAnswer': 1,
      'difficulty': 'Medium',
      'explanation': 'Mixins allow you to reuse a class\'s code in multiple class hierarchies without inheritance.'
    },
    {
      'question': 'What is an Extension Method?',
      'options': [
        'A method that extends class memory',
        'A way to add new methods to existing classes',
        'A method that runs in background',
        'A method that extends runtime'
      ],
      'correctAnswer': 1,
      'difficulty': 'Medium',
      'explanation': 'Extension methods allow adding functionality to existing libraries or classes.'
    },
    {
      'question': 'What is Null Safety in Dart?',
      'options': [
        'A feature that makes all variables nullable',
        'A compiler feature that prevents null reference errors',
        'A runtime check for null values',
        'A way to automatically handle null exceptions'
      ],
      'correctAnswer': 1,
      'difficulty': 'Medium',
      'explanation': 'Null safety helps eliminate null reference errors at compile time.'
    },
    {
      'question': 'What are Isolates in Dart?',
      'options': [
        'Lightweight threads',
        'Independent workers with separate memory heaps',
        'Shared memory workers',
        'Background tasks'
      ],
      'correctAnswer': 1,
      'difficulty': 'Hard',
      'explanation': 'Isolates are independent workers that don\'t share memory and communicate via message passing.'
    },
    {
      'question': 'What is Sound Null Safety?',
      'options': [
        'Runtime null checking',
        'Compile-time guarantee that non-nullable variables can\'t be null',
        'Optional null checking',
        'Automatic null conversion'
      ],
      'correctAnswer': 1,
      'difficulty': 'Hard',
      'explanation': 'Sound null safety provides guarantees at compile time that eliminate null reference errors.'
    },
    {
      'question': 'What are Generics with Constraints?',
      'options': [
        'Generics that can only use primitive types',
        'Generics restricted to specific types using "extends"',
        'Generics with runtime type checking',
        'Generics that work with null types only'
      ],
      'correctAnswer': 1,
      'difficulty': 'Hard',
      'explanation': 'Generics can be constrained to specific types or their subtypes using the "extends" keyword.'
    },
    {
      'question': 'What is a Callable Class?',
      'options': [
        'A class that can be called like a function',
        'A class with only one method',
        'A class that implements Function interface',
        'A class used for callbacks only'
      ],
      'correctAnswer': 0,
      'difficulty': 'Hard',
      'explanation': 'Classes with a call() method can be invoked like functions.'
    },
    {
      'question': 'What is FFI in Dart?',
      'options': [
        'Fast Function Interface',
        'Foreign Function Interface',
        'Flutter Function Integration',
        'Future Function Interface'
      ],
      'correctAnswer': 1,
      'difficulty': 'Hard',
      'explanation': 'FFI (Foreign Function Interface) allows Dart to call C/C++ native libraries.'
    },
    {
      'question': 'What are Stream Transformers?',
      'options': [
        'Tools to convert streams to futures',
        'Objects that transform stream data before delivery',
        'Methods to pause and resume streams',
        'Utilities to merge multiple streams'
      ],
      'correctAnswer': 1,
      'difficulty': 'Hard',
      'explanation': 'Stream transformers modify stream data through various operations before delivering to listeners.'
    },
  ];


void _answerQuestion(int selectedOption) {
  final index = _currentQuestionIndex;
  final correctAnswer =
      _quizQuestions[index]['correctAnswer'] as int;

  setState(() {
    // Purana correct answer tha to score kam karein
    if (_selectedAnswers[index] != null &&
        _selectedAnswers[index] == correctAnswer) {
      _score--;
    }

    _selectedAnswers[index] = selectedOption;

    final isCorrect = selectedOption == correctAnswer;
    _userAnswers[index] = isCorrect;

    if (isCorrect) {
      _score++;
    }
  });
}



  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

Future<void> _saveQuizResult() async {
  if (_resultSaved) return;

  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    debugPrint('ERROR: User is not logged in!');
    return;
  }

  try {
    final total = _quizQuestions.length;

    final percentage =
        (_score / total * 100).round();

    final result = await FirebaseFirestore.instance
        .collection('student_results')
        .add({
      'studentId': user.uid,
      'quizName': 'Dart Final Quiz',
      'courseName': 'Dart',
      'score': _score,
      'total': total,
      'correctAnswers': _score,
      'wrongAnswers': total - _score,
      'percentage': percentage,
      'completedAt': FieldValue.serverTimestamp(),
    });

    _resultSaved = true;

    debugPrint('SUCCESS: Dart Quiz Saved!');
    debugPrint('Document ID: ${result.id}');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Quiz result saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  } on FirebaseException catch (e) {
    debugPrint('FIREBASE ERROR CODE: ${e.code}');
    debugPrint('FIREBASE ERROR MESSAGE: ${e.message}');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: ${e.code}')),
      );
    }
  } catch (e) {
    debugPrint('OTHER ERROR: $e');
  }
}

void _resetQuiz() {
  setState(() {
    _currentQuestionIndex = 0;
    _score = 0;
    _userAnswers = List.filled(_quizQuestions.length, null);
    _selectedAnswers = List.filled(_quizQuestions.length, null);
    _quizCompleted = false;
    _resultSaved = false;
  });
}
  Color _getDifficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return Colors.green;
      case 'Medium':
        return Colors.orange;
      case 'Hard':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF008000),
        title: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            const CircleAvatar(
              radius: 20,
              backgroundImage: AssetImage('assets/pic7.png'),
            ),
            const SizedBox(width: 10),
            const Text(
              'DART FINAL QUIZ',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 20
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: _quizCompleted ? _buildResultsScreen() : _buildQuizScreen(),
        ),
      ),
    );
  }

  Widget _buildQuizScreen() {
    final currentQuestion = _quizQuestions[_currentQuestionIndex];
    final progress = (_currentQuestionIndex + 1) / _quizQuestions.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progress Bar Card
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF006400), Color(0xFF03C03C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                  color: Colors.grey,
                  blurRadius: 4,
                  offset: Offset(2, 2)
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white.withValues(alpha: 0.3),
                color: Colors.white,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question ${_currentQuestionIndex + 1}/${_quizQuestions.length}',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getDifficultyColor(currentQuestion['difficulty']).withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      currentQuestion['difficulty'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Question Card
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF006400), Color(0xFF03C03C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                  color: Colors.grey,
                  blurRadius: 4,
                  offset: Offset(2, 2)
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.white,
                    child: Text(
                      '${_currentQuestionIndex + 1}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF006400)
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      currentQuestion['question'],
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // Options
              ...List.generate(
                (currentQuestion['options'] as List).length,
                    (index) => _buildOptionButton(index, currentQuestion),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Navigation Buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ElevatedButton(
              onPressed: _currentQuestionIndex > 0 ? _previousQuestion : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF006400),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                elevation: 3,
              ),
              child: const Row(
                children: [
                  Icon(Icons.arrow_back),
                  SizedBox(width: 8),
                  Text(
                    'Previous',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            ElevatedButton(
onPressed: () async {
  if (_selectedAnswers[_currentQuestionIndex] == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please select an answer first!'),
      ),
    );
    return;
  }

  if (_currentQuestionIndex < _quizQuestions.length - 1) {
    setState(() {
      _currentQuestionIndex++;
    });
  } else {
    setState(() {
      _quizCompleted = true;
    });

    await _saveQuizResult();
  }
},

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF006400),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                elevation: 3,
              ),
              child: Row(
                children: [
                  Text(
                    _currentQuestionIndex == _quizQuestions.length - 1
                        ? 'Finish'
                        : 'Next',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Question Status
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF006400), Color(0xFF03C03C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                  color: Colors.grey,
                  blurRadius: 4,
                  offset: Offset(2, 2)
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Question Status',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(
                  _quizQuestions.length,
                      (index) => GestureDetector(
                    onTap: () {
                      setState(() {
                        _currentQuestionIndex = index;
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _userAnswers[index] == null
                            ? Colors.white.withValues(alpha: 0.3)
                            : _userAnswers[index]!
                            ? Colors.green
                            : Colors.red,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _currentQuestionIndex == index
                              ? Colors.white
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: _userAnswers[index] == null
                                ? Colors.white
                                : Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

 Widget _buildOptionButton(int index, Map<String, dynamic> question) {
  final selectedOption = _selectedAnswers[_currentQuestionIndex];
  final correctAnswer = question['correctAnswer'] as int;

  final isCorrectOption = index == correctAnswer;
  final isWrongSelected =
      selectedOption == index && index != correctAnswer;

  final isSelected = selectedOption != null && isCorrectOption;
  final isWrong = isWrongSelected;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: ElevatedButton(
        onPressed: () => _answerQuestion(index),
        style: ElevatedButton.styleFrom(
       backgroundColor: selectedOption == null
    ? Colors.white
    : isCorrectOption
        ? Colors.green
        : isWrongSelected
            ? Colors.red
            : Colors.white,
          foregroundColor: isSelected || isWrong
              ? Colors.white
              : const Color(0xFF006400), // Ye color text ka hai
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(
              color: isSelected
                  ? Colors.green
                  : isWrong
                  ? Colors.red
                  : const Color(0xFF006400), // Border color
              width: 2,
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          alignment: Alignment.centerLeft,
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected || isWrong
                    ? Colors.white
                    : const Color(0xFF006400),
                border: Border.all(
                  color: isSelected || isWrong
                      ? Colors.white
                      : const Color(0xFF006400),
                  width: 2,
                ),
              ),
              child: Center(
                child: isSelected
                    ? Icon(Icons.check,
                    size: 18,
                    color: Colors.green[800])
                    : isWrong
                    ? Icon(Icons.close,
                    size: 18,
                    color: Colors.red[800])
                    : Text(
                  String.fromCharCode(65 + index),
                  style: TextStyle(
                    color: isSelected || isWrong
                        ? const Color(0xFF006400)
                        : Colors.white, // Circle ke andar text ka color
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                question['options'][index],
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isSelected || isWrong
                      ? Colors.white
                      : const Color(0xFF006400),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsScreen() {
    final percentage = (_score / _quizQuestions.length * 100).round();
    String resultMessage = '';
    Color resultColor = Colors.white;

    if (percentage >= 90) {
      resultMessage = 'Excellent! Dart Master!';
      resultColor = Colors.white;
    } else if (percentage >= 70) {
      resultMessage = 'Great Job! Well done!';
      resultColor = Colors.white;
    } else if (percentage >= 50) {
      resultMessage = 'Good Effort! Keep learning!';
      resultColor = Colors.white;
    } else {
      resultMessage = 'Keep practicing! You can do better!';
      resultColor = Colors.white;
    }

    return Column(
      children: [
        // Result Card
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF006400), Color(0xFF03C03C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                  color: Colors.grey,
                  blurRadius: 4,
                  offset: Offset(2, 2)
              ),
            ],
          ),
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              Icon(
                percentage >= 70 ? Icons.emoji_events : Icons.school,
                size: 80,
                color: Colors.white,
              ),
              const SizedBox(height: 20),
              Text(
                resultMessage,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: resultColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),

              // Score Circle
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: CircularProgressIndicator(
                      value: percentage / 100,
                      strokeWidth: 10,
                      backgroundColor: Colors.white.withValues(alpha: 0.3),
                      color: Colors.white,
                    ),
                  ),
                  Column(
                    children: [
                      const Text(
                        'Score',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '$_score/${_quizQuestions.length}',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '$percentage%',
                        style: const TextStyle(
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Statistics
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatCard('Easy', Colors.green, _countQuestionsByDifficulty('Easy')),
                  _buildStatCard('Medium', Colors.orange, _countQuestionsByDifficulty('Medium')),
                  _buildStatCard('Hard', Colors.red, _countQuestionsByDifficulty('Hard')),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 30),

        // Action Buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF006400),
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 3,
              ),
              child: const Row(
                children: [
                  Icon(Icons.home),
                  SizedBox(width: 8),
                  Text(
                    'Back to Course',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            ElevatedButton(
              onPressed: _resetQuiz,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF006400),
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 3,
              ),
              child: const Row(
                children: [
                  Icon(Icons.refresh),
                  SizedBox(width: 8),
                  Text(
                    'Retry Quiz',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Review Answers Button
        ElevatedButton(
          onPressed: _showReviewAnswers,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF006400),
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            elevation: 3,
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.reviews_sharp),
              SizedBox(width: 8),
              Text(
                'Review Answers',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildStatCard(String difficulty, Color color, int count) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Text(
              count.toString(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          difficulty,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  int _countQuestionsByDifficulty(String difficulty) {
    return _quizQuestions.where((q) => q['difficulty'] == difficulty).length;
  }

  void _showReviewAnswers() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Color(0xFF006400),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Quiz Review',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(25),
                      topRight: Radius.circular(25),
                    ),
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _quizQuestions.length,
                    itemBuilder: (context, index) {
                      final question = _quizQuestions[index];
                      final isCorrect = _userAnswers[index] == true;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF006400), Color(0xFF03C03C)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.grey,
                              blurRadius: 3,
                              offset: Offset(1, 1),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isCorrect ? Colors.green : Colors.red,
                                    ),
                                    child: Center(
                                      child: Icon(
                                        isCorrect ? Icons.check : Icons.close,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Q${index + 1}:',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _getDifficultyColor(question['difficulty'])
                                          .withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Text(
                                      question['difficulty'],
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                question['question'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 15),
                              Text(
                                'Correct Answer: ${question['options'][question['correctAnswer']]}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.green[100],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Explanation: ${question['explanation']}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.white,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}