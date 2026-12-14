import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:learning_zone/quiz/quiz_result.dart';
import 'package:learning_zone/model_class/question_class.dart';

class QuizPage extends StatefulWidget {
  final String quizId;
  final String quizTitle;

  const QuizPage({
    super.key,
    required this.quizId,
    required this.quizTitle,
  });

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  static const Color primaryColor = Color(0xFF008000);

  int currentIndex = 0;
  List<Question> questions = [];
  List<int> selectedAnswers = [];

  bool isLoading = true;
  bool isSubmitting = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadQuestions();
  }

  Future<void> loadQuestions() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('quizzes')
          .doc(widget.quizId)
          .collection('questions')
          .get();

      final loadedQuestions = <Question>[];

      for (final doc in snapshot.docs) {
        final data = doc.data();

        final questionText = data['question']?.toString().trim() ?? '';
        final rawOptions = data['options'];
        final correctAnswer = data['correctAnswer']?.toString() ?? '';

        if (questionText.isEmpty || rawOptions is! List) {
          continue;
        }

        final options = rawOptions.map((item) => item.toString()).toList();

        // Is quiz mein har question ke 4 options required hain.
        if (options.length != 4) {
          continue;
        }

        final correctIndex = options.indexOf(correctAnswer);
        if (correctIndex == -1) {
          continue;
        }

        loadedQuestions.add(
          Question(
            text: questionText,
            options: options,
            correctIndex: correctIndex,
          ),
        );
      }

      if (!mounted) return;

      loadedQuestions.shuffle(Random());

      setState(() {
        questions = loadedQuestions;
        selectedAnswers = List<int>.filled(loadedQuestions.length, -1);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }


Future<void> goToResultPage() async {
  if (isSubmitting) return;

  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please login first!')),
    );
    return;
  }

  if (questions.isEmpty) return;

  setState(() {
    isSubmitting = true;
  });

  int score = 0;

  for (int i = 0; i < questions.length; i++) {
    if (selectedAnswers[i] == questions[i].correctIndex) {
      score++;
    }
  }

  try {
    final resultData = {
      'studentId': user.uid,
      'studentName':
          user.displayName ?? user.email ?? 'Unknown Student',
      'quizId': widget.quizId,
      'quizTitle': widget.quizTitle,
      'score': score,
      'total': questions.length,
      'percentage': (score / questions.length * 100).round(),
      'timestamp': FieldValue.serverTimestamp(),
    };

    await FirebaseFirestore.instance
        .collection('student_results')
        .add(resultData);

    debugPrint('QUIZ RESULT SAVED SUCCESSFULLY');

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultPage(
          score: score,
          total: questions.length,
        ),
      ),
    );
  } catch (e) {
    debugPrint('FIRESTORE SAVE ERROR: $e');

    if (!mounted) return;

    setState(() {
      isSubmitting = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Unable to save result: $e')),
    );
  }
}

  Future<void> confirmFinish() async {
    final unanswered =
        selectedAnswers.where((answer) => answer == -1).length;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Finish Quiz'),
          content: Text(
            unanswered > 0
                ? 'You have $unanswered unanswered questions. Do you want to finish?'
                : 'Are you sure you want to submit your quiz?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Continue Quiz'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );

    if (confirm == true && mounted) {
      goToResultPage();
    }
  }

  void goBackToHome() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F2),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: primaryColor,
        title: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: goBackToHome,
            ),
            const CircleAvatar(
              radius: 20,
              backgroundImage: AssetImage('assets/pic7.png'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.quizTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
          ],
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline,
                            color: Colors.red, size: 42),
                        const SizedBox(height: 12),
                        const Text(
                          'Questions load nahi ho sake.',
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              isLoading = true;
                              errorMessage = null;
                            });
                            loadQuestions();
                          },
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  ),
                )
              : questions.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'Is quiz mein abhi koi valid question available nahi hai.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Question ${currentIndex + 1} of ${questions.length}',
                            style: const TextStyle(
                              color: primaryColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: (currentIndex + 1) / questions.length,
                            backgroundColor: Colors.green.shade100,
                            color: primaryColor,
                            minHeight: 7,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          const SizedBox(height: 25),
                          Text(
                            questions[currentIndex].text,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Expanded(
                            child: ListView.builder(
                              itemCount:
                                  questions[currentIndex].options.length,
                              itemBuilder: (context, index) {
                                final question = questions[currentIndex];
                                final selectedAnswer =
                                    selectedAnswers[currentIndex];
                                final hasAnswered = selectedAnswer != -1;
                                final isSelected = selectedAnswer == index;
                                final isCorrectOption =
                                    index == question.correctIndex;
                                final isWrongSelected =
                                    hasAnswered &&
                                    isSelected &&
                                    !isCorrectOption;

                                // Answer select karne ke baad sahi option green,
                                // aur ghalat selected option red ho jayega.
                                final Color cardColor = !hasAnswered
                                    ? Colors.white
                                    : isCorrectOption
                                        ? Colors.green.shade100
                                        : isWrongSelected
                                            ? Colors.red.shade100
                                            : Colors.white;

                                final Color borderColor = !hasAnswered
                                    ? (isSelected
                                        ? primaryColor
                                        : Colors.grey.shade300)
                                    : isCorrectOption
                                        ? Colors.green
                                        : isWrongSelected
                                            ? Colors.red
                                            : Colors.grey.shade300;

                                final Color textColor = !hasAnswered
                                    ? Colors.black87
                                    : isCorrectOption
                                        ? Colors.green.shade900
                                        : isWrongSelected
                                            ? Colors.red.shade900
                                            : Colors.black87;

                                return Card(
                                  color: cardColor,
                                  elevation: 1,
                                  margin: const EdgeInsets.only(bottom: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(
                                      color: borderColor,
                                      width: 1.6,
                                    ),
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: isSubmitting
                                        ? null
                                        : () {
                                            setState(() {
                                              selectedAnswers[currentIndex] =
                                                  index;
                                            });
                                          },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 16,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            !hasAnswered
                                                ? (isSelected
                                                    ? Icons.radio_button_checked
                                                    : Icons.radio_button_off)
                                                : isCorrectOption
                                                    ? Icons.check_circle
                                                    : isWrongSelected
                                                        ? Icons.cancel
                                                        : Icons.radio_button_off,
                                            color: !hasAnswered
                                                ? (isSelected
                                                    ? primaryColor
                                                    : Colors.grey)
                                                : isCorrectOption
                                                    ? Colors.green
                                                    : isWrongSelected
                                                        ? Colors.red
                                                        : Colors.grey,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              question.options[index],
                                              style: TextStyle(
                                                fontSize: 16,
                                                color: textColor,
                                                fontWeight:
                                                    isSelected ||
                                                            (hasAnswered &&
                                                                isCorrectOption)
                                                        ? FontWeight.w600
                                                        : FontWeight.normal,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 15),
                          Row(
                            children: [
                              if (currentIndex > 0) ...[
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      setState(() {
                                        currentIndex--;
                                      });
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.grey.shade700,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.all(15),
                                    ),
                                    child: const Text('Previous'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                              ],
                              Expanded(
                                child: ElevatedButton(

onPressed: isSubmitting ? null : () {
  if (selectedAnswers[currentIndex] == -1) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please select an answer first!'),
      ),
    );
    return;
  }

  if (currentIndex < questions.length - 1) {
    setState(() {
      currentIndex++;
    });
  } else {
    confirmFinish();
  }
},

                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryColor,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.all(15),
                                  ),
                                  child: Text(
                                    currentIndex == questions.length - 1
                                        ? 'Finish'
                                        : 'Next',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
    );
  }
}
