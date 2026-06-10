import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../providers/kid_provider.dart';
import 'kids_profile_screen.dart';
import '../education/quiz_history_screen.dart';

import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  Future<void> _changePhoto(BuildContext context, KidProvider provider, Kid activeKid) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery); // أو Camera حسب رغبتك

    if (pickedFile != null) {
      try {
        // إظهار Loading
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Uploading photo...")));

        final file = File(pickedFile.path);
        
        // محاكاة رفع الصورة لتجنب قيود Firebase Storage
        await Future.delayed(const Duration(seconds: 1));
        final downloadUrl = "https://picsum.photos/200";

        // تحديث الفايربيز
        await FirebaseFirestore.instance.collection('kids').doc(activeKid.id).update({
          'imagePath': downloadUrl,
        });

        // تحديث الـ Provider فوراً
        await provider.loadKids();
        
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Photo updated successfully!")));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final primaryColor = const Color(0xFF0D47A1);

    return Scaffold(
      backgroundColor: const Color(0xFFD1E4FF),
      appBar: AppBar(
        title: Text(
          'profile'.tr(),
          style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<KidProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final activeKid = provider.selectedKid;

          if (activeKid == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.child_care, size: 100, color: primaryColor.withOpacity(0.2)),
                    const SizedBox(height: 20),
                    Text(
                      'no_children_added_yet'.tr(), // تم استخدام المفتاح الصحيح من ملفات الترجمة
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const KidsProfileScreen()),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                      child: Text('add_child'.tr(), style: const TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 30),
                // استخدام AssetImage لعرض الأفاتار من ملفات المشروع
                // صورة البروفايل مع أيقونة الكاميرا للتعديل
                Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                      ),
                      child: CircleAvatar(
                        radius: 70,
                        backgroundColor: Colors.white,
                        backgroundImage: (activeKid.imagePath != null && activeKid.imagePath != "")
                            ? (activeKid.imagePath!.startsWith('http') 
                                ? NetworkImage(activeKid.imagePath!) as ImageProvider
                                : AssetImage(activeKid.imagePath!) as ImageProvider)
                            : null,
                        child: (activeKid.imagePath == null || activeKid.imagePath == "")
                            ? Icon(Icons.person, size: 70, color: primaryColor)
                            : null,
                      ),
                    ),
                    // زر الكاميرا الصغير لتغيير الصورة فوراً
                    Positioned(
                      bottom: 5,
                      right: 5,
                      child: GestureDetector(
                        onTap: () => _changePhoto(context, provider, activeKid),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: primaryColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  activeKid.fullName, // استخدام fullName
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: primaryColor),
                ),
                Text(user?.email ?? "", style: TextStyle(color: primaryColor.withOpacity(0.6))),
                
                const SizedBox(height: 10),
                // نظام النجوم (Achievement Stars)
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('quiz_results')
                      .where('kidId', isEqualTo: activeKid.id)
                      .snapshots(),
                  builder: (context, snapshot) {
                    // حساب عدد الكويزات الناجحة (أكبر من أو يساوي 5)
                    int passedQuizzes = 0;
                    if (snapshot.hasData) {
                      passedQuizzes = snapshot.data!.docs.where((doc) {
                        return (doc['score'] ?? 0) >= 5;
                      }).length;
                    }
                    
                    int starsCount = passedQuizzes;
                    if (starsCount > 5) starsCount = 5; // بحد أقصى 5 نجوم حالياً

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return Icon(
                          index < starsCount ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: index < starsCount ? Colors.amber : Colors.grey.withOpacity(0.3),
                          size: 35,
                        );
                      }),
                    );
                  },
                ),
                const SizedBox(height: 30),
                
                _buildDataCard(context, Icons.cake_rounded, "Date of Birth", activeKid.dob), // استخدام dob
                _buildDataCard(context, Icons.perm_identity_rounded, "Student ID", activeKid.studentId),
                const SizedBox(height: 40),
                
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const QuizHistoryScreen()),
                    ),
                    icon: const Icon(Icons.history_edu, color: Colors.white),
                    label: Text("quiz_history".tr(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      minimumSize: const Size(double.infinity, 60),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDataCard(BuildContext context, IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF0D47A1), size: 30),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
            ],
          ),
        ],
      ),
    );
  }
}