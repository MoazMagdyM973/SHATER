import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:final_app/screens/education/single_school_details.dart';
import 'package:easy_localization/easy_localization.dart';

class SchoolsListScreen extends StatelessWidget {
  final String category;
  final dynamic schoolType; // Can be String or List<String>
  final String title;

  const SchoolsListScreen({
    super.key,
    required this.category,
    required this.schoolType,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color cardColor = Theme.of(context).cardColor;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(title,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: primaryColor,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('schools')
            .where('schoolType',
                whereIn: schoolType is List ? schoolType : [schoolType])
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('server_error'.tr()));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text('no_schools_currently'.tr()));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var schoolData = snapshot.data!.docs[index].data() as Map<String, dynamic>;
              String mainImage = schoolData['coverUrl'] ?? schoolData['logoUrl'] ?? "";

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SingleSchoolDetailsScreen(school: schoolData),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // صورة المدرسة
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                        child: mainImage.isNotEmpty
                            ? Image.network(
                                mainImage,
                                height: 140,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (c, e, s) => _buildPlaceholder(primaryColor),
                              )
                            : _buildPlaceholder(primaryColor),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              schoolData['name'] ?? schoolData['schoolName'] ?? 'no_name'.tr(),
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: primaryColor),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.category, size: 16, color: Colors.grey[600]),
                                const SizedBox(width: 5),
                                Text(
                                  schoolData['schoolType'] ?? 'private_american'.tr(),
                                  style: TextStyle(color: Colors.grey[700], fontSize: 14),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.location_on, size: 16, color: Colors.red[400]),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    (schoolData['address'] == null || schoolData['address'] == "" || schoolData['address'] == "No Address")
                                        ? 'no_address'.tr()
                                        : schoolData['address'],
                                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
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
  }

  Widget _buildPlaceholder(Color primaryColor) {
    return Container(
      height: 140,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor.withOpacity(0.3), primaryColor.withOpacity(0.1)],
        )
      ),
      child: const Center(
        child: Icon(Icons.school, color: Colors.white, size: 50),
      ),
    );
  }
}