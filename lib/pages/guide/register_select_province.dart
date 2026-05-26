import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/guide_model.dart';
import 'package:guide_finder_application/Modeldata/provinces.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/register/login.dart';
import 'package:http/http.dart' as http;

class RegisterGuidePage extends StatefulWidget {
  final GuideRegistrationModel registrationData;

  const RegisterGuidePage({
    super.key,
    required this.registrationData,
  });

  @override
  State<RegisterGuidePage> createState() => _RegisterGuidePageState();
}

class _RegisterGuidePageState extends State<RegisterGuidePage> {
  late GuideRegistrationModel data;
  String? selectedProvince;

  // Controller สำหรับ input
  final TextEditingController maxPeopleController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    data = widget.registrationData;
  }

  @override
  void dispose() {
    maxPeopleController.dispose();
    priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffcfcfc), // ปรับพื้นหลังให้ออกขาวนวลแบบในรูป
     appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false, // ป้องกันไม่ให้ Flutter ใส่ปุ่มย้อนกลับให้อัตโนมัติ

        title: ShaderMask(
          shaderCallback: (bounds) {
            return const LinearGradient(
              colors: [
                Color(0xFF6A1B9A),
                Color(0xFF1976D2),
                Color(0xFF00BCD4),
              ],
            ).createShader(bounds);
          },

          child: const Text(
            'GuideFinderApp',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 35),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 50),
            
            // หัวข้อหน้า "ลงทะเบียน"
            const Center(
              child: Text(
                'ลงทะเบียน',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5A5A5A),
                ),
              ),
            ),
            const SizedBox(height: 50),

            // ---------------- Dropdown จังหวัด ----------------
            const Text(
              'เลือกจังหวัดที่ให้บริการ',
              style: TextStyle(
                color: Color(0xFF9E9E9E),
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 10),
            
            // ตกแต่ง Dropdown Container ให้ลอยและขอบมนตามภาพ
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  hint: const Text(
                    'เลือกจังหวัด',
                    style: TextStyle(color: Color(0xFF7E7E7E)),
                  ),
                  value: selectedProvince,
                  icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF5A5A5A), size: 30),
                  items: thaiProvinces.map((p) {
                    return DropdownMenuItem(
                      value: p,
                      child: Text(p, style: const TextStyle(color: Color(0xFF5A5A5A))),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      selectedProvince = val;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 45),

            // หัวข้ออัตราค่าบริการ
            const Text(
              'อัตราค่าบริการจังหวัดที่ให้บริการ',
              style: TextStyle(
                color: Color(0xFF9E9E9E),
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 25),

            // ---------------- Max People ----------------
            _buildNumberField(
              label: 'รองรับได้กี่คนสูงสุด (คน)',
              controller: maxPeopleController,
            ),
            const SizedBox(height: 20),

            // ---------------- Price ----------------
            _buildNumberField(
              label: 'ราคา/วัน/คน',
              controller: priceController,
            ),
            const SizedBox(height: 80),

            // ---------------- ปุ่มสมัครสมาชิก ----------------
            Center(
              child: SizedBox(
                width: 170,
                height: 48,
                child: ElevatedButton(
                  onPressed: _handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF82B1EF), // สีฟ้าพาสเทลตามรูปดีไซน์
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15), // ความโค้งมนของปุ่ม
                    ),
                  ),
                  child: const Text(
                    'สมัครสมาชิก',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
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

  // ======================================================
  // Input Number Field แบบมนกลมขอบบาง (ตามรูปภาพ)
  // ======================================================
  Widget _buildNumberField({
    required String label,
    required TextEditingController controller,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF7E7E7E),
              fontSize: 15,
            ),
          ),
        ),
        SizedBox(
          width: 100,
          height: 45,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF5A5A5A)),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 10),
              filled: true,
              fillColor: Colors.white,
              // ปรับขอบให้มนเป็นวงรีรูปแคปซูลตามภาพ UI
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: const BorderSide(color: Color(0xFFDCDCDC), width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: const BorderSide(color: Color(0xFF82B1EF), width: 1.5),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ======================================================
  // Logic & API Call ฟังก์ชันเดิมทั้งหมด
  // ======================================================
  Future<void> _handleRegister() async {
    if (selectedProvince == null ||
        maxPeopleController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty) {
      _showErrorSnackBar('กรุณากรอกข้อมูลให้ครบถ้วน');
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final uri = Uri.parse(ApiEndpoints.registerGuide);
      final request = http.MultipartRequest('POST', uri);

      request.fields.addAll({
        'guides_name': data.guides_name ?? "",
        'guides_phonenumber': data.guides_phonenumber ?? "",
        'guides_email': data.guides_email ?? "",
        'guides_password': data.guides_password ?? "",
        'guides_facebook': data.guides_facebook ?? "",
        'guides_language': data.guides_language ?? "",
        'guides_province': selectedProvince!,
        'guides_maxcus': maxPeopleController.text.trim(),
        'guides_pricepercusperday': priceController.text.trim(),
      });

      if (data.file_guides_imageprofile != null) {
        request.files.add(await http.MultipartFile.fromPath('guides_imageprofile', data.file_guides_imageprofile!.path));
      }
      if (data.file_guides_imagelicense != null) {
        request.files.add(await http.MultipartFile.fromPath('guides_imagelicense', data.file_guides_imagelicense!.path));
      }
      if (data.file_guides_image_business_license != null) {
        request.files.add(await http.MultipartFile.fromPath('guides_image_business_license', 
        data.file_guides_image_business_license!.path));
      }

      final response = await http.Response.fromStream(await request.send());
      if (mounted) Navigator.pop(context);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showSuccessDialog();
      } else {
        _showErrorSnackBar('เกิดข้อผิดพลาด: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showErrorSnackBar('ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้');
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('ลงทะเบียนสำเร็จ'),
        content: const Text('ระบบได้รับข้อมูลแล้ว กรุณารอการตรวจสอบ'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Login()));
            },
            child: const Text('ตกลง'),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.black),
    );
  }
}