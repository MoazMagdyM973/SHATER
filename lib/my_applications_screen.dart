import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyApplicationsScreen extends StatelessWidget {
  const MyApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // جلب الـ ID بتاع اليوزر اللي مسجل دخول حالياً
    final String? userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFD1E4FF), // نفس لون الخلفية اللبني
      appBar: AppBar(
        title: const Text("My Applications",
            style: TextStyle(color: Color(0xFF0D47A1), fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // هنا السر: الكود ده بيراقب الفايربيس لحظة بلحظة
        stream: FirebaseFirestore.instance
            .collection('applications')
            .where('userId', isEqualTo: userId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          if (snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No applications yet."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var appData = snapshot.data!.docs[index].data() as Map<String, dynamic>;

              // بنشوف الحالة المكتوبة في الداتا بيز إيه
              String status = appData['status'] ?? "PENDING";
              bool isAccepted = status == "ACCEPTED";

              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D47A1), // اللون الأزرق اللي في صورتك
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // السطر الأول: اسم المدرسة والحالة
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            appData['schoolName'] ?? "School Name",
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        // زرار الحالة (PENDING أو ACCEPTED)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isAccepted ? Colors.green : Colors.orange,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            status,
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // تاريخ التقديم
                    Text(
                      "Applied on: ${appData['applyDate'] ?? ""}",
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),

                    // --- الجزء السحري: الورق المطلوب ---
                    // لو إنت غيرت الحالة في الفايربيس لـ ACCEPTED، الجزء ده هيظهر فوراً
                    if (isAccepted) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.fact_check, color: Colors.white, size: 20),
                                SizedBox(width: 10),
                                Text(
                                  "Required Documents:",
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _documentRow("Original Birth Certificate (Computer)."),
                            _documentRow("6 Recent personal photos of the child."),
                            _documentRow("Copy of Father & Mother IDs."),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ويدجت صغيرة عشان ترسم سطور الورق المطلوب بشكل منظم
  Widget _documentRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text("• $text", style: const TextStyle(color: Colors.white, fontSize: 13)),
    );
  }
}