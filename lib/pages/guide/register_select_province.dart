import 'dart:io';

import 'package:flutter/material.dart';
import 'package:guide_finder_application/pages/register/login.dart';

class GuideServiceRegister extends StatefulWidget {
  const GuideServiceRegister({super.key});

  @override
  State<GuideServiceRegister> createState() => _GuideServiceRegisterState();
}

class _GuideServiceRegisterState extends State<GuideServiceRegister> {
  String? selectedProvince;
  final TextEditingController maxPeopleController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  final List<String> provinces = [
    'กรุงเทพมหานคร',
    'เชียงใหม่',
    'ภูเก็ต',
    'ชลบุรี',
    'สุโขทัย',
  ];

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    double height = 45,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xff616161),
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: SizedBox(
              height: height,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 16),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const double fieldHeight = 45;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF6A1B9A), Color(0xFF1976D2), Color(0xFF00BCD4)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ).createShader(bounds),
          child: const Text(
            'GuideFinderApp',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 30, 20, 50),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                'ลงทะเบียน',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff616161),
                ),
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'เลือกจังหวัดที่ให้บริการ',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xff616161),
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 5),
            Container(
              height: fieldHeight,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: DropdownButton<String>(
                value: selectedProvince,
                hint: const Text('เลือกจังหวัด'),
                isExpanded: true,
                underline: const SizedBox(),
                icon: const Icon(Icons.keyboard_arrow_down),
                style: const TextStyle(fontSize: 16, color: Colors.black87),
                items: provinces
                    .map(
                      (prov) =>
                          DropdownMenuItem(value: prov, child: Text(prov)),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedProvince = value;
                  });
                },
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'อัตราค่าบริการจังหวัดที่ให้บริการ',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xff616161),
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 15),
            _buildTextField(
              label: 'รองรับได้กี่คนสูงสุด (คน)',
              controller: maxPeopleController,
              height: fieldHeight,
            ),
            _buildTextField(
              label: 'ราคา/วัน/คน',
              controller: priceController,
              height: fieldHeight,
            ),
            const SizedBox(height: 30),
            Center(
              child: SizedBox(
                width: 150,
                height: 45,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Login(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff71B1F2),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    'ถัดไป',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
