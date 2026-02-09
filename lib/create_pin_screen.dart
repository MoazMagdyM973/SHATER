import 'choose_profile_screen.dart';
import 'package:flutter/material.dart';

class CreatePinScreen extends StatefulWidget {
  const CreatePinScreen({super.key});
  @override
  State<CreatePinScreen> createState() => _CreatePinScreenState();
}

class _CreatePinScreenState extends State<CreatePinScreen> {
  String _pin = "";
  // الألوان الموحدة للأبلكيشن
  final Color mainBlue = const Color(0xFF0D47A1);
  final Color bgBlue = const Color(0xFFD1E4FF);

  void _onKeyTap(String val) {
    if (_pin.length < 4) setState(() => _pin += val);

    if (_pin.length == 4) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const ChooseProfileScreen())
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBlue, // الخلفية السماوي
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 30),
                    Image.asset('assets/logo6.png', height: 130, // مقاس مناسب عشان المساحة
                        errorBuilder: (c, e, s) => Icon(Icons.lock, size: 80, color: mainBlue)),

                    const SizedBox(height: 15),
                    Text("Create New PIN",
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: mainBlue)),

                    const SizedBox(height: 10),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 35),
                      child: Text(
                        "Protect your settings with a secret number.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: mainBlue.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    Row(mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(4, (i) => _pinBox(i))),
                  ],
                ),
              ),
            ),

            // اللوحة الزرقاء الجديدة عشان تليق على باقي الأبلكيشن
            _keypad(),
          ],
        ),
      ),
    );
  }

  Widget _pinBox(int i) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 8),
    width: 50, height: 50,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: _pin.length > i ? mainBlue : Colors.white, width: 2),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
    ),
    child: Center(
        child: _pin.length > i
            ? Icon(Icons.circle, size: 14, color: mainBlue)
            : null
    ),
  );

  Widget _keypad() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 25),
    decoration: BoxDecoration(
        color: mainBlue, // غيرنا اللون للأزرق الغامق
        borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 15)]
    ),
    child: GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      childAspectRatio: 1.8, // نسبة ملمومة عشان تمنع اللون الأصفر
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      children: [
        ...["1","2","3","4","5","6","7","8","9"].map((n) => _numBtn(n)),
        const SizedBox(),
        _numBtn("0"),
        IconButton(
          onPressed: () => setState(() => _pin = _pin.isNotEmpty ? _pin.substring(0, _pin.length - 1) : ""),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: const Icon(Icons.backspace_rounded, color: Color(0xFFFFCDD2), size: 24),
          ),
        ),
      ],
    ),
  );

  Widget _numBtn(String n) => TextButton(
    onPressed: () => _onKeyTap(n),
    style: TextButton.styleFrom(
      shape: const CircleBorder(),
      backgroundColor: Colors.white.withValues(alpha: 0.05),
    ),
    child: Text(n, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
  );
}