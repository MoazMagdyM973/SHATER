import 'screens/auth/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  // الترتيب حسب الصور
  List<Map<String, String>> get onboardingData => [
    {
      "image": "assets/book.png", // صورة الكتاب
      "title": 'ob_title_1'.tr(),
      "desc": 'ob_desc_1'.tr()
    },
    {
      "image": "assets/child.png", // صورة الولد واللاب
      "title": 'ob_title_2'.tr(),
      "desc": 'ob_desc_2'.tr()
    },
    {
      "image": "assets/family.png", // صورة العائلة
      "title": 'ob_title_3'.tr(),
      "desc": 'ob_desc_3'.tr()
    },
    {
      "image": "assets/table.png", // صورة المكتب
      "title": 'get_started'.tr(),
      "desc": 'ob_desc_4'.tr()
    },
  ];

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color mainBlue = Theme.of(context).primaryColor;
    final Color bgBlue = Theme.of(context).scaffoldBackgroundColor;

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
                child: Text('skip'.tr(), style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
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
                            style: TextStyle(fontSize: 16, color: isDark ? Colors.white70 : Colors.black54, height: 1.5),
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
                          color: _currentPage == index ? Colors.orange : (isDark ? Colors.white24 : Colors.grey.shade300),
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
                        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          Text('get_started'.tr(), style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
                          const SizedBox(width: 8),
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: isDark ? Colors.white : Colors.black,
                            child: Icon(Icons.chevron_right, color: isDark ? Colors.black : Colors.white, size: 16),
                          )
                        ],
                      ),
                    )
                        : CircleAvatar(
                      radius: 30,
                      backgroundColor: isDark ? Colors.white : Colors.black,
                      child: Icon(Icons.chevron_right, color: isDark ? Colors.black : Colors.white, size: 30),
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