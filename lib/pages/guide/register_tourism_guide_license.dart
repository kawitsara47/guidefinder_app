import 'dart:io';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/guide_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:guide_finder_application/pages/guide/register_select_province.dart'; 

class RegisterGuide2 extends StatefulWidget {
  // รับข้อมูลจากหน้าแรกมาผ่าน Constructor
  final GuideRegistrationModel registrationData;
  
  const RegisterGuide2({super.key, required this.registrationData});

  @override
  State<RegisterGuide2> createState() => _RegisterGuide2State();
}

class _RegisterGuide2State extends State<RegisterGuide2> {
  // สร้างตัวแปรภายในเพื่อจัดการไฟล์ภาพ
  File? _guideLicense;
  File? _businessLicense;

  // ฟังก์ชันเลือกรูปภาพจาก Gallery
  Future<void> _pickImage(bool isGuideLicense) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80, // ลดขนาดไฟล์ลงเล็กน้อยเพื่อประหยัดพื้นที่ Storage
    );

    if (pickedFile != null) {
      setState(() {
        if (isGuideLicense) {
          _guideLicense = File(pickedFile.path);
          // อัปเดตไฟล์ลงใน Model
          widget.registrationData.file_guides_imagelicense = _guideLicense;
        } else {
          _businessLicense = File(pickedFile.path);
          // อัปเดตไฟล์ลงใน Model
          widget.registrationData.file_guides_image_business_license = _businessLicense;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB), 
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: false,
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [
              Color(0xFF6A1B9A),
              Color(0xFF1976D2),
              Color(0xFF00BCD4),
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
            
            // ปุ่มถัดไป
            SizedBox(
              width: 160,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  // เช็คเบื้องต้นว่าอัปโหลดรูปหรือยัง (ถ้าจำเป็น)
                  if (_guideLicense == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('กรุณาอัปโหลดใบอนุญาตมัคคุเทศก์')),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RegisterGuidePage(
                        registrationData: widget.registrationData,
                      ),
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


  // Widget ภายในคลาสสำหรับสร้างกล่องอัปโหลดรูปภาพ
}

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
                  child: Image.file(
                    imageFile, 
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                )
              : const Center(
                  child: Icon(
                    Icons.cloud_upload_outlined,
                    color: Color(0xffE0E0E0),
                    size: 50,
                  ),
                ),
        ),
        const SizedBox(height: 15),
        Center(
          child: OutlinedButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.image_outlined, size: 22),
            label: Text(
              imageFile == null ? "เพิ่มรูปภาพ" : "เปลี่ยนรูปภาพ",
              style: const TextStyle(fontSize: 15),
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
}