import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';

class GuideReSubmitScreen extends StatefulWidget {
  final int userId;

  const GuideReSubmitScreen({super.key, required this.userId});

  @override
  State<GuideReSubmitScreen> createState() => _GuideReSubmitScreenState();
}

class ThaiPhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (text.length > 10) text = text.substring(0, 10);

    String formatted = '';
    for (int i = 0; i < text.length; i++) {
      if (i == 3 || i == 6) {
        formatted += '-';
      }
      formatted += text[i];
    }

    int cursorPosition = newValue.selection.end;
    int hyphenCountOld =
        oldValue.text
            .substring(0, oldValue.selection.end.clamp(0, oldValue.text.length))
            .split('-')
            .length -
        1;
    int hyphenCountNew =
        formatted
            .substring(0, formatted.length.clamp(0, formatted.length))
            .split('-')
            .length -
        1;
    int newSelectionIndex = cursorPosition + (hyphenCountNew - hyphenCountOld);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: newSelectionIndex.clamp(0, formatted.length),
      ),
    );
  }
}

class _GuideReSubmitScreenState extends State<GuideReSubmitScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController facebookController = TextEditingController();
  final TextEditingController languageController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  File? _newProfileFile;
  File? _newLicenseFile;
  File? _newBusinessFile;

  String? _oldProfileUrl;
  String? _oldLicenseUrl;
  String? _oldBusinessUrl;

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    _fetchOldGuideData();
  }

  Future<void> _fetchOldGuideData() async {
    try {
      final String targetUrl = ApiEndpoints.getGuideById(widget.userId);
      final response = await http.get(Uri.parse(targetUrl));

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        final data =
            jsonResponse['data'] ?? jsonResponse['guide'] ?? jsonResponse;

        setState(() {
          nameController.text = data['guides_name'] ?? '';

          String rawPhone = data['guides_phonenumber'] ?? '';
          if (rawPhone.length == 10) {
            phoneController.text =
                "${rawPhone.substring(0, 3)}-${rawPhone.substring(3, 6)}-${rawPhone.substring(6)}";
          } else {
            phoneController.text = rawPhone;
          }

          emailController.text = data['guides_email'] ?? '';
          facebookController.text = data['guides_facebook'] ?? '';
          languageController.text = data['guides_language'] ?? '';

          _oldProfileUrl = data['guides_imageprofile'];
          _oldLicenseUrl = data['guides_imagelicense'];
          _oldBusinessUrl = data['guides_image_business_license'];

          isLoading = false;
        });
      } else {
        _showSnackBar(
          "ไม่สามารถโหลดข้อมูลเก่าได้ (Error: ${response.statusCode})",
        );
      }
    } catch (e) {
      _showSnackBar("เกิดข้อผิดพลาดในการเชื่อมต่อเซิร์ฟเวอร์");
    }
  }

  void _showSnackBar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.black,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showImageSourceBottomSheet(String type) {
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
                padding: EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                child: Text(
                  'เลือกแหล่งที่มาของรูปภาพ',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: Colors.black87,
                ),
                title: const Text('ถ่ายภาพใหม่'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(type, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.image_outlined,
                  color: Colors.black87,
                ),
                title: const Text('เลือกจากคลังภาพ'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(type, ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(String type, ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        if (type == 'profile') _newProfileFile = File(pickedFile.path);
        if (type == 'license') _newLicenseFile = File(pickedFile.path);
        if (type == 'business') _newBusinessFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _submitData() async {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        facebookController.text.trim().isEmpty ||
        languageController.text.trim().isEmpty) {
      _showSnackBar("กรุณากรอกข้อมูลส่วนตัวให้ครบถ้วน");
      return;
    }

    final nameText = nameController.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final nameRegExp = RegExp(r'^[a-zA-Zก-์\s]+$');
    if (!nameRegExp.hasMatch(nameText)) {
      _showSnackBar("ชื่อ-นามสกุล ต้องเป็นตัวอักษรเท่านั้น");
      return;
    }

    final rawPhoneDigits = phoneController.text
        .replaceAll(RegExp(r'\D'), '')
        .trim();
    if (rawPhoneDigits.length != 10) {
      _showSnackBar("กรุณากรอกเบอร์โทรศัพท์ให้ครบ 10 หลักครับ");
      return;
    }

    final emailText = emailController.text.trim().toLowerCase();
    final gmailRegExp = RegExp(r'^[\w-\.]+@gmail\.com$');
    if (!gmailRegExp.hasMatch(emailText)) {
      _showSnackBar("กรุณากรอกอีเมลที่ใช้เฉพาะ @gmail.com เท่านั้น");
      return;
    }

    if (_newLicenseFile == null &&
        (_oldLicenseUrl == null || _oldLicenseUrl!.isEmpty)) {
      _showSnackBar("กรุณาแนบรูปภาพใบอนุญาตมัคคุเทศก์ด้วยครับ");
      return;
    }
    if (_newBusinessFile == null &&
        (_oldBusinessUrl == null || _oldBusinessUrl!.isEmpty)) {
      _showSnackBar("กรุณาแนบรูปภาพใบอนุญาตประกอบธุรกิจนำเที่ยวด้วยครับ");
      return;
    }

    setState(() => isSaving = true);

    try {
      final uri = Uri.parse(ApiEndpoints.reSubmitGuide(widget.userId));
      final request = http.MultipartRequest('POST', uri);

      request.fields['guides_name'] = nameText;
      request.fields['guides_phonenumber'] = rawPhoneDigits;
      request.fields['guides_email'] = emailText;
      request.fields['guides_facebook'] = facebookController.text.trim();
      request.fields['guides_language'] = languageController.text.trim();

      if (_newProfileFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'guides_imageprofile',
            _newProfileFile!.path,
          ),
        );
      }
      if (_newLicenseFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'guides_imagelicense',
            _newLicenseFile!.path,
          ),
        );
      }
      if (_newBusinessFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'guides_image_business_license',
            _newBusinessFile!.path,
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      Map<String, dynamic> responseData = {};
      try {
        responseData = jsonDecode(response.body);
      } catch (_) {}

      if (streamedResponse.statusCode == 200) {
        _showSuccessDialog(
          responseData['message'] ?? "ส่งข้อมูลแก้ไขเรียบร้อยแล้ว",
        );
      } else {
        print("====== BACKEND ERROR LOG ======");
        print("Status Code: ${streamedResponse.statusCode}");
        print("Response Body: ${response.body}");
        print("===============================");

        _showSnackBar(
          responseData['message'] ??
              "อัปเดตข้อมูลไม่สำเร็จ (โค้ด: ${streamedResponse.statusCode})",
        );
      }
    } catch (e) {
      _showSnackBar("เกิดข้อผิดพลาดในการส่งข้อมูล");
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 10),
            Text('สำเร็จ', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text(
              'ตกลง',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF1976D2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🛠️ ลบฟังก์ชัน buildCleanTextField และ buildCleanImagePickerBox ออกแล้ว
  // นำโครงสร้าง Container, Row, Column เข้าไปเขียนกระจายในเมธอด build ด้านล่างนี้โดยตรง

  @override
  Widget build(BuildContext context) {
    // สไตล์สำหรับการตกแต่ง TextField ที่ใช้งานซ้ำๆ (ประกาศเป็นตัวแปรเพื่อไม่ให้โค้ดยาวเกินไป)
    final inputDecorationTheme = InputDecoration(
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xff71B1F2), width: 1.5),
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        automaticallyImplyLeading: false, 
        title: ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF8E44AD), Color(0xFF1976D2), Color(0xFF00BCD4)],
          ).createShader(bounds),
          child: const Text(
            'GuideFinderApp',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xff71B1F2)),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                  const Center(
                    child: Text(
                      'แก้ไขข้อมูลส่วนตัวและหลักฐาน',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey, 
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // 1. ส่วนรูปโปรไฟล์ (Stack > CircleAvatar)
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage: _newProfileFile != null
                              ? FileImage(_newProfileFile!)
                              : (_oldProfileUrl != null
                                        ? NetworkImage(_oldProfileUrl!)
                                        : null)
                                    as ImageProvider?,
                          child: (_newProfileFile == null && _oldProfileUrl == null)
                              ? const Icon(Icons.person, size: 50, color: Colors.grey)
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: isSaving ? null : () => _showImageSourceBottomSheet('profile'),
                            child: const CircleAvatar(
                              radius: 15,
                              backgroundColor: Color(0xff71B1F2),
                              child: Icon(Icons.edit, size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  // 2. ฟอร์มกรอกข้อมูล: ชื่อ-นามสกุล
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('ชื่อ-นามสกุล', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: nameController,
                          readOnly: isSaving,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Zก-์\s]'))],
                          decoration: inputDecorationTheme,
                        ),
                      ],
                    ),
                  ),

                  // 3. ฟอร์มกรอกข้อมูล: เบอร์โทรศัพท์
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('เบอร์โทรศัพท์', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          readOnly: isSaving,
                          inputFormatters: [ThaiPhoneInputFormatter()],
                          decoration: inputDecorationTheme,
                        ),
                      ],
                    ),
                  ),

                  // 4. ฟอร์มกรอกข้อมูล: อีเมล
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('อีเมล', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          readOnly: isSaving,
                          inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
                          decoration: inputDecorationTheme,
                        ),
                      ],
                    ),
                  ),

                  // 5. ฟอร์มกรอกข้อมูล: ช่องทางติดต่อ Facebook
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('ช่องทางติดต่อ Facebook', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: facebookController,
                          readOnly: isSaving,
                          decoration: inputDecorationTheme,
                        ),
                      ],
                    ),
                  ),

                  // 6. ฟอร์มกรอกข้อมูล: ภาษาที่สื่อสารได้
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('ภาษาที่สื่อสารได้', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: languageController,
                          readOnly: isSaving,
                          decoration: inputDecorationTheme,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 15),

                  // 7. ส่วนอัปโหลดรูปภาพ: ใบอนุญาตมัคคุเทศก์
                  const Text('🪪 รูปภาพใบอนุญาตมัคคุเทศก์ (บัตรไกด์)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
                  const SizedBox(height: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 160,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Center(
                          child: _newLicenseFile != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(_newLicenseFile!, width: double.infinity, height: double.infinity, fit: BoxFit.cover),
                                )
                              : (_oldLicenseUrl != null && _oldLicenseUrl!.isNotEmpty)
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(_oldLicenseUrl!, width: double.infinity, height: double.infinity, fit: BoxFit.cover),
                                    )
                                  : Icon(Icons.image_search_outlined, size: 40, color: Colors.grey.shade400),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: isSaving ? null : () => _showImageSourceBottomSheet('license'),
                          icon: const Icon(Icons.add_a_photo_outlined, size: 16, color: Colors.white),
                          label: const Text('เพิ่มรูปภาพ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff71B1F2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // 8. ส่วนอัปโหลดรูปภาพ: ใบอนุญาตประกอบธุรกิจนำเที่ยว
                  const Text('🏢 รูปภาพใบอนุญาตประกอบธุรกิจนำเที่ยว', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
                  const SizedBox(height: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 160,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Center(
                          child: _newBusinessFile != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(_newBusinessFile!, width: double.infinity, height: double.infinity, fit: BoxFit.cover),
                                )
                              : (_oldBusinessUrl != null && _oldBusinessUrl!.isNotEmpty)
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(_oldBusinessUrl!, width: double.infinity, height: double.infinity, fit: BoxFit.cover),
                                    )
                                  : Icon(Icons.image_search_outlined, size: 40, color: Colors.grey.shade400),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: isSaving ? null : () => _showImageSourceBottomSheet('business'),
                          icon: const Icon(Icons.add_a_photo_outlined, size: 16, color: Colors.white),
                          label: const Text('เพิ่มรูปภาพ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff71B1F2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),
                  
                  // 9. ปุ่มบันทึกข้อมูล (SizedBox > ElevatedButton)
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : _submitData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff71B1F2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: isSaving
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                            )
                          : const Text(
                              'บันทึกและส่งข้อมูลตรวจสอบ',
                              style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    facebookController.dispose();
    languageController.dispose();
    super.dispose();
  }
}