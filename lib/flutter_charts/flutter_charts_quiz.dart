import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FlutterChartFinalQuiz extends StatefulWidget {
  const FlutterChartFinalQuiz({super.key});

  @override
  State<FlutterChartFinalQuiz> createState() => _FlutterChartFinalQuizState();
}

class _FlutterChartFinalQuizState extends State<FlutterChartFinalQuiz> {
  int _currentQuestionIndex = 0;
  int _score = 0;
  List<bool?> _userAnswers = List.filled(15, null);
  bool _quizCompleted = false;

  final List<Map<String, dynamic>> _quizQuestions = [
    {
      'question': 'What is a Chart in Flutter?',
      'options': [
        'A mathematical equation',
        'A database storage method',
        'A graphical representation of data',
        'A state management solution'
      ],
      'correctAnswer': 2,
      'difficulty': 'Easy',
      'explanation': 'Charts are graphical representations used to visualize data trends and patterns.'
    },
    {
      'question': 'Which package is most popular for charts in Flutter?',
      'options': [
        'http',
        'provider',
        'fl_chart',
        'sqflite'
      ],
      'correctAnswer': 2,
      'difficulty': 'Easy',
      'explanation': 'fl_chart is one of the most popular and feature-rich charting packages for Flutter.'
    },
    {
      'question': 'What is the main purpose of a PieChart?',
      'options': [
        'To show trends over time',
        'To compare categories side-by-side',
        'To show proportions of a whole',
        'To display financial data'
      ],
      'correctAnswer': 2,
      'difficulty': 'Easy',
      'explanation': 'Pie charts are ideal for showing how different parts contribute to a whole.'
    },
    {
      'question': 'What is a stacked bar chart?',
      'options': [
        'A chart with bars stacked vertically on top of each other',
        'A chart with horizontal bars only',
        'A chart with animated bars',
        'A chart with rounded corners'
      ],
      'correctAnswer': 0,
      'difficulty': 'Medium',
      'explanation': 'Stacked bar charts show multiple data series stacked on top of each other in a single bar.'
    },
    {
      'question': 'What are chart legends used for?',
      'options': [
        'To add decorative elements',
        'To show data values directly on chart',
        'To explain color/symbol mapping for data series',
        'To enable zoom functionality'
      ],
      'correctAnswer': 2,
      'difficulty': 'Medium',
      'explanation': 'Legends help users understand what each color or symbol represents in the chart.'
    },
    {
      'question': 'How can charts be made interactive?',
      'options': [
        'By adding more colors',
        'Through touch gestures, tooltips, and zoom/pan',
        'By using larger fonts',
        'By removing gridlines'
      ],
      'correctAnswer': 1,
      'difficulty': 'Medium',
      'explanation': 'Interactive features like tooltips, touch gestures, and zoom/pan improve user engagement.'
    },
    {
      'question': 'What is a radar chart?',
      'options': [
        'A circular chart for time-based data',
        'A chart shaped like a radar screen with multiple axes',
        'A chart that shows financial trends',
        'A chart with only two dimensions'
      ],
      'correctAnswer': 1,
      'difficulty': 'Medium',
      'explanation': 'Radar charts display multivariate data on axes starting from the same point.'
    },
    {
      'question': 'What is the purpose of chart tooltips?',
      'options': [
        'To make charts prettier',
        'To show detailed data when user interacts with chart elements',
        'To replace legends',
        'To animate charts'
      ],
      'correctAnswer': 1,
      'difficulty': 'Medium',
      'explanation': 'Tooltips provide additional information when users hover or tap on chart elements.'
    },
    {
      'question': 'How are chart colors typically customized?',
      'options': [
        'Through CSS styles',
        'Using color properties in chart configuration',
        'By editing package source code',
        'Using platform-specific APIs'
      ],
      'correctAnswer': 1,
      'difficulty': 'Medium',
      'explanation': 'Most chart packages provide color customization options through their configuration properties.'
    },
    {
      'question': 'How to implement a real-time chart in Flutter?',
      'options': [
        'Use hardcoded static data',
        'Use Streams or state management with periodic updates',
        'Only use offline data',
        'Use SQLite database directly'
      ],
      'correctAnswer': 1,
      'difficulty': 'Hard',
      'explanation': 'Real-time charts can be implemented using Streams or state management to feed dynamic data.'
    },
    {
      'question': 'What is a Candlestick chart primarily used for?',
      'options': [
        'Weather data visualization',
        'Financial market price movements',
        'Social media analytics',
        'Geographic data mapping'
      ],
      'correctAnswer': 1,
      'difficulty': 'Hard',
      'explanation': 'Candlestick charts are commonly used in finance to show price movements over time.'
    },
    {
      'question': 'What is a Heatmap chart?',
      'options': [
        'A chart that shows temperature data only',
        'A matrix using color intensity to represent values',
        'A chart with heating animations',
        'A 3D surface plot'
      ],
      'correctAnswer': 1,
      'difficulty': 'Hard',
      'explanation': 'Heatmaps use color shading to represent data values in a matrix format.'
    },
    {
      'question': 'How can you handle large datasets in charts?',
      'options': [
        'Display all data points without optimization',
        'Use data sampling, efficient rendering, or lazy loading',
        'Reduce chart size',
        'Use only basic colors'
      ],
      'correctAnswer': 1,
      'difficulty': 'Hard',
      'explanation': 'Large datasets require optimization techniques like sampling or lazy loading for smooth performance.'
    },
    {
      'question': 'What are chart annotations used for?',
      'options': [
        'To add background images',
        'To highlight specific data points or events',
        'To replace axis labels',
        'To change chart type dynamically'
      ],
      'correctAnswer': 1,
      'difficulty': 'Hard',
      'explanation': 'Annotations help draw attention to important data points or events in the chart.'
    },
    {
      'question': 'How can charts be exported as images?',
      'options': [
        'By taking screenshots manually',
        'Using RepaintBoundary and image conversion methods',
        'By emailing the chart data',
        'Using web APIs only'
      ],
      'correctAnswer': 1,
      'difficulty': 'Hard',
      'explanation': 'Flutter provides ways to convert widgets to images using RepaintBoundary for export functionality.'
    },
  ];

Future<void> _saveQuizResult() async {
  try {
    debugPrint('SAVE FUNCTION CALLED');

    final user = FirebaseAuth.instance.currentUser;

    debugPrint('CURRENT USER: ${user?.uid}');

    if (user == null) {
      debugPrint('USER NOT LOGGED IN');
      return;
    }

    await FirebaseFirestore.instance
        .collection('student_results')
        .add({
      'quizId': 'charts_final',
      'quizTitle': 'Flutter Charts',
      'score': _score,
      'studentId': user.uid,
      'studentName':
          user.displayName ?? user.email ?? 'Student',
      'timestamp': FieldValue.serverTimestamp(),
      'total': _quizQuestions.length,
    });

    debugPrint('Flutter Charts result saved successfully!');
  } catch (e) {
    debugPrint('FIREBASE SAVE ERROR: $e');
  }
}

void _answerQuestion(int selectedOption) {
  if (_userAnswers[_currentQuestionIndex] != null) return;

  setState(() {
    _userAnswers[_currentQuestionIndex] =
        selectedOption ==
        _quizQuestions[_currentQuestionIndex]['correctAnswer'];

    if (_userAnswers[_currentQuestionIndex] == true) {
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

  IconData _getChartIcon(String question) {
    if (question.toLowerCase().contains('pie')) return Icons.pie_chart;
    if (question.toLowerCase().contains('bar')) return Icons.bar_chart;
    if (question.toLowerCase().contains('line')) return Icons.show_chart;
    if (question.toLowerCase().contains('heat')) return Icons.whatshot;
    if (question.toLowerCase().contains('candle')) return Icons.candlestick_chart;
    if (question.toLowerCase().contains('radar')) return Icons.radar;
    return Icons.insert_chart;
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
              'FLUTTER CHARTS QUIZ',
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
                      _getChartIcon(currentQuestion['question']),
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
              onPressed: () async {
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
    final isSelected = _userAnswers[_currentQuestionIndex] != null &&
        index == question['correctAnswer'];
    final isWrong = _userAnswers[_currentQuestionIndex] == false &&
        _userAnswers[_currentQuestionIndex] != null &&
        index != question['correctAnswer'];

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
      resultMessage = 'Chart Master! Excellent Work!';
      resultColor = Colors.white;
    } else if (percentage >= 70) {
      resultMessage = 'Great Job! You Understand Charts Well!';
      resultColor = Colors.white;
    } else if (percentage >= 50) {
      resultMessage = 'Good Effort! Keep Practicing Charts!';
      resultColor = Colors.white;
    } else {
      resultMessage = 'Keep Learning! Charts Will Get Easier!';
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
                percentage >= 70 ? Icons.auto_awesome : Icons.school,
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
                                    _getChartIcon(question['question']),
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