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
  List guides = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchGuides();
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
              colors: [Color(0xFF8E44AD), Color(0xFF1976D2), Color(0xFF00BCD4)],
            ).createShader(bounds),
            child: const Text(
              'GuideFinderApp',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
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
          : RefreshIndicator(
              onRefresh: fetchGuides,
              child: ListView.builder(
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
                        // 🔹 ข้อมูลไกด์
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                guide['guides_name'] ?? 'ไม่ระบุชื่อ',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                guide['guides_phonenumber'] ?? '-',
                                style: const TextStyle(color: Colors.grey),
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

                        // 🔘 ปุ่มตรวจสอบ
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF89B6ED),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),

                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => GuideLicenseScreen(
                                  guideId: guide['guides_id'],
                                ),
                              ),
                            );

                            // ✅ ถ้ามีการ approve หรือ reject
                            if (result == true) {
                              await fetchGuides();
                            }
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
            ),
    );
  }

  // ---------------- API ----------------
  Future<void> fetchGuides() async {
    setState(() => isLoading = true);

    try {
      final response = await http.get(
        Uri.parse("${ApiEndpoints.getAllGuides}?status=pending"),
      );

      final data = json.decode(response.body);

      if (!mounted) return;

      setState(() {
        guides = (data['data'] ?? [])
            .where(
              (g) =>
                  g['guides_status'].toString() == '0' ||
                  g['guides_status'].toString() == 'pending',
            )
            .toList();

        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Error fetchGuides: $e");
    }
  }
}
