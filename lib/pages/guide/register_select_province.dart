import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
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

  final TextEditingController maxPeopleController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  bool _isSubmitting = false;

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
      backgroundColor: const Color(0xfffcfcfc),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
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
      // ✅ ใช้ SafeArea ครอบเพื่อป้องกัน UI บดบังกับแถบสถานะหรือรอยบากของหน้าจอ
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              const SizedBox(height: 40),

              // ---------------- ส่วนเลือกจังหวัด ----------------
              const Text(
                'เลือกจังหวัดที่ให้บริการ',
                style: TextStyle(
                  color: Color(0xFF9E9E9E),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              _buildProvinceDropdown(),
              
              const SizedBox(height: 40),
              const Divider(color: Color(0xFFEAEAEA), thickness: 1),
              const SizedBox(height: 30),

              // ---------------- ส่วนอัตราค่าบริการ ----------------
              const Text(
                'อัตราค่าบริการในจังหวัดที่ให้บริการ',
                style: TextStyle(
                  color: Color(0xFF5A5A5A),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // ใช้ Container ห่อหุ้มฟอร์มกรอกตัวเลขเพื่อให้ดูเป็นสัดส่วน
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEFEFEF)),
                ),
                child: Column(
                  children: [
                    _buildNumberField(
                      label: 'รองรับได้สูงสุด (คน)',
                      controller: maxPeopleController,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(color: Color(0xFFF5F5F5)),
                    ),
                    _buildNumberField(
                      label: 'ราคา / วัน / คน (บาท)',
                      controller: priceController,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 60),

              // ---------------- ปุ่มสมัครสมาชิก ----------------
              _buildSubmitButton(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ======================================================
  // ส่วนประกอบ UI ย่อย (Sub-Widgets) เพื่อความระเบียบของโค้ด
  // ======================================================

  // Dropdown สำหรับเลือกจังหวัด
  Widget _buildProvinceDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDCDCDC), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          hint: const Text(
            'คลิกเพื่อเลือกจังหวัด',
            style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 15),
          ),
          value: selectedProvince,
          icon: const Icon(Icons.arrow_drop_down_circle_outlined, color: Color(0xFF82B1EF), size: 24),
          items: thaiProvinces.map((p) {
            return DropdownMenuItem(
              value: p,
              child: Text(p, style: const TextStyle(color: Color(0xFF5A5A5A), fontSize: 15)),
            );
          }).toList(),
          onChanged: _isSubmitting ? null : (val) {
            setState(() {
              selectedProvince = val;
            });
          },
        ),
      ),
    );
  }

  // Input Number Field (ปรับระยะเยื้องด้วย Row และ Padding)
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
          width: 110, // ปรับให้กว้างขึ้นเล็กน้อยเพื่อความสบายตาในการพิมพ์
          height: 45,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            readOnly: _isSubmitting,
            style: const TextStyle(color: Color(0xFF5A5A5A), fontWeight: FontWeight.w500),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 10),
              filled: true,
              fillColor: const Color(0xFFF9F9F9), // เปลี่ยนสีพื้นหลังอินพุตให้อมเทาตัดกับตู้คอนเทนเนอร์ขาว
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF82B1EF), width: 1.5),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ปุ่มส่งข้อมูลสมัครสมาชิก
  Widget _buildSubmitButton() {
    return Center(
      child: SizedBox(
        width: double.infinity, // ปรับขยายเต็มความกว้าง (ลบระยะ Padding ด้านข้างแล้ว) เพื่อความโมเดิร์น
        height: 52,
        child: ElevatedButton(
          onPressed: _isSubmitting ? null : _handleRegister,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF82B1EF),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                )
              : const Text(
                  'สมัครสมาชิก',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
        ),
      ),
    );
  }

  // ======================================================
  // Logic & API Call (คงเดิมตามระบบดักสิทธิ์ของคุณ)
  // ======================================================
  Future<void> _handleRegister() async {
    final maxCusText = maxPeopleController.text.trim();
    final priceText = priceController.text.trim();

    if (selectedProvince == null || maxCusText.isEmpty || priceText.isEmpty) {
      _showErrorSnackBar('กรุณากรอกข้อมูลให้ครบถ้วน');
      return;
    }

    final int? maxCus = int.tryParse(maxCusText);
    final int? price = int.tryParse(priceText);

    if (maxCus == null || maxCus <= 0) {
      _showErrorSnackBar('จำนวนคนสูงสุดต้องมีค่ามากกว่า 0 คนขึ้นไป');
      return;
    }

    if (price == null || price <= 0) {
      _showErrorSnackBar('อัตราค่าบริการต้องมากกว่า 0 บาทขึ้นไป');
      return;
    }

    setState(() => _isSubmitting = true);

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
        'guides_maxcus': maxCus.toString(),
        'guides_pricepercusperday': price.toString(),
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

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showSuccessDialog();
      } else {
        _showErrorSnackBar('เกิดข้อผิดพลาด: ${response.statusCode}');
      }
    } catch (e) {
      _showErrorSnackBar('ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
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