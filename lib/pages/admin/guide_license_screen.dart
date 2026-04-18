import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:guide_finder_application/config/apiendpoint.dart';

class GuideLicenseScreen extends StatefulWidget {
  final dynamic guideId;

  const GuideLicenseScreen({super.key, required this.guideId});

  @override
  State<GuideLicenseScreen> createState() => _GuideLicenseScreenState();
}

class _GuideLicenseScreenState extends State<GuideLicenseScreen> {
  Map<String, dynamic>? guide;
  bool isLoading = false;
  bool isPageLoading = true;

  @override
  void initState() {
    super.initState();
    fetchGuideDetail();
  }

  @override
  Widget build(BuildContext context) {
    if (isPageLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (guide == null) {
      return const Scaffold(body: Center(child: Text("ไม่พบข้อมูล")));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle:
            false, // ปรับเป็น false เพื่อให้เราควบคุมตำแหน่งเองได้แม่นยำขึ้น
        automaticallyImplyLeading: false, // ลบไอคอนย้อนกลับอัตโนมัติออก
        title: Container(
          padding: const EdgeInsets.only(
            left: 8,
          ), // ขยับโลโก้เข้ามาด้านใน (ปรับตัวเลขตามต้องการ)
          child: ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFF6A1B9A), Color(0xFF1976D2), Color(0xFF00BCD4)],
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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              "ข้อมูลพื้นฐาน",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8BB4F8),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          guide?['name'] ?? '-',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          guide?['phone'] ?? '-',
                          style: const TextStyle(color: Colors.black87),
                        ),
                        Text(
                          guide?['email'] ?? '-',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          "ภาษาที่สื่อสาร : ${guide?['language'] ?? '-'}",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
            const Text(
              "รายละเอียด",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 140), // เว้นระยะตามรูป

            const Text(
              "ใบอนุญาตมัคคุเทศก์",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.network(
                guide?['guide_license'] ?? '',
                width: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Image.asset(
                  'assets/placeholder_license.png',
                ), // ใส่รูปตัวอย่างถ้าไม่มี
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "ใบอนุญาตธุรกิจนำเที่ยว",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.network(
                guide?['business_license'] ?? '',
                width: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Container(
                  height: 300,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Center(child: Text("รูปใบอนุญาตธุรกิจ")),
                ),
              ),
            ),

            const SizedBox(height: 40),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(
                        color: Color(0xFFE57373),
                      ), // สีส้มแดงตามรูป
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "ยกเลิก",
                      style: TextStyle(color: Color(0xFFD32F2F)),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _approveGuide,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8BB4F8), // สีฟ้าตามรูป
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            "ตรวจสอบแล้ว",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void fetchGuideDetail() async {
    try {
      final gid = widget.guideId.toString();
      var uri = Uri.parse(ApiEndpoints.getGuideById(gid));
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final raw = data['data'];
        setState(() {
          guide = {
            'name': raw['guides_name'],
            'phone': raw['guides_phonenumber'],
            'email': raw['guides_email'],
            'language': raw['guides_language'],
            'guide_license': raw['guides_imagelicense'],
            'business_license': raw['guides_image_business_license'],
          };
          isPageLoading = false;
        });
      } else {
        throw Exception("โหลดไม่สำเร็จ");
      }
    } catch (e) {
      setState(() => isPageLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("โหลดข้อมูลไม่สำเร็จ: $e")));
      }
    }
  }

  void _approveGuide() async {
    setState(() => isLoading = true);
    try {
      final gid = widget.guideId.toString();
      var uri = Uri.parse(ApiEndpoints.approveGuide(gid));
      final response = await http.post(uri);
      final data = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? "อนุมัติสำเร็จ")),
        );
        Navigator.pop(context, true);
      } else {
        throw Exception(data['message']);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
    if (mounted) setState(() => isLoading = false);
  }
}
