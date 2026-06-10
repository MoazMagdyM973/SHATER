import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter_tts/flutter_tts.dart';

// استيراد الشاشات الخاصة بك - تأكد أن المسارات صحيحة في مشروعك
import 'screens/education/school_type_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/education/single_school_details.dart';
import 'my_applications_screen.dart';
import 'screens/education/materials_screen.dart';
import 'screens/profile/user_profile_screen.dart';
import 'settings_screen.dart';
import 'interview_screen.dart'; // تم إضافة استيراد صفحة المواعيد

// تأكد من إنشاء هذا الملف ووضعه في نفس المجلد أو استيراده صح
import 'screens/education/schools_list_screen.dart';
import 'grade_selection_screen.dart';
import 'providers/kid_provider.dart';
import 'screens/profile/add_child_screen.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  final bool isParent;
  final String? kidName;

  const HomeScreen({super.key, this.isParent = false, this.kidName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _pages = [
      HomeMainContent(isParent: widget.isParent, kidName: widget.kidName),
      const UserProfileScreen(),
      const SettingsScreen(),
    ];
    _setupFCM();
    _initializeNotifications();
    _listenToApplicationStatus();
    _listenToInterviewStatus();
  }

  void _initializeNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);
    
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // طلب صلاحيات الإشعارات لأندرويد 13 فما فوق
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidImplementation?.requestNotificationsPermission();
  }

  void _listenToApplicationStatus() {
    String? userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    FirebaseFirestore.instance
        .collection('applications')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        // نراقب التغييرات (عندما يقوم الأدمن بتغيير الحالة)
        if (change.type == DocumentChangeType.modified) {
          var data = change.doc.data() as Map<String, dynamic>;
          String status = (data['status'] ?? '').toString().toUpperCase();
          String childNameInNotif = data['childName'] ?? '';
          String studentIdInNotif = data['studentId'] ?? '';

          // جلب الطفل المختار حالياً
          final kidProvider = Provider.of<KidProvider>(context, listen: false);
          final activeKid = kidProvider.selectedKid;

          // لا نظهر التنبيه إلا إذا كان يخص الطفل النشط حالياً
          if (activeKid != null && 
              (activeKid.fullName == childNameInNotif || activeKid.studentId == studentIdInNotif)) {
            
            if (status == 'APPROVED' || status == 'ACCEPTED') {
              _showNotification(
                "notif_congrats".tr(),
                "notif_accepted".tr(args: [childNameInNotif]),
              );
            } else if (status == 'REJECTED') {
              _showNotification(
                "notif_update".tr(),
                "notif_rejected".tr(args: [childNameInNotif]),
              );
            } else if (status == 'MISSING_DOCS') {
              String note = data['missingPapersNote'] ?? '';
              _showNotification(
                "status_missing".tr(),
                "notif_missing_papers".tr(args: [childNameInNotif, note]),
              );
            }
          }
        }
      }
    });
  }
  
  void _listenToInterviewStatus() {
    String? userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    FirebaseFirestore.instance
        .collection('interviewSchedules')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        // نراقب فقط المواعيد الجديدة التي يتم إضافتها
        if (change.type == DocumentChangeType.added) {
          var data = change.doc.data() as Map<String, dynamic>;
          
          String studentNameInNotif = data['studentName'] ?? '';
          String studentIdInNotif = data['studentId'] ?? '';
          String date = data['date'] ?? '';
          String time = data['time'] ?? '';

          // جلب الطفل المختار حالياً من الـ Provider
          final kidProvider = Provider.of<KidProvider>(context, listen: false);
          final activeKid = kidProvider.selectedKid;

          // لا نظهر التنبيه إلا إذا كان يخص الطفل النشط حالياً
          if (activeKid != null && 
              (activeKid.fullName == studentNameInNotif || activeKid.studentId == studentIdInNotif)) {
            _showNotification(
              "notif_interview_title".tr(),
              "notif_interview_body".tr(args: [studentNameInNotif, date, time]),
            );
          }
        }
      }
    });
  }

  Future<void> _showNotification(String title, String body) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'shater_notifications',
      'Shater Notifications',
      channelDescription: 'Notifications for student status and interviews',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
    
    // استخدام ID فريد لكل إشعار لمنع التداخل
    int notificationId = DateTime.now().millisecondsSinceEpoch.remainder(100000);
    
    await flutterLocalNotificationsPlugin.show(
      notificationId,
      title,
      body,
      platformChannelSpecifics,
    );
  }

  Future<void> _setupFCM() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    
    // 1. طلب الصلاحيات
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // 2. جلب التوكن وحفظه في حساب المستخدم
      String? token = await messaging.getToken();
      String? userId = FirebaseAuth.instance.currentUser?.uid;
      
      if (token != null && userId != null) {
        await FirebaseFirestore.instance.collection('users').doc(userId).update({
          'fcmToken': token,
        }).catchError((e) {
          // If the document doesn't exist or other error
          print("Error saving FCM token: $e");
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color activeColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Theme.of(context).primaryColor;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        selectedItemColor: activeColor,
        unselectedItemColor: Colors.grey,
        backgroundColor: Theme.of(context).cardColor,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.home_rounded), label: 'home'.tr()),
          BottomNavigationBarItem(
              icon: const Icon(Icons.person_rounded), label: 'profile'.tr()),
          BottomNavigationBarItem(
              icon: const Icon(Icons.settings_rounded), label: 'settings'.tr()),
        ],
      ),
    );
  }
}

