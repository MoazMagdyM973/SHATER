// 1. الاستدعاءات (Imports) لازم تكون أول حاجة فوق خالص
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // استدعاء الفايربيز
import 'onboarding_screen.dart';
import 'login_screen.dart';

// 2. دالة تجريبية لجلب البيانات (مكانها الصح هنا بعد الـ import)
void testFirebase() async {
  try {
    var data = await FirebaseFirestore.instance.collection('users').get();
    for (var doc in data.docs) {
      print("تم إيجاد مستخدم من القاعدة: ${doc["name"]}");
    }
  } catch (e) {
    print("خطأ في جلب البيانات: $e");  }
}

// 3. كود شاشة الـ Splash
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _rotationAnimation = Tween<double>(begin: -0.5, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutBack),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutBack),
    );

    _controller.forward();

    // تشغيل الدالة التجريبية عشان نتأكد إن Firebase شغال أول ما التطبيق يفتح
    testFirebase();

    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Transform.rotate(
                angle: _rotationAnimation.value * 2 * 3.14159,
                child: Image.asset(
                  'assets/logo.png', // تأكدي إن الصورة موجودة في ملف assets
                  width: 180,
                  height: 180,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}