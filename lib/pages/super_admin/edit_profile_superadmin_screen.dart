import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:http/http.dart' as http;
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/Modeldata/session.dart';

class EditProfileSuperAdminScreen extends StatefulWidget {
  const EditProfileSuperAdminScreen({super.key});

  @override
  State<EditProfileSuperAdminScreen> createState() =>
      _EditProfileSuperAdminScreenState();
}

// ✅ คลาสจัดฟอร์แมตเบอร์โทรศัพท์แบบเสถียร (ล้างค่าแล้วจัดฟอร์แมตใหม่ทุกครั้ง)
class ThaiPhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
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

class _EditProfileSuperAdminScreenState
    extends State<EditProfileSuperAdminScreen> {
  final fullNameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isLoading = true; 
  bool isSubmitting = false; 

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  void dispose() {
    fullNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // ฟังก์ชันแปลงเบอร์โทรจาก API ให้มีขีดตอนโหลดข้อมูลมาแสดงครั้งแรก
  String formatPhoneNumber(String phone) {
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    if (cleanPhone.length == 10) {
      return "${cleanPhone.substring(0, 3)}-${cleanPhone.substring(3, 6)}-${cleanPhone.substring(6)}";
    }
    return phone;
  }

  Future<void> loadProfile() async {
    try {
      final userId = await Session.getUserId();
      final response = await http.get(
        Uri.parse(ApiEndpoints.getMyAdminProfile),
        headers: {
          "Content-Type": "application/json",
          "user-id": userId.toString(),
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final admin = data["data"];

        if (mounted) {
          setState(() {
            fullNameController.text = admin["admin_name"] ?? "";
            
            String rawPhone = admin["admin_phonenumber"] ?? "";
            phoneController.text = formatPhoneNumber(rawPhone);

            emailController.text = admin["admin_email"] ?? "";
            isLoading = false; 
          });
        }
      } else {
        showMessage("ไม่สามารถดึงข้อมูลโปรไฟล์ได้");
      }
    } catch (e) {
      showMessage("เกิดข้อผิดพลาดในการโหลดข้อมูล: $e");
    }
  }

  Future<void> updateProfile() async {
    final name = fullNameController.text.trim();
    final rawPhone = phoneController.text.trim();
    final email = emailController.text.trim();

    if (name.isEmpty || rawPhone.isEmpty || email.isEmpty) {
      showMessage("กรุณากรอกข้อมูลให้ครบ");
      return;
    }

    // เพิ่มการตรวจสอบอีเมล ให้ใช้เฉพาะ @gmail.com เท่านั้น และห้ามพิมพ์อะไรต่อท้าย
    final gmailRegex = RegExp(r'^[\w-\.]+@gmail\.com$');
    if (!gmailRegex.hasMatch(email)) {
      showMessage("กรุณากรอกอีเมลที่ใช้เฉพาะ @gmail.com เท่านั้น");
      return;
    }

    // เอาขีด (-) ออกชั่วคราวเพื่อตรวจสอบความยาว 10 หลัก
    final cleanPhone = rawPhone.replaceAll('-', '');
    if (cleanPhone.length != 10) {
      showMessage("กรุณากรอกเบอร์โทรศัพท์ให้ครบ 10 หลัก");
      return;
    }

    if (passwordController.text.isNotEmpty &&
        passwordController.text != confirmPasswordController.text) {
      showMessage("รหัสผ่านและยืนยันรหัสผ่านไม่ตรงกัน");
      return;
    }

    setState(() => isSubmitting = true);

    try {
      final userId = await Session.getUserId();
      final Map<String, dynamic> body = {
        "admin_name": name,
        "admin_phonenumber": cleanPhone, 
        "admin_email": email.toLowerCase(), // บันทึกเป็นตัวพิมพ์เล็กทั้งหมด
      };

      if (passwordController.text.isNotEmpty) {
        body["admin_password"] = passwordController.text.trim();
      }

      final response = await http.put(
        Uri.parse(ApiEndpoints.updateMyAdminProfile),
        headers: {
          "Content-Type": "application/json",
          "user-id": userId.toString(),
        },
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);
      showMessage(data["message"] ?? "แก้ไขข้อมูลสำเร็จ");

      if (response.statusCode == 200 && mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      showMessage("Error : $e");
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    InputDecoration inputDecoration({Widget? suffixIcon, String? hintText}) {
      return InputDecoration(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        suffixIcon: suffixIcon, 
        hintText: hintText, 
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.blue.shade300),
        ),
      );
    }

    const labelStyle = TextStyle(color: Colors.black54, fontSize: 16);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        centerTitle: false,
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
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      'แก้ไขโปรไฟล์',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // NAME
                  const Text('ชื่อจริง นามสกุล', style: labelStyle),
                  const SizedBox(height: 10),
                  TextField(
                    controller: fullNameController,
                    decoration: inputDecoration(),
                    // บล็อกแป้นพิมพ์: ให้ผู้ใช้พิมพ์ได้เฉพาะตัวอักษรไทย อังกฤษ และเคาะเว้นวรรคได้
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Zก-์\s]')),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // PHONE
                  const Text('เบอร์โทรศัพท์', style: labelStyle),
                  const SizedBox(height: 10),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: inputDecoration(hintText: "0xx-xxx-xxxx"),
                    // ✅ ปรับเปลี่ยนมาใช้ ThaiPhoneInputFormatter ตัวเดียวจบ ไม่เอ๋อแน่นอน
                    inputFormatters: [
                      ThaiPhoneInputFormatter(),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // EMAIL
                  const Text('อีเมล', style: labelStyle),
                  const SizedBox(height: 10),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: inputDecoration(hintText: "example@gmail.com"),
                    // บล็อกแป้นพิมพ์: ป้องกันไม่ให้ผู้ใช้เผลอกดเว้นวรรค (Space) ในช่องอีเมล
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(RegExp(r'\s')),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // PASSWORD
                  const Text('รหัสผ่านใหม่', style: labelStyle),
                  const SizedBox(height: 10),
                  TextField(
                    controller: passwordController,
                    obscureText: _obscurePassword, 
                    decoration: inputDecoration(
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
                  const SizedBox(height: 24),

                  // CONFIRM PASSWORD
                  const Text('ยืนยันรหัสผ่าน', style: labelStyle),
                  const SizedBox(height: 10),
                  TextField(
                    controller: confirmPasswordController,
                    obscureText: _obscureConfirmPassword, 
                    decoration: inputDecoration(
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

                  // CONFIRM BUTTON
                  Center(
                    child: SizedBox(
                      width: 140,
                      height: 45,
                      child: ElevatedButton(
                        onPressed: isSubmitting ? null : updateProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade300,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'ยืนยัน',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}