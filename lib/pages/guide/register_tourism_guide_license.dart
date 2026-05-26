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
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'เลือกช่องทางอัปโหลดรูปภาพ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff757575),
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: Color(0xff8DB4EB),
                ),
                title: const Text('ถ่ายรูปภาพใหม่ (Camera)'),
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
                title: const Text('เลือกจากคลังภาพ (Gallery)'),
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
      backgroundColor: const Color(0xFFFAFAFC), // สีพื้นหลังขาวอมเทาอ่อนตามภาพ
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.white,
        title: Row(
          children: [
            ShaderMask(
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
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 40),
        child: Column(
          children: [
            const Text(
              "ลงทะเบียน",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Color(0xff5A5A5A),
              ),
            ),
            const SizedBox(height: 40),

            // ==========================================
            // 1. กล่องอัปโหลดใบอนุญาตมัคคุเทศก์ (เส้นประ)
            // ==========================================
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "อัปโหลดใบอนุญาตมัคคุเทศก์",
                  style: TextStyle(color: Color(0xff8E8E93), fontSize: 15),
                ),
                const SizedBox(height: 12),
                DottedBorder(
                  color: const Color(0xffB5B5B5),
                  strokeWidth: 1.5,
                  dashPattern: const [6, 4],
                  borderType: BorderType.RRect,
                  radius: const Radius.circular(
                    12,
                  ), // แก้ไข Error โดยใช้ Radius แยกต่างหาก
                  child: Container(
                    width: double.infinity,
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        12,
                      ), // ใช้ BorderRadius สำหรับ Container
                    ),
                    child: _guideLicense == null
                        ? const SizedBox.shrink()
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              _guideLicense!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 15),
                Center(
                  child: OutlinedButton.icon(
                    onPressed: () => _showSourceBottomSheet(true),
                    icon: const Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 20,
                    ),
                    label: Text(
                      _guideLicense == null ? "เพิ่มรูปภาพ" : "เปลี่ยนรูปภาพ",
                      style: const TextStyle(
                        fontSize: 15,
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
                        borderRadius: BorderRadius.circular(
                          20,
                        ), // ขอบมนกลมแบบแคปซูลตามดีไซน์รูปภาพ
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 35),

            // ==========================================
            // 2. กล่องอัปโหลดใบอนุญาตประกอบธุรกิจนำเที่ยว (เส้นประ)
            // ==========================================
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "อัปโหลดใบอนุญาตประกอบธุรกิจนำเที่ยว",
                  style: TextStyle(color: Color(0xff8E8E93), fontSize: 15),
                ),
                const SizedBox(height: 12),
                DottedBorder(
                  color: const Color(0xffB5B5B5),
                  strokeWidth: 1.5,
                  dashPattern: const [6, 4],
                  borderType: BorderType.RRect,
                  radius: const Radius.circular(12),
                  child: Container(
                    width: double.infinity,
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: _businessLicense == null
                        ? const SizedBox.shrink()
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              _businessLicense!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 15),
                Center(
                  child: OutlinedButton.icon(
                    onPressed: () => _showSourceBottomSheet(false),
                    icon: const Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 20,
                    ),
                    label: Text(
                      _businessLicense == null
                          ? "เพิ่มรูปภาพ"
                          : "เปลี่ยนรูปภาพ",
                      style: const TextStyle(
                        fontSize: 15,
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
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 50),

            // ==========================================
            // 3. ปุ่มถัดไป
            // ==========================================
            SizedBox(
              width: 170,
              height: 46,
              child: ElevatedButton(
                onPressed: () {
                  if (_guideLicense == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('กรุณาอัปโหลดใบอนุญาตมัคคุเทศก์'),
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
                  elevation:
                      0, // นำเงาออกเพื่อให้ปุ่มดูเรียบแบนราบตามภาพ Mockup
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "ถัดไป",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
