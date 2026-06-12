import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:guide_finder_application/Modeldata/guide_model.dart';
import 'package:guide_finder_application/pages/guide/register_select_province.dart';

class RegisterGuide2 extends StatefulWidget {
  final GuideRegistrationModel registrationData;

  const RegisterGuide2({super.key, required this.registrationData});

  @override
  State<RegisterGuide2> createState() => _RegisterGuide2State();
}

class _RegisterGuide2State extends State<RegisterGuide2> {
  File? _guideLicense;
  File? _businessLicense;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(bool isGuideLicense, ImageSource source) async {
    XFile? pickedFile;

    if (source == ImageSource.camera) {
      pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
    } else {
      pickedFile = await _picker.pickMedia(imageQuality: 80);
    }

    if (pickedFile == null) return;

    setState(() {
      final file = File(pickedFile!.path);

      if (isGuideLicense) {
        _guideLicense = file;
        widget.registrationData.file_guides_imagelicense = file;
      } else {
        _businessLicense = file;
        widget.registrationData.file_guides_image_business_license = file;
      }
    });
  }

  void _showSourceBottomSheet(bool isGuideLicense) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Center(
                  child: Text(
                    'เลือกช่องทางอัปโหลดรูปภาพ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff5A5A5A),
                    ),
                  ),
                ),
              ),
              const Divider(height: 1, color: Color(0xFFEAEAEA)),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: Color(0xff8DB4EB),
                ),
                title: const Text('ถ่ายรูปภาพใหม่ (Camera)', style: TextStyle(color: Color(0xFF5A5A5A))),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(isGuideLicense, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.folder_open_outlined,
                  color: Color(0xff8DB4EB),
                ),
                title: const Text('เลือกจากคลังภาพ (Gallery)', style: TextStyle(color: Color(0xFF5A5A5A))),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(isGuideLicense, ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFC),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.white,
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
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                "ลงทะเบียน",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff5A5A5A),
                ),
              ),
              const SizedBox(height: 35),

              // ==========================================
              // 1. ส่วนอัปโหลดใบอนุญาตมัคคุเทศก์ (เรียกใช้ตัวแปรแบบย่อย)
              // ==========================================
              _buildUploadCard(
                title: "อัปโหลดใบอนุญาตมัคคุเทศก์",
                imageFile: _guideLicense,
                onTap: () => _showSourceBottomSheet(true),
              ),
              
              const SizedBox(height: 30),

              // ==========================================
              // 2. ส่วนอัปโหลดใบอนุญาตประกอบธุรกิจนำเที่ยว
              // ==========================================
              _buildUploadCard(
                title: "อัปโหลดใบอนุญาตประกอบธุรกิจนำเที่ยว (ถ้ามี)",
                imageFile: _businessLicense,
                onTap: () => _showSourceBottomSheet(false),
              ),
              
              const SizedBox(height: 50),

              // ==========================================
              // 3. ปุ่มถัดไป ขยายขนาดให้เต็มความกว้างสวยงามสไตล์แอปสมัยใหม่
              // ==========================================
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (_guideLicense == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('กรุณาอัปโหลดใบอนุญาตมัคคุเทศก์ก่อนดำเนินการต่อ'),
                          backgroundColor: Colors.black,
                        ),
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
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "ถัดไป",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ======================================================
  // Sub-Widget: สร้างกล่องอัปโหลดรูปภาพที่ลดความซ้ำซ้อนของโค้ด
  // ======================================================
  Widget _buildUploadCard({
    required String title,
    required File? imageFile,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xff7E7E7E),
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        DottedBorder(
          color: const Color(0xffB5B5B5),
          strokeWidth: 1.5,
          dashPattern: const [6, 4],
          borderType: BorderType.RRect,
          radius: const Radius.circular(12),
          child: Container(
            width: double.infinity,
            height: 190,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            // ✅ เปลี่ยนแปลง: หากไม่มีรูป จะแสดง Icon บอกตำแหน่งตรงกลางอย่างเรียบร้อย
            child: imageFile == null
                ? InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(12),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cloud_upload_outlined,
                          size: 42,
                          color: Color(0xFFB5B5B5),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'ยังไม่มีไฟล์รูปภาพที่ถูกเลือก',
                          style: TextStyle(color: Color(0xFFA5A5A5), fontSize: 13),
                        )
                      ],
                    ),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      imageFile,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: OutlinedButton.icon(
            onPressed: onTap,
            icon: const Icon(
              Icons.add_photo_alternate_outlined,
              size: 18,
            ),
            label: Text(
              imageFile == null ? "เพิ่มรูปภาพ" : "เปลี่ยนรูปภาพ",
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xff7AA7EC),
              side: const BorderSide(
                color: Color(0xff7AA7EC),
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 8,
              ),
            ),
          ),
        ),
      ],
    );
  }
}