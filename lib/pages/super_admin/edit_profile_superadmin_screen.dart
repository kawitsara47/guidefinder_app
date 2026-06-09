import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/Modeldata/session.dart';

class EditProfileSuperAdminScreen extends StatefulWidget {
  const EditProfileSuperAdminScreen({super.key});

  @override
  State<EditProfileSuperAdminScreen> createState() =>
      _EditProfileSuperAdminScreenState();
}

class _EditProfileSuperAdminScreenState
    extends State<EditProfileSuperAdminScreen> {
  final fullNameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isLoading = true; // เริ่มต้นเป็น true เพื่อรอโหลดข้อมูลเก่า
  bool isSubmitting = false; // ใช้คุมสถานะตอนกดปุ่มยืนยัน

  // ตัวแปรควบคุมการเปิด/ปิดตาของช่องรหัสผ่านและยืนยันรหัสผ่าน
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
            phoneController.text = admin["admin_phonenumber"] ?? "";
            emailController.text = admin["admin_email"] ?? "";
            isLoading = false; // โหลดเสร็จแล้ว ปิดหน้าจอโหลด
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
    if (fullNameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty) {
      showMessage("กรุณากรอกข้อมูลให้ครบ");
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
        "admin_name": fullNameController.text.trim(),
        "admin_phonenumber": phoneController.text.trim(),
        "admin_email": emailController.text.trim(),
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
    // ปรับสไตล์ช่องพิมพ์ให้สามารถส่ง suffixIcon เข้ามาแปะทางขวาได้
    InputDecoration inputDecoration({Widget? suffixIcon}) {
      return InputDecoration(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        suffixIcon: suffixIcon, // นำไอคอนรูปตามาใส่ตรงนี้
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
                  ),
                  const SizedBox(height: 24),

                  // PHONE
                  const Text('เบอร์โทรศัพท์', style: labelStyle),
                  const SizedBox(height: 10),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: inputDecoration(),
                  ),
                  const SizedBox(height: 24),

                  // EMAIL
                  const Text('อีเมล', style: labelStyle),
                  const SizedBox(height: 10),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: inputDecoration(),
                  ),
                  const SizedBox(height: 24),

                  // PASSWORD
                  const Text('รหัสผ่านใหม่', style: labelStyle),
                  const SizedBox(height: 10),
                  TextField(
                    controller: passwordController,
                    obscureText: _obscurePassword, // ผูกกับสถานะซ่อนรหัสผ่าน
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
                    obscureText: _obscureConfirmPassword, // ผูกกับสถานะซ่อนยืนยันรหัสผ่าน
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