import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/register/login.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class RegisterCustomer extends StatefulWidget {
  const RegisterCustomer({super.key});

  @override
  State<RegisterCustomer> createState() => _RegisterCustomerState();
}

//  คลาสจัดฟอร์แมตเบอร์โทรศัพท์ชุดเสถียร (0xx-xxx-xxxx) ลบหรือพิมพ์ตรงไหนขีดไม่ค้าง ไม่เอ๋อ คลื่นย้ายเคอร์เซอร์ได้อิสระ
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

class _RegisterCustomerState extends State<RegisterCustomer> {
  File? image;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  // ตัวแปรควบคุมการเปิด/ปิดตาของทั้ง 2 ช่องรหัสผ่าน
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // เพิ่มตัวแปรเช็กสถานะเพื่อบล็อกปุ่มสมัครสมาชิก ไม่ให้ผู้ใช้กดรัว ๆ (Double Click)
  bool _isSubmitting = false;

  // ปรับเอาพารามิเตอร์ hintText ออกเพื่อให้ช่องกรอกโล่งสะอาดตา
  InputDecoration _inputDecoration({Widget? suffixIcon}) {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      filled: true,
      fillColor: Colors.white,
      suffixIcon: suffixIcon,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xff71B1F2), width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xffE0E0E0), width: 1.2),
      ),
    );
  }

  void _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        image = File(pickedFile.path);
      });
    }
  }

  void _register() async {
    // ตรวจสอบว่าเลือกรูปภาพโปรไฟล์หรือยัง
    if (image == null) {
      _showErrorSnackBar('กรุณาเลือกรูปภาพโปรไฟล์ด้วยครับ');
      return;
    }

    // ตรวจสอบข้อมูลทั่วไปในฟอร์ม (ห้ามว่าง)
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty ||
        phoneController.text.trim().isEmpty ||
        nameController.text.trim().isEmpty ||
        confirmPasswordController.text.isEmpty) {
      _showErrorSnackBar('กรุณากรอกข้อมูลให้ครบถ้วน');
      return;
    }

    // ตรวจสอบชื่อ: คลีนช่องว่างหัวท้าย บีบเว้นวรรคกลางชื่อที่ซ้ำกัน และตรวจด้วย RegExp
    final nameText = nameController.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final nameRegExp = RegExp(r'^[a-zA-Zก-์\s]+$');
    if (!nameRegExp.hasMatch(nameText)) {
      _showErrorSnackBar('ชื่อ-นามสกุล ต้องเป็นตัวอักษรเท่านั้น');
      return;
    }

    //ตรวจสอบเบอร์โทรศัพท์: สกัดเอาเฉพาะตัวเลขดิบเพื่อเช็คความยาว 10 หลัก
    final rawPhoneDigits = phoneController.text.replaceAll(RegExp(r'\D'), '').trim();
    if (rawPhoneDigits.length != 10) {
      _showErrorSnackBar('กรุณากรอกเบอร์โทรศัพท์ให้ครบ 10 หลักครับ');
      return;
    }

    //ด่านตรวจอีเมล บังคับล็อกเฉพาะตระกูลกลุ่ม @gmail.com เท่านั้นตามมาตรฐานระบบ
    final emailText = emailController.text.trim().toLowerCase();
    final gmailRegExp = RegExp(r'^[\w-\.]+@gmail\.com$');
    if (!gmailRegExp.hasMatch(emailText)) {
      _showErrorSnackBar('กรุณากรอกอีเมลที่ใช้เฉพาะ @gmail.com เท่านั้น');
      return;
    }

    //ตรวจสอบความถูกต้องของรหัสผ่าน (ตรงกันไหม)
    if (passwordController.text != confirmPasswordController.text) {
      _showErrorSnackBar('รหัสผ่านไม่ตรงกัน');
      return;
    }

    //ตรวจสอบความยาวรหัสผ่านขั้นต่ำ
    if (passwordController.text.length < 6) {
      _showErrorSnackBar('รหัสผ่านต้องมีความยาวอย่างน้อย 6 ตัวอักษร');
      return;
    }

    //ตรวจสอบ: รหัสผ่านห้ามเป็นสัญลักษณ์พิเศษอย่างเดียว
    final passwordText = passwordController.text;
    final hasLetterOrDigit = RegExp(r'[a-zA-Z0-9]');
    if (!hasLetterOrDigit.hasMatch(passwordText)) {
      _showErrorSnackBar('รหัสผ่านห้ามเป็นสัญลักษณ์พิเศษอย่างเดียว จำเป็นต้องมีตัวอักษรหรือตัวเลขด้วย');
      return;
    }

    //เปลี่ยนสถานะเพื่อเปิดระบบ Loader และบล็อกปุ่มกดป้องกันการกดซ้ำ
    setState(() => _isSubmitting = true);

    // เริ่มต้นส่งข้อมูลไปยัง Backend API
    try {
      var uri = Uri.parse(ApiEndpoints.registerCustomer);
      var request = http.MultipartRequest("POST", uri);

      request.fields['cus_name'] = nameText;
      request.fields['cus_email'] = emailText; 
      request.fields['cus_phonenumber'] = rawPhoneDigits; //ส่งเฉพาะตัวเลขดิบ 10 หลักล้วน (ไม่มีขีดคั่น) ไปหลังบ้าน
      request.fields['cus_password'] = passwordController.text;

      // แนบไฟล์รูปภาพโปรไฟล์
      request.files.add(
        await http.MultipartFile.fromPath('cus_imageprofile', image!.path),
      );

      var response = await request.send();
      var resBody = await response.stream.bytesToString();

      if (response.statusCode == 201) {
        _showSuccessSnackBar('สมัครสมาชิกสำเร็จ');
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const Login()),
          );
        }
      } else {
        _showErrorSnackBar(resBody);
      }
    } catch (e) {
      _showErrorSnackBar('ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้');
    } finally {
      // ✅ คลีนสเตตคืนค่าสถานะปุ่มกดเมื่อทำงานเสร็จสิ้น
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.black),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green.shade700),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFF8E44AD), Color(0xFF1976D2), Color(0xFF00BCD4)],
            ).createShader(bounds),
            child: const Text(
              'GuideFinderApp',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              const Center(
                child: Text(
                  'ลงทะเบียน',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF616161),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // PROFILE IMAGE
              Center(
                child: Stack(
                  children: [
                    Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCCCCCC),
                        borderRadius: BorderRadius.circular(35),
                        image: image != null
                            ? DecorationImage(
                                image: FileImage(image!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: image == null
                          ? const Icon(
                              Icons.person,
                              size: 75,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _isSubmitting ? null : _pickImage, // บล็อกเลือกรูปตอนกำลังส่งข้อมูล
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFF71B1F2),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.edit,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // NAME
              const Text(
                'ชื่อจริง นามสกุล',
                style: TextStyle(color: Color(0xff757575), fontSize: 15),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                readOnly: _isSubmitting,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Zก-์\s]')),
                ],
                decoration: _inputDecoration(),
              ),
              const SizedBox(height: 20),

              // PHONE
              const Text(
                'เบอร์โทรศัพท์',
                style: TextStyle(color: Color(0xff757575), fontSize: 15),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                readOnly: _isSubmitting,
                inputFormatters: [
                  ThaiPhoneInputFormatter(),
                ],
                decoration: _inputDecoration(), 
              ),
              const SizedBox(height: 20),

              // EMAIL
              const Text(
                'อีเมล',
                style: TextStyle(color: Color(0xff757575), fontSize: 15),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                readOnly: _isSubmitting,
                //ดักแป้นพิมพ์อีเมล: ห้ามเคาะเว้นวรรค (Spacebar) เด็ดขาดขณะกำลังพิมพ์
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'\s')),
                ],
                decoration: _inputDecoration(), // ลบข้อความบอกใบ้ออกแล้ว
              ),
              const SizedBox(height: 20),

              // PASSWORD
              const Text(
                'รหัสผ่าน',
                style: TextStyle(color: Color(0xff757575), fontSize: 15),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: passwordController,
                obscureText: _obscurePassword,
                readOnly: _isSubmitting,
                decoration: _inputDecoration(
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // CONFIRM PASSWORD
              const Text(
                'ยืนยันรหัสผ่าน',
                style: TextStyle(color: Color(0xff757575), fontSize: 15),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                readOnly: _isSubmitting,
                decoration: _inputDecoration(
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // SUBMIT BUTTON
              Center(
                child: SizedBox(
                  width: 180,
                  height: 46,
                  child: ElevatedButton(
                    //ล็อกฟังก์ชันเมื่อกดส่งข้อมูลอยู่ ป้องกัน Request ซ้อนกันรัว ๆ 
                    onPressed: _isSubmitting ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff71B1F2),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            'สมัครสมาชิก',
                            style: TextStyle(
                              fontSize: 16,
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
      ),
    );
  }
}