import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:http/http.dart' as http;
import 'package:guide_finder_application/config/apiendpoint.dart';

class EditAdminProfilePage extends StatefulWidget {
  final int adminId;
  const EditAdminProfilePage({super.key, required this.adminId});

  @override
  State<EditAdminProfilePage> createState() => _EditAdminProfilePageState();
}

class _EditAdminProfilePageState extends State<EditAdminProfilePage> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();

  String currentRole = ""; 
  bool isLoading = true; 
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    loadAdmin();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  // ฟังก์ชันแปลงเบอร์โทรจาก API ให้มีขีดตอนโหลดข้อมูลมาแสดงครั้งแรก
  String formatPhoneNumber(String phone) {
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    if (cleanPhone.length == 10) {
      return "${cleanPhone.substring(0, 3)}-${cleanPhone.substring(3, 6)}-${cleanPhone.substring(6)}";
    }
    return phone;
  }

  Future<void> loadAdmin() async {
    try {
      final response = await http.get(
        Uri.parse(ApiEndpoints.getAdminById(widget.adminId)),
      );
      if (response.statusCode == 200) {
        final admin = jsonDecode(response.body)["data"];
        if (mounted) {
          setState(() {
            nameController.text = admin["admin_name"] ?? "";
            // ดักแปลงเบอร์โทรให้มีขีด (-) ก่อนนำไปใส่ใน Controller
            String rawPhone = admin["admin_phonenumber"] ?? "";
            phoneController.text = formatPhoneNumber(rawPhone);
            
            emailController.text = admin["admin_email"] ?? "";
            currentRole = admin["admin_role"] ?? ""; 
            isLoading = false; 
          });
        }
      } else {
        showMessage("ไม่สามารถดึงข้อมูลแอดมินได้");
      }
    } catch (e) {
      showMessage("เกิดข้อผิดพลาดในการโหลดข้อมูล");
    }
  }

  Future<void> updateProfile() async {
    final name = nameController.text.trim();
    final rawPhone = phoneController.text.trim();
    final email = emailController.text.trim();

    if (name.isEmpty || rawPhone.isEmpty || email.isEmpty) {
      showMessage("กรุณากรอกข้อมูลให้ครบ");
      return;
    }

    // ✅ เปลี่ยนแปลงการตรวจสอบอีเมล ให้รองรับเฉพาะ @gmail.com เท่านั้น และห้ามมีอะไรต่อท้าย
    // ตัวอย่างผ่าน: test@gmail.com
    // ตัวอย่างไม่ผ่าน: test@hotmail.com, test@gmail.com.th, test@gmail.co
    final gmailRegex = RegExp(r'^[\w-\.]+@gmail\.com$');
    if (!gmailRegex.hasMatch(email)) {
      showMessage("กรุณากรอกอีเมลที่ใช้เฉพาะ @gmail.com เท่านั้น");
      return;
    }

    // เอาขีด (-) ออกก่อนเช็คความยาว และก่อนส่งไปหลังบ้าน (ให้เหลือแต่ตัวเลข 10 หลัก)
    final cleanPhone = rawPhone.replaceAll('-', '');
    if (cleanPhone.length != 10) {
      showMessage("กรุณากรอกเบอร์โทรศัพท์ให้ครบ 10 หลัก");
      return;
    }

    setState(() => isSubmitting = true);
    try {
      final response = await http.put(
        Uri.parse(ApiEndpoints.updateAdmin(widget.adminId)),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "admin_name": name,
          "admin_phonenumber": cleanPhone, 
          "admin_email": email,
          "admin_role": currentRole, 
        }),
      );

      final data = jsonDecode(response.body);
      showMessage(data["message"] ?? "แก้ไขข้อมูลสำเร็จ");

      if (response.statusCode == 200 && mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      showMessage("Error: $e");
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  Future<void> deleteAdmin() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "คุณแน่ใจหรือไม่ที่จะลบบัญชีนี้ ?",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              const Text(
                "การลบนี้ไม่สามารถย้อนกลับได้",
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFE26A45), width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text("ยกเลิก", style: TextStyle(color: Color(0xFFE26A45), fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7AA7EC),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text("ตกลง", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirm != true) return;
    setState(() => isSubmitting = true);

    try {
      final response = await http.delete(
        Uri.parse(ApiEndpoints.deleteAdmin(widget.adminId)),
      );
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        showMessage(data["message"] ?? "ลบแอดมินสำเร็จ");
        if (mounted) Navigator.pop(context, true);
      } else {
        showMessage(data["message"] ?? "ลบไม่สำเร็จ");
      }
    } catch (e) {
      showMessage("เกิดข้อผิดพลาด: $e");
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inputDecoration = InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDCDCDC), width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF7CA8EC), width: 1.5),
      ),
    );

    const labelStyle = TextStyle(fontSize: 15, color: Color(0xFF8E8E8E));

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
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
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                  const Center(
                    child: Text(
                      'แก้ไขโปรไฟล์แอดมิน',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500, color: Color(0xFF5A5A5A)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton(
                      onPressed: isSubmitting ? null : deleteAdmin,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFE57373), width: 1.2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      ),
                      child: const Text("ลบบัญชี", style: TextStyle(color: Color(0xFFE57373), fontSize: 15, fontWeight: FontWeight.w500)),
                    ),
                  ),
                  const SizedBox(height: 10),

                  const Text("ชื่อจริง นามสกุล", style: labelStyle),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameController,
                    decoration: inputDecoration,
                    // พิมพ์ได้เฉพาะตัวอักษรไทย อังกฤษ และเคาะเว้นวรรคได้
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Zก-์\s]')),
                    ],
                  ),
                  const SizedBox(height: 24),

                  const Text("เบอร์โทรศัพท์", style: labelStyle),
                  const SizedBox(height: 8),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: inputDecoration.copyWith(
                      hintText: "0xx-xxx-xxxx",
                    ),
                    // ใส่ inputFormatters เพื่อดักจับตอนพิมพ์ให้ขึ้นขีดอัตโนมัติ
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly, // รับเฉพาะตัวเลข
                      LengthLimitingTextInputFormatter(10), // จำกัดความยาวไม่เกิน 10 ตัวเลข
                      _PhoneNumberFormatter(), // ตัวจัดฟอร์แมตขีด (Custom ด้านล่าง)
                    ],
                  ),
                  const SizedBox(height: 24),

                  const Text("อีเมล", style: labelStyle),
                  const SizedBox(height: 8),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: inputDecoration.copyWith(
                      hintText: "example@gmail.com", // ✅ เปลี่ยน Hint text นำสายตา
                    ),
                    // ป้องกันไม่ให้เผลอกดเว้นวรรคในช่องอีเมล
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(RegExp(r'\s')),
                    ],
                  ),
                  const SizedBox(height: 35),

                  Center(
                    child: SizedBox(
                      width: 160,
                      height: 45,
                      child: ElevatedButton(
                        onPressed: isSubmitting ? null : updateProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7CA8EC),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text("ยืนยัน", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// คลาสสำหรับช่วยจัดฟอร์แมตใส่ขีดระหว่างพิมพ์ (0xx-xxx-xxxx)
class _PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;

    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }

    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      final nonZeroIndex = i + 1;
      if (nonZeroIndex == 3 && text.length > 3) {
        buffer.write('-');
      } else if (nonZeroIndex == 6 && text.length > 6) {
        buffer.write('-');
      }
    }

    final string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}