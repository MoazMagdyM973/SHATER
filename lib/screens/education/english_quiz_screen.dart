import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:confetti/confetti.dart';
import 'package:provider/provider.dart';
import '../../providers/kid_provider.dart';

// --- الشاشة الرئيسية للكويز ---
class EnglishQuizScreen extends StatefulWidget {
  final Map<String, dynamic> materialData;
  final int startIndex;

  const EnglishQuizScreen(
      {super.key, required this.materialData, required this.startIndex});

  @override
  State<EnglishQuizScreen> createState() => _EnglishQuizScreenState();
}

class _EnglishQuizScreenState extends State<EnglishQuizScreen> {
  late int currentIndex;
  final FlutterTts flutterTts = FlutterTts();
  Map<int, bool> userResults = {}; // لحفظ (صح/غلط) لكل سؤال
  Map<int, String> userSelectedOptions = {}; // لحفظ اختيار الطالب الفعلي
  int questionsAnswered = 0;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.startIndex;
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _speakQuestion();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    flutterTts.stop();
    super.dispose();
  }

  Future<void> _speakQuestion() async {
    List questions = widget.materialData['questions'] ?? [];
    if (questions.isNotEmpty && currentIndex < questions.length) {
      String text = questions[currentIndex]['question'] ?? '';
      await flutterTts.setLanguage("en-US");
      await flutterTts.speak(text);
    }
  }

//
  Future<void> _saveResultToFirebase(int score) async {
    try {
      final String? userId = FirebaseAuth.instance.currentUser?.uid;
      final String? userEmail = FirebaseAuth.instance.currentUser?.email;

      // جلب بيانات الطفل النشط من الـ Provider
      final kidProvider = Provider.of<KidProvider>(context, listen: false);
      final activeKid = kidProvider.selectedKid;

      if (activeKid == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Error: No active kid selected. Please select a kid first.")),
          );
        }
        return;
      }

      String studentName = activeKid.fullName;
      String studentId = activeKid.studentId;
      String kidId = activeKid.id;

      await FirebaseFirestore.instance.collection('quiz_results').add({
        'userId': userId,
        'userEmail': userEmail,
        'kidId': kidId,
        'studentName': studentName,
        'studentId': studentId,
        'subject': widget.materialData['subject'],
        'quizTitle': "Level ${widget.startIndex ~/ 10 + 1}",
        'score': score,
        'totalQuestions': 10,
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("quiz_saved_to_history".tr()),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }

      print("Success: Quiz result saved for $studentName ($studentId)");
    } catch (e) {
      print("Error saving quiz result: $e");
    }
  }

  void _handleAnswer(String selectedOption, String correctAnswer) {
    setState(() {
      userResults[currentIndex] = (selectedOption == correctAnswer);
      userSelectedOptions[currentIndex] = selectedOption; // حفظ اختيار الطالب
      questionsAnswered++;
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      if (questionsAnswered < 10 &&
          currentIndex < (widget.materialData['questions'].length - 1)) {
        setState(() => currentIndex++);
        _speakQuestion();
      } else {
        int finalScore = userResults.values.where((v) => v == true).length;
        _saveResultToFirebase(finalScore);

        // الانتقال لشاشة النتيجة (Review Screen) بدلاً من الرسالة
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => QuizReviewScreen(
              questions: widget.materialData['questions'],
              userResults: userResults,
              userSelectedOptions: userSelectedOptions,
              startIndex: widget.startIndex,
              score: finalScore,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    List questions = widget.materialData['questions'] ?? [];
    if (questions.isEmpty || currentIndex >= questions.length) {
      return Scaffold(
          body: Center(child: Text("no_questions".tr())));
    }
    var currentQ = questions[currentIndex];

    return Scaffold(
      appBar: AppBar(
          title: Text("question_count".tr(args: [(questionsAnswered + 1).toString()])),
          centerTitle: true),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 30),
            IconButton(
                icon: const Icon(Icons.volume_up, size: 80, color: Colors.blue),
                onPressed: _speakQuestion),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Text(currentQ['question'] ?? '',
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center),
            ),
            const SizedBox(height: 30),
            ...List.generate(
              (currentQ['options'] as List).length,
              (index) => Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 65),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () => _handleAnswer(
                      currentQ['options'][index], currentQ['correctAnswer']),
                  child: Text(currentQ['options'][index],
                      style: const TextStyle(fontSize: 19)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- شاشة مراجعة النتيجة بالكامل (الجديدة) ---
class QuizReviewScreen extends StatefulWidget {
  final List questions;
  final Map<int, bool> userResults;
  final Map<int, String> userSelectedOptions;
  final int startIndex;
  final int score;

  const QuizReviewScreen({
    super.key,
    required this.questions,
    required this.userResults,
    required this.userSelectedOptions,
    required this.startIndex,
    required this.score,
  });

  @override
  State<QuizReviewScreen> createState() => _QuizReviewScreenState();
}

class _QuizReviewScreenState extends State<QuizReviewScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 4));
    // إطلاق الاحتفالية لو الدرجة 5 أو أكتر
    if (widget.score >= 5) {
      _confettiController.play();
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text("quiz_review".tr()),
        backgroundColor: const Color(0xFF0D47A1),
        centerTitle: true,
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          Column(
            children: [
              // كارت السكور العلوي
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: const BoxDecoration(
                  color: Color(0xFF0D47A1),
                  borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30)),
                ),
                child: Column(
                  children: [
                    Text("total_score".tr(),
                        style: const TextStyle(color: Colors.white70, fontSize: 18)),
                    Text("${widget.score} / 10",
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 45,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Text(widget.score >= 5 ? "great_job".tr() : "keep_learning".tr(),
                        style: const TextStyle(color: Colors.white, fontSize: 20)),
                  ],
                ),
              ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: 10,
                  itemBuilder: (context, index) {
                    int qIndex = widget.startIndex + index;
                    bool isCorrect = widget.userResults[qIndex] ?? false;
                    String userAnswer = widget.userSelectedOptions[qIndex] ?? "No Answer";
                    var qData = widget.questions[qIndex];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                    radius: 15,
                                    backgroundColor: isDark ? const Color(0xFF2C2C2C) : Colors.grey[200],
                                    child: Text("${index + 1}",
                                        style: TextStyle(fontSize: 12, color: isDark ? Colors.white : Colors.black))),
                                const SizedBox(width: 10),
                                Expanded(
                                    child: Text(qData['question'],
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold))),
                                Icon(isCorrect ? Icons.check_circle : Icons.cancel,
                                    color: isCorrect ? Colors.green : Colors.red),
                              ],
                            ),
                            const Divider(height: 25),
                            Text("your_answer".tr(args: [userAnswer]),
                                style: TextStyle(
                                    color: isCorrect ? Colors.green : Colors.red,
                                    fontWeight: FontWeight.w500)),
                            if (!isCorrect) ...[
                              const SizedBox(height: 5),
                              Text("correct_answer".tr(args: [qData['correctAnswer'] ?? '']),
                                  style: const TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // زرار العودة
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D47A1),
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text("back_to_levels".tr(),
                      style: const TextStyle(color: Colors.white, fontSize: 18)),
                ),
              ),
            ],
          ),
          
          // احتفالية القصاصات الملونة
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.yellow],
            gravity: 0.1,
          ),
        ],
      ),
    );
  }
}
