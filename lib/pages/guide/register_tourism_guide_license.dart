import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class RegisterGuide2 extends StatefulWidget {
  const RegisterGuide2({super.key});

  @override
  State<RegisterGuide2> createState() => _RegisterGuide2State();
}

class _RegisterGuide2State extends State<RegisterGuide2> {
  File? guideLicense;
  File? businessLicense;

  Future<void> _pickImage(bool isGuideLicense) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        if (isGuideLicense) {
          guideLicense = File(pickedFile.path);
        } else {
          businessLicense = File(pickedFile.path);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [
              Color(0xFF6A1B9A),
              Color(0xFF1976D2),
              Color(0xFF00BCD4),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 50),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'ลงทะเบียน',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey),
                ),
              ),
              const SizedBox(height: 30),

              // กล่องอัปโหลดใบอนุญาตไกด์
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("อัปโหลดใบอนุญาตไกด์",
                      style: TextStyle(color: Color(0xff616161), fontSize: 14)),
                  const SizedBox(height: 5),
                  Stack(
                    children: [
                      // กรอบเส้นประ (ใช้รูป)
                      Container(
                        width: double.infinity,
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            "assets/images/dash line.png", 
                            fit: BoxFit.fill,
                          ),
                        ),
                      ),
                      // รูปที่อัพโหลด
                      Container(
                        width: double.infinity,
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: guideLicense != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  guideLicense!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              )
                            : const Center(
                                child: Text(
                                  'ยังไม่ได้อัพโหลด',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(true),
                      icon: const Icon(Icons.image,
                          size: 16, color: Color(0xff1976D2)),
                      label: const Text(
                        'เพิ่มรูปภาพ',
                        style: TextStyle(fontSize: 14, color: Color(0xff1976D2)),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xff1976D2)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // กล่องอัปโหลดใบอนุญาตประกอบธุรกิจนำเที่ยว
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("อัปโหลดใบอนุญาตประกอบธุรกิจนำเที่ยว",
                      style: TextStyle(color: Color(0xff616161), fontSize: 14)),
                  const SizedBox(height: 5),
                  Stack(
                    children: [
                      // กรอบเส้นประ (ใช้รูป)
                      Container(
                        width: double.infinity,
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            "assets/images/dash line.png",
                            fit: BoxFit.fill,
                          ),
                        ),
                      ),
                      // รูปที่อัพโหลด
                      Container(
                        width: double.infinity,
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: businessLicense != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  businessLicense!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              )
                            : const Center(
                                child: Text(
                                  'ยังไม่ได้อัพโหลด',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(false),
                      icon: const Icon(Icons.image,
                          size: 16, color: Color(0xff1976D2)),
                      label: const Text(
                        'เพิ่มรูปภาพ',
                        style: TextStyle(fontSize: 14, color: Color(0xff1976D2)),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xff1976D2)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // ปุ่มถัดไป
              Center(
                child: SizedBox(
                  width: 150,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: () {
                      print('Next button tapped');
                      // TODO: logic ต่อไป
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff71B1F2),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15)),
                    ),
                    child: const Text(
                      'ถัดไป',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}

