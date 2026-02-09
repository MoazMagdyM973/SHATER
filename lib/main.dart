import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

// استيراد الملفات الخاصة بك (تأكد أن أسماء الملفات صحيحة في مشروعك)
import 'admin_upload_screen.dart';
import 'splash_screen.dart';
import 'materials_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة الفايربيز
  await Firebase.initializeApp();

  // إعداد خدمة الرسائل (FCM)
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  // طلب إذن الإشعارات (لإظهار التنبيه للمستخدم)
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  // جلب الـ Token وطباعته بوضوح في الـ Console
  String? token = await messaging.getToken();
  print("##############################################");
  print("Your Device Token is: $token");
  print("##############################################");

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shater App',
      theme: ThemeData(
        primaryColor: const Color(0xFFD1E4FF),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // أثناء التحقق من حالة تسجيل الدخول
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          // البدء بشاشة الـ Splash دائمًا كما طلبت
          return const SplashScreen();
        },
      ),
    );
  }
}