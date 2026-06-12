import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // สำหรับเรียกใช้งาน TextInputFormatter
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:guide_finder_application/pages/register/login.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';

class EditProfilePage extends StatefulWidget {
  final int userId;
  const EditProfilePage({super.key, required this.userId});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

// ✅ คลาสจัดฟอร์แมตเบอร์โทรศัพท์แบบเสถียร (0xx-xxx-xxxx) ล้างค่าแล้วจัดโครงสร้างใหม่หมดตอนพิมพ์/ลบ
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

class _EditProfilePageState extends State<EditProfilePage> {
  File? imageFile;
  String? imageUrl;

  bool loading = true;
  bool submitting = false;

  final picker = ImagePicker();

  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();

  // ตัวแปรควบคุมการเปิด/ปิดตาของทั้ง 2 ช่องรหัสผ่าน
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    fetchUser();
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmCtrl.dispose();
    super.dispose();
  }

  void showMessage(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ✅ ฟังก์ชันช่วยแปลงข้อมูลเบอร์โทรศัพท์ดิบจาก API ให้มีขีดคั่นเมื่อนำมาแสดงผลในช่องพิมพ์ครั้งแรก
  String formatPhoneNumber(String phone) {
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    
    if (cleanPhone.length >= 10) {
      return "${cleanPhone.substring(0, 3)}-${cleanPhone.substring(3, 6)}-${cleanPhone.substring(6, 10)}";
    } else if (cleanPhone.length > 3 && cleanPhone.length <= 6) {
      return "${cleanPhone.substring(0, 3)}-${cleanPhone.substring(3)}";
    } else if (cleanPhone.length > 6) {
      return "${cleanPhone.substring(0, 3)}-${cleanPhone.substring(3, 6)}-${cleanPhone.substring(6)}";
    }
    return cleanPhone;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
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
      endDrawer: Drawer(
        child: Container(
          color: const Color(0xFF8BB5F1),
          child: SafeArea(
            child: ListView(
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  title: const Text(
                    "ออกจากระบบ",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  onTap: logout,
                ),
              ],
            ),
          ),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 25),
                  const Text(
                    "แก้ไขโปรไฟล์",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF555555),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // ================= IMAGE & DELETE BUTTON =================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const SizedBox(width: 80),
                      Expanded(
                        child: Center(
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFCCCCCC),
                                  borderRadius: BorderRadius.circular(36),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(36),
                                  child: imageFile != null
                                      ? Image.file(
                                          imageFile!,
                                          fit: BoxFit.cover,
                                        )
                                      : (imageUrl != null &&
                                            imageUrl!.isNotEmpty)
                                      ? Image.network(
                                          imageUrl!,
                                          fit: BoxFit.cover,
                                        )
                                      : const Icon(
                                          Icons.person,
                                          size: 85,
                                          color: Colors.white,
                                        ),
                                ),
                              ),
                              Positioned(
                                bottom: -5,
                                right: -5,
                                child: GestureDetector(
                                  onTap: pickImage,
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF72A4E8),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.edit,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      OutlinedButton(
                        onPressed: confirmDeleteAccount,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE07A5F)),
                          minimumSize: const Size(85, 32),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          "ลบบัญชี",
                          style: TextStyle(
                            color: Color(0xFFE07A5F),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // NAME
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(top: 14, bottom: 6),
                      child: Text(
                        "ชื่อจริง นามสกุล",
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 48,
                    child: TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFFAFAFA),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0E0E0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFF8BB5F1),
                          ),
                        ),
                      ),
                      // บล็อกแป้นพิมพ์ชื่อ: ให้กรอกได้เฉพาะตัวอักษรไทย อังกฤษ และเว้นวรรค
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Zก-์\s]')),
                      ],
                    ),
                  ),

                  // PHONE
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(top: 14, bottom: 6),
                      child: Text(
                        "เบอร์โทรศัพท์",
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 48,
                    child: TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        hintText: "0xx-xxx-xxxx",
                        filled: true,
                        fillColor: const Color(0xFFFAFAFA),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0E0E0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFF8BB5F1),
                          ),
                        ),
                      ),
                      // เรียกใช้งาน Formatter ตัวเสถียร
                      inputFormatters: [
                        ThaiPhoneInputFormatter(),
                      ],
                    ),
                  ),

                  // EMAIL
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(top: 14, bottom: 6),
                      child: Text(
                        "อีเมล",
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 48,
                    child: TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: "example@gmail.com",
                        filled: true,
                        fillColor: const Color(0xFFFAFAFA),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0E0E0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFF8BB5F1),
                          ),
                        ),
                      ),
                      // บล็อกแป้นพิมพ์อีเมล: ป้องกันไม่ให้มีช่องว่างเด็ดขาด
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp(r'\s')),
                      ],
                    ),
                  ),

                  // PASSWORD
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(top: 14, bottom: 6),
                      child: Text(
                        "รหัสผ่าน",
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 52,
                    child: TextField(
                      controller: passwordCtrl,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFFAFAFA),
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
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0E0E0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFF8BB5F1),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // CONFIRM PASSWORD
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(top: 14, bottom: 6),
                      child: Text(
                        "ยืนยันรหัสผ่าน",
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 52,
                    child: TextField(
                      controller: confirmCtrl,
                      obscureText: _obscureConfirmPassword,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFFAFAFA),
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
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0E0E0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFF8BB5F1),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // SUBMIT BUTTON
                  SizedBox(
                    width: 160,
                    height: 44,
                    child: TextButton(
                      onPressed: submitting ? null : updateProfile,
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFF7FA9E9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: submitting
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
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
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

  Future<void> fetchUser() async {
    try {
      final res = await http.get(
        Uri.parse(ApiEndpoints.getProfile(widget.userId)),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body)['data'];
        setState(() {
          nameCtrl.text = (data['cus_name'] ?? '').toString().trim();
          
          // ✅ ล้างช่องว่างที่แฝงมา และสั่งแปลงเบอร์โทรศัพท์ให้มีขีดคั่นก่อนนำเข้า Controller
          String rawPhone = (data['cus_phonenumber'] ?? '').toString().trim();
          phoneCtrl.text = formatPhoneNumber(rawPhone);

          emailCtrl.text = (data['cus_email'] ?? '').toString().trim();
          imageUrl = data['cus_imageprofile'];
          loading = false;
        });
      } else {
        showMessage("ไม่สามารถดึงข้อมูลโปรไฟล์ได้");
      }
    } catch (e) {
      showMessage("เกิดข้อผิดพลาดในการเชื่อมต่อเครือข่าย");
    }
  }

  Future<void> updateProfile() async {
    final name = nameCtrl.text.trim();
    final rawPhone = phoneCtrl.text.trim();
    final email = emailCtrl.text.trim();

    if (name.isEmpty || rawPhone.isEmpty || email.isEmpty) {
      showMessage("กรุณากรอกข้อมูล ชื่อ เบอร์โทร และอีเมลให้ครบถ้วน");
      return;
    }

    // ตรวจเช็กรูปแบบชื่อจริง นามสกุล (ห้ามมีเลข)
    final namePattern = RegExp(r'^[a-zA-Zก-์\s]+$');
    if (!namePattern.hasMatch(name)) {
      showMessage("ชื่อจริง นามสกุล ต้องเป็นตัวอักษรเท่านั้น");
      return;
    }

    // ตรวจสอบเบอร์โทรต้องมีตัวเลขดิบครบ 10 หลักพอดี
    final cleanPhone = rawPhone.replaceAll(RegExp(r'\D'), '');
    if (cleanPhone.length != 10) {
      showMessage("กรุณากรอกเบอร์โทรศัพท์ให้ครบ 10 หลัก");
      return;
    }

    // ดักตรวจรูปแบบอีเมล ให้ยอมรับเฉพาะ @gmail.com เท่านั้น
    final gmailPattern = RegExp(r'^[\w-\.]+@gmail\.com$');
    if (!gmailPattern.hasMatch(email.toLowerCase())) {
      showMessage("กรุณากรอกอีเมลที่ใช้เฉพาะ @gmail.com เท่านั้น");
      return;
    }

    if (passwordCtrl.text.isNotEmpty || confirmCtrl.text.isNotEmpty) {
      if (passwordCtrl.text != confirmCtrl.text) {
        showMessage("รหัสผ่านและการยืนยันรหัสผ่านไม่ตรงกัน!");
        return;
      }
      if (passwordCtrl.text.length < 6) {
        showMessage("รหัสผ่านต้องมีความยาวอย่างน้อย 6 ตัวอักษร");
        return;
      }
    }

    setState(() => submitting = true);

    try {
      final req = http.MultipartRequest(
        "PUT",
        Uri.parse(ApiEndpoints.updateCustomerProfile(widget.userId)),
      );

      req.fields['cus_name'] = name;
      req.fields['cus_phonenumber'] = cleanPhone; // ส่งตัวเลขดิบ 10 หลักไม่มีขีดเข้าเซิร์ฟเวอร์
      req.fields['cus_email'] = email.toLowerCase();

      if (passwordCtrl.text.isNotEmpty) {
        req.fields['cus_password'] = passwordCtrl.text;
        req.fields['confirm_password'] = confirmCtrl.text; 
      }

      if (imageFile != null) {
        req.files.add(
          await http.MultipartFile.fromPath(
            'cus_imageprofile',
            imageFile!.path,
          ),
        );
      }

      final streamedResponse = await req.send();
      final response = await http.Response.fromStream(streamedResponse);

      setState(() => submitting = false);

      if (response.statusCode == 200 || response.statusCode == 201) {
        showMessage("บันทึกการแก้ไขโปรไฟล์สำเร็จ");
        passwordCtrl.clear();
        confirmCtrl.clear();
        fetchUser();
      } else {
        String errorMessage = "แก้ไขโปรไฟล์ไม่สำเร็จ กรุณาลองใหม่อีกครั้ง";
        try {
          final data = jsonDecode(response.body);
          if (data["message"] != null) {
            errorMessage = data["message"];
          }
        } catch (_) {}
        
        showMessage(errorMessage);
      }
    } catch (e) {
      setState(() => submitting = false);
      showMessage("เกิดข้อผิดพลาดในการเชื่อมต่อเซิร์ฟเวอร์");
    }
  }

  Future<void> confirmDeleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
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
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "การลบนี้ไม่สามารถย้อนกลับได้",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext, false);
                        },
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
                        onPressed: () {
                          Navigator.pop(dialogContext, true);
                        },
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

  try {
    final url = ApiEndpoints.deleteCustomer(widget.userId);

    print("DELETE URL : $url");

    final res = await http.delete(
      Uri.parse(url),
      headers: {
        "Content-Type": "application/json",
      },
    );

    print("STATUS : ${res.statusCode}");
    print("BODY : ${res.body}");

    if (res.statusCode == 200) {
      await logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const Login(),
        ),
        (route) => false,
      );
    } else {
      String errorMessage = "ไม่สามารถลบบัญชีได้";

      try {
        final data = jsonDecode(res.body);

        if (data["message"] != null) {
          errorMessage = data["message"];
        }
      } catch (_) {}

      showMessage(errorMessage);
    }
  } catch (e) {
    print("DELETE ERROR : $e");
    showMessage("เกิดข้อผิดพลาด: $e");
  }
}

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => imageFile = File(picked.path));
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const Login()),
      (route) => false,
    );
  }
}