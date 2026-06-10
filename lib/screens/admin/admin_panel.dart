import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// صلحنا اسم الكلاس هنا عشان يطابق اللي في الـ main.dart
class AdminPanel extends StatelessWidget {
  final String materialId;

  // صلحنا الـ Constructor والاسم
  const AdminPanel({super.key, required this.materialId});

  @override
  Widget build(BuildContext context) {
    // اللستة اللي إنت بعتها يا معاذ
    final List<Map<String, dynamic>> allQuestions = [
      {"id": 1, "question": "What is this animal?", "correctAnswer": "Lion", "options": ["Lion", "Cat", "Dog"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/616/616412.png"},
      {"id": 2, "question": "Which animal says 'Meow'?", "correctAnswer": "Cat", "options": ["Lion", "Cat", "Bird"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/616/616430.png"},
      {"id": 3, "question": "Which animal has a long neck?", "correctAnswer": "Giraffe", "options": ["Tiger", "Dog", "Giraffe"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/3429/3429170.png"},
      {"id": 4, "question": "Which animal likes bananas?", "correctAnswer": "Monkey", "options": ["Monkey", "Fish", "Cow"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/616/616408.png"},
      {"id": 5, "question": "What animal is this?", "correctAnswer": "Elephant", "options": ["Elephant", "Ant", "Bee"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/616/616557.png"},
      {"id": 6, "question": "Which animal is pink?", "correctAnswer": "Pig", "options": ["Pig", "Lion", "Zebra"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/2264/2264775.png"},
      {"id": 7, "question": "Which animal has stripes?", "correctAnswer": "Zebra", "options": ["Cow", "Zebra", "Cat"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/3513/3513360.png"},
      {"id": 8, "question": "Which animal gives us milk?", "correctAnswer": "Cow", "options": ["Cow", "Tiger", "Bird"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/2395/2395796.png"},
      {"id": 9, "question": "Which animal is slow?", "correctAnswer": "Turtle", "options": ["Horse", "Turtle", "Cheetah"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/2809/2809714.png"},
      {"id": 10, "question": "Which animal lives in water?", "correctAnswer": "Fish", "options": ["Sheep", "Fish", "Chicken"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/616/616432.png"},
      {"id": 11, "question": "How many fingers? (🖐️)", "correctAnswer": "5", "options": ["3", "5", "10"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/3211/3211181.png"},
      {"id": 12, "question": "Count the ducks (🦆🦆)", "correctAnswer": "2", "options": ["1", "2", "4"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/826/826923.png"},
      {"id": 13, "question": "What is 1 + 1?", "correctAnswer": "2", "options": ["1", "2", "3"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/3840/3840754.png"},
      {"id": 14, "question": "How many wheels on a car?", "correctAnswer": "4", "options": ["2", "4", "5"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/744/744465.png"},
      {"id": 15, "question": "How many eyes do you have?", "correctAnswer": "2", "options": ["1", "2", "3"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/2855/2855577.png"},
      {"id": 16, "question": "Find Number 3", "correctAnswer": "3", "options": ["1", "3", "5"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/3601/3601639.png"},
      {"id": 17, "question": "Count the star (⭐)", "correctAnswer": "1", "options": ["1", "2", "3"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/1828/1828884.png"},
      {"id": 18, "question": "Find Number 8", "correctAnswer": "8", "options": ["6", "8", "9"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/3601/3601675.png"},
      {"id": 19, "question": "How many legs on a dog?", "correctAnswer": "4", "options": ["2", "4", "6"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/616/616554.png"},
      {"id": 20, "question": "Find Number 10", "correctAnswer": "10", "options": ["5", "10", "15"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/3601/3601712.png"},
      {"id": 21, "question": "What color is the Banana?", "correctAnswer": "Yellow", "options": ["Yellow", "Red", "Blue"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/2909/2909808.png"},
      {"id": 22, "question": "What color is the Apple?", "correctAnswer": "Red", "options": ["Green", "Red", "Pink"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/1202/1202125.png"},
      {"id": 23, "question": "What color is the Sky?", "correctAnswer": "Blue", "options": ["Orange", "Blue", "Black"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/3222/3222800.png"},
      {"id": 24, "question": "What color is the Grass?", "correctAnswer": "Green", "options": ["Purple", "Green", "Red"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/616/616565.png"},
      {"id": 25, "question": "What color is Milk?", "correctAnswer": "White", "options": ["White", "Black", "Yellow"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/2405/2405479.png"},
      {"id": 26, "question": "What color is an Orange?", "correctAnswer": "Orange", "options": ["Blue", "Orange", "Green"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/1041/1041305.png"},
      {"id": 27, "question": "What color is the Sun?", "correctAnswer": "Yellow", "options": ["Yellow", "Purple", "Green"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/439/439842.png"},
      {"id": 28, "question": "What color is the Carrot?", "correctAnswer": "Orange", "options": ["Orange", "White", "Blue"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/2909/2909837.png"},
      {"id": 29, "question": "What color is a Strawberry?", "correctAnswer": "Red", "options": ["Red", "Yellow", "Green"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/590/590685.png"},
      {"id": 30, "question": "What color is the Grapes?", "correctAnswer": "Purple", "options": ["Yellow", "Purple", "Pink"], "color": "#0D47A1", "questionImage": "https://cdn-icons-png.flaticon.com/512/2909/2909761.png"},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Admin Panel Update")),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            // إضافة رقم المستوى لكل سؤال قبل الرفع
            List<Map<String, dynamic>> structuredQuestions = [];

            for (int i = 0; i < allQuestions.length; i++) {
              int level;
              if (i < 10) {
                level = 1; // أول 10 أسئلة (حيوانات)
              } else if (i < 20) {
                level = 2; // ثاني 10 أسئلة (أرقام)
              } else {
                level = 3; // آخر 10 أسئلة (ألوان)
              }

              // بناخد نسخة من السؤال ونزود عليها الـ level
              var q = Map<String, dynamic>.from(allQuestions[i]);
              q['level'] = level;
              structuredQuestions.add(q);
            }

            // رفع البيانات المعدلة للفايربيز
            await FirebaseFirestore.instance.collection('materials').doc('English').set({
              'subject': 'English',
              'materialColor': '#0D47A1',
              'questions': structuredQuestions, // بنرفع اللي فيها الـ level دلوقتي
              'fileUrl': 'https://firebasestorage.googleapis.com/...',
              'quizLevels': 3, // عشان الأبلكيشن يعرف إن فيه 3 مستويات
            }, SetOptions(merge: true));

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("All 30 Questions with 3 Levels Uploaded!")),
            );
          },
          child: const Text("Update Firebase Now"),
        ),
      ),
    );
  }
}