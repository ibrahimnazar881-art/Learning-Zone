import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class StateManagementFinalQuiz extends StatefulWidget {
  const StateManagementFinalQuiz({super.key});

  @override
  State<StateManagementFinalQuiz> createState() => _StateManagementFinalQuizState();
}

class _StateManagementFinalQuizState extends State<StateManagementFinalQuiz> {
  int _currentQuestionIndex = 0;
  int _score = 0;
  List<bool?> _userAnswers = List.filled(15, null);
  bool _quizCompleted = false;

  final List<Map<String, dynamic>> _quizQuestions = [
    {
      'question': 'What is State in Flutter?',
      'options': [
        'A fixed configuration of a widget',
        'Data or information that can change during a widget\'s lifetime',
        'The visual appearance of a widget',
        'A method to create animations'
      ],
      'correctAnswer': 1,
      'difficulty': 'Easy',
      'explanation': 'State represents mutable data that can change and trigger UI updates in Flutter widgets.'
    },
    {
      'question': 'What is the main difference between StatelessWidget and StatefulWidget?',
      'options': [
        'StatelessWidget is faster',
        'StatefulWidget can maintain mutable state',
        'StatelessWidget has more features',
        'StatefulWidget cannot be animated'
      ],
      'correctAnswer': 1,
      'difficulty': 'Easy',
      'explanation': 'StatefulWidget can maintain mutable state while StatelessWidget is immutable once built.'
    },
    {
      'question': 'What does setState() do?',
      'options': [
        'Changes the widget type',
        'Notifies Flutter that state has changed and UI needs rebuilding',
        'Saves state to local storage',
        'Creates a new widget instance'
      ],
      'correctAnswer': 1,
      'difficulty': 'Easy',
      'explanation': 'setState() tells Flutter that the state has changed, triggering a rebuild of the widget.'
    },
    {
      'question': 'What is the difference between local and global state?',
      'options': [
        'Local state is for animations only',
        'Local state affects one widget, global state affects multiple widgets',
        'Global state is faster than local state',
        'Local state cannot be changed'
      ],
      'correctAnswer': 1,
      'difficulty': 'Easy',
      'explanation': 'Local state is managed within a single widget, while global state is shared across multiple widgets.'
    },
    {
      'question': 'What is State Lifting?',
      'options': [
        'Moving state down to child widgets',
        'Removing state from widgets',
        'Moving state up to a common ancestor to share between widgets',
        'Optimizing state for performance'
      ],
      'correctAnswer': 2,
      'difficulty': 'Easy',
      'explanation': 'State lifting involves moving state up the widget tree to make it accessible to multiple widgets.'
    },
    {
      'question': 'What is Provider in Flutter?',
      'options': [
        'A database management package',
        'A state management package using InheritedWidget internally',
        'A UI animation library',
        'A network request handler'
      ],
      'correctAnswer': 1,
      'difficulty': 'Medium',
      'explanation': 'Provider is a popular state management solution that uses InheritedWidget to efficiently propagate data.'
    },
    {
      'question': 'What is ChangeNotifier?',
      'options': [
        'A widget that changes color',
        'A class that provides change notifications to its listeners',
        'A method to notify parent widgets',
        'A type of animation controller'
      ],
      'correctAnswer': 1,
      'difficulty': 'Medium',
      'explanation': 'ChangeNotifier is a class that notifies listeners when its state changes, commonly used with Provider.'
    },
    {
      'question': 'What is the difference between context.read() and context.watch()?',
      'options': [
        'read() is faster, watch() is slower',
        'read() listens to changes, watch() reads once',
        'read() reads value without listening, watch() listens and rebuilds',
        'There is no difference'
      ],
      'correctAnswer': 2,
      'difficulty': 'Medium',
      'explanation': 'context.read() reads a provider value once without listening, while context.watch() listens for changes and rebuilds.'
    },
    {
      'question': 'What is Riverpod?',
      'options': [
        'A river animation package',
        'A modern, compile-safe state management solution',
        'A database ORM tool',
        'A UI testing framework'
      ],
      'correctAnswer': 1,
      'difficulty': 'Medium',
      'explanation': 'Riverpod is a modern state management library that provides compile-time safety and testability.'
    },
    {
      'question': 'What is ValueNotifier used for?',
      'options': [
        'Managing complex state hierarchies',
        'Holding a single value and notifying listeners when it changes',
        'Creating animations only',
        'Handling network requests'
      ],
      'correctAnswer': 1,
      'difficulty': 'Medium',
      'explanation': 'ValueNotifier is a simple way to hold a single mutable value and notify listeners when it changes.'
    },
    {
      'question': 'What is the BLoC pattern?',
      'options': [
        'A UI design pattern',
        'A state management pattern using streams and events',
        'A database architecture',
        'A navigation pattern'
      ],
      'correctAnswer': 1,
      'difficulty': 'Hard',
      'explanation': 'BLoC (Business Logic Component) is a state management pattern that uses streams to separate business logic from UI.'
    },
    {
      'question': 'What are Events in BLoC?',
      'options': [
        'UI animations',
        'User interactions or inputs that trigger state changes',
        'Network response objects',
        'Database queries'
      ],
      'correctAnswer': 1,
      'difficulty': 'Hard',
      'explanation': 'Events in BLoC represent user actions or inputs that trigger state transitions.'
    },
    {
      'question': 'What is a Cubit?',
      'options': [
        'A simplified version of BLoC without events',
        'A 3D animation tool',
        'A database migration tool',
        'A UI component library'
      ],
      'correctAnswer': 0,
      'difficulty': 'Hard',
      'explanation': 'Cubit is a simpler alternative to BLoC that doesn\'t use events, making it easier for simpler state management.'
    },
    {
      'question': 'What is HydratedBloc?',
      'options': [
        'A BLoC that needs water',
        'A BLoC that persists and restores state from local storage',
        'A BLoC with animations',
        'A BLoC for network requests only'
      ],
      'correctAnswer': 1,
      'difficulty': 'Hard',
      'explanation': 'HydratedBloc automatically persists and restores BLoC state to local storage.'
    },
    {
      'question': 'What is immutable state and why is it important?',
      'options': [
        'State that cannot be animated',
        'State that cannot be changed after creation, preventing unexpected bugs',
        'State that is stored in memory only',
        'State that is automatically saved'
      ],
      'correctAnswer': 1,
      'difficulty': 'Hard',
      'explanation': 'Immutable state cannot be modified after creation, which helps prevent bugs and makes state changes predictable.'
    },
  ];

Future<void> _saveQuizResult() async {
  try {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      debugPrint('USER NOT LOGGED IN');
      return;
    }

    await FirebaseFirestore.instance
        .collection('student_results')
        .add({
      'quizId': 'state_management_final',
      'quizTitle': 'State Management',
      'score': _score,
      'studentId': user.uid,
      'studentName': user.displayName ?? user.email ?? 'Student',
      'timestamp': FieldValue.serverTimestamp(),
      'total': _quizQuestions.length,
    });

    debugPrint('State Management result saved successfully!');
  } catch (e) {
    debugPrint('Error saving State Management result: $e');
  }
}

