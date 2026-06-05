import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:guide_finder_application/config/apiendpoint.dart';

class EditProfileGuidePage extends StatefulWidget {
  final int guideId;
  const EditProfileGuidePage({super.key, required this.guideId});

  @override
  State<EditProfileGuidePage> createState() => _EditProfileGuidePageState();
}

class _EditProfileGuidePageState extends State<EditProfileGuidePage> {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final facebookCtrl = TextEditingController();

  bool isLoading = true;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    loadGuide();
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
    facebookCtrl.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> loadGuide() async {
    try {
      final res = await http.get(
        Uri.parse(ApiEndpoints.getGuideById(widget.guideId)),
      );
      if (res.statusCode == 200) {
        final guide = jsonDecode(res.body)['data'] ?? jsonDecode(res.body);
        if (mounted) {
          setState(() {
            nameCtrl.text = guide['guides_name'] ?? '';
            phoneCtrl.text = guide['guides_phonenumber'] ?? '';
            emailCtrl.text = guide['guides_email'] ?? '';
            facebookCtrl.text = guide['guides_facebook'] ?? '';
            isLoading = false;
          });
        }
      } else {
        showMessage("ไม่สามารถดึงข้อมูลโปรไฟล์ได้");
      }
    } catch (e) {
      showMessage("เกิดข้อผิดพลาดในการเชื่อมต่อเครือข่าย");
    }
  }

  Future<void> updateGuide() async {
    final name = nameCtrl.text.trim();
    final phone = phoneCtrl.text.trim();
    final email = emailCtrl.text.trim();
    final facebook = facebookCtrl.text.trim();

    if (name.isEmpty || phone.isEmpty || email.isEmpty || facebook.isEmpty) {
      showMessage("กรุณากรอกข้อมูลให้ครบถ้วน");
      return;
    }

    setState(() => isSubmitting = true);
    try {
      final res = await http.put(
        Uri.parse(ApiEndpoints.updateGuide(widget.guideId)),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "guides_name": name,
          "guides_phonenumber": phone,
          "guides_email": email,
          "guides_facebook": facebook,
        }),
      );

      if (res.statusCode == 200) {
        showMessage(jsonDecode(res.body)["message"] ?? "แก้ไขสำเร็จ");
        if (mounted) Navigator.pop(context, true);
      } else {
        showMessage("แก้ไขไม่สำเร็จ");
      }
    } catch (e) {
      showMessage("เกิดข้อผิดพลาด: $e");
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  Future<void> deleteGuide() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("คุณแน่ใจหรือไม่ที่จะลบไกด์นี้ ?"),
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
      final res = await http.delete(
        Uri.parse(ApiEndpoints.deleteGuideByadmin(widget.guideId)),
      );
      if (res.statusCode == 200) {
        showMessage("ลบสำเร็จ");
        if (mounted) Navigator.pop(context, true);
      } else {
        showMessage("ลบไม่สำเร็จ");
      }
    } catch (e) {
      showMessage("เกิดข้อผิดพลาด: $e");
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ย้ายสไตล์ขอบมารวมไว้ที่เดียวสั้นๆ
    final inputDecoration = const InputDecoration(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
        borderSide: BorderSide(color: Color(0xFFDBDBDB)),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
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
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment
                    .start, // ให้ชิดซ้ายทั้งหมด ไม่ต้องใช้ Align ครอบทีละตัว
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

                  // ปุ่มลบบัญชี ขยับมาชิดขวาด้วยแถว Row แบบเรียบง่าย
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: isSubmitting ? null : deleteGuide,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE58A73)),
                        ),
                        child: const Text(
                          "ลบบัญชี",
                          style: TextStyle(color: Color(0xFFE58A73)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  // ฟอร์มกรอกข้อมูลแบบเขียนตรงๆ (Linear) สั้นกระชับ ไม่ง้อฟังก์ชันเสริม
                  const Text(
                    "ชื่อจริง นามสกุล",
                    style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  TextField(controller: nameCtrl, decoration: inputDecoration),
                  const SizedBox(height: 24),

                  const Text(
                    "เบอร์โทรศัพท์",
                    style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: inputDecoration,
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    "อีเมล",
                    style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: inputDecoration,
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    "ช่องทางติดต่อ Facebook",
                    style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: facebookCtrl,
                    decoration: inputDecoration,
                  ),
                  const SizedBox(height: 45),

                  // ปุ่มยืนยันอยู่ตรงกลาง
                  Center(
                    child: SizedBox(
                      width: 160,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: isSubmitting ? null : updateGuide,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF82B1EC),
                          elevation: 0,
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
                  ),
                ],
              ),
            ),
    );
  }
}
