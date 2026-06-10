import 'package:final_app/screens/education/schools_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'school_details_screen.dart';

class SchoolTypeScreen extends StatelessWidget {
  const SchoolTypeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color textColor = isDark ? Colors.white : primaryColor;

    final List<Map<String, dynamic>> schoolCategories = [
      {
        "mainTitle": 'international_schools'.tr(),
        "icon": Icons.public_rounded,
        "color": Colors.blue,
        "subTypes": [
          {"name": 'full_international'.tr(), "dbType": "International"},
        ]
      },
      {
        "mainTitle": 'private_schools'.tr(),
        "icon": Icons.business_rounded,
        "color": Colors.purple,
        "subTypes": [
          {"name": 'national_curriculum'.tr(), "dbType": ["Private", "National"]},
          {"name": 'american_division'.tr(), "dbType": "Private-American"},
          {"name": 'igcse_division'.tr(), "dbType": "Private-IG"},
        ]
      },
      {
        "mainTitle": 'government_schools'.tr(),
        "icon": Icons.account_balance_rounded,
        "color": Colors.green,
        "subTypes": [
          {"name": 'general_government'.tr(), "dbType": "Government"},
        ]
      },
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'choose_school_type'.tr(),
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'select_category'.tr(),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: schoolCategories.length,
                itemBuilder: (context, index) {
                  var category = schoolCategories[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1A1A1A) : primaryColor,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? Colors.black26
                              : primaryColor.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: Theme(
                      data: Theme.of(context)
                          .copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        iconColor: Colors.white,
                        collapsedIconColor: Colors.white,
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(category['icon'],
                              color: Colors.white, size: 28),
                        ),
                        title: Text(
                          category['mainTitle'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        children: (category['subTypes'] as List).map((sub) {
                          return StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('schools')
                                .where('schoolType',
                                    whereIn: sub['dbType'] is List
                                        ? sub['dbType']
                                        : [sub['dbType']]) // ✅ Support multiple types
                                .snapshots(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) {
                                return const Padding(
                                  padding: EdgeInsets.all(10),
                                  child: CircularProgressIndicator(
                                      color: Colors.white),
                                );
                              }

                              int count = snapshot.data!.docs.length;

                              return ListTile(
                                contentPadding:
                                const EdgeInsets.symmetric(horizontal: 30),
                                title: Text(
                                  sub['name'],
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500),
                                ),
                                subtitle: Text(
                                  'schools_available'.tr(args: [count.toString()]),
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.6),
                                    fontSize: 12,
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.white54,
                                  size: 14,
                                ),

                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => SchoolsListScreen(
                                          category: category['mainTitle'],
                                          schoolType: sub['dbType'],
                                          title: sub['name'],
                                        ),
                                      ),
                                    );
                                  },
                              );
                            },
                          );
                        }).toList(),
                      ),
                    ),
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