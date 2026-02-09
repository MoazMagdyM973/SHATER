import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ForgetPasswordScreen extends StatelessWidget {
  const ForgetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController emailController = TextEditingController();

    return Scaffold(
      // لون الخلفية من تصميمك في فيجما
      backgroundColor: const Color(0xFFD1E4FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          children: [
            const Text(
                "Forget Password",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 30),

            // الصورة بالاسم الجديد اللي قلته
            Image.asset(
                'assets/dadababy.png',
                height: 250,
                errorBuilder: (c, e, s) => const Icon(Icons.lock_person, size: 100, color: Colors.blue)
            ),

            const SizedBox(height: 30),
            const Text(
                "Enter Your Email",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)
            ),
            const SizedBox(height: 15),

            // حقل الإدخال
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                hintText: "Email",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none
                ),
              ),
            ),

            const SizedBox(height: 40),

            // زرار Send Link المطور (نفس ستايل اللوجن)
            GestureDetector(
              onTap: () async {
                if (emailController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("من فضلك أدخل البريد الإلكتروني"))
                  );
                  return;
                }
                try {
                  await FirebaseAuth.instance.sendPasswordResetEmail(
                      email: emailController.text.trim()
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("تم إرسال رابط استعادة كلمة المرور"), backgroundColor: Colors.green)
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("خطأ: ${e.toString()}"), backgroundColor: Colors.red)
                  );
                }
              },
              child: Container(
                width: double.infinity,
                height: 60,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(40)
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: const [
                    Text(
                        "Send Link",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)
                    ),
                    Positioned(
                        right: 10,
                        child: CircleAvatar(
                            backgroundColor: Colors.black,
                            radius: 20,
                            child: Icon(Icons.arrow_forward_ios, color: Colors.white, size: 15)
                        )
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}