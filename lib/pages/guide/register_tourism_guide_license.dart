import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
// ตรวจสอบชื่อไฟล์หน้าถัดไปให้ตรงกับโปรเจกต์ของคุณ
import 'package:guide_finder_application/pages/guide/register_select_province.dart'; 

class RegisterGuide2 extends StatefulWidget {
  const RegisterGuide2({super.key});

  @override
  State<RegisterGuide2> createState() => _RegisterGuide2State();
}

class _RegisterGuide2State extends State<RegisterGuide2> {
  File? _guideLicense;
  File? _businessLicense;

  // ฟังก์ชันเลือกรูปภาพจาก Gallery
  Future<void> _pickImage(bool isGuideLicense) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        if (isGuideLicense) {
          _guideLicense = File(pickedFile.path);
        } else {
          _businessLicense = File(pickedFile.path);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // สีพื้นหลังขาวนวลตามที่กำหนด
      backgroundColor: const Color(0xFFFBFBFB), 
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: false,
        leading: IconButton(
          // เปลี่ยนเป็นลูกศรแบบมีก้าน (arrow_back) ตามที่เลือก
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 26),
          onPressed: () => Navigator.pop(context),
        ),
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [
              Color(0xFF6A1B9A), // ม่วง
              Color(0xFF1976D2), // น้ำเงิน
              Color(0xFF00BCD4), // ฟ้า
            ],
          ).createShader(bounds),
          child: const Text(
            'GuideFinderApp',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
        child: Column(
          children: [
            const SizedBox(height: 10),
            const Text(
              "ลงทะเบียน",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xff757575),
              ),
            ),
            const SizedBox(height: 40),
            
            // ส่วนอัปโหลดใบอนุญาตมัคคุเทศก์
            _buildUploadBox(
              label: "อัปโหลดใบอนุญาตมัคคุเทศก์",
              imageFile: _guideLicense,
              onTap: () => _pickImage(true),
            ),
            
            const SizedBox(height: 30),
            
            // ส่วนอัปโหลดใบอนุญาตประกอบธุรกิจนำเที่ยว
            _buildUploadBox(
              label: "อัปโหลดใบอนุญาตประกอบธุรกิจนำเที่ยว",
              imageFile: _businessLicense,
              onTap: () => _pickImage(false),
            ),
            
            const SizedBox(height: 50),
            
            // ปุ่มถัดไปเพื่อไปหน้า RegisterGuidePage
            SizedBox(
              width: 160,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RegisterGuidePage(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff8DB4EB),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "ถัดไป",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
<<<<<<< Updated upstream
<<<<<<< Updated upstream
}

=======
=======
>>>>>>> Stashed changes

  // Widget สำหรับสร้างกล่องอัปโหลดรูปภาพ
  Widget _buildUploadBox({
    required String label,
    required File? imageFile,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xffBDBDBD),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          height: 190,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: const Color(0xffE0E0E0),
              width: 1,
            ),
          ),
          child: imageFile != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.file(imageFile, fit: BoxFit.cover),
                )
              : null,
        ),
        const SizedBox(height: 15),
        Center(
          child: OutlinedButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.image_outlined, size: 22),
            label: const Text(
              "เพิ่มรูปภาพ",
              style: TextStyle(fontSize: 15),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xff8DB4EB),
              side: const BorderSide(color: Color(0xff8DB4EB)),
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
          ),
        ),
      ],
    );
  }
<<<<<<< Updated upstream
}
>>>>>>> Stashed changes
=======
}
>>>>>>> Stashed changes
