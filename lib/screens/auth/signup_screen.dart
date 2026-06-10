import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../profile/choose_profile_screen.dart';

class SignUpScreen extends StatefulWidget {
  // شلنا const عشان ميعملش Error في ملف الـ Login
  SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _obscureText = true;
  bool _isLoading = false;

  // الألوان اللي ثبتناها يا معاذ
  final Color myBlue = const Color(0xFF0D47A1); // الكحلي الفل
  final Color bgBlue = const Color(0xFFD1E3FF); // اللبني الرايق

  void signUpUser() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        UserCredential userCredential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );

        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .set({
          'uid': userCredential.user!.uid,
          'first_name': firstNameController.text.trim(),
          'last_name': lastNameController.text.trim(),
          'email': emailController.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
          'role': 'parent',
        });

        if (mounted) {
          // شلنا const هنا عشان التنقل يبقى سليم
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => ChooseProfileScreen()),
          );
        }
      } on FirebaseAuthException catch (e) {
        String message = "An error occurred";
        if (e.code == 'email-already-in-use')
          message = "This email is already registered";
        else if (e.code == 'weak-password') message = "Password is too weak";

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, // لدعم الدارك مود
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  // اللوجو
                  Image.asset('assets/logo.png',
                      height: 100,
                      errorBuilder: (c, e, s) => Icon(Icons.person_add_alt_1,
                          size: 80, color: myBlue)),

                  const SizedBox(height: 10),
                  // النص الترحيبي (كحلي شفاف - درجة هادية)
                  Text(
                    'getting_started'.tr(),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      // معاذ: الـ withAlpha(153) تعادل بالظبط opacity 0.6
                      color: myBlue.withAlpha(153),
                    ),
                  ),

                  const SizedBox(height: 10), // مسافة بسيطة بين السطرين

// العنوان الرئيسي (كحلي صريح - الدرجة اللي اتفقنا عليها)
                  Text(
                    'create_new_account'.tr(),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: myBlue, // 0xFF0D47A1
                    ),
                  ),

                  const SizedBox(height: 25), // المسافة المريحة للعين اللي اخترتها,

                  // الحقول باستخدام الـ Widget الموحد تحت
                  _field("first_name".tr(), firstNameController),
                  _field("last_name".tr(), lastNameController),
                  _field("email_address".tr(), emailController),
                  _field("password".tr(), passwordController, isPass: true),
                  _field("confirm_password".tr(), confirmPasswordController,
                      isPass: true, isConfirm: true),

                  const SizedBox(height: 30),
                  _btn(), // زرار الساين أب الكحلي

                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('already_have_account'.tr(),
                          style: TextStyle(color: myBlue.withOpacity(0.7))),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Text('sign_in'.tr(),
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
        ),
      ),
    );
  }

  // الـ Widget الخاص بالحقول (متعدل الألوان للكحلي)
  Widget _field(String hint, TextEditingController ctr,
      {bool isPass = false, bool isConfirm = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctr,
        obscureText: isPass ? _obscureText : false,
        style: TextStyle(color: myBlue),
        // لون الكتابة كحلي
        validator: (value) {
          if (value == null || value.trim().isEmpty) return "$hint is required";
          if (hint == "Email" && !value.contains('@'))
            return "Enter valid email";
          if (isPass && value.length < 6) return "Min 6 characters";
          if (isConfirm && value != passwordController.text)
            return "Not matching!";
          return null;
        },
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: myBlue.withOpacity(0.4)),
          filled: true,
          fillColor: Theme.of(context).cardColor,
          suffixIcon: isPass
              ? IconButton(
                  icon: Icon(
                      _obscureText ? Icons.visibility_off : Icons.visibility,
                      color: myBlue.withOpacity(0.5)),
                  onPressed: () => setState(() => _obscureText = !_obscureText),
                )
              : null,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }

  // الزرار الكحلي الكبير
  Widget _btn() {
    return GestureDetector(
      onTap: _isLoading ? null : signUpUser,
      child: Container(
        width: double.infinity,
        height: 55,
        decoration: BoxDecoration(
          color: myBlue,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
                color: myBlue.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5))
          ],
        ),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white))
            : Center(
                child: Text('sign_up'.tr(),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.white))),
      ),
    );
  }
}
