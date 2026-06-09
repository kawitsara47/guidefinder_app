import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:guide_finder_application/Modeldata/guide_model.dart';
import 'package:guide_finder_application/pages/guide/register_tourism_guide_license.dart';

class RegisterGuide extends StatefulWidget {
  const RegisterGuide({super.key});

  @override
  State<RegisterGuide> createState() => _RegisterGuideState();
}

class _RegisterGuideState extends State<RegisterGuide> {
  File? guidesImageprofile;

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final facebookController = TextEditingController();
  final languageController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // 1. เพิ่มตัวแปรควบคุมการเปิด/ปิดตาส่วนรหัสผ่านทั้ง 2 ช่อง
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: ShaderMask(
          shaderCallback: (bounds) {
            return const LinearGradient(
              colors: [Color(0xFF6A1B9A), Color(0xFF1976D2), Color(0xFF00BCD4)],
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
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          children: [
            const SizedBox(height: 25),
            const Text(
              'ลงทะเบียน',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w500,
                color: Color(0xFF5F5F5F),
              ),
            ),
            const SizedBox(height: 30),
            Stack(
              children: [
                Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC4C4C4),
                    borderRadius: BorderRadius.circular(42),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(42),
                    child: guidesImageprofile != null
                        ? Image.file(guidesImageprofile!, fit: BoxFit.cover)
                        : const Icon(
                            Icons.person,
                            size: 90,
                            color: Colors.white,
                          ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: InkWell(
                    onTap: _pickImage,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Color(0xFF7FA9E9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 35),

            // ================= FIELDS =================
            _buildField("ชื่อจริง นามสกุล", nameController),
            _buildField(
              "เบอร์โทรศัพท์",
              phoneController,
              type: TextInputType.phone,
            ),
            _buildField(
              "อีเมล",
              emailController,
              type: TextInputType.emailAddress,
            ),
            _buildField("ช่องทางติดต่อ Facebook", facebookController),
            _buildField(
              "ภาษาที่สื่อสารได้ (เลือกภาษาที่สามารถสื่อสารได้)",
              languageController,
            ),
            
            // 2. ส่งค่าปุ่มรูปตาและการเปิด/ปิดไปที่ช่อง รหัสผ่าน
            _buildField(
              "รหัสผ่าน", 
              passwordController, 
              obscure: _obscurePassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: Colors.grey,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
            
            // 3. ส่งค่าปุ่มรูปตาและการเปิด/ปิดไปที่ช่อง ยืนยันรหัสผ่าน
            _buildField(
              "ยืนยันรหัสผ่าน",
              confirmPasswordController,
              obscure: _obscureConfirmPassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: Colors.grey,
                ),
                onPressed: () {
                  setState(() {
                    _obscureConfirmPassword = !_obscureConfirmPassword;
                  });
                },
              ),
            ),

            const SizedBox(height: 35),

            // ================= BUTTON =================
            SizedBox(
              width: 170,
              height: 46,
              child: ElevatedButton(
                onPressed: _validateAndNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7FA9E9),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  "ถัดไป",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  // ================= REUSABLE TEXT FIELD =================
  // 4. อัปเดตฟังก์ชันรับพารามิเตอร์ suffixIcon เพิ่มเติมเพื่อรองรับปุ่มไอคอนรูปตา
  Widget _buildField(
    String label,
    TextEditingController controller, {
    TextInputType type = TextInputType.text,
    bool obscure = false,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF8A8A8A), fontSize: 13),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 46,
          child: TextField(
            controller: controller,
            keyboardType: type,
            obscureText: obscure,
            cursorColor: const Color(0xFF7FA9E9),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFFBFBFB),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 10,
              ),
              suffixIcon: suffixIcon, // นำไอคอนมาใส่ตรงนี้
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFFDBDBDB),
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFF7FA9E9),
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  // ================= IMAGE PICK =================
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);

    if (file != null) {
      setState(() {
        guidesImageprofile = File(file.path);
      });
    }
  }

  // ================= VALIDATE =================
  void _validateAndNext() {
    if (nameController.text.isEmpty ||
        phoneController.text.isEmpty ||
        emailController.text.isEmpty ||
        facebookController.text.isEmpty ||
        languageController.text.isEmpty ||
        passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty ||
        guidesImageprofile == null) {
      _showError("กรุณากรอกข้อมูลให้ครบ");
      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      _showError("รหัสผ่านไม่ตรงกัน");
      return;
    }

    final data = GuideRegistrationModel()
      ..guides_name = nameController.text
      ..guides_phonenumber = phoneController.text
      ..guides_email = emailController.text
      ..guides_password = passwordController.text
      ..guides_language = languageController.text
      ..guides_facebook = facebookController.text
      ..file_guides_imageprofile = guidesImageprofile
      ..guides_status = 0;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RegisterGuide2(registrationData: data)),
    );
  }

  // ================= ERROR =================
  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.black));
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    facebookController.dispose();
    languageController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}