import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/pages/change_password/forgot_your_password.dart';
import 'package:guide_finder_application/pages/super_admin/superadmin_manage_admin_screen.dart';
import 'package:http/http.dart' as http;

import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/customer/main_screen.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_detail.dart';
import 'package:guide_finder_application/pages/register/guide_or_customer.dart';
import 'package:guide_finder_application/pages/admin/user_management_screen.dart';

// 💡 นำเข้าหน้าตรวจสอบและส่งข้อมูลใหม่ของไกด์ที่นี่ (ปรับแก้โฟลเดอร์ path ให้ถูกต้องตามโปรเจกต์จริงของคุณนะครับ)
import 'package:guide_finder_application/pages/guide/guide_re_submit_screen.dart'; 

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLoading = false;
  bool _obscurePassword = true; 

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Column(
            children: [
              const SizedBox(height: 40),
              SizedBox(
                height: screenHeight * 0.75,
                child: Card(
                  color: Colors.white,
                  elevation: 5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ยินดีต้อนรับ',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1976D2),
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'กรุณาลงชื่อเข้าใช้บัญชีที่มีอยู่ของคุณ',
                          style: TextStyle(fontSize: 14, color: Colors.black),
                        ),
                        const SizedBox(height: 25),

                        TextField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            hintText: 'อีเมล',
                            prefixIcon: const Icon(Icons.email_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                    vertical: 15, horizontal: 10),
                          ),
                        ),

                        const SizedBox(height: 20),

                        TextField(
                          controller: passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            hintText: 'รหัสผ่าน',
                            prefixIcon: const Icon(Icons.lock_outline),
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
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                    vertical: 15, horizontal: 10),
                          ),
                        ),

                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ForgotYourPassword(),
                                ),
                              );
                            },
                            child: const Text(
                              'ลืมรหัสผ่าน',
                              style: TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () {
                                    login(
                                      emailController.text.trim(),
                                      passwordController.text.trim(),
                                    );
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff71B1F2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text(
                                    'เข้าสู่ระบบ',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'คุณยังไม่เป็นสมาชิกใช่หรือไม่? ',
                              style: TextStyle(color: Colors.black),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const Guide_or_customer(),
                                  ),
                                );
                              },
                              child: const Text(
                                'สมัครสมาชิก',
                                style: TextStyle(
                                  color: Color(0xFF5B51C5),
                                  fontWeight: FontWeight.bold,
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
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // ================= LOGIN =================
  Future<void> login(String email, String password) async {
    if (!email.toLowerCase().endsWith("@gmail.com")) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("❌ กรุณาใช้เฉพาะบัญชี @gmail.com เท่านั้นค่ะ"),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(ApiEndpoints.login),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final role = data['role'];
        final userId = data['user']['id'];

        await Session.saveLogin(userId: userId, role: role);

        if (!mounted) return;

        if (role == 'customers') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => MainScreen(userId: userId)),
          );
        } else if (role == 'superadmin') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const AdminManagementScreen()),
          );
        } else if (role == 'admin') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => UserManagementScreen(role: role)),
          );
        } else if (role == 'guide') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const CustomerBookingDetail()),
          );
        }
      } else {
        final serverMessage = data['message'] ?? "";
        if (!mounted) return;

        if (serverMessage == "REJECTED_GUIDE") {
          final userId = data['user']['id'];
          _showRejectedGuideDialog(context, userId);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data['message'] ?? "Login failed"),
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("เกิดข้อผิดพลาด"),
        ),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // ================= POPUP DIALOG FOR REJECTED GUIDE =================
  // ================= POPUP DIALOG FOR REJECTED GUIDE =================
  void _showRejectedGuideDialog(BuildContext context, int userId) {
    showDialog(
      context: context,
      barrierDismissible: false, 
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 28),
              const SizedBox(width: 10),
              // 🛠️ แก้ไขจุดที่ 1: ใส่ Expanded ครอบ Text หัวข้อ ป้องกันแถบลายเหลืองดำ (Overflow)
              Expanded(
                child: const Text(
                  'บัญชีของคุณยังไม่ผ่านการอนุมัติ',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  softWrap: true,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView( // ช่วยเซฟกรณีเปิดบนมือถือจอเล็กๆ ไม่ให้ล้นแนวตั้ง
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ขออภัยค่ะ แอดมินได้ตรวจสอบใบสมัครของคุณแล้ว พบว่าข้อมูลบางส่วนยังไม่ถูกต้องตามเงื่อนไข',
                  style: TextStyle(fontSize: 14, color: Colors.black87),
                ),
                const SizedBox(height: 15),
                
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '📌 สาเหตุส่วนใหญ่ที่อาจไม่ผ่าน:',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1976D2)),
                      ),
                      SizedBox(height: 6),
                      Text('• รูปภาพบัตรไกด์ / ใบอนุญาตธุรกิจ ไม่ชัดเจนหรือเบลอ', style: TextStyle(fontSize: 13, color: Colors.black54)),
                      Text('• ใบอนุญาตหมดอายุ หรือชื่อไม่ตรงกับใบสมัคร', style: TextStyle(fontSize: 13, color: Colors.black54)),
                      Text('• รูปโปรไฟล์ไม่เหมาะสม หรือข้อมูลบริการไม่ครบถ้วน', style: TextStyle(fontSize: 13, color: Colors.black54)),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  '💡 คุณสามารถตรวจสอบรายละเอียดเหตุผลเพิ่มเติมได้ใน "อีเมลของคุณ" จากนั้นกดปุ่มด้านล่างเพื่อเข้าไปแก้ไขข้อมูลและส่งตรวจอีกครั้งค่ะ',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.redAccent),
                ),
              ],
            ),
          ),
          actions: [
            // 🛠️ แก้ไขจุดที่ 2: ใช้ Row + Expanded จัดระเบียบปุ่มกดสองฝั่งให้พอดีกับหน้าจอ ไม่ดันทะลุขอบขวา
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(), 
                    child: const Text(
                      'ยกเลิก',
                      style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(); // ปิด Popup ก่อนเปลี่ยนหน้าจอ
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => GuideReSubmitScreen(userId: userId), 
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff71B1F2), 
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'ไปหน้าแก้ไขข้อมูล',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}