import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/guide_model.dart';
import 'package:guide_finder_application/Modeldata/provinces.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/register/login.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterGuidePage extends StatefulWidget {
  final GuideRegistrationModel registrationData;

  const RegisterGuidePage({super.key, required this.registrationData});

  @override
  State<RegisterGuidePage> createState() => _RegisterGuidePageState();
}

class _RegisterGuidePageState extends State<RegisterGuidePage> {
  String? selectedProvince;
  final TextEditingController maxPeopleController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.white,
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF6A1B9A), Color(0xFF1976D2), Color(0xFF00BCD4)],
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
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            const Center(
              child: Text(
                'ข้อมูลรายละเอียดอื่นๆ',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff545454),
                ),
              ),
            ),
            const SizedBox(height: 40),

            const Text(
              'เลือกจังหวัดที่ให้บริการ',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  hint: const Text('เลือกจังหวัด'),
                  value: selectedProvince,
                  items: thaiProvinces
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (val) => setState(() => selectedProvince = val),
                ),
              ),
            ),

            const SizedBox(height: 40),
            const Text(
              'อัตราค่าบริการ',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 20),
            _buildPriceRow('จำนวนลูกค้าสูงสุด (คน)', maxPeopleController),
            const SizedBox(height: 20),
            _buildPriceRow('ราคาต่อคน/ต่อวัน (บาท)', priceController),

            const SizedBox(height: 80),
            Center(
              child: SizedBox(
                width: 160,
                height: 45,
                child: ElevatedButton(
                  onPressed: _handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff8DB9F2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'สมัครสมาชิก',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- UI Helper: สร้างแถวสำหรับกรอกตัวเลข ---
  Widget _buildPriceRow(String label, TextEditingController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
        SizedBox(
          width: 80,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.grey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.blue),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- UI Helper: แจ้งเตือนเมื่อสำเร็จ ---
  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('ลงทะเบียนสำเร็จ'),
        content: const Text(
          'ข้อมูลของคุณถูกส่งเข้าระบบแล้ว\nกรุณารอการตรวจสอบและอนุมัติจากเจ้าหน้าที่',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const Login()),
              );
            },
            child: const Text('ตกลง'),
          ),
        ],
      ),
    );
  }

  /// --- UI Helper: แสดงแถบแจ้งเตือน Error ---
  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.black,
        behavior: SnackBarBehavior.floating, // ทำให้ดูทันสมัยขึ้น
      ),
    );
  }

  // ใช้ void เพราะเรียกจาก onPressed และมี async/await ภายใน
  void _handleRegister() async {
    // 1. Validation: ตรวจสอบความครบถ้วนของข้อมูลก่อนส่ง
    if (selectedProvince == null ||
        maxPeopleController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty) {
      _showErrorSnackBar('กรุณากรอกข้อมูลให้ครบถ้วน');
      return;
    }

    // 2. UI Feedback: แสดง Loading Dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF1976D2)),
      ),
    );

    try {
      // 3. Request Setup: เตรียมส่งข้อมูลแบบ Multipart
      var uri = Uri.parse(ApiEndpoints.registerGuide);
      var request = http.MultipartRequest('POST', uri);

      // --- ข้อมูล Text จาก registrationData และหน้าปัจจุบัน ---
      Map<String, String> fields = {
        // เปลี่ยนชื่อตัวแปรให้ตรงกับใน GuideRegistrationModel
        'guides_name': widget.registrationData.guides_name ?? "",
        'guides_phonenumber': widget.registrationData.guides_phonenumber ?? "",
        'guides_email': widget.registrationData.guides_email ?? "",
        'guides_password': widget.registrationData.guides_password ?? "",
        'guides_facebook': widget.registrationData.guides_facebook ?? "",
        'guides_language': widget.registrationData.guides_language ?? "",
        'guides_province': selectedProvince!,
        'guides_maxcus': maxPeopleController.text.trim(),
        'guides_pricepercusperday': priceController.text.trim(),
      };

      request.fields.addAll(fields);

      // รูปโปรไฟล์
      if (widget.registrationData.file_guides_imageprofile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'guides_imageprofile', // ชื่อ Key ที่ส่งไป Server
            widget.registrationData.file_guides_imageprofile!.path,
          ),
        );
      }

      // บัตรใบอนุญาตมัคคุเทศก์
      if (widget.registrationData.file_guides_imagelicense != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'guides_imagelicense',
            widget.registrationData.file_guides_imagelicense!.path,
          ),
        );
      }

      // ใบอนุญาตประกอบธุรกิจ (ถ้ามี)
      if (widget.registrationData.file_guides_image_business_license != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'guides_image_business_license',
            widget.registrationData.file_guides_image_business_license!.path,
          ),
        );
      }
      // 4. Execution: ส่งข้อมูลไปยัง API
      // กำหนด Timeout เพื่อไม่ให้แอปค้างนานเกินไปหากเซิร์ฟเวอร์ไม่ตอบสนอง
      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
      );
      var response = await http.Response.fromStream(streamedResponse);

      // ปิด Loading Dialog
      if (!mounted) return;
      Navigator.pop(context);

      // 5. Result Handling: ตรวจสอบสถานะการตอบกลับ
      if (response.statusCode == 201 || response.statusCode == 200) {
        // บันทึกลง DB สำเร็จ
        _showSuccessDialog();
      } else {
        // เกิด Error จากฝั่ง Backend (เช่น Email ซ้ำ)
        try {
          final errorData = json.decode(response.body);
          _showErrorSnackBar(errorData['message'] ?? 'เกิดข้อผิดพลาดจากระบบ');
        } catch (e) {
          _showErrorSnackBar('เกิดข้อผิดพลาด: ${response.statusCode}');
        }
      }
    } catch (e) {
      // ปิด Loading ถ้าเกิด Exception
      if (mounted) Navigator.pop(context);

      // พิมพ์ Error ลง Console เพื่อการตรวจสอบ (Debug)
      print("Registration Error: $e");

      _showErrorSnackBar('ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้ กรุณาลองใหม่');
    }
  }
}
