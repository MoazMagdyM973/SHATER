import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

// استيراد شاشة المذاكرة (تأكد أن المسار صحيح في مشروعك)
import 'study_and_quiz_screen.dart';

class MaterialsScreen extends StatelessWidget {
  final String gradeId;
  final String gradeTitle;

  const MaterialsScreen({super.key, required this.gradeId, required this.gradeTitle});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    const Color primaryBlue = Color(0xFF0D47A1);
    final Color appBarTextColor = isDark ? Colors.white : primaryBlue;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(gradeTitle,
            style:
                TextStyle(fontWeight: FontWeight.bold, color: appBarTextColor)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: appBarTextColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // هنا الفلترة بناءً على الـ grade اللي جاي من الصفحة اللي فاتت
        stream: FirebaseFirestore.instance
            .collection('materials')
          .where('gradeId', isEqualTo: gradeId) // استخدام المعرف الجديد
          .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off_rounded,
                      size: 100, color: Colors.grey),
                  const SizedBox(height: 15),
                  Text(
                    "no_materials_for_grade".tr(args: [gradeTitle]),
                    style: TextStyle(
                        color: isDark ? Colors.white70 : Colors.black54,
                        fontSize: 16),
                  ),
                  const SizedBox(height: 5),
                  Text("check_back_soon".tr(),
                      style: const TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var materialData =
                  snapshot.data!.docs[index].data() as Map<String, dynamic>;

              return InkWell(
                onTap: () {
                  // ننتقل لصفحة الـ (PDF / يوتيوب / كويزات)
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => StudyAndQuizScreen(
                        materialData: materialData,
                      ),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF263238) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      // أيقونة المادة (مثلاً مادة الإنجليزي)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: primaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(Icons.menu_book_rounded,
                            color: primaryBlue, size: 35),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (materialData['subject'] ?? materialData['Subject'] ?? materialData['subject_name'] ?? 'Math Material').toString(),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              "tap_to_access".tr(),
                              style:
                                  const TextStyle(color: Colors.grey, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          color: Colors.grey, size: 16),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
