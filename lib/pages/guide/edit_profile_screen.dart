import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final facebookCtrl = TextEditingController();
  final languageCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();

  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool isPageLoading = true;
  bool isSubmitting = false;

  bool _isDeleted = false; // ตัวแปรล็อกสถานะเมื่อบัญชีถูกลบไปแล้ว

  String? currentImageUrl;
  File? imageFile;

  @override
  void initState() {
    super.initState();
    fetchGuideData();
  }

  // ล้างหน่วยความจำเมื่อปิดหน้าจอ ป้องกัน Memory Leak
  @override
  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
    facebookCtrl.dispose();
    languageCtrl.dispose();
    passCtrl.dispose();
    confirmCtrl.dispose();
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
      body: isPageLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    "แก้ไขโปรไฟล์",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 25),

                  // PROFILE IMAGE
                  Center(
                    child: Stack(
                      children: [
                        Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFD9D9D9,
                            ), // แก้ไขโค้ดสีที่เคย Error เรียบร้อยครับ
                            borderRadius: BorderRadius.circular(35),
                            image: imageFile != null
                                ? DecorationImage(
                                    image: FileImage(imageFile!),
                                    fit: BoxFit.cover,
                                  )
                                : (currentImageUrl != null
                                      ? DecorationImage(
                                          image: NetworkImage(currentImageUrl!),
                                          fit: BoxFit.cover,
                                        )
                                      : null),
                          ),
                          child: (currentImageUrl == null && imageFile == null)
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
                            onTap: pickImage,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: const BoxDecoration(
                                color: Color(0xFF8CB1F3),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ปุ่มลบบัญชี (ย้ายมาขวาบนตาม UI)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Transform.translate(
                      offset: const Offset(0, -15),
                      child: OutlinedButton(
                        onPressed: deleteGuideAccount,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: Color(0xFFE2574C),
                            width: 1,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          "ลบบัญชี",
                          style: TextStyle(
                            color: Color(0xFFE2574C),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  _buildLabel("ชื่อจริง นามสกุล"),
                  _field(nameCtrl),

                  _buildLabel("เบอร์โทรศัพท์"),
                  _field(phoneCtrl),

                  _buildLabel("อีเมล"),
                  _field(emailCtrl),

                  _buildLabel("ช่องทางติดต่อ Facebook"),
                  _field(facebookCtrl),

                  _buildLabel("ภาษาที่สื่อสารได้ (เลือกภาษาที่สื่อสารได้)"),
                  _field(languageCtrl),

                  _buildLabel("รหัสผ่าน"),
                  _field(passCtrl, isPass: true),

                  _buildLabel("ยืนยันรหัสผ่าน"),
                  _field(confirmCtrl, isPass: true),

                  const SizedBox(height: 30),

                  // ปุ่มยืนยัน
                  SizedBox(
                    width: 160,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: isSubmitting ? null : updateGuideProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8CB1F3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: isSubmitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "ยืนยัน",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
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

  Widget _buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 2),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 15,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, {bool isPass = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextField(
        controller: ctrl,
        obscureText:
            isPass, // ซ่อนข้อความถ้ารหัสผ่านตามดีไซน์ UI (ไม่มีไอคอนตา)
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Color(0xFF8CB1F3), width: 1.5),
          ),
        ),
      ),
    );
  }

  // ================= API (คงเดิมทั้งหมด) =================

  Future<void> fetchGuideData() async {
    if (_isDeleted) return;

    try {
      // ดึง userId ผ่านคลาส Session
      final userId = await Session.getUserId();

      if (userId == 0) {
        if (mounted) setState(() => isPageLoading = false);
        return;
      }

      final res = await http.get(Uri.parse(ApiEndpoints.getGuideById(userId)));

      if (_isDeleted || !mounted) return;

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body)['data'];
        setState(() {
          nameCtrl.text = data['guides_name'] ?? '';
          phoneCtrl.text = data['guides_phonenumber'] ?? '';
          emailCtrl.text = data['guides_email'] ?? '';
          facebookCtrl.text = data['guides_facebook'] ?? '';
          languageCtrl.text = data['guides_language'] ?? '';
          currentImageUrl = data['guides_imageprofile'];
          isPageLoading = false;
        });
      } else {
        // 💡 ถ้า Server บอกว่าหาไม่เจอ (เช่น โดนลบไปแล้ว) ให้เด้งออกไปหน้า Login เลย
        if (mounted) {
          showMsg("ไม่พบข้อมูลผู้ใช้งานในระบบ (ข้อมูลอาจถูกลบไปแล้ว)");
          await Session.logout();
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/login',
            (route) => false,
          );
        }
      }
    } catch (e) {
      print("Fetch Error: $e");
      if (mounted) setState(() => isPageLoading = false);
    }
  }

  Future<void> updateGuideProfile() async {
    setState(() => isSubmitting = true);

    try {
      // 1. เปลี่ยนมาดึง userId ผ่าน Session class ที่ปลอดภัยกว่า
      final userId = await Session.getUserId();

      if (userId == 0) {
        showMsg("ไม่พบรหัสผู้ใช้ กรุณาล็อกอินใหม่");
        return;
      }

      var req = http.MultipartRequest(
        "PUT",
        Uri.parse(ApiEndpoints.updateGuideProfile(userId)),
      );

      // --- ส่วนนี้คือโค้ดเซ็ตฟิลด์เดิมของคุณทั้งหมดครับ ---
      req.fields['guides_name'] = nameCtrl.text;
      req.fields['guides_phonenumber'] = phoneCtrl.text;
      req.fields['guides_email'] = emailCtrl.text;
      req.fields['guides_facebook'] = facebookCtrl.text;
      req.fields['guides_language'] = languageCtrl.text;

      if (passCtrl.text.isNotEmpty && passCtrl.text == confirmCtrl.text) {
        req.fields['guides_password'] = passCtrl.text;
      }

      if (imageFile != null) {
        req.files.add(
          await http.MultipartFile.fromPath(
            'guides_imageprofile',
            imageFile!.path,
          ),
        );
      }
      // --------------------------------------------------

      final res = await req.send();

      if (res.statusCode == 200) {
        showMsg("บันทึกสำเร็จ");
        fetchGuideData(); // ดึงข้อมูลใหม่มาแสดงบนหน้าจอ
      } else {
        showMsg("อัปเดตไม่สำเร็จ (Status: ${res.statusCode})");
      }
    } catch (e) {
      showMsg("เกิดข้อผิดพลาดในการเชื่อมต่อ: $e");
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  Future<void> deleteGuideAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("ยืนยันลบบัญชี"),
        content: const Text("ลบแล้วไม่สามารถกู้คืนได้"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("ยกเลิก"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("ลบ"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt("user_id");

      if (userId == null) {
        showMsg("ไม่พบรหัสผู้ใช้งาน (User ID เป็น null)");
        return;
      }

      final res = await http.delete(
        Uri.parse(ApiEndpoints.deleteGuideProfile(userId)),
      );

      print("Status Code: ${res.statusCode}");
      print("Response Body: ${res.body}");

      if (res.statusCode >= 200 && res.statusCode < 300) {
        await prefs.clear();

        if (!mounted) return;

        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      } else {
        showMsg("ลบไม่สำเร็จ (Server ตอบกลับมาด้วยรหัส: ${res.statusCode})");
      }
    } catch (e) {
      print("Error detail: $e");
      showMsg("เกิดข้อผิดพลาด: $e");
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);

    if (file != null) {
      setState(() => imageFile = File(file.path));
    }
  }

  void showMsg(String msg) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }
}
