import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class ApplicationFormScreen extends StatefulWidget {
  final String schoolName;

  const ApplicationFormScreen({super.key, required this.schoolName});

  @override
  State<ApplicationFormScreen> createState() => _ApplicationFormScreenState();
}

class _ApplicationFormScreenState extends State<ApplicationFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _childNameController = TextEditingController();
  final TextEditingController _childIdController = TextEditingController();
  final TextEditingController _childAgeController = TextEditingController();
  final TextEditingController _fatherNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _gradeController = TextEditingController();

  bool _isLoading = false;
  bool _isFileUploaded = false;
  String? _pdfUrl;

  Future<void> _pickAndUploadFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result == null) return;

      setState(() => _isLoading = true);
      
      final filePath = result.files.single.path;
      if (filePath == null) {
        throw Exception("Could not retrieve file path. Please select the file from local storage.");
      }

      File file = File(filePath);
      if (!await file.exists()) {
        throw Exception("The selected file does not exist on this device: $filePath");
      }

      // رفع الملف الفعلي إلى Firebase Storage
      final String fileName = "${DateTime.now().millisecondsSinceEpoch}_${result.files.single.name}";
      final Reference storageRef = FirebaseStorage.instance
          .ref()
          .child('birth_certificates')
          .child(fileName);

      final UploadTask uploadTask = storageRef.putFile(file);
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      setState(() {
        _pdfUrl = downloadUrl;
        _isFileUploaded = true;
        _isLoading = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("File Uploaded Successfully ✅")),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint("General Upload Error: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Upload Error: $e"),
          duration: const Duration(seconds: 6),
        ),
      );
    }
  }

  // 📌 إرسال الطلب (بعد تعديل منع التكرار)
  Future<void> _submitToSchool() async {
    if (!_formKey.currentState!.validate() || !_isFileUploaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete all fields and upload the file ⚠️")),
      );
      return;
    }

    setState(() => _isLoading = true);
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final uid = user.uid;

      // ⭐ التعديل هنا: نمنع التكرار فقط لو نفس الطفل (بواسطة National ID) اتقدم لنفس المدرسة
      final String childNationalId = _childIdController.text.trim();
      final existing = await FirebaseFirestore.instance
          .collection('applications')
          .where('userId', isEqualTo: uid)
          .where('schoolName', isEqualTo: widget.schoolName)
          .where('childID', isEqualTo: childNationalId) 
          .get();

      if (existing.docs.isNotEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("This child is already applied to this school ❌")),
        );
        setState(() => _isLoading = false);
        return;
      }

      // جلب الـ studentId لو موجود قبل كدة لنفس الطفل في أي تقديم آخر
      String finalStudentId = "";
      final anyExistingApp = await FirebaseFirestore.instance
          .collection('applications')
          .where('childID', isEqualTo: childNationalId)
          .limit(1)
          .get();

      if (anyExistingApp.docs.isNotEmpty) {
        finalStudentId = anyExistingApp.docs.first['studentId'] ?? "";
      }

      // لو مش موجود، نولد رقم جديد باستخدام الـ Transaction
      if (finalStudentId == "") {
        final DocumentReference counterRef = FirebaseFirestore.instance.collection('counters').doc('students');
        finalStudentId = await FirebaseFirestore.instance.runTransaction((transaction) async {
          DocumentSnapshot counterSnap = await transaction.get(counterRef);
          int newCount = 1;
          if (counterSnap.exists) {
            newCount = (counterSnap.data() as Map<String, dynamic>)['count'] + 1;
          }
          transaction.set(counterRef, {'count': newCount});
          return "S${newCount.toString().padLeft(3, '0')}";
        });
      }

      // إضافة الطلب لفايربيز
      await FirebaseFirestore.instance.collection('applications').add({
        'userId': uid,
        'studentId': finalStudentId, // حفظ الرقم المنظم
        'schoolName': widget.schoolName,
        'childName': _childNameController.text.trim(),
        'childID': childNationalId,
        'childAge': _childAgeController.text.trim(),
        'grade': _gradeController.text.trim(),
        'fatherName': _fatherNameController.text.trim(),
        'contactPhone': _phoneController.text.trim(),
        'pdfFileUrl': _pdfUrl,
        'status': 'PENDING',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      _showSuccessDialog();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Icon(Icons.check_circle, color: Colors.green, size: 60),
        content: const Text("Application Submitted Successfully!"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Apply to: ${widget.schoolName}"),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: _isFileUploaded ? Colors.green : Colors.blue,
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      _isFileUploaded ? Icons.check_circle : Icons.upload_file,
                      size: 50,
                      color: _isFileUploaded ? Colors.green : Colors.blue,
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: _pickAndUploadFile,
                      child: Text(
                        _isFileUploaded ? "Birth Certificate Uploaded" : "Upload Birth Certificate (PDF)",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              _buildField(_childNameController, "Child Name", Icons.person),
              _buildField(_childIdController, "Child National ID", Icons.badge),
              _buildField(_childAgeController, "Child Age", Icons.cake),
              _buildField(_gradeController, "Grade Level", Icons.school),
              _buildField(_fatherNameController, "Father's Name", Icons.family_restroom),
              _buildField(_phoneController, "Contact Phone", Icons.phone),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isFileUploaded ? _submitToSchool : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D47A1),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text("Submit Application", style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController c, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: c,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        ),
        validator: (v) => v!.isEmpty ? "This field is required" : null,
      ),
    );
  }
}