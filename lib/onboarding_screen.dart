import 'login_screen.dart';
import 'package:flutter/material.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  // الألوان الموحدة للأبلكيشن
  final Color mainBlue = const Color(0xFF0D47A1);
  final Color bgBlue = const Color(0xFFD1E4FF);

  // الترتيب حسب الصور
  final List<Map<String, String>> onboardingData = [
    {
      "image": "assets/book.png", // صورة الكتاب
      "title": "Welcome to (Shater)",
      "desc": "The easiest way to find the best school for your child with confidence,"
    },
    {
      "image": "assets/child.png", // صورة الولد واللاب
      "title": "Compare school easily",
      "desc": "View fees, Ratings, and Curricula- all in one place,"
    },
    {
      "image": "assets/family.png", // صورة العائلة
      "title": "Personalized for your child",
      "desc": "We recommend the best schools based on your child's age, level, and interests,"
    },
    {
      "image": "assets/table.png", // صورة المكتب
      "title": "Get Started",
      "desc": "Create your account and explore the best school options for your child."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBlue,
      body: SafeArea(
        child: Column(
          children: [
            // زر Skip
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: () => _controller.jumpToPage(onboardingData.length - 1),
                child: const Text("Skip", style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),

            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: onboardingData.length,
                itemBuilder: (context, index) {
                  // الـ SingleChildScrollView هنا عشان يمنع الأيرور الأصفر
                  return SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        Image.asset(onboardingData[index]['image']!, height: 300),
                        const SizedBox(height: 40),
                        Text(
                          onboardingData[index]['title']!,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: mainBlue),
                        ),
                        const SizedBox(height: 15),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                            onboardingData[index]['desc']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, color: Colors.black54, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // الجزء السفلي (النقاط والزرار)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // الـ Dots
                  Row(
                    children: List.generate(
                      onboardingData.length,
                          (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 6),
                        height: 10,
                        width: _currentPage == index ? 30 : 10,
                        decoration: BoxDecoration(
                          color: _currentPage == index ? Colors.orange : Colors.white,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ),
                  ),

                  // زرار التنقل - دائرة سوداء في البداية وزرار أبيض في الآخر
                  InkWell(
                    onTap: () {
                      if (_currentPage < onboardingData.length - 1) {
                        _controller.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
                      } else {
                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
                      }
                    },
                    child: _currentPage == onboardingData.length - 1
                        ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          const Text("Get Started", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                          const SizedBox(width: 8),
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: Colors.black,
                            child: const Icon(Icons.chevron_right, color: Colors.white, size: 16),
                          )
                        ],
                      ),
                    )
                        : const CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.black,
                      child: Icon(Icons.chevron_right, color: Colors.white, size: 30),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}