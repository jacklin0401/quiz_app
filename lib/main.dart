import 'package:flutter/material.dart';
import 'quiz_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: QuizScreen(),
    );
  }
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List questions = [];
  int currentIndex = 0;
  int score = 0;
  bool isAnswered = false;
  String? selectedAnswer;

  @override
  void initState() {
    super.initState();
    loadQuestions();
  }

  void loadQuestions() async {
    try {
      final data = await QuizService.fetchQuestions();
      setState(() {
        questions = data;
      });
    } catch (e) {
      debugPrint("API Error: $e");
    }
  }

  void checkAnswer(String key) {
    if (isAnswered) return;

    final q = questions[currentIndex];

    final correctEntry = (q['correct_answers'] as Map).entries.firstWhere(
      (e) => e.value == "true",
      orElse: () => const MapEntry("", "false"),
    );

    final correctKey = correctEntry.key.replaceAll("_correct", "");

    setState(() {
      isAnswered = true;
      selectedAnswer = key;

      if (key == correctKey) {
        score++;
      }
    });
  }

  void nextQuestion() {
    setState(() {
      currentIndex++;
      isAnswered = false;
      selectedAnswer = null;
    });
  }

  /// ✅ SAFE ANSWER PARSER (FIXES ALL ERRORS)
  List<MapEntry<String, dynamic>> getAnswers(dynamic raw) {
    if (raw == null) return [];

    if (raw is Map) {
      return raw.entries
          .map((e) => MapEntry<String, dynamic>(
                e.key.toString(),
                e.value,
              ))
          .toList();
    }

    if (raw is List) {
      return raw
          .asMap()
          .entries
          .map((e) => MapEntry<String, dynamic>(
                "answer_${e.key}",
                e.value,
              ))
          .toList();
    }

    return [];
  }

  @override
  Widget build(BuildContext context) {
    // 🔹 LOADING STATE
    if (questions.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset("assets/images/loading.png"),
              const SizedBox(height: 10),
              const Text("Loading questions..."),
            ],
          ),
        ),
      );
    }

    // 🔹 RESULTS SCREEN
    if (currentIndex >= questions.length) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset("assets/images/trophy.png"),
              const SizedBox(height: 20),
              Text(
                "Score: $score / ${questions.length}",
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    currentIndex = 0;
                    score = 0;
                    isAnswered = false;
                    selectedAnswer = null;
                  });
                },
                child: const Text("Restart Quiz"),
              )
            ],
          ),
        ),
      );
    }

    final q = questions[currentIndex];
    final answersList = getAnswers(q['answers']);

    return Scaffold(
      appBar: AppBar(title: const Text("Quiz App")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              q['question'] ?? "No question available",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),

            // 🔹 ANSWER BUTTONS (FULL SAFE VERSION)
            ...answersList.where((e) => e.value != null).map((entry) {
              final key = entry.key;
              final value = entry.value.toString();

              Color color = Colors.grey;

              if (isAnswered) {
                final isCorrect =
                    q['correct_answers']["${key}_correct"] == "true";

                if (isCorrect) {
                  color = Colors.green;
                } else if (selectedAnswer == key) {
                  color = Colors.red;
                }
              }

              return Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(vertical: 5),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                  ),
                  onPressed: () => checkAnswer(key),
                  child: Text(value),
                ),
              );
            }),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: isAnswered ? nextQuestion : null,
              child: const Text("Next Question"),
            )
          ],
        ),
      ),
    );
  }
}