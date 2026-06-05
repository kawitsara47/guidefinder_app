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
                            color: const Color(0xFFD9D9D9),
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

                  // DELETE BUTTON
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

                  // NAME
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8, left: 2),
                      child: const Text(
                        "ชื่อจริง นามสกุล",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: Color(0xFF8CB1F3),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // PHONE
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8, left: 2),
                      child: const Text(
                        "เบอร์โทรศัพท์",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: TextField(
                      controller: phoneCtrl,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: Color(0xFF8CB1F3),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // EMAIL
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8, left: 2),
                      child: const Text(
                        "อีเมล",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: TextField(
                      controller: emailCtrl,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: Color(0xFF8CB1F3),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // FACEBOOK
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8, left: 2),
                      child: const Text(
                        "ช่องทางติดต่อ Facebook",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: TextField(
                      controller: facebookCtrl,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: Color(0xFF8CB1F3),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // LANGUAGE
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8, left: 2),
                      child: const Text(
                        "ภาษาที่สื่อสารได้",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: TextField(
                      controller: languageCtrl,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: Color(0xFF8CB1F3),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // PASSWORD
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8, left: 2),
                      child: const Text(
                        "รหัสผ่าน",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: TextField(
                      controller: passCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: Color(0xFF8CB1F3),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // CONFIRM PASSWORD
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8, left: 2),
                      child: const Text(
                        "ยืนยันรหัสผ่าน",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: TextField(
                      controller: confirmCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: Color(0xFF8CB1F3),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // SAVE BUTTON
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

  Future<void> fetchGuideData() async {
    if (_isDeleted) return;

    try {
      final userId = await Session.getUserId();

      if (userId == 0) {
        if (mounted) {
          setState(() => isPageLoading = false);
        }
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

        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    } catch (e) {
      print("Fetch Error: $e");

      if (mounted) {
        setState(() => isPageLoading = false);
      }
    }
  }

  Future<void> updateGuideProfile() async {
    setState(() => isSubmitting = true);

    try {
      final userId = await Session.getUserId();

      if (userId == 0) {
        showMsg("กรุณาล็อกอินใหม่");
        return;
      }

      var req = http.MultipartRequest(
        "PUT",
        Uri.parse(ApiEndpoints.updateGuideProfile(userId)),
      );

      req.fields['guides_name'] = nameCtrl.text;
      req.fields['guides_phonenumber'] = phoneCtrl.text;
      req.fields['guides_email'] = emailCtrl.text;
      req.fields['guides_facebook'] = facebookCtrl.text;
      req.fields['guides_language'] = languageCtrl.text;

      if (passCtrl.text.isNotEmpty) {
        if (passCtrl.text != confirmCtrl.text) {
          showMsg("รหัสผ่านไม่ตรงกัน");
          return;
        }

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

      final res = await req.send();

      if (res.statusCode == 200) {
        showMsg("บันทึกสำเร็จ");
        fetchGuideData();
      } else {
        showMsg("อัปเดตไม่สำเร็จ (${res.statusCode})");
      }
    } catch (e) {
      showMsg("เกิดข้อผิดพลาด: $e");
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  Future<void> deleteGuideAccount() async {
    final TextEditingController inputCtrl = TextEditingController();

    final confirm = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.0),
        ),
        clipBehavior: Clip.antiAlias,
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
        child: Container(
          width: MediaQuery.of(ctx).size.width * 0.85,
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "คุณแน่ใจหรือไม่ที่จะลบบัญชีนี้ ?",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  "การลบนี้ไม่สามารถย้อนกลับได้",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE2574C), width: 1.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          "ยกเลิก",
                          style: TextStyle(
                            color: Color(0xFFE2574C),
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8CB1F3),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          "ตกลง",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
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
      ),
    );

    // เก็บค่าข้อความก่อนทำลาย Controller
    String deleteReason = inputCtrl.text.trim();
    inputCtrl.dispose(); 

    if (confirm != true) return;

    try {
      final userId = await Session.getUserId();

      if (userId == 0) {
        showMsg("ไม่พบรหัสผู้ใช้งาน กรุณาล็อกอินใหม่");
        return;
      }

      // 🛠️ ปรับการส่งข้อมูลให้มีประสิทธิภาพมากขึ้น: แนบ Headers และ Body เหตุผลการลบเผื่อหลังบ้านเรียกตรวจ
      final res = await http.delete(
        Uri.parse(ApiEndpoints.deleteGuideProfile(userId)),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "reason": deleteReason, 
        }),
      );

      print("[Delete API Status]: ${res.statusCode}");
      print("[Delete API Body]: ${res.body}");

      if (res.statusCode >= 200 && res.statusCode < 300) {
        // ล้างข้อมูล SharedPreferences และ Session ออกให้หมดเมื่อลบบัญชีสำเร็จ
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        await Session.logout(); 

        if (!mounted) return;

        // ดันผู้ใช้ออกจากระบบกลับไปหน้า Login ทันที
       Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const Login()),
          (route) => false, // ล้างหน้าจอก่อนหน้าทั้งหมดทิ้ง ป้องกันการกด Back กลับมา
        );
      } else {
        // หากลบไม่สำเร็จ จะทำการแปลงข้อความ Error จากหลังบ้านมาแสดงให้รู้จุดบกพร่องชัดเจน
        String errorMsg = "ลบไม่สำเร็จ";
        try {
          final resData = jsonDecode(res.body);
          if (resData['message'] != null) {
            errorMsg = resData['message'];
          }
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