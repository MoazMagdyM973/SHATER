import 'package:flutter/material.dart';
import 'kids_profile_screen.dart';
import 'home_screen.dart';

class ChooseProfileScreen extends StatelessWidget {
  const ChooseProfileScreen({super.key});

  // قائمة تجريبية للأطفال (بعد كدة هنخليها تيجي من Firebase)
  final List<Map<String, String>> children = const [
    {"name": "Shater1", "image": "assets/lion.png"},
    {"name": "Shater2", "image": "assets/giraffe.png"},
    {"name": "Shater3", "image": "assets/elephant.png"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD1E4FF),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 50),
            const Text("Who will read today?",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text("Choose the account by clicking on your picture",
                style: TextStyle(color: Colors.black54)),

            const SizedBox(height: 40),

            // عرض صور البروفايلات بشكل شبكة (Grid) أو قائمة
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // عرض بروفايلين في كل صف
                  mainAxisSpacing: 20,
                  crossAxisSpacing: 20,
                ),
                itemCount: children.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen())),
                    onLongPress: () => _showMoreOptions(context), // ضغطة طويلة تفتح الخيارات
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: Image.asset(children[index]["image"]!, height: 80, width: 80,
                              errorBuilder: (c,e,s) => const Icon(Icons.person, size: 50)),
                        ),
                        const SizedBox(height: 10),
                        Text(children[index]["name"]!,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // الزر الأخضر لإضافة طفل جديد
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const KidsProfileScreen())),
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // شاشة الـ More Option اللي بتطلع من تحت
  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        height: 200,
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.person_add, color: Colors.green),
              title: const Text("Add Child Profile"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const KidsProfileScreen()));
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.blue),
              title: const Text("Go to Login Screen"),
              onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
            ),
          ],
        ),
      ),
    );
  }
}