void _answerQuestion(int selectedOption) {
  if (_userAnswers[_currentQuestionIndex] != null) {
    return;
  }

  bool isCorrect = selectedOption ==
      _quizQuestions[_currentQuestionIndex]['correctAnswer'];

  setState(() {
    _userAnswers[_currentQuestionIndex] = isCorrect;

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

  void _resetQuiz() {
    setState(() {
      _currentQuestionIndex = 0;
      _score = 0;
      _userAnswers = List.filled(_quizQuestions.length, null);
      _quizCompleted = false;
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
              'STATE MANAGEMENT QUIZ',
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
                    child: Icon(
                      Icons.sync,
                      color: Colors.blue[400],
                      size: 24,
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
              onPressed: () {
                if (_userAnswers[_currentQuestionIndex] == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Please select an answer before proceeding!'),
                      backgroundColor: Colors.orange[800],
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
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
                _saveQuizResult();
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
    
final selectedAnswer = _userAnswers[_currentQuestionIndex];

final isSelected = selectedAnswer != null &&
    index == question['correctAnswer'];

final isWrong = selectedAnswer != null &&
    index != question['correctAnswer'] &&
    selectedAnswer == false;


    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: ElevatedButton(
        onPressed: () => _answerQuestion(index),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected
              ? Colors.green.withValues(alpha: 0.9)
              : isWrong
              ? Colors.red.withValues(alpha: 0.8)
              : Colors.white,
          foregroundColor: isSelected || isWrong
              ? Colors.white
              : const Color(0xFF006400),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(
              color: isSelected
                  ? Colors.green
                  : isWrong
                  ? Colors.red
                  : const Color(0xFF006400),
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
                        : Colors.white,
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
      resultMessage = 'State Management Master! Excellent!';
      resultColor = Colors.white;
    } else if (percentage >= 70) {
      resultMessage = 'Great Job! You Understand State Management Well!';
      resultColor = Colors.white;
    } else if (percentage >= 50) {
      resultMessage = 'Good Effort! Keep Practicing State Management!';
      resultColor = Colors.white;
    } else {
      resultMessage = 'Keep Learning! State Management Gets Easier!';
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
                Icons.sync_outlined,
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
                                  Icon(
                                    Icons.sync,
                                    color: Colors.white,
                                    size: 24,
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