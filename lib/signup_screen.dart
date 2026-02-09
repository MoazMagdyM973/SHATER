import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'create_pin_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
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

  void signUpUser() async {
    if (_formKey.currentState!.validate()) {
      if (passwordController.text != confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Passwords do not match! ⚠️"), backgroundColor: Colors.orange),
        );
        return;
      }

      setState(() => _isLoading = true);
      try {
        UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );

        await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
          'uid': userCredential.user!.uid,
          'first_name': firstNameController.text.trim(),
          'last_name': lastNameController.text.trim(),
          'email': emailController.text.trim(),
          'createdAt': FieldValue.serverTimestamp(), // أفضل من DateTime.now()
        });

        if (mounted) {
          // التوجه الأكيد لشاشة الـ PIN
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const CreatePinScreen()),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffD6E9FF),
      body: SafeArea(
        // التعديل هنا: استخدام Center مع SingleChildScrollView لمنع الـ Overflow
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  // لو عايز تستخدم logo6.png غير الاسم هنا
                  Image.asset('assets/logo.png', height: 100,
                      errorBuilder: (c, e, s) => const Icon(Icons.person_add_alt_1, size: 80, color: Colors.blue)),
                  const Text("Getting Started!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),

                  _field("First Name", firstNameController),
                  _field("Last Name", lastNameController),
                  _field("Email", emailController),
                  _field("Password", passwordController, isPass: true),
                  _field("Confirm Password", confirmPasswordController, isPass: true),

                  const SizedBox(height: 30),
                  _btn(),

                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Already have an account? "),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Text("Sign In", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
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

  Widget _field(String hint, TextEditingController ctr, {bool isPass = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: ctr,
      obscureText: isPass ? _obscureText : false,
      validator: (value) {
        if (value == null || value.isEmpty) return "$hint is required";
        if (hint == "Email" && !value.contains('@')) return "Enter a valid email";
        if (isPass && value.length < 6) return "Min 6 characters";
        return null;
      },
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        suffixIcon: isPass ? IconButton(
          icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => _obscureText = !_obscureText),
        ) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16), // تقليل الارتفاع شوية
      ),
    ),
  );

  Widget _btn() => GestureDetector(
    onTap: _isLoading ? null : signUpUser,
    child: Container(
      width: double.infinity,
      height: 55, // صغرنا الارتفاع حاجة بسيطة عشان الشاشة تاخد الكل
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : const Center(child: Text("Sign Up", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
    ),
  );
}