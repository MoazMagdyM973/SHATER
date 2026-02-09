import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

// استيراد الملفات حسب الأسامي اللي عندك في الصورة
import 'create_pin_screen.dart';
import 'kids_profile_screen.dart'; // صفحة Who will read today
import 'email_login_screen.dart';
import 'signup_screen.dart';
import 'forget_password_screen.dart';
// السطر ده زيادة عشان صفحة الـ Admin تشتغل
import 'admin_upload_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color mainBlue = Color(0xFF0D47A1);
    const Color bgBlue = Color(0xFFD1E4FF);

    return Scaffold(
      backgroundColor: bgBlue,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Column(
            children: [
              const SizedBox(height: 50),

              // التعديل هنا فقط: لفينا الصورة بـ GestureDetector عشان الحركة السحرية
              GestureDetector(
                onLongPress: () {
                  // دوسة طويلة تفتح لك الـ Admin فوراً
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AdminUploadScreen()),
                  );
                },
                child: Image.asset(
                  'assets/girl.png',
                  height: 250,
                  errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.person, size: 100, color: mainBlue),
                ),
              ),

              const SizedBox(height: 30),
              const Text(
                "Let's you in",
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: mainBlue,
                ),
              ),
              const SizedBox(height: 40),

              // زرار جوجل (زي ما هو)
              _buildCustomButton(
                label: "Continue With Google",
                icon: 'assets/google.png',
                color: mainBlue,
                onTap: () async {
                  try {
                    final GoogleSignIn googleSignIn = GoogleSignIn(
                      clientId: "276986466106-n364j1eo7c4pt0958b8apitolsle61eu.apps.googleusercontent.com",
                    );

                    await googleSignIn.signOut();
                    final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

                    if (googleUser != null) {
                      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
                      final AuthCredential credential = GoogleAuthProvider.credential(
                        accessToken: googleAuth.accessToken,
                        idToken: googleAuth.idToken,
                      );

                      // تسجيل الدخول في الفايربيس
                      UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);

                      if (context.mounted) {
                        if (userCredential.additionalUserInfo!.isNewUser) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const CreatePinScreen()),
                          );
                        } else {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const KidsProfileScreen()),
                          );
                        }
                      }
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("خطأ في الاتصال: $e")),
                    );
                  }
                },
              ),

              const SizedBox(height: 25),
              const Text("OR", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
              const SizedBox(height: 25),

              // زرار الدخول بالإيميل (زي ما هو)
              _buildCustomButton(
                label: "Sign In with Your Account",
                color: mainBlue,
                isPrimary: true,
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (c) => const EmailLoginScreen()));
                },
              ),

              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const ForgetPasswordScreen())),
                  child: const Text("Forgot Password?", style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account? "),
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const SignUpScreen())),
                    child: const Text("Sign Up", style: TextStyle(color: mainBlue, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ويدجت الزرار (زي ما هو)
  Widget _buildCustomButton({
    required String label,
    String? icon,
    required Color color,
    bool isPrimary = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(35),
      child: Container(
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isPrimary ? color : Colors.white,
          borderRadius: BorderRadius.circular(35),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isPrimary ? Colors.white : color,
              ),
            ),
            if (icon != null)
              Positioned(
                left: 20,
                child: Image.asset(icon, height: 26, errorBuilder: (c, e, s) => const Icon(Icons.g_mobiledata, size: 30)),
              ),
          ],
        ),
      ),
    );
  }
}