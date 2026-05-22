import 'dart:io';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/register/guide_or_customer.dart';
import 'package:guide_finder_application/pages/register/login.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class RegisterCustomer extends StatefulWidget {
  const RegisterCustomer({super.key});

  @override
  State<RegisterCustomer> createState() => _RegisterCustomerState();
}

class _RegisterCustomerState extends State<RegisterCustomer> {
  File? image;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  InputDecoration _inputDecoration() {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 15),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xff343434), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xffcfd8dc), width: 1),
      ),
    );
  }

  void _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        image = File(pickedFile.path);
      });
    }
  }

  void _register() async {
    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('รหัสผ่านไม่ตรงกัน')));
      return;
    }

    // เช็คค่าว่าง
    if (emailController.text.isEmpty ||
        passwordController.text.isEmpty ||
        phoneController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('กรุณากรอกข้อมูลให้ครบ')));
      return;
    }

    try {
      var uri = Uri.parse(ApiEndpoints.registerCustomer);

      var request = http.MultipartRequest("POST", uri);

      // 📌 ส่งข้อมูลไป backend (ต้องตรงกับ API)
      request.fields['cus_name'] = nameController.text;
      request.fields['cus_email'] = emailController.text;
      request.fields['cus_phonenumber'] = phoneController.text;
      request.fields['cus_password'] = passwordController.text;

      // 📌 ส่งรูป
      if (image != null) {
        request.files.add(
          await http.MultipartFile.fromPath('cus_imageprofile', image!.path),
        );
      }

      var response = await request.send();

      // 📌 แปลง response
      var resBody = await response.stream.bytesToString();

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('สมัครสมาชิกสำเร็จ')));

        // ไปหน้า Login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const Login()),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(resBody)));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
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
              colors: [
                Color(0xFF8E44AD),
                Color(0xFF1976D2),
                Color(0xFF00BCD4),
              ],
            ).createShader(bounds),
            child: const Text(
              'GuideFinderApp',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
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
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'ลงทะเบียน',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF757575),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Center(
                child: Stack(
                  children: [
                    SizedBox(
                      width: 100,
                      height: 100,
                      child: ClipOval(
                        child: (image != null)
                            ? Image.file(image!, fit: BoxFit.cover)
                            : Image.asset(
                                'assets/images/user.png',
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 2,
                          ),
                        ),
                        child: InkWell(
                          onTap: _pickImage,
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Image.asset(
                              'assets/images/edit-text.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'ชื่อจริง นามสกุล',
                style: TextStyle(color: Color(0xff616161), fontSize: 15),
              ),
              const SizedBox(height: 5),
              SizedBox(
                height: 40,
                child: TextField(
                  controller: nameController,
                  decoration: _inputDecoration(),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'เบอร์โทรศัพท์',
                style: TextStyle(color: Color(0xff616161), fontSize: 15),
              ),
              const SizedBox(height: 5),
              SizedBox(
                height: 40,
                child: TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: _inputDecoration(),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'อีเมล',
                style: TextStyle(color: Color(0xff616161), fontSize: 15),
              ),
              const SizedBox(height: 5),
              SizedBox(
                height: 40,
                child: TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _inputDecoration(),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'รหัสผ่าน',
                style: TextStyle(color: Color(0xff616161), fontSize: 15),
              ),
              const SizedBox(height: 5),
              SizedBox(
                height: 40,
                child: TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: _inputDecoration(),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'ยืนยันรหัสผ่าน',
                style: TextStyle(color: Color(0xff616161), fontSize: 15),
              ),
              const SizedBox(height: 5),
              SizedBox(
                height: 40,
                child: TextField(
                  controller: confirmPasswordController,
                  obscureText: true,
                  decoration: _inputDecoration(),
                ),
              ),
              const SizedBox(height: 50),
              Center(
                child: SizedBox(
                  width: 150,
                  height: 40,
                  child: ElevatedButton(
                    onPressed: _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff71B1F2),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      'สมัครสมาชิก',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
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
