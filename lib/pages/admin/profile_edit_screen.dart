import 'package:flutter/material.dart';

class ProfileEditScreen extends StatefulWidget {
  final int userId; // รับ userId มาจากหน้า UserManagementScreen
  const ProfileEditScreen({super.key, required this.userId});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final emailCtrl = TextEditingController();

  @override
  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.grey),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'GuideFinderApp',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF4AC2D9),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            
            // หัวข้อหน้าจอ
            Text(
              "แก้ไขโปรไฟล์ (ID: ${widget.userId})",
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w500,
                color: Color(0xFF555555),
              ),
            ),
            
            const SizedBox(height: 10),

            // ปุ่มลบบัญชีด้านขวา
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                onPressed: () {
                  // TODO: ใส่ Logic สำหรับลบบัญชี
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFE76F51), width: 1.2),
                  minimumSize: const Size(100, 38),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  "ลบบัญชี",
                  style: TextStyle(
                    color: Color(0xFFE76F51),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // ช่องกรอก: ชื่อจริง นามสกุล
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "ชื่อจริง นามสกุล",
                style: TextStyle(color: Color(0xFFAAAAAA), fontSize: 16),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFCCCCCC)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFF7FA9E9)),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ช่องกรอก: เบอร์โทรศัพท์
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "เบอร์โทรศัพท์",
                style: TextStyle(color: Color(0xFFAAAAAA), fontSize: 16),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFCCCCCC)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFF7FA9E9)),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ช่องกรอก: อีเมล
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "อีเมล",
                style: TextStyle(color: Color(0xFFAAAAAA), fontSize: 16),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFCCCCCC)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFF7FA9E9)),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // ปุ่มยืนยัน
            SizedBox(
              width: 150,
              height: 46,
              child: ElevatedButton(
                onPressed: () {
                  // TODO: ใส่ Logic สำหรับกดบันทึกข้อมูล
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7FA9E9),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "ยืนยัน",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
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