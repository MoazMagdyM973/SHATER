import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'kids_profile_screen.dart';
import 'home_screen.dart';

class ChooseProfileScreen extends StatelessWidget {
  const ChooseProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // الألوان الموحدة للأبلكيشن
    Color mainBlue = const Color(0xFF0D47A1);
    Color bgBlue = const Color(0xFFD1E4FF);

    final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: bgBlue, // الخلفية السماوي
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 50),
            Text(
                "Who will read today?",
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: mainBlue // العنوان بالأزرق الغامق
                )
            ),
            const SizedBox(height: 30),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('kids')
                    .where('userId', isEqualTo: currentUserId)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Text(
                        "No kids added. Click + to start.",
                        style: TextStyle(fontSize: 16, color: mainBlue.withValues(alpha: 0.6)),
                      ),
                    );
                  }

                  var kidsDocs = snapshot.data!.docs;

                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 30, // مسافة أكبر بين الصفوف عشان الأيرور
                        crossAxisSpacing: 20,
                        childAspectRatio: 0.75 // تعديل النسبة عشان يشيل الاسم الطويل
                    ),
                    itemCount: kidsDocs.length,
                    itemBuilder: (context, index) {
                      var kid = kidsDocs[index].data() as Map<String, dynamic>;
                      return GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const HomeScreen())
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.1),
                                        blurRadius: 10,
                                        offset: const Offset(0, 5)
                                    )
                                  ]
                              ),
                              child: CircleAvatar(
                                radius: 55, // صغرنا القطر سنة بسيطة للمساحة
                                backgroundColor: Colors.white,
                                backgroundImage: AssetImage(kid['imagePath'] ?? 'assets/lion.png'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            // استخدام Flexible بيخلي الاسم ينزل سطر جديد بدل ما يعمل أيرور
                            Flexible(
                              child: Text(
                                  kid['fullName'] ?? 'Unknown',
                                  textAlign: TextAlign.center,
                                  maxLines: 2, // مسموح بسطرين
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: mainBlue
                                  )
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // الزرار بالأزرق الفخم
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const KidsProfileScreen())
        ),
        backgroundColor: mainBlue,
        elevation: 8,
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }
}