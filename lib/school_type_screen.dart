import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; //
import 'school_details_screen.dart';

class SchoolTypeScreen extends StatelessWidget {
  const SchoolTypeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color cardColor = Color(0xFF0D47A1);
    const Color scaffoldBg = Color(0xFFD1E4FF);

    // قائمة الأنواع مع إضافة اللون الخاص بكل أيقونة
    // في قائمة الـ schoolTypes جوه الملف بتاعك، خلي الـ dbType كدة:
    final List<Map<String, dynamic>> schoolTypes = [
      {"name": "International Schools", "icon": Icons.public_rounded, "color": Colors.blue, "dbType": "International Schools"},
      {"name": "National Schools", "icon": Icons.translate_rounded, "color": Colors.green, "dbType": "National Schools"},
      {"name": "Private Schools", "icon": Icons.business_rounded, "color": Colors.purple, "dbType": "Private Schools"},
      {"name": "Government Schools", "icon": Icons.account_balance_rounded, "color": Colors.orange, "dbType": "Government Schools"},
    ];

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: const Text(
          "Choose School Type",
          style: TextStyle(color: cardColor, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: cardColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Select Category",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: cardColor),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: schoolTypes.length,
                itemBuilder: (context, index) {
                  // الـ StreamBuilder هنا وظيفته يعد المدارس لكل نوع حالاً
                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('schools')
                        .where('type', isEqualTo: schoolTypes[index]["dbType"])
                        .snapshots(),
                    builder: (context, snapshot) {
                      // لو لسه بيحمل أو مفيش داتا، الرقم هيكون 0
                      int schoolCount = snapshot.hasData ? snapshot.data!.docs.length : 0;

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SchoolDetailsScreen(
                                schoolType: schoolTypes[index]["name"],
                              ),
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: cardColor.withOpacity(0.3),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              // الأيقونة بلونها المميز
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Icon(
                                  schoolTypes[index]["icon"],
                                  color: schoolTypes[index]["color"], // اللون المخصص
                                  size: 30,
                                ),
                              ),
                              const SizedBox(width: 20),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    schoolTypes[index]["name"],
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  // عداد المدارس الذكي
                                  Text(
                                    "$schoolCount Schools Available",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white.withOpacity(0.7),
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
                            ],
                          ),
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
    );
  }
}