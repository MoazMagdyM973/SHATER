import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:easy_localization/easy_localization.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final user = FirebaseAuth.instance.currentUser;
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();
  bool _isLoading = false;
  File? _image;
  String? _existingImageUrl;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    var ds = await FirebaseFirestore.instance
        .collection('users')
        .doc(user?.uid)
        .get();
    if (ds.exists) {
      setState(() {
        firstNameController.text = ds['first_name'] ?? '';
        lastNameController.text = ds['last_name'] ?? '';
        phoneController.text = ds['phone'] ?? '';
        _existingImageUrl = ds['photo_url'];
      });
    }
  }

  Future<void> _pickImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _image = File(pickedFile.path));
    }
  }

  void _updateProfile() async {
    setState(() => _isLoading = true);
    try {
      String? imageUrl = _existingImageUrl;

      if (_image != null) {
        // محاكاة رفع الصورة لتجنب قيود Firebase Storage
        await Future.delayed(const Duration(seconds: 1));
        imageUrl = "https://picsum.photos/200";
      }

      await FirebaseFirestore.instance.collection('users').doc(user?.uid).set({
        'first_name': firstNameController.text.trim(),
        'last_name': lastNameController.text.trim(),
        'phone': phoneController.text.trim(),
        'photo_url': imageUrl,
      }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('profile_updated'.tr())));
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: Text('edit_profile'.tr()), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 60,
                backgroundImage: _image != null
                    ? FileImage(_image!)
                    : (_existingImageUrl != null
                        ? NetworkImage(_existingImageUrl!)
                        : null) as ImageProvider?,
                child: (_image == null && _existingImageUrl == null)
                    ? const Icon(Icons.camera_alt, size: 40)
                    : null,
              ),
            ),
            const SizedBox(height: 30),
            TextField(
                controller: firstNameController,
                decoration: InputDecoration(labelText: 'first_name'.tr())),
            TextField(
                controller: lastNameController,
                decoration: InputDecoration(labelText: 'last_name'.tr())),
            TextField(
                controller: phoneController,
                decoration: InputDecoration(labelText: 'phone_number'.tr())),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _updateProfile,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : Text('save_changes'.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
