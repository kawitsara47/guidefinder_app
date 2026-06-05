import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:http/http.dart' as http;
import 'package:guide_finder_application/config/apiendpoint.dart';

class ProfileEditCustomer extends StatefulWidget {
  final int userId; // รับแค่ userId ตัวเดียวพอแล้ว

  const ProfileEditCustomer({super.key, required this.userId});

  @override
  State<ProfileEditCustomer> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditCustomer> {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final emailCtrl = TextEditingController();

  bool isLoading = true; // เปิดหน้ามาให้เป็น true ก่อนเพื่อรอโหลดข้อมูล
  bool isSubmitting = false; // ตัวแปรคุมสถานะตอนกดบันทึกหรือลบ

  @override
  void initState() {
    super.initState();
    fetchUser(); // เรียกฟังก์ชันดึงข้อมูลทันทีที่เปิดหน้า
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // ================= ฟีเจอร์ FETCH USER ดึงข้อมูลจาก API =================
  Future<void> fetchUser() async {
    try {
      final res = await http.get(
        Uri.parse(ApiEndpoints.getProfile(widget.userId)), // ดึงตาม URL ของคุณ
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body)['data'];
        if (mounted) {
          setState(() {
            nameCtrl.text = data['cus_name'] ?? '';
            phoneCtrl.text = data['cus_phonenumber'] ?? '';
            emailCtrl.text = data['cus_email'] ?? '';
            isLoading = false; // โหลดเสร็จแล้ว ปิดหน้าจอโหลด
          });
        }
      } else {
        showMessage("ไม่สามารถดึงข้อมูลโปรไฟล์ได้");
      }
    } catch (e) {
      showMessage("เกิดข้อผิดพลาดในการเชื่อมต่อเครือข่าย");
    }
  }

  Future<void> updateCustomer() async {
    final name = nameCtrl.text.trim();
    final phone = phoneCtrl.text.trim();
    final email = emailCtrl.text.trim();

    if (name.isEmpty || phone.isEmpty || email.isEmpty) {
      showMessage("กรุณากรอกข้อมูลให้ครบถ้วน");
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final role = await Session.getRole();

      final response = await http.put(
        Uri.parse(ApiEndpoints.updateCustomer(widget.userId)),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "cus_name": name,
          "cus_phonenumber": phone,
          "cus_email": email,
          "role": role,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        showMessage(data["message"] ?? "แก้ไขข้อมูลสำเร็จ");
        if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        showMessage(data["message"] ?? "แก้ไขข้อมูลไม่สำเร็จ");
      }
    } catch (e) {
      showMessage("เกิดข้อผิดพลาดในการเชื่อมต่อ: $e");
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  Future<void> deleteCustomer() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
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
                        onPressed: () => Navigator.pop(dialogContext, false),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: Color(0xFFE26A45),
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "ยกเลิก",
                          style: TextStyle(
                            color: Color(0xFFE26A45),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7AA7EC),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "ตกลง",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirm != true) return;

    setState(() {
      isSubmitting = true;
    });

    try {
      final role = await Session.getRole();

      final response = await http.delete(
        Uri.parse(ApiEndpoints.deleteCustomerByAdmin(widget.userId)),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"cus_role": role}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        showMessage(data["message"] ?? "ลบบัญชีสำเร็จ");
        if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        showMessage(data["message"] ?? "ลบบัญชีไม่สำเร็จ");
      }
    } catch (e) {
      showMessage("เกิดข้อผิดพลาดในการเชื่อมต่อเซิร์ฟเวอร์: $e");
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final borderStyle = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: Color(0xFFDBDBDB)),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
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

      // เช็กสถานะถ้ากำลังโหลดให้หมุนๆ ถ้าเสร็จแล้วค่อยโชว์หน้าฟอร์ม
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  Column(
                    children: [
                      const Center(
                        child: Text(
                          "แก้ไขโปรไฟล์",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF5D5D5D),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton(
                          onPressed: isSubmitting ? null : deleteCustomer,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: Color(0xFFE57373),
                              width: 1.2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                          ),
                          child: const Text(
                            "ลบบัญชี",
                            style: TextStyle(
                              color: Color(0xFFE57373),
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "ชื่อจริง นามสกุล",
                      style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      enabledBorder: borderStyle,
                      focusedBorder: borderStyle,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "เบอร์โทรศัพท์",
                      style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      enabledBorder: borderStyle,
                      focusedBorder: borderStyle,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "อีเมล",
                      style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      enabledBorder: borderStyle,
                      focusedBorder: borderStyle,
                    ),
                  ),
                  const SizedBox(height: 45),
                  SizedBox(
                    width: 160,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: isSubmitting ? null : updateCustomer,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF82B1EC),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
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
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }
}
