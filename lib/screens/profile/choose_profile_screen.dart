import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../providers/kid_provider.dart';
import 'kids_profile_screen.dart';
import '../../home_screen.dart';

class ChooseProfileScreen extends StatelessWidget {
  const ChooseProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    const Color mainBlue = Color(0xFF0D47A1);
    final Color textColor = isDark ? Colors.white : mainBlue;
    final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 50),
            Text('who_read_today'.tr(),
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: textColor)),
            const SizedBox(height: 10),
            Text('choose_account'.tr(),
                style:
                    TextStyle(fontSize: 14, color: textColor.withOpacity(0.6))),
            const SizedBox(height: 30),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                // الفلترة بالـ userId بتضمن إن Shater ما يظهروش
                stream: FirebaseFirestore.instance
                    .collection('kids')
                    .where('userId', isEqualTo: currentUserId)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  var kidsDocs = snapshot.data?.docs ?? [];

                  // الحالة اللي طلبتها: لو الأكونت جديد ومافهوش بروفايلات
                  if (kidsDocs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_search,
                              size: 80, color: textColor.withOpacity(0.2)),
                          const SizedBox(height: 20),
                          Text('no_profiles_found'.tr(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 18,
                                  color: textColor.withOpacity(0.5))),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 25, vertical: 20),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 20,
                            crossAxisSpacing: 20,
                            childAspectRatio: 0.75),
                    itemCount: kidsDocs.length,
                    // مفيش +1 هنا عشان شلنا الـ Parent
                    itemBuilder: (context, index) {
                      var kid = kidsDocs[index].data() as Map<String, dynamic>;
                      return GestureDetector(
                        onTap: () {
                          // إخبار الـ Provider بالطفل المختار
                          Provider.of<KidProvider>(context, listen: false).selectKidByName(kid['fullName'] ?? '');
                          
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => HomeScreen(
                                      isParent: false,
                                      kidName: kid['fullName'],
                                    )));
                        },
                        child: _buildProfileCard(
                          isDark: isDark,
                          textColor: textColor,
                          label: kid['fullName'] ?? 'Unknown',
                          image: kid['imagePath'] ?? 'assets/lion.png',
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
      // زرار الزائد (+) لإضافة بروفايل جديد
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (context) => const KidsProfileScreen())),
        backgroundColor: mainBlue,
        child: const Icon(Icons.add, color: Colors.white, size: 60),
      ),
    );
  }

  Widget _buildProfileCard(
      {required bool isDark,
      required Color textColor,
      required String label,
      required String image}) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5))
              ]),
          child: CircleAvatar(
            radius: 60,
            backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            backgroundImage:
                AssetImage(image), // صورة الطفل أو الأفاتار المختار
          ),
        ),
        const SizedBox(height: 12),
        Text(label,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
      ],
    );
  }
}
