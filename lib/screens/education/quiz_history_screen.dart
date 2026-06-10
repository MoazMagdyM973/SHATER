import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/kid_provider.dart';

class QuizHistoryScreen extends StatelessWidget {
  const QuizHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String? userId = FirebaseAuth.instance.currentUser?.uid;
    final Color primaryColor = const Color(0xFF0D47A1);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text("quiz_history".tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: primaryColor,
        elevation: 0,
      ),
      body: userId == null
          ? Center(child: Text("login_required".tr()))
          : Consumer<KidProvider>(
              builder: (context, provider, child) {
                final activeKidId = provider.selectedKid?.id;

                return StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('quiz_results')
                      .where('userId', isEqualTo: userId)
                      .where('kidId', isEqualTo: activeKidId ?? 'Unknown')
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
                            Icon(Icons.quiz_outlined, size: 80, color: Colors.grey.withOpacity(0.5)),
                            const SizedBox(height: 10),
                            Text("no_quiz_results".tr(), style: const TextStyle(color: Colors.grey)),
                          ],
                        ),
                      );
                    }

                    // حساب الإحصائيات
                    int totalQuizzes = snapshot.data!.docs.length;
                    int bestScore = 0;
                    for (var doc in snapshot.data!.docs) {
                      int score = doc['score'] ?? 0;
                      if (score > bestScore) bestScore = score;
                    }

                    return Column(
                      children: [
                        _buildAnalyticsCard(context, totalQuizzes, bestScore),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(15),
                            itemCount: snapshot.data!.docs.length,
                            itemBuilder: (context, index) {
                              var data = snapshot.data!.docs[index];
                              return _buildResultCard(context, data);
                            },
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _buildAnalyticsCard(BuildContext context, int total, int best) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D47A1).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(Icons.assignment_turned_in_rounded, total.toString(), "total_quizzes".tr()),
          Container(height: 40, width: 1, color: Colors.white24),
          _buildStatItem(Icons.emoji_events_rounded, "$best/10", "best_score".tr()),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildResultCard(BuildContext context, DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final score = data['score'] ?? 0;
    final isPassed = score >= 5;
    final timestamp = data['timestamp'] as Timestamp?;
    final dateStr = timestamp != null 
        ? DateFormat('dd/MM/yyyy - HH:mm', 'en').format(timestamp.toDate()) 
        : "N/A";

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        title: Text(
          "${data['studentName'] ?? 'Student'} - ${data['subject'] ?? 'Quiz'}",
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("${data['quizTitle'] ?? ''}", style: const TextStyle(fontSize: 14)),
            Text(dateStr, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        leading: CircleAvatar(
          backgroundColor: (isPassed ? Colors.green : Colors.red).withOpacity(0.1),
          child: Text(score.toString(), style: TextStyle(color: isPassed ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: (isPassed ? Colors.green : Colors.red).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            isPassed ? "Passed" : "Failed",
            style: TextStyle(color: isPassed ? Colors.green : Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
