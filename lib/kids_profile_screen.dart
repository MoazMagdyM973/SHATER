import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'choose_profile_screen.dart';

class KidsProfileScreen extends StatefulWidget {
  const KidsProfileScreen({super.key});

  @override
  State<KidsProfileScreen> createState() => _KidsProfileScreenState();
}

class _KidsProfileScreenState extends State<KidsProfileScreen> {
  String? selectedImage;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();

  final List<String> animalImages = [
    'assets/giraffe.png',
    'assets/lion.png',
    'assets/horse.png',
    'assets/deer.png',
    'assets/elephant.png',
    'assets/turtle.png',
  ];

  // شلنا const من هنا عشان ده اللي كان عامل الأيرور الأحمر
  Color mainBlue = const Color(0xFF0D47A1);
  Color bgBlue = const Color(0xFFD1E4FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBlue,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text("Create Profile", style: TextStyle(color: mainBlue, fontWeight: FontWeight.bold)),
        iconTheme: IconThemeData(color: mainBlue),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 5))
                ],
              ),
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Colors.white,
                child: selectedImage == null
                    ? Icon(Icons.person_add, size: 50, color: mainBlue)
                    : ClipOval(child: Image.asset(selectedImage!, fit: BoxFit.cover)),
              ),
            ),
            const SizedBox(height: 30),

            _buildInputField("Full Name", "Write name here", nameController),
            _buildInputField("Date of Birth", "2012 / 3 / 15", dobController),

            const SizedBox(height: 25),

            Text("Choose Your Avatar", style: TextStyle(color: mainBlue, fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 15),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 15,
                  crossAxisSpacing: 15
              ),
              itemCount: animalImages.length,
              itemBuilder: (context, index) {
                bool isSelected = selectedImage == animalImages[index];
                return GestureDetector(
                  onTap: () => setState(() => selectedImage = animalImages[index]),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: isSelected ? mainBlue : Colors.transparent,
                          width: 4
                      ),
                      boxShadow: isSelected ? [BoxShadow(color: mainBlue.withValues(alpha: 0.3), blurRadius: 10)] : [],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Image.asset(animalImages[index]),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),

            ElevatedButton(
              onPressed: (selectedImage == null || nameController.text.isEmpty)
                  ? null
                  : () async {
                try {
                  final String? uid = FirebaseAuth.instance.currentUser?.uid;
                  if (uid != null) {
                    await FirebaseFirestore.instance.collection('kids').add({
                      'fullName': nameController.text,
                      'imagePath': selectedImage,
                      'dob': dobController.text,
                      'userId': uid,
                      'createdAt': FieldValue.serverTimestamp(),
                    });

                    if (mounted) {
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const ChooseProfileScreen())
                      );
                    }
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
                }
              },
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55),
                  backgroundColor: mainBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 5
              ),
              child: const Text("Continue", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, String hint, TextEditingController controller) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: TextFormField(
      controller: controller,
      style: TextStyle(color: mainBlue, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: mainBlue),
        hintText: hint,
        hintStyle: TextStyle(color: mainBlue.withValues(alpha: 0.4)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: mainBlue, width: 2)),
      ),
    ),
  );
}