class HomeMainContent extends StatefulWidget {
  final bool isParent;
  final String? kidName;

  const HomeMainContent({super.key, required this.isParent, this.kidName});

  @override
  State<HomeMainContent> createState() => _HomeMainContentState();
}

class _HomeMainContentState extends State<HomeMainContent> {
  final FlutterTts flutterTts = FlutterTts();
  String? _lastGreetedKidId;

  @override
  void initState() {
    super.initState();
    // سيتم الترحيب بعد قليل من فتح الصفحة لضمان استقرار الواجهة
    Future.delayed(const Duration(seconds: 1), _speakWelcome);
  }

  Future<void> _speakWelcome() async {
    if (!mounted) return;

    final kidProvider = Provider.of<KidProvider>(context, listen: false);
    final activeKid = kidProvider.selectedKid;

    if (activeKid != null && activeKid.id != _lastGreetedKidId) {
      String language = context.locale.languageCode;
      String message = "";

      if (language == 'ar') {
        await flutterTts.setLanguage("ar-SA");
        message = "أهلاً يا ${activeKid.fullName}، هل أنت مستعد للتعلم اليوم؟";
      } else {
        await flutterTts.setLanguage("en-US");
        message = "Welcome ${activeKid.fullName}, ready to learn today?";
      }

      await flutterTts.speak(message);
      _lastGreetedKidId = activeKid.id; // حفظ المعرف لكي لا يكرر الترحيب لنفس الطفل
    }
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // مراقبة التغيير في الطفل المختار لإعادة الترحيب
    final activeKidId = Provider.of<KidProvider>(context).selectedKid?.id;
    if (activeKidId != null && activeKidId != _lastGreetedKidId) {
      // ننتظر انتهاء بناء الواجهة ثم ننطق الترحيب
      WidgetsBinding.instance.addPostFrameCallback((_) => _speakWelcome());
    }

    final String userName =
        FirebaseAuth.instance.currentUser?.displayName ?? "user".tr();
    final Color primaryTextColor =
        Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/logo.png', height: 35),
            const SizedBox(width: 10),
            const Text("Shater",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
          ],
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Consumer<KidProvider>(
            builder: (context, provider, child) {
              return PopupMenuButton<String>(
                icon: Icon(Icons.switch_account_rounded, color: primaryTextColor),
                onSelected: (value) {
                  if (value == 'add') {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const AddChildScreen()));
                  } else {
                    final kid = provider.kids.firstWhere((k) => k.id == value);
                    provider.selectKid(kid);
                  }
                },
                itemBuilder: (context) => [
                  ...provider.kids.map((kid) => PopupMenuItem(
                    value: kid.id,
                    child: Row(
                      children: [
                        Icon(Icons.child_care, color: provider.selectedKid?.id == kid.id ? primaryTextColor : Colors.grey),
                        const SizedBox(width: 10),
                        Text(kid.fullName, style: TextStyle(fontWeight: provider.selectedKid?.id == kid.id ? FontWeight.bold : FontWeight.normal)),
                      ],
                    ),
                  )),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'add',
                    child: Row(
                      children: [
                        const Icon(Icons.add_circle_outline, color: Colors.green),
                        const SizedBox(width: 10),
                        Text('add_child'.tr()),
                      ],
                    ),
                  ),
                ],
              );
            },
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
              // تحسين ظهور النص العربي
              Consumer<KidProvider>(
                builder: (context, provider, child) {
                  final activeName = provider.selectedKid?.fullName ?? userName;
                  return Directionality(
                    textDirection: context.locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                    child: Text(
                        widget.isParent
                            ? 'parent_dashboard'.tr()
                            : 'hello'.tr(args: [activeName]),
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: primaryTextColor)),
                  );
                },
              ),
              const SizedBox(height: 25),
              if (widget.isParent)
                _buildParentDashboard(context, primaryTextColor)
              else
                _buildKidsGrid(context),
              
              const SizedBox(height: 30),
              _buildApplicationTracking(context, primaryTextColor),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParentDashboard(BuildContext context, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withAlpha(51))),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.analytics, color: Colors.orange, size: 30),
            title: Text('kids_progress'.tr(),
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('track_kids'.tr()),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.add_circle_outline, color: Colors.green),
            title: Text('add_child'.tr()),
            onTap: () => Navigator.pushNamed(context, '/add_child'),
          ),
        ],
      ),
    );
  }

  Widget _buildKidsGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      childAspectRatio: 1.3,
      children: [
        _buildServiceCard(
            context,
            Icons.school,
            'schools'.tr(),
            Colors.orange,
                () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const SchoolTypeScreen()))),

        _buildServiceCard(
            context,
            Icons.menu_book,
            'interview_prep'.tr(),
            Colors.purple,
                () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const PhaseSelectionScreen()))),

        _buildServiceCard(
            context,
            Icons.psychology,
            'interview'.tr(),
            Colors.redAccent,
                () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const InterviewScreen()))),
      ],
    );
  }

  Widget _buildApplicationTracking(BuildContext context, Color primaryTextColor) {
    final String? userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('application_tracking'.tr(),
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: primaryTextColor)),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MyApplicationsScreen()),
              ),
              child: Text('view_all'.tr(), style: const TextStyle(color: Colors.orange)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('applications')
              .where('userId', isEqualTo: userId)
              // .orderBy('createdAt', descending: true) // تم التعليق لتجنب مشكلة الـ Missing Index
              .limit(2)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(fontSize: 10, color: Colors.red)));
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 50, child: Center(child: CircularProgressIndicator()));
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: primaryTextColor.withAlpha(12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Center(
                child: Column(
                  children: [
                    Text('no_applications'.tr(), style: TextStyle(color: primaryTextColor.withAlpha(127))),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SchoolTypeScreen())),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryTextColor.withAlpha(25),
                        foregroundColor: primaryTextColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('find_schools'.tr()),
                    ),
                  ],
                ),
                ),
              );
            }

            return Column(
              children: snapshot.data!.docs.map((doc) {
                var data = doc.data() as Map<String, dynamic>;
                String status = (data['status'] ?? "PENDING").toString().toUpperCase();
                Color statusColor = status == "APPROVED" || status == "ACCEPTED" ? Colors.green : (status == "REJECTED" ? Colors.red : Colors.orange);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 5, offset: const Offset(0, 2))
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: statusColor.withAlpha(25),
                        child: Icon(Icons.assignment, color: statusColor, size: 20),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(data['childName'] ?? 'Student', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text(data['schoolName'] ?? 'School', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                            const SizedBox(height: 12),
                            _buildStatusTimeline(context, status),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatusTimeline(BuildContext context, String status) {
    int step = 0;
    if (status == "PENDING") step = 1;
    if (status == "WAITING") step = 2;
    if (status == "APPROVED" || status == "ACCEPTED") step = 3;
    if (status == "REJECTED") step = -1;

    final Color activeColor = Theme.of(context).primaryColor;
    
    return Row(
      children: [
        _buildStep(context, "status_pending".tr(), step >= 1, isFirst: true, isRejected: step == -1),
        _buildStep(context, "status_waiting".tr(), step >= 2, isRejected: step == -1 && status == "REJECTED"),
        _buildStep(context, "status_approved".tr(), step >= 3, isLast: true),
      ],
    );
  }

  Widget _buildStep(BuildContext context, String label, bool isActive, {bool isFirst = false, bool isLast = false, bool isRejected = false}) {
    Color color = isActive ? Theme.of(context).primaryColor : Colors.grey.withOpacity(0.3);
    if (isRejected && isActive) color = Colors.red;

    return Expanded(
      child: Column(
        children: [
          Row(
            children: [
              if (!isFirst) Expanded(child: Container(height: 2, color: color)),
              Icon(isRejected ? Icons.cancel : Icons.check_circle, size: 16, color: color),
              if (!isLast) Expanded(child: Container(height: 2, color: isActive ? color : Colors.grey.withOpacity(0.3))),
            ],
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 9, color: color, fontWeight: isActive ? FontWeight.bold : FontWeight.normal), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  String _translateStatus(String status) {
    switch (status.toUpperCase()) {
      case "ACCEPTED":
      case "APPROVED":
        return "status_approved".tr();
      case "REJECTED":
        return "status_rejected".tr();
      case "PENDING":
        return "status_pending".tr();
      case "MISSING_DOCS":
        return "status_missing".tr();
      default:
        return status;
    }
  }

   Widget _buildServiceCard(BuildContext context, IconData icon, String title,
      Color color, VoidCallback onTap) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isDark ? Colors.white10 : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}