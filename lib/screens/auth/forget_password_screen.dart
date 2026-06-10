import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ForgetPasswordScreen extends StatelessWidget {
  ForgetPasswordScreen({super.key}); // شلنا الـ const عشان الـ Controller

  // الألوان اللي ثبتناها يا معاذ
  final Color myBlue = const Color(0xFF0D47A1); // الكحلي الصريح
  final Color bgBlue = const Color(0xFFD1E3FF); // اللبني الرايق

  @override
  Widget build(BuildContext context) {
    final TextEditingController emailController = TextEditingController();

    return Scaffold(
      backgroundColor: bgBlue, // توحيد الخلفية
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: myBlue), // السهم بقى كحلي
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          children: [
            // العنوان بنفس المقاس اللي اتفقنا عليه (28 كحلي صريح)
            Text(
              "Forget Password",
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: myBlue
              ),
            ),
            const SizedBox(height: 30),

            // الصورة اللي قلت عليها
            Image.asset(
              'assets/dadababy.png',
              height: 250,
              errorBuilder: (c, e, s) => Icon(Icons.lock_reset, size: 100, color: myBlue),
            ),

            const SizedBox(height: 30),

            // نص فرعي (كحلي شفاف شوية)
            Text(
              "Enter Your Email to reset password",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: myBlue.withAlpha(180)
              ),
            ),
            const SizedBox(height: 25),

            // حقل الإدخال (الطقم الكحلي)
            TextField(
              controller: emailController,
              style: TextStyle(color: myBlue),
              decoration: InputDecoration(
                hintText: "Email",
                hintStyle: TextStyle(color: myBlue.withAlpha(100)),
                filled: true,
                fillColor: Colors.white,
                prefixIcon: Icon(Icons.email, color: myBlue),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 40),

            // الزرار المطور (كحلي صريح والكلام أبيض عشان يليق)
            GestureDetector(
              onTap: () async {
                if (emailController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please enter your email"))
                  );
                  return;
                }
                try {
                  await FirebaseAuth.instance.sendPasswordResetEmail(
                      email: emailController.text.trim()
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Reset link sent!"), backgroundColor: Colors.green)
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.red)
                  );
                }
              },
              child: Container(
                width: double.infinity,
                height: 60,
                decoration: BoxDecoration(
                    color: myBlue, // الزرار بقى كحلي عشان الهيبة
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(color: myBlue.withAlpha(50), blurRadius: 10, offset: const Offset(0, 5))
                    ]
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Text(
                        "Send Link",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)
                    ),
                    Positioned(
                        right: 10,
                        child: CircleAvatar(
                            backgroundColor: Colors.white.withAlpha(50),
                            radius: 20,
                            child: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 15)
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