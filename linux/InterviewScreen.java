import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class InterviewScreen extends StatelessWidget {
  const InterviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. الحصول على ID الأب الحالي
    final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? "";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Interviews Schedule", 
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        backgroundColor: const Color(0xFF0D47A1), // اللون الأزرق الخاص بك
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0D47A1).withOpacity(0.05), // خلفية خفيفة جداً
        ),
        child: StreamBuilder<QuerySnapshot>(
          // 2. الفلترة بـ userId عشان الأب يشوف كل أولاده
          stream: FirebaseFirestore.instance
              .collection('interviewSchedules')
              .where('userId', isEqualTo: currentUserId)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.event_note, size: 80, color: Colors.grey),
                    SizedBox(height: 15),
                    Text("No interviews found", 
                        style: TextStyle(fontSize: 18, color: Colors.grey)),
                  ],
                ),
              );
            }

            var interviews = snapshot.data!.docs;

            return ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: interviews.length,
              itemBuilder: (context, index) {
                var data = interviews[index].data() as Map<String, dynamic>;

                return Card(
                  elevation: 5,
                  margin: const EdgeInsets.only(bottom: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // الجزء الخاص بالحالة واسم الطفل
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // ⭐ أهم جزء: عرض اسم الطفل عشان الأب يعرف المقابلة لمين
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Interview for:", 
                                      style: TextStyle(fontSize: 14, color: Colors.grey)),
                                  Text(
                                    data['childName'] ?? "Unknown Child", // اسم الطفل من الفايربيز
                                    style: const TextStyle(
                                        fontSize: 20, 
                                        fontWeight: FontWeight.bold, 
                                        color: Color(0xFF0D47A1)),
                                  ),
                                ],
                              ),
                            ),
                            _buildStatusBadge(data['status'] ?? 'waiting'),
                          ],
                        ),
                        
                        const Divider(height: 30, thickness: 1.2),

                        // تفاصيل الموعد
                        _buildInfoRow(Icons.calendar_month, "Date", data['date'] ?? 'N/A'),
                        const SizedBox(height: 12),
                        _buildInfoRow(Icons.access_time_filled, "Time", data['time'] ?? 'N/A'),

                        // رسالة المدرسة
                        if (data['message'] != null && data['message'].toString().isNotEmpty) ...[
                          const SizedBox(height: 20),
                          const Text("School Message:", 
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.blue.withOpacity(0.2)),
                            ),
                            child: Text(
                              "${data['message']}",
                              style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.black87),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // ويدجت لعرض الصفوف بشكل منظم
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF0D47A1).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: const Color(0xFF0D47A1)),
        ),
        const SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }

  // ويدجت الحالة بألوان متغيرة
  Widget _buildStatusBadge(String status) {
    Color color;
    if (status.toLowerCase() == 'approved') {
      color = Colors.green;
    } else if (status.toLowerCase() == 'waiting') {
      color = Colors.orange;
    } else {
      color = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}