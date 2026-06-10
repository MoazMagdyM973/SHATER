import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../profile/choose_profile_screen.dart';

import 'signup_screen.dart';
import 'forget_password_screen.dart';

class EmailLoginScreen extends StatefulWidget {
  const EmailLoginScreen({super.key});

  @override
  State<EmailLoginScreen> createState() => _EmailLoginScreenState();
}

class _EmailLoginScreenState extends State<EmailLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _isPasswordHidden = true;
  bool _isLoading = false;

  // درجة الأزرق الكحلي الموحدة لكل الأبلكيشن (نفس درجة اللوجو)
  final Color myBlue = const Color(0xFF0D47A1);

  // درجة اللبني الفاتح للخلفية
  final Color bgBlue = const Color(0xFFD1E3FF);

  void loginUser() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const ChooseProfileScreen()),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Invalid login details"),
              backgroundColor: Colors.red),
        );
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
                  Image.asset('assets/logo.png', height: 120),
                  const SizedBox(height: 10),

                  // Getting Started (كحلي بس شفاف شوية عشان تبقى أهدى)
                  Text('getting_started'.tr(),
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: myBlue.withOpacity(0.6))),

                  // العنوان الرئيسي (كحلي صريح 0xFF0D47A1)
                  Text(
                    'sign_in'.tr(),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: myBlue, // الكحلي اللي اتفقنا عليه
                    ),
                  ),

                  const SizedBox(height: 40),

                  _buildTextField(
                      "email_address".tr(), emailController, Icons.email_outlined, false),
                  const SizedBox(height: 20),
                  _buildTextField(
                      "password".tr(), passwordController, Icons.lock_outline, true),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                   ForgetPasswordScreen())),
                      child: Text('forgot_password'.tr(),
                          style: TextStyle(
                              color: myBlue.withOpacity(0.7),
                              fontWeight: FontWeight.bold)),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // الزرار الكحلي
                  GestureDetector(
                    onTap: _isLoading ? null : loginUser,
                    child: Container(
                      width: double.infinity,
                      height: 55,
                      decoration: BoxDecoration(
                        color: myBlue,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                              color: myBlue.withOpacity(0.2), blurRadius: 10)
                        ],
                      ),
                      child: _isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                  color: Colors.white))
                          : Center(
                              child: Text('login'.tr(),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: Colors.white))),
                    ),
                  ),

                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('dont_have_account'.tr(),
                          style: TextStyle(color: myBlue.withOpacity(0.8))),
                      GestureDetector(
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => SignUpScreen())),
                        child: Text('sign_up'.tr(),
                            style: TextStyle(
                                color: myBlue, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String hint, TextEditingController controller,
      IconData icon, bool isPassword) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? _isPasswordHidden : false,
      style: TextStyle(color: myBlue),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: myBlue.withOpacity(0.4)),
        prefixIcon: Icon(icon, color: myBlue.withOpacity(0.5)),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                    _isPasswordHidden ? Icons.visibility_off : Icons.visibility,
                    color: myBlue.withOpacity(0.5)),
                onPressed: () =>
                    setState(() => _isPasswordHidden = !_isPasswordHidden),
              )
            : null,
        filled: true,
        fillColor: Theme.of(context).cardColor,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      ),
    );
  }
}
