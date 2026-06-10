import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:easy_localization/easy_localization.dart';

class InterviewScreen extends StatelessWidget {
  const InterviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // الحصول على الـ UID الخاص بالأب المسجل حالياً
    final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? "";

    return Scaffold(
      appBar: AppBar(
        title: Text("interview_schedules".tr(),
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        backgroundColor: const Color(0xFF0D47A1), // اللون الأزرق الموحد
      ),
      body: StreamBuilder<QuerySnapshot>(
        // البحث باستخدام userId لضمان ظهور مواعيد كل الأبناء التابعين لهذا الأب
        stream: FirebaseFirestore.instance
            .collection('interviewSchedules')
            .where('userId', isEqualTo: currentUserId)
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
                  const Icon(Icons.event_busy, size: 80, color: Colors.grey),
                  const SizedBox(height: 15),
                  Text("no_interviews".tr(),
                      style: const TextStyle(fontSize: 18, color: Colors.grey)),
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
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("interview_for".tr(),
                                    style: const TextStyle(fontSize: 13, color: Colors.grey)),
                                // ⭐ استخدام studentName ليتطابق مع الـ Firebase
                                Text(
                                  data['studentName'] ?? "Student",
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0D47A1)),
                                ),
                              ],
                            ),
                          ),
                          // عرض الحالة بلونها المخصص
                          _buildStatusBadge(context, data['status'] ?? 'waiting'),
                        ],
                      ),
                      const Divider(height: 30, thickness: 1),

                      _buildInfoRow(Icons.calendar_today, "date_label".tr(args: [data['date'] ?? 'N/A'])),
                      const SizedBox(height: 10),
                      _buildInfoRow(Icons.access_time, "time_label".tr(args: [data['time'] ?? 'N/A'])),

                      // رسالة المدرسة إن وجدت
                      if (data['message'] != null && data['message'].toString().isNotEmpty) ...[
                        const SizedBox(height: 15),
                        Text("school_note".tr(),
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey[100],
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.withOpacity(0.2)),
                          ),
                          child: Text("${data['message']}",
                              style: const TextStyle(fontStyle: FontStyle.italic)),
                        ),
                      ]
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

  // ويدجت لعرض الصفوف
  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF0D47A1)),
        const SizedBox(width: 10),
        Text(text, style: const TextStyle(fontSize: 16)),
      ],
    );
  }

  // ويدجت الحالة (Badge) مع تغيير الألوان
  Widget _buildStatusBadge(BuildContext context, String status) {
    Color color;
    String label;

    if (status.toLowerCase() == 'waiting') {
      color = Colors.orange;
      label = "status_waiting".tr();
    } else if (status.toLowerCase() == 'approved') {
      color = Colors.green;
      label = "status_approved".tr();
    } else if (status.toLowerCase() == 'rejected') {
      color = Colors.red;
      label = "status_rejected".tr();
    } else {
      color = Colors.blue;
      label = status.toUpperCase();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold),
      ),
    );
  }
}