import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/super_admin/superadmin_manage_admin_screen.dart';
import 'package:http/http.dart' as http;

class AddAdminPage extends StatefulWidget {
  const AddAdminPage({super.key});

  @override
  State<AddAdminPage> createState() => _AddAdminPageState();
}

// คลาสสำหรับดักฟอร์แมตเบอร์โทรศัพท์เวลาพิมพ์กรอก (0XX-XXX-XXXX)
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

class _AddAdminPageState extends State<AddAdminPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool isLoading = false;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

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
      backgroundColor: const Color(0xFFF9FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF6A1B9A), Color(0xFF1976D2), Color(0xFF00BCD4)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
          child: Column(
            children: [
              const Text(
                "เพิ่มแอดมิน",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF555555),
                ),
              ),

              const SizedBox(height: 40),

              // NAME
              _buildInput(
                "ชื่อจริง นามสกุล",
                nameController,
                TextInputType.text,
                // ✅ บล็อกระดับแป้นพิมพ์: พิมพ์ได้เฉพาะตัวอักษรไทย อังกฤษ และเคาะเว้นวรรคได้
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Zก-์\s]')),
                ],
              ),
              const SizedBox(height: 20),

              // PHONE
              _buildInput(
                "เบอร์โทรศัพท์",
                phoneController,
                TextInputType.phone,
                inputFormatters: [ThaiPhoneInputFormatter()],
              ),
              const SizedBox(height: 20),

              // EMAIL
              _buildInput(
                "อีเมล", 
                emailController, 
                TextInputType.emailAddress,
                // ✅ ป้องกันไม่ให้กด Spacebar เผลอเว้นวรรคในช่องอีเมล
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'\s')),
                ],
              ),
              const SizedBox(height: 20),

              // PASSWORD
              _buildInput(
                "รหัสผ่าน",
                passwordController,
                TextInputType.visiblePassword,
                obscure: _obscurePassword,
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
              const SizedBox(height: 20),

              // CONFIRM PASSWORD
              _buildInput(
                "ยืนยันรหัสผ่าน",
                confirmPasswordController,
                TextInputType.visiblePassword,
                obscure: _obscureConfirmPassword,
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

              const SizedBox(height: 40),

              // SUBMIT BUTTON
              SizedBox(
                width: 160,
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF82B1EF),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: isLoading
                      ? null
                      : () async {
                          await createAdmin();
                        },
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          "ยืนยัน",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= INPUT WIDGET =================
  Widget _buildInput(
    String label,
    TextEditingController controller,
    TextInputType type, {
    bool obscure = false,
    Widget? suffixIcon,
    List<TextInputFormatter>? inputFormatters,
    String? hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF8E8E8E),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: type,
          obscureText: obscure,
          inputFormatters: inputFormatters,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            hintText: hintText,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
            suffixIcon: suffixIcon, 
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: Color(0xFFE2E2E2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: Color(0xFF82B1EF)),
            ),
          ),
        ),
      ],
    );
  }

  // ================= CREATE ADMIN API =================
  Future<void> createAdmin() async {
    if (isLoading) return;

    final url = Uri.parse(ApiEndpoints.createAdmin);

    // 1. เช็กค่าว่าง
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ กรุณากรอกข้อมูลให้ครบทุกช่อง")),
      );
      return;
    }

    // 2. ดักตรวจรูปแบบชื่อ-นามสกุล (ห้ามมีตัวเลขปน)
    final namePattern = RegExp(r'^[a-zA-Zก-์\s]+$');
    if (!namePattern.hasMatch(nameController.text.trim())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ ชื่อจริง นามสกุล ต้องเป็นตัวอักษรเท่านั้น")),
      );
      return;
    }

    // 3. ดักตรวจเบอร์โทรศัพท์ (ต้องมีตัวเลขดิบครบ 10 หลักพอดี)
    String cleanPhoneNumber = phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (cleanPhoneNumber.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ กรุณากรอกเบอร์โทรศัพท์ให้ครบ 10 หลัก")),
      );
      return;
    }

    // 4. ✅ ปรับปรุงเงื่อนไขตรวจสอบอีเมล ให้ใช้เฉพาะโครงสร้าง @gmail.com เท่านั้น
    final gmailPattern = RegExp(r'^[\w-\.]+@gmail\.com$');
    if (!gmailPattern.hasMatch(emailController.text.trim().toLowerCase())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ ใช้เฉพาะบัญชี @gmail.com เท่านั้น")),
      );
      return;
    }

    // 5. เช็กรหัสผ่านตรงกัน
    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ รหัสผ่านและยืนยันรหัสผ่านไม่ตรงกัน")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "admin_name": nameController.text.trim(),
          "admin_phonenumber": cleanPhoneNumber, 
          "admin_email": emailController.text.trim().toLowerCase(),
          "admin_password": passwordController.text,
          "admin_role": "admin",
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "เพิ่มแอดมินสำเร็จ")),
        );

        nameController.clear();
        phoneController.clear();
        emailController.clear();
        passwordController.clear();
        confirmPasswordController.clear();

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const AdminManagementScreen(),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "เกิดข้อผิดพลาด")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Server Error: $e")));
    }

    setState(() => isLoading = false);
  }
}