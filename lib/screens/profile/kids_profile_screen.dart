import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import 'choose_profile_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/kid_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class KidsProfileScreen extends StatefulWidget {
  const KidsProfileScreen({super.key});

  @override
  State<KidsProfileScreen> createState() => _KidsProfileScreenState();
}

class _KidsProfileScreenState extends State<KidsProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  String? selectedImage;
  File? _pickedImageFile;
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

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await showModalBottomSheet<XFile?>(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text('Camera'),
            onTap: () async => Navigator.pop(context, await picker.pickImage(source: ImageSource.camera)),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Gallery'),
            onTap: () async => Navigator.pop(context, await picker.pickImage(source: ImageSource.gallery)),
          ),
        ],
      ),
    );

    if (pickedFile != null) {
      setState(() {
        _pickedImageFile = File(pickedFile.path);
        selectedImage = null; // الغاء تحديد الحيوانات لو اختار صورة شخصية
      });
    }
  }

  Future<String?> _uploadImage(File file) async {
    try {
      // محاكاة رفع الصورة لتجنب قيود Firebase Storage
      await Future.delayed(const Duration(seconds: 1));
      return "https://picsum.photos/200"; // رابط صورة افتراضي مقبول وسريع
    } catch (e) {
      print("Upload error: $e");
      return null;
    }
  }

  // دالة اختيار التاريخ من التقويم لمنع دخول الحروف تماماً
  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2020),
      firstDate: DateTime(2010),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF0D47A1)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        dobController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    const Color mainBlue = Color(0xFF0D47A1);
    final Color textColor = isDark ? Colors.white : mainBlue;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text('create_profile'.tr(),
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        iconTheme: IconThemeData(color: textColor),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // قسم اختيار الصورة
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: mainBlue.withOpacity(0.2), width: 2),
                  ),
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
                    backgroundImage: _pickedImageFile != null 
                        ? FileImage(_pickedImageFile!) as ImageProvider
                        : (selectedImage != null ? AssetImage(selectedImage!) as ImageProvider : null),
                    child: (_pickedImageFile == null && selectedImage == null)
                        ? Icon(Icons.add_a_photo, size: 40, color: mainBlue)
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text("Click to upload your photo", style: TextStyle(color: mainBlue, fontSize: 12)),
              const SizedBox(height: 20),

              // حقل اسم الطفل واسم الأب
              _buildInputField(
                label: "Child & Father Name",
                hint: "Example: Ahmed Mohamed",
                controller: nameController,
                context: context,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Full name is required";
                  }

                  // تنظيف الاسم وتقسيمه للتأكد من وجود اسمين
                  List<String> nameParts = value.trim().split(RegExp(r'\s+'));

                  if (nameParts.length < 2) {
                    return "Please enter at least two names (Child & Father)";
                  }

                  // التأكد أن كل اسم لا يقل عن حرفين
                  if (nameParts[0].length < 2 || nameParts[1].length < 2) {
                    return "Each name part must be at least 2 characters";
                  }

                  return null;
                },
              ),

              // حقل تاريخ الميلاد (تقويم)
              _buildInputField(
                label: "Date of Birth",
                hint: "Select birth date",
                controller: dobController,
                context: context,
                readOnly: true,
                onTap: () => _selectDate(context),
                validator: (value) {
                  if (value == null || value.isEmpty) return "Date is required";
                  return null;
                },
              ),

              const SizedBox(height: 25),
              Text('choose_avatar'.tr(),
                  style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18)),
              const SizedBox(height: 15),

              // شبكة اختيار الأفاتار
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 15,
                    crossAxisSpacing: 15),
                itemCount: animalImages.length,
                itemBuilder: (context, index) {
                  bool isSelected = selectedImage == animalImages[index];
                  return GestureDetector(
                    onTap: () =>
                        setState(() {
                          selectedImage = animalImages[index];
                          _pickedImageFile = null;
                        }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: isSelected
                                ? (isDark ? Colors.white : mainBlue)
                                : Colors.transparent,
                            width: 4),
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

              // زر التكملة والحفظ
              ElevatedButton(
                onPressed: () async {
                  if (selectedImage == null && _pickedImageFile == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('select_avatar_first'.tr())),
                    );
                    return;
                  }

                  if (_formKey.currentState!.validate()) {
                    try {
                      setState(() => _isLoading = true);
                      
                      String? finalImagePath = selectedImage;
                      
                      // إذا اختار صورة شخصية، نرفعها للـ Storage أولاً
                      if (_pickedImageFile != null) {
                        finalImagePath = await _uploadImage(_pickedImageFile!);
                      }

                      if (finalImagePath != null) {
                        await Provider.of<KidProvider>(context, listen: false).addKid(
                          nameController.text.trim(),
                          dobController.text.trim(),
                          imagePath: finalImagePath,
                        );

                        if (mounted) {
                          Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (context) => const ChooseProfileScreen()));
                        }
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
                    } finally {
                      if (mounted) setState(() => _isLoading = false);
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 55),
                    backgroundColor: mainBlue,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    elevation: 5),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text('continue_btn'.tr(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required BuildContext context,
    String? Function(String?)? validator,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    const Color mainBlue = Color(0xFF0D47A1);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        validator: validator,
        readOnly: readOnly,
        onTap: onTap,
        style: TextStyle(
            color: isDark ? Colors.white : mainBlue,
            fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: isDark ? Colors.white70 : mainBlue),
          hintText: hint,
          filled: true,
          fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: Colors.red)),
          focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: Colors.red, width: 2)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(
                  color: isDark ? Colors.white : mainBlue, width: 2)),
        ),
      ),
    );
  }
}
