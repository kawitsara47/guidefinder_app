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

  // ฟังก์ชันสำหรับใส่ขีดให้เบอร์โทรศัพท์ (รองรับเบอร์มือถือไทย 10 หลัก)
  String formatPhoneNumber(String phone) {
    // ลบตัวอักษรหรือช่องว่างที่ไม่ใช่ตัวเลขออกก่อน
    String cleaned = phone.replaceAll(RegExp(r'\D'), '');
    
    if (cleaned.length == 10) {
      // ฟอร์แมตเป็น XXX-XXX-XXXX
      return "${cleaned.substring(0, 3)}-${cleaned.substring(3, 6)}-${cleaned.substring(6)}";
    }
    
    return phone; // ถ้าหลักไม่ครบ 10 หลัก ให้ส่งค่าเดิมกลับไป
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
            
            // นำเบอร์โทรมาจัดฟอร์แมตใส่ขีดก่อนแสดงผลใน Controller
            String rawPhone = guide['guides_phonenumber'] ?? '';
            phoneCtrl.text = formatPhoneNumber(rawPhone);
            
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

 Future<void> deleteGuide() async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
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
              "คุณแน่ใจหรือไม่ที่จะลบไกด์นี้ ?",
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
                    onPressed: () => Navigator.pop(ctx, true), 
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
    final inputDecoration = const InputDecoration(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
        borderSide: BorderSide(color: Color(0xFFDBDBDB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
        borderSide: BorderSide(color: Color(0xFFE0E0E0)),
      ),
      filled: true,
      fillColor: Color(0xFFF5F5F5), 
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      "ข้อมูลโปรไฟล์ไกด์", 
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF5D5D5D),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton(
                      onPressed: isSubmitting ? null : deleteGuide,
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
                  const SizedBox(height: 15),

                  const Text(
                    "ชื่อจริง นามสกุล",
                    style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameCtrl, 
                    decoration: inputDecoration,
                    readOnly: true, 
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    "เบอร์โทรศัพท์",
                    style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: phoneCtrl,
                    decoration: inputDecoration,
                    readOnly: true, 
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    "อีเมล",
                    style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: emailCtrl,
                    decoration: inputDecoration,
                    readOnly: true, 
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
                    readOnly: true, 
                  ),
                  const SizedBox(height: 45),

                  Center(
                    child: SizedBox(
                      width: 160,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF82B1EC),
                          elevation: 0,
                        ),
                        child: const Text(
                          "ย้อนกลับ",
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