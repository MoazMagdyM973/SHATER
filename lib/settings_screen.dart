import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'screens/admin/admin_quiz_results_screen.dart';
import 'main.dart'; // تأكد أن هذا الملف يحتوي على ThemeProvider
import 'screens/auth/login_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/education/quiz_history_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final themeProvider = Provider.of<ThemeProvider>(context);

    // معرفة الحالة الحالية (لغة ونظام ألوان)
    final bool isDark = themeProvider.isDarkMode;

    final Color primaryColor = Theme.of(context).primaryColor;
    final Color textColor = isDark ? Colors.white : primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: Text(
            'settings_title'.tr(),
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold)
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // كارت البريد الإلكتروني
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: ListTile(
              leading: Icon(Icons.email_outlined, color: primaryColor),
              title: Text('email_address'.tr()),
              subtitle: Text(user?.email ?? "moazmagdy973@gmail.com"),
            ),
          ),
          const SizedBox(height: 15),

          // زرار تبديل الـ Dark Mode
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: SwitchListTile(
              secondary: Icon(
                  isDark ? Icons.dark_mode : Icons.light_mode,
                  color: isDark ? Colors.orangeAccent : primaryColor
              ),
              title: Text(
                  'dark_mode'.tr(),
                  style: const TextStyle(fontWeight: FontWeight.w500)
              ),
              value: isDark,
              activeColor: primaryColor,
              onChanged: (bool value) {
                themeProvider.toggleTheme(value);
              },
            ),
          ),

          const SizedBox(height: 10),

          // خيارات الإعدادات مع الترجمة
          _buildOption(
              context,
              Icons.person_outline,
              'edit_profile'.tr(),
                  () => Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen()))
          ),

          _buildOption(
              context,
              Icons.lock_outline,
              'change_password'.tr(),
                  () => _showResetPasswordDialog(context, user?.email)
          ),

          _buildOption(
              context,
              Icons.notifications_none,
              'notifications'.tr(),
                  () => _showSimpleDialog(context, 'notifications'.tr(), 'enable_notifications'.tr())
          ),

          _buildOption(
              context,
              Icons.language,
              'language'.tr(),
                  () => _showLanguageDialog(context)
          ),

          _buildOption(
              context,
              Icons.history_edu,
              'quiz_history'.tr(),
                  () => Navigator.push(context, MaterialPageRoute(builder: (context) => const QuizHistoryScreen()))
          ),

          _buildOption(
              context,
              Icons.shield_outlined,
              'privacy_policy'.tr(),
                  () => _showSimpleDialog(context, 'privacy_policy'.tr(), 'privacy_desc'.tr())
          ),

          const Divider(height: 40),

          // زرار تسجيل الخروج
          ListTile(
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
            },
            leading: const Icon(Icons.logout, color: Colors.red),
            title: Text(
                'logout'.tr(),
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: isDark ? Colors.white70 : Theme.of(context).primaryColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      ),
    );
  }

  // ديالوج تغيير اللغة المعدل
  void _showLanguageDialog(BuildContext context) {
    final bool isArabic = context.locale.languageCode == 'ar';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('select_language'.tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.check_circle, color: !isArabic ? Colors.green : Colors.transparent),
              title: Text('english_lang'.tr()),
              onTap: () {
                context.setLocale(const Locale('en'));
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.check_circle, color: isArabic ? Colors.green : Colors.transparent),
              title: Text('arabic_lang'.tr()),
              onTap: () {
                context.setLocale(const Locale('ar'));
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showResetPasswordDialog(BuildContext context, String? email) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('change_password'.tr()),
        content: Text('password_reset_sent'.tr(args: [email ?? 'your email'])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('cancel'.tr())),
          TextButton(
            onPressed: () async {
              if (email != null) {
                await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('link_sent'.tr())));
                }
              }
            },
            child: Text('send_link'.tr()),
          ),
        ],
      ),
    );
  }

  void _showSimpleDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('ok'.tr()))],
      ),
    );
  }
}