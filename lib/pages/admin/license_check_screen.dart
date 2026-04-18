import 'package:flutter/material.dart';
import 'package:guide_finder_application/pages/admin/guide_license_screen.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class LicenseCheckScreen extends StatefulWidget {
  const LicenseCheckScreen({super.key});

  @override
  State<LicenseCheckScreen> createState() => _LicenseCheckScreenState();
}

class _LicenseCheckScreenState extends State<LicenseCheckScreen> {
  // --- 1. ตัวแปรเก็บสถานะ (State Variables) ---
  List guides = [];
  bool isLoading = true;

  // --- 2. วงจรชีวิตของ Widget (Lifecycle) ---
  @override
  void initState() {
    super.initState();
    fetchGuides();
  }

  // --- 3. ส่วนการสร้างหน้าจอ (UI Build) ---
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
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : guides.isEmpty
          ? const Center(
              child: Text(
                "ไม่มีไกด์รอตรวจสอบ",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: guides.length,
              itemBuilder: (context, index) {
                final guide = guides[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              guide['guides_name'] ?? 'ไม่ระบุชื่อ',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const SizedBox(width: 6),
                                Text(
                                  guide['guides_phonenumber'] ?? '-',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                            Text(
                              guide['guides_email'] ?? '-',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.blueGrey,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF89B6ED),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => GuideLicenseScreen(
                                guideId: guide['guides_id'],
                              ),
                            ),
                          ).then(
                            (_) => fetchGuides(),
                          ); // รีเฟรชข้อมูลเมื่อกลับหน้าเดิม
                        },
                        child: const Text(
                          'ตรวจสอบ',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  // --- 4. ส่วนของ Logic และฟังก์ชัน (ย้ายมาไว้ล่างสุดของ Class) ---
  void fetchGuides() async {
    try {
      final response = await http.get(
        Uri.parse("${ApiEndpoints.getAllGuides}?status=pending"),
      );
      final data = json.decode(response.body);
      if (mounted) {
        setState(() {
          guides = data['data'] ?? [];
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
      }
      debugPrint("Error fetchGuides: $e");
    }
  }
}
