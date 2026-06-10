import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String? email;
  const ResetPasswordScreen({super.key, this.email});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController passwordController = TextEditingController();
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    // نعرف هل إحنا في الدارك مود ولا لا
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // 1. الخلفية تتغير حسب الثيم أوتوماتيك
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          // 2. لون السهم يقلب أبيض في الدارك مود
          icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'reset_your_password'.tr(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                // 3. لون النص الرئيسي
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'for_email'.tr(args: [widget.email ?? 'sohaila467@gmail.com']),
              style: TextStyle(
                fontSize: 16,
                color: isDark ? Colors.white70 : Colors.grey,
              ),
            ),
            const SizedBox(height: 30),

            // حقل كلمة السر الجديدة
            TextField(
              controller: passwordController,
              obscureText: _obscureText,
              // تغيير لون النص اللي المستخدم بيكتبه
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: InputDecoration(
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureText ? Icons.visibility_off : Icons.visibility,
                    color: isDark ? Colors.white60 : Colors.grey,
                  ),
                  onPressed: () => setState(() => _obscureText = !_obscureText),
                ),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: isDark ? Colors.white30 : Colors.grey),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF3F4EAD), width: 2),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // زرار الحفظ (SAVE)
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () {
                  // كود تحديث الباسورد
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('password_updated'.tr())),
                  );
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  // الزرار يفضل بلونه الكحلي عشان ده هويّة التطبيق
                  backgroundColor: const Color(0xFF3F4EAD),
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                ),
                child: Text('save'.tr(), style: const TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}