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
  File? guides_imageprofile;

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final facebookController = TextEditingController();
  final languageController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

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
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              'ลงทะเบียน',
              style: TextStyle(fontSize: 22, color: Color(0xFF757575)),
            ),
            const SizedBox(height: 30),

            Center(
              child: Stack(
                children: [
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD9D9D9),
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(40),
                      child: guides_imageprofile != null
                          ? Image.file(guides_imageprofile!, fit: BoxFit.cover)
                          : const Icon(
                              Icons.person,
                              size: 80,
                              color: Colors.white,
                            ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: InkWell(
                      onTap: _pickImage,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Image.asset('assets/images/edit-text.png'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // --- ช่องกรอก: ชื่อจริง นามสกุล ---
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "ชื่อจริง นามสกุล",
                style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 40,
              child: TextField(
                controller: nameController,
                decoration: _inputDecoration(),
              ),
            ),
            const SizedBox(height: 12),

            // --- ช่องกรอก: เบอร์โทรศัพท์ ---
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "เบอร์โทรศัพท์",
                style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 40,
              child: TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: _inputDecoration(),
              ),
            ),
            const SizedBox(height: 12),

            // --- ช่องกรอก: อีเมล ---
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "อีเมล",
                style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 40,
              child: TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _inputDecoration(),
              ),
            ),
            const SizedBox(height: 12),

            // --- ช่องกรอก: Facebook ---
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Facebook",
                style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 40,
              child: TextField(
                controller: facebookController,
                decoration: _inputDecoration(),
              ),
            ),
            const SizedBox(height: 12),

            // --- ช่องกรอก: ภาษา ---
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "ภาษา",
                style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 40,
              child: TextField(
                controller: languageController,
                decoration: _inputDecoration(),
              ),
            ),
            const SizedBox(height: 12),

            // --- ช่องกรอก: รหัสผ่าน ---
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "รหัสผ่าน",
                style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 40,
              child: TextField(
                controller: passwordController,
                obscureText: true,
                decoration: _inputDecoration(),
              ),
            ),
            const SizedBox(height: 12),

            // --- ช่องกรอก: ยืนยันรหัสผ่าน ---
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "ยืนยันรหัสผ่าน",
                style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 40,
              child: TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: _inputDecoration(),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: 180,
              height: 48,
              child: ElevatedButton(
                onPressed: _validateAndNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8BB8F1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'ถัดไป',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }


  InputDecoration _inputDecoration() {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      fillColor: Colors.white,
      filled: true,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFFBDBDBD), width: 1.5),
      ),
    );
  }

  void _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);

    if (file != null) {
      setState(() {
        guides_imageprofile = File(file.path);
      });
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.black));
  }

  void _validateAndNext() {
    if (nameController.text.isEmpty ||
        phoneController.text.isEmpty ||
        emailController.text.isEmpty ||
        facebookController.text.isEmpty ||
        languageController.text.isEmpty ||
        passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty ||
        guides_imageprofile == null) {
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
      ..file_guides_imageprofile = guides_imageprofile
      ..guides_status = 0;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RegisterGuide2(registrationData: data)),
    );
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