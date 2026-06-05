import 'dart:convert';
import 'package:flutter/material.dart';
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

  bool isLoading = true; // เปิดหน้าจอมาให้โหลดข้อมูลก่อน
  bool isSubmitting = false; // คุมสถานะตอนกดปุ่มยืนยันหรือลบ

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
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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
            phoneController.text = admin["admin_phonenumber"] ?? "";
            emailController.text = admin["admin_email"] ?? "";
            isLoading = false; // โหลดเสร็จแล้ว ปิด Loading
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
    final phone = phoneController.text.trim();
    final email = emailController.text.trim();

    if (name.isEmpty || phone.isEmpty || email.isEmpty) {
      showMessage("กรุณากรอกข้อมูลให้ครบ");
      return;
    }

    setState(() => isSubmitting = true);
    try {
      final response = await http.put(
        Uri.parse(ApiEndpoints.updateAdmin(widget.adminId)),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "admin_name": name,
          "admin_phonenumber": phone,
          "admin_email": email,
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
      builder: (ctx) => AlertDialog(
        title: const Text("คุณแน่ใจหรือไม่ที่จะลบบัญชีนี้ ?"),
        content: const Text("การลบนี้ไม่สามารถย้อนกลับได้"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("ยกเลิก", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("ตกลง", style: TextStyle(color: Colors.red)),
          ),
        ],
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
    // รวมสไตล์ InputDecoration ไว้ใช้ร่วมกัน สั้นและแก้ไขง่าย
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start, // บังคับให้หัวข้อชิดซ้ายทั้งหมด
                children: [
                  const Center(
                    child: Text(
                      'แก้ไขโปรไฟล์แอดมิน',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF5A5A5A),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: isSubmitting ? null : deleteAdmin,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE78367)),
                        ),
                        child: const Text(
                          'ลบบัญชี',
                          style: TextStyle(
                            color: Color(0xFFE78367),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // ส่วนฟอร์มเรียงลงมาเป็นแนวเส้นตรง (Linear) สะอาดตา
                  const Text("ชื่อจริง นามสกุล", style: labelStyle),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameController,
                    decoration: inputDecoration,
                  ),
                  const SizedBox(height: 24),

                  const Text("เบอร์โทรศัพท์", style: labelStyle),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameController,
                    keyboardType: TextInputType.phone,
                    decoration: inputDecoration,
                  ),
                  const SizedBox(height: 24),

                  const Text("อีเมล", style: labelStyle),
                  const SizedBox(height: 8),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: inputDecoration,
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
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                "ยืนยัน",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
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
