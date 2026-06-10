import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import '../profile/choose_profile_screen.dart';
import 'email_login_screen.dart';
import 'signup_screen.dart';
import 'forget_password_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  Future<void> _signInWithGoogle(BuildContext context) async {
    try {
      await GoogleSignIn().signOut();
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);

      if (context.mounted) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (c) => const ChooseProfileScreen()));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${'google_error'.tr()}$e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color myBlue = Theme.of(context).primaryColor;
    final Color bgBlue = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: bgBlue,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Column(
            children: [
              const SizedBox(height: 50),
              Image.asset('assets/girl.png',
                  height: 250,
                  errorBuilder: (context, error, stackTrace) =>
                      Icon(Icons.person, size: 100, color: myBlue)),
              const SizedBox(height: 30),
              Text('lets_you_in'.tr(),
                  style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: myBlue)),
              const SizedBox(height: 40),

              _buildCustomButton(
                context,
                label: 'continue_with_google'.tr(),
                icon: 'assets/google.png',
                color: myBlue,
                onTap: () => _signInWithGoogle(context),
              ),

              const SizedBox(height: 25),
              Text('or'.tr(),
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: myBlue.withOpacity(0.6))),
              const SizedBox(height: 25),

              _buildCustomButton(
                context,
                label: 'sign_in_with_account'.tr(),
                color: myBlue,
                isPrimary: true,
                onTap: () {
                  Navigator.push(context,
                      MaterialPageRoute(builder: (c) => const EmailLoginScreen()));
                },
              ),
              const SizedBox(height: 14),
              Align(
                alignment: context.locale.languageCode == 'ar' ? Alignment.centerLeft : Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (c) => ForgetPasswordScreen())),
                  child: Text('forgot_password'.tr(),
                      style: TextStyle(
                          color: myBlue.withOpacity(0.8),
                          fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('dont_have_account'.tr(),
                      style: TextStyle(color: myBlue.withOpacity(0.8))),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (c) => SignUpScreen()));
                    },
                    child: Text('sign_up'.tr(),
                        style: TextStyle(
                            color: myBlue, fontWeight: FontWeight.bold)),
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

  Widget _buildCustomButton(BuildContext context,
      {required String label,
        String? icon,
        required Color color,
        bool isPrimary = false,
        VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(35),
      child: Container(
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isPrimary ? color : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(35),
          border: Border.all(color: color.withOpacity(0.2), width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Image.asset(icon,
                  height: 26,
                  errorBuilder: (c, e, s) =>
                  const Icon(Icons.g_mobiledata, size: 30)),
              const SizedBox(width: 15),
            ],
            Text(label,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isPrimary ? Colors.white : color)),
          ],
        ),
      ),
    );
  }
}