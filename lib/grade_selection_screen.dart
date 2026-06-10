import 'package:final_app/screens/education/materials_screen.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class PhaseSelectionScreen extends StatelessWidget {
  const PhaseSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> phases = [
      {
        'id': 'KG',
        'title': 'KG',
        'icon': Icons.child_care_rounded,
        'color': const Color(0xFFFF9800),
      },
      {
        'id': 'Primary',
        'title': 'primary_stage'.tr(),
        'icon': Icons.auto_stories_rounded,
        'color': const Color(0xFF2196F3),
      },
      {
        'id': 'Preparatory',
        'title': 'preparatory_stage'.tr(),
        'icon': Icons.school_rounded,
        'color': const Color(0xFF9C27B0),
      },
    ];

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          "select_stage".tr(),
          style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ListView.builder(
          itemCount: phases.length,
          itemBuilder: (context, index) {
            final phase = phases[index];
            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GradeListScreen(phaseId: phase['id'], phaseTitle: phase['title']),
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: phase['color'].withOpacity(0.15),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: phase['color'].withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(phase['icon'], size: 40, color: phase['color']),
                    ),
                    const SizedBox(width: 25),
                    Expanded(
                      child: Text(
                        phase['title'],
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: phase['color'],
                        ),
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios_rounded, color: phase['color'].withOpacity(0.5)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// --- شاشة عرض الصفوف بناءً على المرحلة المختارة ---
class GradeListScreen extends StatelessWidget {
  final String phaseId;
  final String phaseTitle;

  const GradeListScreen({super.key, required this.phaseId, required this.phaseTitle});

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> grades = [];

    if (phaseId == 'KG') {
      grades = [
        {'id': 'KG1', 'name': 'KG 1'},
        {'id': 'KG2', 'name': 'KG 2'},
      ];
    } else if (phaseId == 'Primary') {
      grades = List.generate(6, (index) => {
        'id': 'Grade${index + 1}',
        'name': 'grade_n'.tr(args: [(index + 1).toString()])
      });
    } else if (phaseId == 'Preparatory') {
      grades = List.generate(3, (index) => {
        'id': 'Prep${index + 1}',
        'name': 'prep_n'.tr(args: [(index + 1).toString()])
      });
    }

    final Color primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: Text(phaseTitle),
        backgroundColor: primaryColor,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: grades.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          childAspectRatio: 1.3,
        ),
        itemBuilder: (context, index) {
          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MaterialsScreen(
                    gradeId: grades[index]['id']!,
                    gradeTitle: grades[index]['name']!,
                  ),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: primaryColor.withOpacity(0.2)),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
              ),
              child: Center(
                child: Text(
                  grades[index]['name']!,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}