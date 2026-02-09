import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'single_school_details.dart';

class SchoolDetailsScreen extends StatelessWidget {
  final String schoolType;
  const SchoolDetailsScreen({super.key, required this.schoolType});

  @override
  Widget build(BuildContext context) {
    const Color cardColor = Color(0xFF0D47A1);

    return Scaffold(
      backgroundColor: const Color(0xFFD1E4FF),
      appBar: AppBar(
        title: Text(
          schoolType,
          style: const TextStyle(fontWeight: FontWeight.bold, color: cardColor),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        // إضافة زر رجوع بشكل شيك
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: cardColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // التأكد من جلب البيانات بناءً على النوع المختار
        stream: FirebaseFirestore.instance
            .collection('schools')
            .where('type', isEqualTo: schoolType)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("No schools found in this category."),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var schoolData = snapshot.data!.docs[index].data() as Map<String, dynamic>;

              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SingleSchoolDetailsScreen(school: schoolData),
                  ),
                ),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // الجزء الأول: الصورة مع حواف مستديرة من الأعلى
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                        child: Image.network(
                          // يقرأ حقل image اللي رفعناه في الـ Admin
                          schoolData['image'] ?? "",
                          height: 190,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          // حل مشكلة الصور اللي مابتظهرش (Broken Links)
                          errorBuilder: (context, error, stackTrace) => Container(
                            height: 190,
                            color: Colors.grey[200],
                            child: const Icon(Icons.broken_image, size: 50, color: cardColor),
                          ),
                        ),
                      ),

                      // الجزء الثاني: البيانات (الاسم واللوكيشن) بتصميم يدوي
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              schoolData['name'] ?? "School Name",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 19,
                                color: cardColor,
                              ),
                            ),
                            const SizedBox(height: 10),
                            // تعديل علامة اللوكيشن عشان ماتبقاش بايظة أو محشورة
                            Row(
                              children: [
                                const Icon(Icons.location_on, size: 20, color: Colors.redAccent),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    schoolData['area'] ?? "Location not specified",
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                // سهم صغير للإشارة إنه قابل للضغط
                                const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                              ],
                            ),
                          ],
                        ),
                      ),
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