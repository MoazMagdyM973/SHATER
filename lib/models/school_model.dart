import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../screens/admin/ApplicationFormScreen.dart';
class SingleSchoolDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> school;

  const SingleSchoolDetailsScreen({super.key, required this.school});

  @override
  State<SingleSchoolDetailsScreen> createState() =>
      _SingleSchoolDetailsScreenState();
}

class _SingleSchoolDetailsScreenState extends State<SingleSchoolDetailsScreen> {
  String selectedSection = "About School";

  // دالة لفتح رابط جوجل مابس اللي دخلناه في الـ Dashboard
  Future<void> _openGoogleMaps() async {
    final String? mapUrl = widget.school['locationUrl'];
    if (mapUrl != null && mapUrl.isNotEmpty) {
      final Uri uri = Uri.parse(mapUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  // دالة لفتح ملف الـ PDF اللي اترفع من الـ Dashboard
  Future<void> _openPdfFile() async {
    final String? pdfUrl = widget.school['documentsPdfUrl'];
    if (pdfUrl != null && pdfUrl.isNotEmpty) {
      final Uri uri = Uri.parse(pdfUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryColor = isDark ? Colors.white : const Color(0xFF0D47A1);

    // جلب صورة الغلاف اللي رفعناها
    String mainImage = widget.school['coverUrl'] ?? "";

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.school['name'] ?? "School Details"),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImageHeader(mainImage),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.school['name'] ?? "No Name",
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryColor)),
                      const SizedBox(height: 10),
                      _buildInfoDropdown(),
                      const SizedBox(height: 20),
                      _buildSectionContent(isDark, primaryColor),
                      const SizedBox(height: 30),
                      _buildMapButton(primaryColor),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _buildApplyButton(),
        ],
      ),
    );
  }

  // --- الـ Methods اللي كانت ناقصة عندك ---

  Widget _buildImageHeader(String imageUrl) {
    return SizedBox(
      height: 250,
      width: double.infinity,
      child: imageUrl.isNotEmpty
          ? Image.network(imageUrl, fit: BoxFit.cover,
          errorBuilder: (c, e, s) => Container(color: Colors.grey[300], child: const Icon(Icons.broken_image)))
          : Container(color: Colors.blue.shade50, child: const Icon(Icons.school, size: 80, color: Color(0xFF0D47A1))),
    );
  }

  Widget _buildInfoDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedSection,
          isExpanded: true,
          items: ["About School", "Available Grades", "Required Documents"]
              .map((val) => DropdownMenuItem(value: val, child: Text(val)))
              .toList(),
          onChanged: (value) => setState(() => selectedSection = value!),
        ),
      ),
    );
  }

  Widget _buildSectionContent(bool isDark, Color primaryColor) {
    if (selectedSection == "Available Grades") {
      // هنا بنعرض الجدول اللي سيفناه في الويب (availableGrades)
      List<dynamic> grades = widget.school['availableGrades'] ?? [];
      if (grades.isEmpty) return const Text("No grade info available.");

      return Column(
        children: grades.map((grade) => Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: const Icon(Icons.star, color: Colors.orange),
            title: Text(grade['name'] ?? ''),
            subtitle: Text("Age: ${grade['ageRange'] ?? ''}"),
            trailing: Text("${grade['price']} EGP",
                style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          ),
        )).toList(),
      );
    }

    if (selectedSection == "Required Documents") {
      return ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        tileColor: Colors.red.withOpacity(0.1),
        leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
        title: const Text("Download Documents PDF", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.download, color: Colors.red),
        onTap: _openPdfFile,
      );
    }

    return Text(widget.school['about'] ?? "No description provided.",
        style: const TextStyle(fontSize: 16, height: 1.5));
  }

  Widget _buildMapButton(Color color) {
    return OutlinedButton.icon(
      onPressed: _openGoogleMaps,
      icon: const Icon(Icons.map, color: Colors.red),
      label: const Text("Open in Google Maps"),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 55),
        side: BorderSide(color: color),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  Widget _buildApplyButton() {
    return Positioned(
      bottom: 20,
      left: 20,
      right: 20,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0D47A1),
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => ApplicationFormScreen(schoolName: widget.school['name'] ?? ""))
        ),
        child: const Text("Apply Now", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}