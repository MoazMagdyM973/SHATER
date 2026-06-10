import 'package:flutter/material.dart';

class SchoolCardWidget extends StatelessWidget {
  final Map<String, dynamic> schoolData;
  final VoidCallback onTap;

  const SchoolCardWidget({
    super.key,
    required this.schoolData,
    required this.onTap
  });

  @override
  Widget build(BuildContext context) {
    // تحديد الألوان بناءً على ذوقك الأزرق الموحد
    const Color primaryBlue = Color(0xFF0D47A1);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25), // حواف دائرية لستايل مودرن
          boxShadow: [
            BoxShadow(
              color: primaryBlue.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(color: primaryBlue.withOpacity(0.1), width: 1),
        ),
        child: Row(
          children: [
            // 🏫 أيقونة المدرسة داخل مربع ملون شيك بدل الصورة
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.account_balance_rounded, // أيقونة مبنى تعليمي
                color: primaryBlue,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),

            // 📝 تفاصيل المدرسة
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    schoolData['name'] ?? schoolData['schoolName'] ?? 'اسم المدرسة',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14, color: Colors.redAccent),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          schoolData['address'] ?? "No Location Specified",
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // ويدجت الحالة أو نوع المدرسة
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      schoolData['schoolType'] ?? "Private",
                      style: const TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            // سهم الانتقال
            const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}