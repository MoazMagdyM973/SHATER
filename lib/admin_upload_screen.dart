import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminUploadScreen extends StatefulWidget {
  const AdminUploadScreen({super.key});

  @override
  State<AdminUploadScreen> createState() => _AdminUploadScreenState();
}

class _AdminUploadScreenState extends State<AdminUploadScreen> {
  bool loading = false;

  // القائمة المحدثة بالصور والوصف واللوكيشن - مفيش تغيير في الهيكل
  final List<Map<String, dynamic>> schools = [
    {
      "id": "nc_british",
      "name": "New Cairo British International School",
      "area": "New Cairo",
      "type": "International Schools",
      "imageUrl": "https://images.unsplash.com/photo-1523050854058-8df90110c9f1?q=80&w=1000",
      "description": "A top-tier international school in New Cairo providing world-class British education."
    },
    {
      "id": "cis_egypt",
      "name": "Canadian International School of Egypt",
      "area": "New Cairo",
      "type": "International Schools",
      "imageUrl": "https://images.unsplash.com/photo-1541339907198-e08756defeec?q=80&w=1000",
      "description": "Offering the Canadian curriculum with a focus on innovation and student excellence."
    },
    {
      "id": "bicc",
      "name": "British International College of Cairo",
      "area": "New Cairo",
      "type": "International Schools",
      "imageUrl": "https://images.unsplash.com/photo-1509062522246-3755977927d7?q=80&w=1000",
      "description": "Distinguished British education in the heart of New Cairo with modern facilities."
    },
    {
      "id": "royal_college",
      "name": "The Royal College International School",
      "area": "New Cairo",
      "type": "International Schools",
      "imageUrl": "https://images.unsplash.com/photo-1525921429624-479b6a29d84c?q=80&w=1000",
      "description": "Committed to academic success and providing a supportive learning environment."
    },
    {
      "id": "sacre_coeur",
      "name": "Collège du Sacré-Coeur Heliopolis",
      "area": "Heliopolis",
      "type": "Private Schools",
      "imageUrl": "https://images.unsplash.com/photo-1519452575417-564c1401ecc0?q=80&w=1000",
      "description": "A historic French school in Heliopolis known for its values and high standards."
    },
    {
      "id": "b_karnak",
      "name": "B Karnak School",
      "area": "Heliopolis",
      "type": "National Schools",
      "imageUrl": "https://images.unsplash.com/photo-1580582932707-520aed937b7b?q=80&w=1000",
      "description": "A premier national school in Heliopolis focusing on Egyptian curriculum excellence."
    },
    {
      "id": "new_egyptian_language",
      "name": "New Egyptian Language School",
      "area": "Heliopolis",
      "type": "Private Schools",
      "imageUrl": "https://images.unsplash.com/photo-1497633762265-9d179a990aa6?q=80&w=1000",
      "description": "Modern language school providing quality education in Heliopolis."
    },
    {
      "id": "sheraton_language",
      "name": "Sheraton Heliopolis Language Schools",
      "area": "Sheraton",
      "type": "Private Schools",
      "imageUrl": "https://images.unsplash.com/photo-1564981797816-1043664bf78d?q=80&w=1000",
      "description": "Excellence in language teaching located in the Sheraton district."
    },
    {
      "id": "cairo_american_college",
      "name": "Cairo American College",
      "area": "Maadi",
      "type": "International Schools",
      "imageUrl": "https://images.unsplash.com/photo-1523580494863-6f3031224c94?q=80&w=1000",
      "description": "The leading American curriculum school in Egypt, located in Maadi."
    },
    {
      "id": "maadi_british",
      "name": "Maadi British International School",
      "area": "Maadi",
      "type": "International Schools",
      "imageUrl": "https://images.unsplash.com/photo-1546410531-bb4caa6b424d?q=80&w=1000",
      "description": "A vibrant British primary and nursery school serving the Maadi community."
    },
    {
      "id": "maadi_narmer",
      "name": "Maadi Narmer School",
      "area": "Maadi",
      "type": "Private Schools",
      "imageUrl": "https://images.unsplash.com/photo-1511632765486-a01980e01a18?q=80&w=1000",
      "description": "Trusted private education for generations in the heart of Maadi."
    },
    {
      "id": "orouba_maadi",
      "name": "Orouba Language Schools (Maadi)",
      "area": "Maadi",
      "type": "Private Schools",
      "imageUrl": "https://images.unsplash.com/photo-1592285734435-0679159b9f33?q=80&w=1000",
      "description": "Building a bright future for students with strong language programs."
    },
    {
      "id": "st_fatima",
      "name": "St. Fatima Language School",
      "area": "Nasr City",
      "type": "Private Schools",
      "imageUrl": "https://images.unsplash.com/photo-1567057403166-5e04e135832a?q=80&w=1000",
      "description": "Renowned school in Nasr City focusing on language and discipline."
    },
    {
      "id": "nasr_city_private_schools",
      "name": "Nasr City Private Schools",
      "area": "Nasr City",
      "type": "Private Schools",
      "imageUrl": "https://images.unsplash.com/photo-1613896527026-f19999084f6c?q=80&w=1000",
      "description": "Comprehensive private education services in Nasr City."
    },
    {
      "id": "manarat_cairo",
      "name": "Manarat Cairo School",
      "area": "Nasr City",
      "type": "Private Schools",
      "imageUrl": "https://images.unsplash.com/photo-1503676260728-1c00da094a0b?q=80&w=1000",
      "description": "A pillar of education in Nasr City with a strong academic track record."
    },
    {
      "id": "roots_school",
      "name": "Roots School",
      "area": "Nasr City",
      "type": "Private Schools",
      "imageUrl": "https://images.unsplash.com/photo-1501290741922-b56c07af44e1?q=80&w=1000",
      "description": "Nurturing young minds and building strong academic foundations."
    }
  ];

  // في صفحة الـ Admin Upload
  // استبدل دالة uploadSchools بالدالة دي عشان تضمن إن المسمى موحد
  Future<void> uploadSchools() async {
    final firestore = FirebaseFirestore.instance;
    final collection = firestore.collection("schools");

    // 1. مسح أي داتا قديمة موجودة عشان ننضف الداتابيز
    final snapshots = await collection.get();
    for (var doc in snapshots.docs) {
      await doc.reference.delete();
    }

    // 2. رفع الـ 16 مدرسة اللي في القائمة بتاعتك
    for (var school in schools) {
      await collection.doc(school["id"]).set({
        "id": school["id"],
        "name": school["name"],
        "area": school["area"],
        "type": school["type"],
        "image": school["imageUrl"], // بنخزن اللينك في 'image'
        "description": school["description"],
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Upload Schools"),
        backgroundColor: Colors.blueAccent,
      ),
      body: Center(
        child: loading
            ? const CircularProgressIndicator()
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_upload, size: 100, color: Colors.blue),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))
              ),
              onPressed: () async {
                setState(() => loading = true);
                try {
                  await uploadSchools();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("تم رفع المدارس وتصنيفها بنجاح ✅")),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Error: $e")),
                    );
                  }
                } finally {
                  if (mounted) setState(() => loading = false);
                }
              },
              child: const Text(
                "Update & Classify Schools",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}