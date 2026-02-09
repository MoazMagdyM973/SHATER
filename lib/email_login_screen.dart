import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'signup_screen.dart';
import 'create_pin_screen.dart';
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

  void loginUser() async {
    // التأكد من صحة البيانات قبل محاولة الدخول
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );

        if (mounted) {
          // التوجيه الأكيد لشاشة الـ PIN
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const CreatePinScreen()),
          );
        }
      } on FirebaseAuthException catch (e) {
        String message = "خطأ في البريد أو كلمة المرور";
        if (e.code == 'user-not-found') message = "الحساب غير موجود";
        else if (e.code == 'wrong-password') message = "كلمة المرور خطأ";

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
      backgroundColor: const Color(0xFFD1E4FF),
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
                  // لو الصورة لوجو 6 غير الاسم هنا
                  Image.asset('assets/logo.png', height: 120,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.email_outlined, size: 80, color: Colors.blue)),
                  const SizedBox(height: 20),
                  const Text("Sign In", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 40),

                  _buildTextField("Email", emailController, Icons.email_outlined, false),
                  const SizedBox(height: 20),
                  _buildTextField("Password", passwordController, Icons.lock_outline, true),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ForgetPasswordScreen())),
                      child: const Text("Forgot Password?", style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // زرار تسجيل الدخول
                  GestureDetector(
                    onTap: _isLoading ? null : loginUser,
                    child: Container(
                      width: double.infinity,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(40),
                        boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 10)],
                      ),
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : const Center(child: Text("Login", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
                    ),
                  ),
                  const SizedBox(height: 30),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Don't have an Account? "),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SignUpScreen())),
                        child: const Text("SignUp", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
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

  Widget _buildTextField(String hint, TextEditingController controller, IconData icon, bool isPassword) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? _isPasswordHidden : false,
      // التحقق من أن الحقل ليس فارغاً
      validator: (val) {
        if (val == null || val.isEmpty) return "يرجى ملء هذا الحقل";
        if (hint == "Email" && !val.contains("@")) return "بريد غير صحيح";
        return null;
      },
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.grey),
        suffixIcon: isPassword ? IconButton(
          icon: Icon(_isPasswordHidden ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => _isPasswordHidden = !_isPasswordHidden),
        ) : null,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      ),
    );
  }
}