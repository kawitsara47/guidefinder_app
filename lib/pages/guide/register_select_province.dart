import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/provinces.dart';
import 'package:guide_finder_application/pages/register/login.dart';

class RegisterGuidePage extends StatefulWidget {
  const RegisterGuidePage({super.key});

  @override
  State<RegisterGuidePage> createState() => _RegisterGuidePageState();
}

class _RegisterGuidePageState extends State<RegisterGuidePage> {
  String? selectedProvince;
  final TextEditingController maxPeopleController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  void _handleRegister() {
    // ตรวจสอบค่าว่างก่อนส่งข้อมูล
    if (selectedProvince == null || maxPeopleController.text.isEmpty || priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณากรอกข้อมูลให้ครบถ้วน')),
      );
      return;
    }

    // Logic การสมัครสมาชิก (เช่น ส่ง API) ทำที่นี่
    print("สมัครสมาชิก: $selectedProvince, Max: ${maxPeopleController.text}, Price: ${priceController.text}");

    // สมัครเสร็จแล้วไปหน้า Login
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const Login()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF6A1B9A), Color(0xFF1976D2), Color(0xFF00BCD4)],
          ).createShader(bounds),
          child: const Text(
            'GuideFinderApp',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            const Center(
              child: Text(
                'ลงทะเบียน',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xff545454)),
              ),
            ),
            const SizedBox(height: 50),
            const Text('เลือกจังหวัดที่ให้บริการ', style: TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 10),
            
            // --- Dropdown เลือกจังหวัดจาก Model/Data ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  hint: const Text('เลือกจังหวัด', style: TextStyle(color: Colors.grey)),
                  value: selectedProvince,
                  icon: const Icon(Icons.keyboard_arrow_down),
                  items: thaiProvinces.map((String value) {
                    return DropdownMenuItem<String>(value: value, child: Text(value));
                  }).toList(),
                  onChanged: (newValue) => setState(() => selectedProvince = newValue),
                ),
              ),
            ),

            const SizedBox(height: 40),
            const Text('อัตราค่าบริการจังหวัดที่ให้บริการ', style: TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 20),
            _buildPriceRow('รองรับได้กี่คนสูงสุด (คน)', maxPeopleController),
            const SizedBox(height: 20),
            _buildPriceRow('ราคา/วัน/คน', priceController),

            const SizedBox(height: 80),
            Center(
              child: SizedBox(
                width: 140,
                height: 40,
                child: ElevatedButton(
                  onPressed: _handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff8DB9F2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text('สมัครสมาชิก', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper สร้าง Row สำหรับกรอกตัวเลข
  Widget _buildPriceRow(String label, TextEditingController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        SizedBox(
          width: 80,
          height: 35,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 10),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.grey, width: 0.5)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.blue, width: 1)),
            ),
          ),
        ),
      ],
    );
  }
}