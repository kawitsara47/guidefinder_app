import 'dart:io';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/guide_model.dart';
import 'package:image_picker/image_picker.dart';

import 'package:guide_finder_application/pages/guide/register_tourism_guide_license.dart';

class RegisterGuide extends StatefulWidget {
  const RegisterGuide({super.key});

  @override
  State<RegisterGuide> createState() => _RegisterGuideState();
}

class _RegisterGuideState extends State<RegisterGuide> {
  File? guides_imageprofile;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController facebookController = TextEditingController();
  final TextEditingController languageController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // ปรับแต่ง Input ให้เหมือนรูป (ขอบมนและเส้นบางสีเทาอ่อน)
  InputDecoration _inputDecoration() {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      fillColor: Colors.white,
      filled: true,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFFBDBDBD), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1),
      ),
    );
  }

  TextStyle _labelStyle() {
    return const TextStyle(
      fontSize: 14,
      color: Color(0xFF9E9E9E), // สีเทาจางตาม UI
      fontWeight: FontWeight.w400,
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
       guides_imageprofile = File(pickedFile.path);
      });
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: false,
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'ลงทะเบียน',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF757575),
                  ),
                ),
              ),
              const SizedBox(height: 35),

              // Profile Picture - ทรงสี่เหลี่ยมมุมมน (Super Ellipse)
              Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9D9D9),
                        borderRadius: BorderRadius.circular(
                          40,
                        ), // โค้งมนกว้างแบบในรูป
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(40),
                        child: (guides_imageprofile != null)
                            ? Image.file(guides_imageprofile!, fit: BoxFit.cover)
                            : const Icon(
                                Icons.person,
                                size: 90,
                                color: Colors.white,
                              ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: -5,
                      child: InkWell(
                        onTap: _pickImage,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: Color(0xFF8BB8F1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.edit,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Form Group
              Text('ชื่อจริง นามสกุล', style: _labelStyle()),
              const SizedBox(height: 6),
              TextField(
                controller: nameController,
                decoration: _inputDecoration(),
              ),

              const SizedBox(height: 18),

              Text('เบอร์โทรศัพท์', style: _labelStyle()),
              const SizedBox(height: 6),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: _inputDecoration(),
              ),

              const SizedBox(height: 18),

              Text('อีเมล', style: _labelStyle()),
              const SizedBox(height: 6),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _inputDecoration(),
              ),

              const SizedBox(height: 18),

              Text('ช่องทางติดต่อ Facebook', style: _labelStyle()),
              const SizedBox(height: 6),
              TextField(
                controller: facebookController,
                decoration: _inputDecoration(),
              ),

              const SizedBox(height: 18),

              Text(
                'ภาษาที่สื่อสารได้ (เลือกภาษาที่สามารถสื่อสารได้)',
                style: _labelStyle(),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: languageController,
                decoration: _inputDecoration(),
              ),

              const SizedBox(height: 18),

              Text('รหัสผ่าน', style: _labelStyle()),
              const SizedBox(height: 6),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: _inputDecoration(),
              ),

              const SizedBox(height: 18),

              Text('ยืนยันรหัสผ่าน', style: _labelStyle()),
              const SizedBox(height: 6),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: _inputDecoration(),
              ),

              const SizedBox(height: 45),

              // ปุ่มถัดไป
              Center(
                child: SizedBox(
                  width: 160,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: () {
                      // 1. สร้างก้อนข้อมูล (Object) จาก Class Model
                      GuideRegistrationModel data = GuideRegistrationModel()
                        ..guides_name = nameController.text
                        ..guides_phonenumber = phoneController.text
                        ..guides_email = emailController.text
                        ..guides_password = passwordController.text
                        ..guides_language = languageController.text
                        ..guides_facebook = facebookController.text
                        ..file_guides_imageprofile = guides_imageprofile 
                        ..guides_status = 0;

                      // 2. ส่ง data ก้อนนี้ไปที่หน้าถัดไป
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              RegisterGuide2(registrationData: data),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8BB8F1),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'ถัดไป',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }
}
