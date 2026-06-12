import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:image_picker/image_picker.dart';

import 'package:guide_finder_application/Modeldata/guide_model.dart';
import 'package:guide_finder_application/pages/guide/register_tourism_guide_license.dart';

class RegisterGuide extends StatefulWidget {
  const RegisterGuide({super.key});

  @override
  State<RegisterGuide> createState() => _RegisterGuideState();
}

// คลาสจัดฟอร์แมตเบอร์โทรศัพท์ชุดเสถียร (0xx-xxx-xxxx) ลบหรือพิมพ์ตรงไหนขีดไม่ค้าง ไม่เอ๋อ คลื่นย้ายเคอร์เซอร์ได้อิสระ
class ThaiPhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text.replaceAll(RegExp(r'\D'), ''); // กรองเอาเฉพาะตัวเลข
    if (text.length > 10) text = text.substring(0, 10); // จำกัดไม่ให้เกิน 10 หลัก

    String formatted = '';
    for (int i = 0; i < text.length; i++) {
      if (i == 3 || i == 6) {
        formatted += '-';
      }
      formatted += text[i];
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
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

  // ตัวแปรควบคุมการเปิด/ปิดตาส่วนรหัสผ่านทั้ง 2 ช่อง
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
            _buildField("name", "ชื่อจริง นามสกุล", nameController),
            
            _buildField(
              "phone",
              "เบอร์โทรศัพท์",
              phoneController,
              type: TextInputType.phone,
            ),
            
            _buildField(
              "email",
              "อีเมล",
              emailController,
              type: TextInputType.emailAddress,
            ),
            _buildField("text", "ช่องทางติดต่อ Facebook", facebookController),
            _buildField(
              "text",
              "ภาษาที่สื่อสารได้ (เลือกภาษาที่สามารถสื่อสารได้)",
              languageController,
            ),
            
            _buildField(
              "text",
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
            
            _buildField(
              "text",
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

  // ✅ ฟังก์ชันสร้างช่องกรอกข้อมูลแยกตามประเภท ดักพฤติกรรมการพิมพ์ของแต่ละฟิลด์อย่างมีประสิทธิภาพ
  Widget _buildField(
    String fieldType,
    String label,
    TextEditingController controller, {
    TextInputType type = TextInputType.text,
    bool obscure = false,
    Widget? suffixIcon,
  }) {
    List<TextInputFormatter>? formatters;
    String? hint;

    if (fieldType == 'phone') {
      formatters = [ThaiPhoneInputFormatter()];
    } else if (fieldType == 'name') {
      // ✅ ดักแป้นพิมพ์ชื่อ: พิมพ์ได้เฉพาะภาษาไทย อังกฤษ และเว้นวรรคเท่านั้น ตัวเลขและสัญลักษณ์พิเศษกดไม่ขึ้น
      formatters = [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Zก-์\s]'))];
    } else if (fieldType == 'email') {
      // ✅ ดักแป้นพิมพ์อีเมล: ป้องกันและห้ามกดปุ่มเว้นวรรค (Spacebar) เด็ดขาด
      formatters = [FilteringTextInputFormatter.deny(RegExp(r'\s'))];
    }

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
            inputFormatters: formatters, 
            cursorColor: const Color(0xFF7FA9E9),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFFBFBFB),
              hintText: hint,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 10,
              ),
              suffixIcon: suffixIcon,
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

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);

    if (file != null) {
      setState(() {
        guidesImageprofile = File(file.path);
      });
    }
  }

  // ================= VALIDATE & NEXT =================
  void _validateAndNext() {
    if (guidesImageprofile == null) {
      _showError("กรุณาเลือกรูปภาพโปรไฟล์ด้วยครับ");
      return;
    }

    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        facebookController.text.trim().isEmpty ||
        languageController.text.trim().isEmpty ||
        passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      _showError("กรุณากรอกข้อมูลให้ครบถ้วน");
      return;
    }

    // ✅ คลีนช่องว่างหัวท้าย และช่วยบีบช่องว่างที่เคาะซ้ำ ๆ ตรงกลางชื่อให้เหลือเคาะเดียวเพื่อความเรียบร้อยสวยงาม
    final nameText = nameController.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final nameRegExp = RegExp(r'^[a-zA-Zก-์\s]+$');
    if (!nameRegExp.hasMatch(nameText)) {
      _showError("ชื่อ-นามสกุล ต้องเป็นตัวอักษรเท่านั้น");
      return;
    }

    // สกัดเอาตัวเลขดิบเพื่อเช็คความยาวและเตรียมส่งเข้าเซิร์ฟเวอร์
    final rawPhoneDigits = phoneController.text.replaceAll(RegExp(r'\D'), '').trim();
    if (rawPhoneDigits.length != 10) {
      _showError("กรุณากรอกเบอร์โทรศัพท์ให้ครบ 10 หลักครับ");
      return;
    }

    final emailText = emailController.text.trim().toLowerCase();
    // ✅ ล็อกโครงสร้างอีเมล บังคับกรอกตระกูลกลุ่ม @gmail.com เท่านั้น ตามมาตรฐานความปลอดภัยของระบบ
    final gmailRegExp = RegExp(r'^[\w-\.]+@gmail\.com$');
    if (!gmailRegExp.hasMatch(emailText)) {
      _showError("กรุณากรอกอีเมลที่ใช้เฉพาะ @gmail.com เท่านั้น");
      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      _showError("รหัสผ่านไม่ตรงกัน");
      return;
    }

    if (passwordController.text.length < 6) {
      _showError("รหัสผ่านต้องมีความยาวอย่างน้อย 6 ตัวอักษร");
      return;
    }

    final passwordText = passwordController.text;
    final hasLetterOrDigit = RegExp(r'[a-zA-Z0-9]');
    if (!hasLetterOrDigit.hasMatch(passwordText)) {
      _showError("รหัสผ่านห้ามเป็นสัญลักษณ์พิเศษอย่างเดียว จำเป็นต้องมีตัวอักษรหรือตัวเลขด้วย");
      return;
    }

    // ✅ บันทึกข้อมูลที่ถูกจัดฟอร์แมตและล้างค่าขีด/ช่องว่างเรียบร้อยแล้วลงในวัตถุ Model เพื่อส่งต่อไปหน้าถัดไป
    final data = GuideRegistrationModel()
      ..guides_name = nameText
      ..guides_phonenumber = rawPhoneDigits // ส่งเฉพาะตัวเลขดิบ 10 หลักล้วน (ไม่มีขีด)
      ..guides_email = emailText 
      ..guides_password = passwordController.text
      ..guides_language = languageController.text.trim()
      ..guides_facebook = facebookController.text.trim()
      ..file_guides_imageprofile = guidesImageprofile
      ..guides_status = 0;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RegisterGuide2(registrationData: data)),
    );
  }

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