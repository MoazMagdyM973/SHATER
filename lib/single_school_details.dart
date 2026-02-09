import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SingleSchoolDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> school;
  const SingleSchoolDetailsScreen({super.key, required this.school});

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF0D47A1);

    return Scaffold(
      appBar: AppBar(
        title: Text(school['name'] ?? "Details"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Stack( // استخدمنا Stack عشان الزرار يفضل تحت خالص
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network(
                  school['image'] ?? "",
                  height: 250, width: double.infinity, fit: BoxFit.cover,
                  errorBuilder: (context, e, s) => Container(height: 250, color: Colors.grey[300], child: const Icon(Icons.school, size: 80)),
                ),
                Padding(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(school['name'] ?? "", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryColor)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: Colors.red),
                          const SizedBox(width: 5),
                          Text(school['area'] ?? "Egypt"),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text("About the School", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text(school['description'] ?? "No description available.", style: const TextStyle(fontSize: 16, height: 1.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // زرار Apply Now
          Positioned(
            bottom: 20, left: 20, right: 20,
            child: SizedBox(
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                onPressed: () async {
                  final user = FirebaseAuth.instance.currentUser;
                  if (user == null) return;

                  // تسجيل الطلب في الفايربيس
                  await FirebaseFirestore.instance.collection('applications').add({
                    'userId': user.uid,
                    'schoolName': school['name'],
                    'applyDate': DateTime.now().toString().substring(0, 10),
                    'status': 'PENDING', // الحالة الافتراضية
                  });

                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Application Sent!")));
                },
                child: const Text("Apply Now", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}