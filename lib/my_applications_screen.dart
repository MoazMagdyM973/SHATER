import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class MyApplicationsScreen extends StatefulWidget {
  const MyApplicationsScreen({super.key});

  @override
  State<MyApplicationsScreen> createState() => _MyApplicationsScreenState();
}

class _MyApplicationsScreenState extends State<MyApplicationsScreen> {
  final String? userId = FirebaseAuth.instance.currentUser?.uid;
  static const Color primaryBlue = Color(0xFF0D47A1);

  @override
  void initState() {
    super.initState();
    _setupMessagingListeners();
  }

  void _setupMessagingListeners() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        _showTopBanner(message.notification!.title ?? "Notification",
            message.notification!.body ?? "");
      }
    });
  }

  void _showTopBanner(String title, String body) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("🔔 $title: $body"),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("my_apps".tr(),
            style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('applications')
            .where('userId', isEqualTo: userId)
            // .orderBy('createdAt', descending: true) // ترتيب التقديمات من الأحدث
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("no_applications".tr()));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var appData = snapshot.data!.docs[index].data() as Map<String, dynamic>;
              String status = (appData['status'] ?? "PENDING").toString().toUpperCase();

              // تحديد لو الطالب مقبول
              bool isAccepted = status == "ACCEPTED";
              bool isRejected = status == "REJECTED";

              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  // تغيير لون الكارت بالكامل في حالة القبول لتمييزه
                  color: isAccepted ? Colors.green.shade600 : primaryBlue,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(appData['schoolName'] ?? "School Name",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                        ),
                        // ⭐ استدعاء الـ Badge الملون حسب الحالة
                        _buildStatusBadge(status),
                      ],
                    ),
                    const SizedBox(height: 15),

                    // ⭐ توضيح اسم الطفل والجريد بشكل أشيك
                    Row(
                      children: [
                        const Icon(Icons.person, color: Colors.white70, size: 18),
                        const SizedBox(width: 8),
                        Text("child_label".tr(args: [appData['childName'] ?? 'N/A']),
                            style: const TextStyle(color: Colors.white, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(Icons.school, color: Colors.white70, size: 18),
                        const SizedBox(width: 8),
                        Text("grade_label".tr(args: [appData['grade'] ?? 'N/A']),
                            style: const TextStyle(color: Colors.white, fontSize: 16)),
                      ],
                    ),

                    if (isAccepted) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(color: Colors.white54),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.celebration, color: Colors.white),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text("acceptance_congrats".tr(),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ],
                    if (status == "MISSING_DOCS" && appData['missingPapersNote'] != null) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(color: Colors.white54),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline, color: Colors.white, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("missing_papers_note".tr(),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14)),
                                const SizedBox(height: 4),
                                Text(appData['missingPapersNote'],
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ]
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ⭐ ويدجت لتغيير لون الـ Badge حسب الحالة
  Widget _buildStatusBadge(String status) {
    Color badgeColor;
    if (status == "ACCEPTED") {
      badgeColor = Colors.white.withOpacity(0.3); // لون فاتح داخل الكارت الأخضر
    } else if (status == "REJECTED") {
      badgeColor = Colors.red.shade400;
    } else if (status == "MISSING_DOCS") {
      badgeColor = Colors.amber.shade700;
    } else {
      badgeColor = Colors.orange; // الـ Pending برتقالي
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          color: badgeColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24)),
      child: Text(_translateStatus(status),
          style: const TextStyle(
              color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  String _translateStatus(String status) {
    switch (status.toUpperCase()) {
      case "ACCEPTED":
        return "status_approved".tr();
      case "REJECTED":
        return "status_rejected".tr();
      case "PENDING":
        return "status_pending".tr();
      case "MISSING_DOCS":
        return "status_missing".tr();
      default:
        return status;
    }
  }
}