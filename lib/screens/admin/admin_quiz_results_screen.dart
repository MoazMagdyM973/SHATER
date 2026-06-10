import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:intl/intl.dart';

class AdminQuizResultsScreen extends StatefulWidget {
  const AdminQuizResultsScreen({super.key});

  @override
  State<AdminQuizResultsScreen> createState() => _AdminQuizResultsScreenState();
}

class _AdminQuizResultsScreenState extends State<AdminQuizResultsScreen> {
  String searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryColor = const Color(0xFF0D47A1);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text("students_quiz_results".tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: primaryColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          // شريط البحث
          Container(
            padding: const EdgeInsets.all(15),
            color: primaryColor,
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => searchQuery = value),
              decoration: InputDecoration(
                hintText: "search_by_name_or_id".tr(),
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: isDark ? Colors.black26 : Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),

          // قائمة النتائج
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('quiz_results')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text("no_results_found".tr()));
                }

                // فلترة النتائج حسب البحث
                var docs = snapshot.data!.docs.where((doc) {
                  var data = doc.data() as Map<String, dynamic>;
                  String name = (data['studentName'] ?? "").toString().toLowerCase();
                  String id = (data['studentId'] ?? "").toString().toLowerCase();
                  return name.contains(searchQuery.toLowerCase()) || id.contains(searchQuery.toLowerCase());
                }).toList();

                if (docs.isEmpty) {
                  return Center(child: Text("no_matches_found".tr()));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var data = docs[index].data() as Map<String, dynamic>;
                    DateTime? date = (data['timestamp'] as Timestamp?)?.toDate();
                    String formattedDate = date != null ? DateFormat('dd/MM/yyyy HH:mm').format(date) : "";
                    bool isPassed = (data['score'] ?? 0) >= 5;
                    String userId = data['userId'] ?? "";

                    return FutureBuilder<DocumentSnapshot>(
                      future: FirebaseFirestore.instance.collection('students').doc(userId).get(),
                      builder: (context, userSnapshot) {
                        String displayName = "Student";
                        
                        if (userSnapshot.hasData && userSnapshot.data != null && userSnapshot.data!.exists) {
                          var userData = userSnapshot.data!.data() as Map<String, dynamic>;
                          // محاولة جلب الاسم من حقول مختلفة قد تكون موجودة في مجموعة students
                          String fullName = "${userData['first_name'] ?? ''} ${userData['last_name'] ?? ''}".trim();
                          if (fullName.isEmpty) fullName = userData['name'] ?? "";
                          if (fullName.isEmpty) fullName = userData['childName'] ?? "";

                          if (fullName.isNotEmpty) {
                            displayName = fullName;
                          } else if (userData['email'] != null) {
                            displayName = userData['email'].toString().split('@')[0];
                          }
                        } 
                        else if (data['studentName'] != null && data['studentName'] != "Student") {
                          displayName = data['studentName'];
                        }

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(color: Colors.grey.withOpacity(0.1)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: ListTile(
                              leading: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: isPassed ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Center(
                                  child: Text(
                                    "${data['score'] ?? 0}",
                                    style: TextStyle(
                                      color: isPassed ? Colors.green : Colors.red,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ),
                              title: Text(
                                displayName.isNotEmpty ? displayName : "Student",
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(
                                    "${data['subject'] ?? ''} - ${data['quizTitle'] ?? ''}",
                                    style: TextStyle(color: primaryColor, fontWeight: FontWeight.w500, fontSize: 13),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      const Icon(Icons.access_time, size: 12, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Text(formattedDate, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: Icon(
                                isPassed ? Icons.check_circle : Icons.error_outline,
                                color: isPassed ? Colors.green : Colors.red,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
