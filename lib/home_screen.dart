import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'school_type_screen.dart';
import 'login_screen.dart';
import 'single_school_details.dart';
import 'my_applications_screen.dart';
import 'materials_screen.dart'; // تأكد إنك عملت الملف ده بالكود اللي فات

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // سحب اسم المستخدم الحقيقي
  final String userName = FirebaseAuth.instance.currentUser?.displayName ?? "Maaz";
  final Color primaryColor = const Color(0xFF0D47A1);
  final Color scaffoldBg = const Color(0xFFD1E4FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: Text("Shater", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 24)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
              icon: Icon(Icons.logout, color: primaryColor),
              onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()))
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text("Welcome, $userName 👋", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primaryColor)),
              const SizedBox(height: 25),

              // --- الـ Dashboard ---
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.3,
                children: [
                  _buildServiceCard(Icons.school, "Schools", Colors.orange,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SchoolTypeScreen()))),

                  // التعديل هنا يا معاذ: الزرار دلوقتي شغال وبيفتح صفحة المواد
                  _buildServiceCard(Icons.menu_book, "Materials", Colors.purple,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MaterialsScreen()))),

                  _buildServiceCard(Icons.psychology, "Interview", Colors.redAccent,
                          () { /* قريباً: دليل النجاح في الانترفيو */ }),

                  _buildServiceCard(Icons.assignment_turned_in, "My Apps", Colors.green,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MyApplicationsScreen()))),
                ],
              ),

              const SizedBox(height: 35),
              Text("Explore Schools", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryColor)),
              const SizedBox(height: 15),
              _buildHorizontalList(),

              const SizedBox(height: 35),
              Text("Top Rated Schools ⭐", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryColor)),
              const SizedBox(height: 15),
              _buildTopRatedList(),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // Widget الكارت الصغير الملون للـ Dashboard
  Widget _buildServiceCard(IconData icon, String title, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 35),
            const SizedBox(height: 10),
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 16)),
          ],
        ),
      ),
    );
  }

  // --- القائمة العرضية (Explore Schools) ---
  Widget _buildHorizontalList() => SizedBox(
    height: 220,
    child: StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('schools').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        var schools = snapshot.data!.docs;
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(vertical: 10),
          itemCount: schools.length,
          itemBuilder: (context, index) {
            var schoolData = schools[index].data() as Map<String, dynamic>;
            return GestureDetector(
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SingleSchoolDetailsScreen(school: schoolData))
              ),
              child: Container(
                width: 180,
                margin: const EdgeInsets.only(right: 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))
                  ],
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: Image.network(
                        schoolData['image'] ?? schoolData['imageUrl'] ?? '',
                        height: double.infinity,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(color: Colors.grey[300], child: const Icon(Icons.school)),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 15,
                      left: 12,
                      right: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            schoolData['name'] ?? '',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.location_on, color: Colors.white70, size: 12),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  schoolData['location'] ?? schoolData['address'] ?? 'Location',
                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                  maxLines: 1,
                                ),
                              ),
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

  Widget _buildTopRatedList() => StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance.collection('schools').orderBy('rating', descending: true).limit(5).snapshots(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) return const SizedBox();
      return Column(
        children: snapshot.data!.docs.map((doc) {
          var schoolData = doc.data() as Map<String, dynamic>;
          return GestureDetector(
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SingleSchoolDetailsScreen(school: schoolData))
            ),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
              child: Row(
                children: [
                  ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(schoolData['image'] ?? schoolData['imageUrl'] ?? '', width: 60, height: 60, fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => const Icon(Icons.school, size: 30),
                      )
                  ),
                  const SizedBox(width: 15),
                  Expanded(child: Text(schoolData['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold))),
                  Text("⭐ ${schoolData['rating'] ?? '0'}", style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          );
        }).toList(),
      );
    },
  );

  Widget _buildBottomNav() => BottomNavigationBar(
    currentIndex: _selectedIndex,
    onTap: (i) => setState(() => _selectedIndex = i),
    selectedItemColor: primaryColor,
    items: const [
      BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: "Home"),
      BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: "Profile"),
      BottomNavigationBarItem(icon: Icon(Icons.settings_rounded), label: "Settings"),
    ],
  );
}