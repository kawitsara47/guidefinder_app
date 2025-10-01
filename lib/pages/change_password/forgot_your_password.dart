import 'package:flutter/material.dart';
import 'package:guide_finder_application/pages/register/homepage.dart';

class Forgot_Your_Password extends StatefulWidget {
  const Forgot_Your_Password({super.key});

  @override
  State<Forgot_Your_Password> createState() => _ForgotYourPasswordState();
}

class _ForgotYourPasswordState extends State<Forgot_Your_Password> {
  final TextEditingController emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    
    final screenHeight = MediaQuery.of(context).size.height;
    

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: screenHeight, 
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                color: const Color(0xfffafafa),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
                  child: Column(
                    mainAxisSize: MainAxisSize.min, // ให้ Card สูงตามเนื้อหา
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      const Text(
                        'ลืมรหัสผ่าน',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3629B7),
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'รีเซ็ตรหัสผ่าน?',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 7),
                      const Text(
                        'กรอกอีเมลของคุณแล้วเราจะส่งลิงก์สำหรับตั้งค่ารหัสผ่านใหม่ให้คุณ โปรดป้อนข้อมูลของคุณเพื่อรับลิงก์รีเซ็ตรหัสผ่าน',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xff343434),
                        ),
                      ),
                      const SizedBox(height: 40),
                      const Text(
                        'ป้อนที่อยู่อีเมล',
                        style: TextStyle(
                          color: Color(0xff616161),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 40,
                        child: TextField(
                          controller: emailController,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: const BorderSide(
                                color: Color(0xff343434),
                                width: 1,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: const BorderSide(
                                color: Color(0xffcfd8dc),
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      Center(
                        child: SizedBox(
                          width: 150,
                          height: 40,
                          child: ElevatedButton(
                            onPressed: () {
                              // TODO: เพิ่มฟังก์ชันส่งอีเมล reset
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff71B1F2),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: const Text(
                              'ขั้นตอนต่อไป',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
