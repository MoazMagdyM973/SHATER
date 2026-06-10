import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:final_app/screens/admin/ApplicationFormScreen.dart';
import 'package:easy_localization/easy_localization.dart';

class SingleSchoolDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> school;

  const SingleSchoolDetailsScreen({super.key, required this.school});

  @override
  State<SingleSchoolDetailsScreen> createState() =>
      _SingleSchoolDetailsScreenState();
}

class _SingleSchoolDetailsScreenState extends State<SingleSchoolDetailsScreen> {
  int selectedSectionIndex = 0;

  // ================== فتح الخريطة ==================
  Future<void> _openGoogleMaps() async {
    final String? mapUrl = widget.school['locationUrl'];
    if (mapUrl != null && mapUrl.isNotEmpty) {
      final Uri uri = Uri.parse(mapUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showSnackBar('could_not_open_map'.tr());
      }
    } else {
      _showSnackBar('no_map_link'.tr());
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color cardColor = Theme.of(context).cardColor;

    String mainImage = widget.school['coverUrl'] ?? widget.school['logoUrl'] ?? "";

    List<String> sections = [
      'about_school'.tr(),
      'available_grades'.tr(),
      'required_documents'.tr()
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.school['name'] ?? 'school_details'.tr()),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImageHeader(mainImage),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // كارت تفاصيل المدرسة المحسن
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            )
                          ],
                          border: Border.all(color: primaryColor.withOpacity(0.1)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    widget.school['name'] ?? 'no_name'.tr(),
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: primaryColor,
                                    ),
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    color: primaryColor.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    onPressed: _openGoogleMaps,
                                    icon: Icon(Icons.location_on, color: primaryColor, size: 28),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(Icons.category, size: 18, color: Colors.grey[600]),
                                const SizedBox(width: 8),
                                Text(
                                  "${'type'.tr()} ${widget.school['schoolType'] ?? 'private_american'.tr()}",
                                  style: TextStyle(fontSize: 15, color: Colors.grey[700], fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: _openGoogleMaps,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.location_on, size: 18, color: Colors.red[400]),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      (widget.school['address'] == null || widget.school['address'] == "" || widget.school['address'] == "No Address")
                                          ? 'no_address'.tr()
                                          : widget.school['address'],
                                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 25),
                      Text('information'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 15),
                      _buildInfoDropdown(sections, primaryColor, cardColor),
                      const SizedBox(height: 25),
                      _buildSectionContent(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _buildApplyButton(primaryColor),
        ],
      ),
    );
  }

  Widget _buildImageHeader(String imageUrl) {
    return Container(
      height: 230,
      width: double.infinity,
      margin: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: imageUrl.isNotEmpty
            ? Image.network(
          imageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const Center(child: CircularProgressIndicator());
          },
          errorBuilder: (context, error, stackTrace) => Container(
            color: Colors.grey[100],
            child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
          ),
        )
            : Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade100, Colors.blue.shade50],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          ),
          child: const Icon(Icons.school, size: 70, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildInfoDropdown(List<String> sections, Color primaryColor, Color cardColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: primaryColor.withOpacity(0.3)),
        color: cardColor,
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 3),
          )
        ]
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: selectedSectionIndex,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down, color: primaryColor),
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.bodyLarge?.color),
          items: List.generate(sections.length, (index) {
            return DropdownMenuItem(
              value: index,
              child: Text(sections[index]),
            );
          }),
          onChanged: (v) {
            if (v != null) {
              setState(() => selectedSectionIndex = v);
            }
          },
        ),
      ),
    );
  }

  Widget _buildSectionContent() {
    if (selectedSectionIndex == 1) { // Available Grades
      List grades = widget.school['availableGrades'] ?? [];
      if (grades.isEmpty) return Text('no_grades'.tr());
      return Column(
        children: grades.map((g) => Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            title: Text(g['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text("${'age_range'.tr()} ${g['ageRange'] ?? ''}"),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text("${g['price']} ${'egp'.tr()}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 15)),
            ),
          ),
        )).toList(),
      );
    }

    if (selectedSectionIndex == 2) { // Required Documents
      List docs = widget.school['documents'] ?? [];
      if (docs.isEmpty) return Text('no_documents'.tr());
      return Column(
        children: docs.map((doc) => Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.picture_as_pdf, color: Colors.red),
            ),
            title: Text(doc['name'] ?? 'required_document'.tr(), style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: const Icon(Icons.open_in_new, size: 20, color: Colors.blue),
            onTap: () async {
              final Uri uri = Uri.parse(doc['url']);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
          ),
        )).toList(),
      );
    }

    // افتراضي: About School
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Text(
        widget.school['about'] ?? 'no_description'.tr(),
        style: const TextStyle(fontSize: 16, height: 1.6),
      ),
    );
  }

  Widget _buildApplyButton(Color primaryColor) {
    return Positioned(
      bottom: 20, left: 20, right: 20,
      child: ElevatedButton(
        onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => ApplicationFormScreen(schoolName: widget.school['name'] ?? ''))
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 60),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 8,
          shadowColor: primaryColor.withOpacity(0.5),
        ),
        child: Text('apply_now'.tr(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1)),
      ),
    );
  }
}