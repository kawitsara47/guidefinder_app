import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/register/login.dart';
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

  bool isPageLoading = true;
  bool isSubmitting = false;
  bool _isDeleted = false;

  String? currentImageUrl;
  File? imageFile;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    fetchGuideData();
  }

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

  // ✅ ปรับดีไซน์ให้เป็นแถบสีดำเต็มขอบ เหมือนในรูปหน้าสมัครสมาชิกเป๊ะๆ
  void showMsg(String msg) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).clearSnackBars(); // เคลียร์บาร์เก่าออกก่อน

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(
            fontSize: 15, 
            color: Colors.white, 
            fontWeight: FontWeight.w400, 
          ),
        ),
        backgroundColor: Colors.black, 
        behavior: SnackBarBehavior.fixed, 
        duration: const Duration(seconds: 3),
      ),
    );
  }

 
  Future<void> updateGuideProfile() async {
    if (nameCtrl.text.trim().isEmpty) {
      showMsg('กรุณากรอกข้อมูลให้ครบ'); // หรือ 'กรุณากรอกข้อมูล: ชื่อจริง นามสกุล'
      return;
    }
    if (phoneCtrl.text.trim().isEmpty) {
      showMsg('กรุณากรอกข้อมูลให้ครบ');
      return;
    }
    if (emailCtrl.text.trim().isEmpty) {
      showMsg('กรุณากรอกข้อมูลให้ครบ');
      return;
    }
    if (facebookCtrl.text.trim().isEmpty) {
      showMsg('กรุณากรอกข้อมูลให้ครบ');
      return;
    }
    if (languageCtrl.text.trim().isEmpty) {
      showMsg('กรุณากรอกข้อมูลให้ครบ');
      return;
    }

    if (passCtrl.text.isNotEmpty) {
      if (passCtrl.text != confirmCtrl.text) {
        showMsg('รหัสผ่านใหม่และรหัสผ่านยืนยันไม่ตรงกัน');
        return;
      }
    }

    setState(() => isSubmitting = true);

    try {
      final userId = await Session.getUserId();

      if (userId == 0) {
        setState(() => isSubmitting = false);
        showMsg('กรุณาล็อกอินใหม่');
        return;
      }

      var req = http.MultipartRequest(
        "PUT",
        Uri.parse(ApiEndpoints.updateGuideProfile(userId)),
      );

      req.fields['guides_name'] = nameCtrl.text.trim();
      req.fields['guides_phonenumber'] = phoneCtrl.text.trim();
      req.fields['guides_email'] = emailCtrl.text.trim();
      req.fields['guides_facebook'] = facebookCtrl.text.trim();
      req.fields['guides_language'] = languageCtrl.text.trim();

      if (passCtrl.text.isNotEmpty) {
        req.fields['guides_password'] = passCtrl.text;
        req.fields['confirm_password'] = confirmCtrl.text;
      }

      if (imageFile != null) {
        req.files.add(
          await http.MultipartFile.fromPath(
            'guides_imageprofile',
            imageFile!.path,
          ),
        );
      }

      final streamedRes = await req.send();
      final res = await http.Response.fromStream(streamedRes);

      if (res.statusCode == 200) {
        showMsg("บันทึกสำเร็จ");
        fetchGuideData();
        passCtrl.clear();
        confirmCtrl.clear();
      } else {
        String serverMsg = "อัปเดตไม่สำเร็จ";
        try {
          final resData = jsonDecode(res.body);
          if (resData['message'] != null) serverMsg = resData['message'];
        } catch (_) {}
        
        showMsg("$serverMsg (${res.statusCode})");
      }
    } catch (e) {
      showMsg("เกิดข้อผิดพลาด: $e");
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  Future<void> fetchGuideData() async {
    if (_isDeleted) return;

    try {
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
        showMsg("ไม่พบข้อมูลผู้ใช้งาน");
        await Session.logout();
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    } catch (e) {
      print("Fetch Error: $e");
      if (mounted) setState(() => isPageLoading = false);
    }
  }

  Future<void> deleteGuideAccount() async {
    final TextEditingController inputCtrl = TextEditingController();

    final confirm = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22.0)),
        backgroundColor: Colors.white,
        child: Container(
          width: MediaQuery.of(ctx).size.width * 0.85,
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("คุณแน่ใจหรือไม่ที่จะลบบัญชีนี้ ?", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 6),
                const Text("การลบนี้ไม่สามารถย้อนกลับได้", style: TextStyle(fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE2574C), width: 1.2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text("ยกเลิก", style: TextStyle(color: Color(0xFFE2574C), fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8CB1F3),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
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
      ),
    );

    String deleteReason = inputCtrl.text.trim();
    inputCtrl.dispose();

    if (confirm != true) return;

    try {
      final userId = await Session.getUserId();
      if (userId == 0) {
        showMsg("ไม่พบรหัสผู้ใช้งาน กรุณาล็อกอินใหม่");
        return;
      }

      final res = await http.delete(
        Uri.parse(ApiEndpoints.deleteGuideProfile(userId)),
        headers: {"Content-Type": "application/json", "Accept": "application/json"},
        body: jsonEncode({"reason": deleteReason}),
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        await Session.logout();
        if (!mounted) return;
        setState(() => _isDeleted = true);
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const Login()), (route) => false);
      } else {
        String errorMsg = "ลบไม่สำเร็จ";
        try {
          final resData = jsonDecode(res.body);
          if (resData['message'] != null) errorMsg = resData['message'];
        } catch (_) {}
        showMsg("$errorMsg (รหัส: ${res.statusCode})");
      }
    } catch (e) {
      showMsg("เกิดข้อผิดพลาดในการเชื่อมต่อ: $e");
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      setState(() {
        imageFile = File(file.path);
      });
    }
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
            child: const Text('GuideFinderApp', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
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
                  const Text("แก้ไขโปรไฟล์", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 25),

                  Center(
                    child: Stack(
                      children: [
                        Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD9D9D9),
                            borderRadius: BorderRadius.circular(35),
                            image: imageFile != null
                                ? DecorationImage(image: FileImage(imageFile!), fit: BoxFit.cover)
                                : (currentImageUrl != null ? DecorationImage(image: NetworkImage(currentImageUrl!), fit: BoxFit.cover) : null),
                          ),
                          child: (currentImageUrl == null && imageFile == null) ? const Icon(Icons.person, size: 75, color: Colors.white) : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: pickImage,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: const BoxDecoration(color: Color(0xFF8CB1F3), shape: BoxShape.circle),
                              child: const Icon(Icons.edit, color: Colors.white, size: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: Transform.translate(
                      offset: const Offset(0, -15),
                      child: OutlinedButton(
                        onPressed: deleteGuideAccount,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE2574C), width: 1),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text("ลบบัญชี", style: TextStyle(color: Color(0xFFE2574C), fontSize: 14, fontWeight: FontWeight.w500)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                  buildLabel("ชื่อจริง นามสกุล"),
                  buildTextField(nameCtrl),
                  buildLabel("เบอร์โทรศัพท์"),
                  buildTextField(phoneCtrl),
                  buildLabel("อีเมล"),
                  buildTextField(emailCtrl),
                  buildLabel("ช่องทางติดต่อ Facebook"),
                  buildTextField(facebookCtrl),
                  buildLabel("ภาษาที่สื่อสารได้"),
                  buildTextField(languageCtrl),

                  buildLabel("รหัสผ่าน"),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: TextField(
                      controller: passCtrl,
                      obscureText: _obscurePassword,
                      decoration: buildInputDecoration().copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.grey),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                    ),
                  ),

                  buildLabel("ยืนยันรหัสผ่าน"),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: TextField(
                      controller: confirmCtrl,
                      obscureText: _obscureConfirmPassword,
                      decoration: buildInputDecoration().copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(_obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.grey),
                          onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: 160,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: isSubmitting ? null : updateGuideProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8CB1F3),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      child: isSubmitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("ยืนยัน", style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w500)),
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
    );
  }

  Widget buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 2),
        child: Text(text, style: const TextStyle(color: Colors.grey, fontSize: 15, fontWeight: FontWeight.w400)),
      ),
    );
  }

  Widget buildTextField(TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextField(
        controller: controller,
        decoration: buildInputDecoration(),
      ),
    );
  }

  InputDecoration buildInputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey.shade300, width: 1.2)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF8CB1F3), width: 1.5)),
    );
  }
}