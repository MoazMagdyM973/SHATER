import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Kid {
  final String id;
  final String fullName;
  final String dob;
  final String? imagePath;
  final String studentId;

  Kid({
    required this.id,
    required this.fullName,
    required this.dob,
    this.imagePath,
    required this.studentId,
  });

  factory Kid.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Kid(
      id: doc.id,
      fullName: data['fullName'] ?? 'Unknown',
      dob: data['dob'] ?? '',
      imagePath: data['imagePath'],
      studentId: data['studentId'] ?? 'Unknown',
    );
  }
}

class KidProvider with ChangeNotifier {
  List<Kid> _kids = [];
  Kid? _selectedKid;
  bool _isLoading = false;

  List<Kid> get kids => _kids;
  Kid? get selectedKid => _selectedKid;
  bool get isLoading => _isLoading;

  KidProvider() {
    loadKids();
  }

  Future<void> loadKids() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('kids')
          .where('userId', isEqualTo: user.uid)
          .get();

      _kids = snapshot.docs.map((doc) => Kid.fromFirestore(doc)).toList();

      final prefs = await SharedPreferences.getInstance();
      final lastKidId = prefs.getString('selectedKidId');

      if (lastKidId != null && _kids.any((k) => k.id == lastKidId)) {
        _selectedKid = _kids.firstWhere((k) => k.id == lastKidId);
      } else if (_kids.isNotEmpty) {
        _selectedKid = _kids.first;
      }
    } catch (e) {
      print("Error loading kids: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectKid(Kid kid) async {
    _selectedKid = kid;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedKidId', kid.id);
    notifyListeners();
  }

  // دالة لاختيار الطفل عن طريق الاسم (مفيدة للشاشات القديمة)
  Future<void> selectKidByName(String name) async {
    if (_kids.any((k) => k.fullName == name)) {
      _selectedKid = _kids.firstWhere((k) => k.fullName == name);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selectedKidId', _selectedKid!.id);
      notifyListeners();
    }
  }

  Future<void> addKid(String name, String birthDate, {String? imagePath}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final counterRef = FirebaseFirestore.instance.collection('counters').doc('students');
    int newCount = 1;

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      DocumentSnapshot snapshot = await transaction.get(counterRef);
      if (snapshot.exists) {
        newCount = (snapshot.data() as Map<String, dynamic>)['count'] + 1;
        transaction.update(counterRef, {'count': newCount});
      } else {
        transaction.set(counterRef, {'count': 1});
      }
    });

    String studentId = "S${newCount.toString().padLeft(3, '0')}";

    final docRef = await FirebaseFirestore.instance.collection('kids').add({
      'userId': user.uid,
      'fullName': name,
      'dob': birthDate,
      'imagePath': imagePath,
      'studentId': studentId,
      'createdAt': FieldValue.serverTimestamp(),
    });

    final newKid = Kid(
      id: docRef.id,
      fullName: name,
      dob: birthDate,
      imagePath: imagePath,
      studentId: studentId,
    );

    _kids.add(newKid);
    await selectKid(newKid);
    notifyListeners();
  }
}
