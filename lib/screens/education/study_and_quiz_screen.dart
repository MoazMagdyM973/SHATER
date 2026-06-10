import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'english_quiz_screen.dart'; // تأكد من اسم الملف
import 'package:easy_localization/easy_localization.dart';

class StudyAndQuizScreen extends StatelessWidget {
  final Map<String, dynamic> materialData;

  const StudyAndQuizScreen({super.key, required this.materialData});

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF0D47A1);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : primaryColor;

    // تحسين قراءة الاسم والنوع لضمان ظهورها
    final String subject = (materialData['subject'] ?? materialData['Subject'] ?? 'Exam').toString();
    final bool isExam = subject.toLowerCase().contains('exam') || (materialData['isExam'] ?? false);
    
    // التحقق من توفر المصادر
    final String youtubeUrl = materialData['youtubeLink'] ?? materialData['videoUrl'] ?? '';
    final List<dynamic> questions = materialData['questions'] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(subject),
        backgroundColor: primaryColor,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              // أيقونة تتغير بناءً على النوع (امتحان أم درس)
              CircleAvatar(
                radius: 50,
                backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                child: Icon(
                    isExam ? Icons.school_rounded : Icons.menu_book_rounded,
                    size: 50, 
                    color: isExam ? Colors.redAccent : primaryColor
                ),
              ),
              const SizedBox(height: 20),
              Text(
                isExam ? "exam_tasks".tr(args: [subject]) : "learn_and_practice".tr(args: [subject]),
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isExam ? Colors.redAccent : textColor),
              ),
              const SizedBox(height: 30),

              // --- أيقونات المذاكرة (تظهر فقط لو الرابط موجود) ---
              if (youtubeUrl.isNotEmpty) ...[
                _buildActionCard(
                    context,
                    "watch_video".tr(),
                    Icons.play_circle_fill,
                    Colors.red.shade700,
                    () => _launchYoutube(context, youtubeUrl)),
                const SizedBox(height: 15),
              ],
              
              _buildActionCard(context, isExam ? "open_exam_pdf".tr() : "open_pdf".tr(), Icons.picture_as_pdf,
                  Colors.blue.shade700, () => _openPdf(context)),

              // --- قسم الكويزات (يظهر فقط لو فيه أسئلة) ---
              if (questions.isNotEmpty) ...[
                const SizedBox(height: 30),
                const Divider(),
                const SizedBox(height: 10),
                Text("practice_quizzes".tr(),
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textColor)),
                const SizedBox(height: 20),
                _buildQuizCard(context, "level_beginner".tr(), Colors.green, 0),
                const SizedBox(height: 12),
                _buildQuizCard(context, "level_intermediate".tr(), Colors.orange, 10),
                const SizedBox(height: 12),
                _buildQuizCard(context, "level_advanced".tr(), Colors.redAccent, 20),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // تعديل دالة اليوتيوب لاستقبال الرابط
  void _launchYoutube(BuildContext context, String url) async {
    if (url.isNotEmpty) {
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  // دالة فتح الـ PDF
  void _openPdf(BuildContext context) {
    String url = materialData['fileUrl'] ?? '';
    if (url.isNotEmpty) {
      Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => Scaffold(
              appBar: AppBar(title: Text("lesson_pdf".tr())),
              body: SfPdfViewer.network(url),
            ),
          ));
    }
  }

  // تصميم كارت الكويز
  Widget _buildQuizCard(
      BuildContext context, String title, Color color, int start) {
    return _buildActionCard(context, title, Icons.stars_rounded, color, () {
      Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EnglishQuizScreen(
              materialData: materialData,
              startIndex: start,
            ),
          ));
    });
  }

  // التصميم المشترك للأزرار
  Widget _buildActionCard(BuildContext context, String title, IconData icon,
      Color color, VoidCallback onTap) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(width: 20),
            Text(title,
                style: TextStyle(
                    fontSize: 17, fontWeight: FontWeight.bold, color: color)),
            const Spacer(),
            Icon(Icons.arrow_forward_ios_rounded,
                color: color.withOpacity(0.5), size: 18),
          ],
        ),
      ),
    );
  }
}
