import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../providers/kid_provider.dart';

class AddChildScreen extends StatefulWidget {
  const AddChildScreen({super.key});

  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  DateTime? _selectedDate;
  String _selectedAvatar = 'lion'; // الافتراضي
  bool _isSaving = false;

  // قائمة الشخصيات المتاحة
  final List<Map<String, String>> _avatars = [
    {'id': 'giraffe', 'url': 'https://cdn-icons-png.flaticon.com/512/1998/1998627.png'},
    {'id': 'lion', 'url': 'https://cdn-icons-png.flaticon.com/512/1998/1998765.png'},
    {'id': 'horse', 'url': 'https://cdn-icons-png.flaticon.com/512/1998/1998713.png'},
    {'id': 'deer', 'url': 'https://cdn-icons-png.flaticon.com/512/1998/1998610.png'},
    {'id': 'elephant', 'url': 'https://cdn-icons-png.flaticon.com/512/1998/1998662.png'},
    {'id': 'turtle', 'url': 'https://cdn-icons-png.flaticon.com/512/1998/1998781.png'},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      locale: const Locale('en'), // لإجبار الأرقام تكون إنجليزية في التاريخ
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _selectedDate == null) {
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('please_select_birthdate'.tr())),
        );
      }
      return;
    }

    setState(() => _isSaving = true);

    try {
      final kidProvider = Provider.of<KidProvider>(context, listen: false);
      // تنسيق التاريخ ليكون دائماً أرقام إنجليزية للتخزين
      final formattedDate = DateFormat('dd-MM-yyyy', 'en').format(_selectedDate!);
      
      final avatarUrl = _avatars.firstWhere((a) => a['id'] == _selectedAvatar)['url'];

      await kidProvider.addKid(
        _nameController.text.trim(),
        formattedDate,
        imagePath: avatarUrl,
      );

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('error_adding_child'.tr()), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color(0xFF0D47A1);

    return Scaffold(
      backgroundColor: const Color(0xFFD1E4FF),
      appBar: AppBar(
        title: Text('Create Profile', style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),
              // المعاينة الكبيرة للصورة المختارة
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                ),
                child: CircleAvatar(
                  radius: 70,
                  backgroundColor: Colors.white,
                  backgroundImage: NetworkImage(_avatars.firstWhere((a) => a['id'] == _selectedAvatar)['url']!),
                ),
              ),
              const SizedBox(height: 40),

              // حقل الاسم
              _buildInputField(
                label: 'Child & Father Name',
                child: TextFormField(
                  controller: _nameController,
                  style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 18),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 15),
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
              ),

              const SizedBox(height: 20),

              // حقل التاريخ
              _buildInputField(
                label: 'Date of Birth',
                child: InkWell(
                  onTap: () => _selectDate(context),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                    child: Text(
                      _selectedDate == null 
                          ? 'Select Date' 
                          : DateFormat('dd-MM-yyyy', 'en').format(_selectedDate!),
                      style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),
              const Text("Choose Your Avatar", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
              const SizedBox(height: 20),

              // شبكة الشخصيات
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 15,
                  crossAxisSpacing: 15,
                ),
                itemCount: _avatars.length,
                itemBuilder: (context, index) {
                  final avatar = _avatars[index];
                  final isSelected = _selectedAvatar == avatar['id'];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedAvatar = avatar['id']!),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(
                          color: isSelected ? primaryColor : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Image.network(avatar['url']!),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 40),

              // زر الحفظ
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: _isSaving 
                      ? const CircularProgressIndicator(color: Colors.white) 
                      : const Text('Continue', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 10, bottom: 5),
          child: Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF0D47A1), width: 2),
          ),
          child: child,
        ),
      ],
    );
  }
}
