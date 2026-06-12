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

  String formatPhoneNumber(String? phone) {
    if (phone == null || phone.isEmpty || phone == '-') return '-';
    
    String cleaned = phone.replaceAll(RegExp(r'\D'), '');

    if (cleaned.length == 10) {
      return '${cleaned.substring(0, 3)}-${cleaned.substring(3, 6)}-${cleaned.substring(6)}';
    } 
    else if (cleaned.length == 9) {
      return '${cleaned.substring(0, 2)}-${cleaned.substring(2, 5)}-${cleaned.substring(5)}';
    }
    
    return phone;
  }

  @override
  Widget build(BuildContext context) {
    if (isPageLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (guide == null) {
      return const Scaffold(body: Center(child: Text("ไม่พบข้อมูล")));
    }

    // Palette สีตามแบบ UI
    const primaryBlue = Color(0xFF7FB3D5);
    const textGray = Color(0xFF7F8C8D);
    const borderRed = Color(0xFFE74C3C);

    return Scaffold(
      backgroundColor: const Color(0xFFFDFEFE),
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

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // --- Section: ข้อมูลพื้นฐาน ---
            const Text(
              "ข้อมูลพื้นฐาน",
              style: TextStyle(
                fontSize: 18,
                color: textGray,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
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
                      color: const Color(0xFF7FB3D5).withOpacity(0.8),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child:
                        (guide?['profile_image'] != null &&
                            guide?['profile_image'] != 'null' &&
                            guide?['profile_image']
                                    .toString()
                                    .trim()
                                    .isNotEmpty ==
                                true)
                        ? Image.network(
                            guide?['profile_image'].toString() ?? '',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.account_box,
                                size: 50,
                                color: Colors.white,
                              );
                            },
                          )
                        : const Icon(
                            Icons.account_box,
                            size: 50,
                            color: Colors.white,
                          ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "คุณ ${guide?['name'] ?? '-'}",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          "เบอร์โทร : ${formatPhoneNumber(guide?['phone'])}",
                          style: const TextStyle(color: textGray, fontSize: 14),
                        ),

                        Text(
                          "อีเมล : ${guide?['email'] ?? '-'}",
                          style: const TextStyle(color: textGray, fontSize: 14),
                        ),

                        Text(
                          "ภาษาที่สื่อสาร : ${guide?['language'] ?? '-'}",
                          style: const TextStyle(color: textGray, fontSize: 14),
                        ),

                        const Divider(height: 16, thickness: 0.5),

                        // 🎉 ปรับแก้ตรงนี้ให้เป็นสี textGray และความหนาปกติเหมือนอันอื่นๆ แล้วครับ
                        Text(
                          "จังหวัดที่เชี่ยวชาญ : ${guide?['province'] ?? '-'}",
                          style: const TextStyle(
                            color: textGray,
                            fontSize: 14,
                            fontWeight: FontWeight.normal,
                          ),
                        ),

                        Text(
                          "รับนักท่องเที่ยวสูงสุด : ${guide?['max_cus'] ?? '-'} คน",
                          style: const TextStyle(color: textGray, fontSize: 14),
                        ),

                        Text(
                          "ราคา : ${guide?['price'] ?? '-'} บาท / คน / วัน",
                          style: const TextStyle(
                            color: textGray,
                            fontSize: 14,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // --- Section: ใบอนุญาตมัคคุเทศก์ ---
            const Text(
              "ใบอนุญาตมัคคุเทศก์",
              style: TextStyle(
                fontSize: 18,
                color: textGray,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Image.network(
                guide?['guide_license'] ?? '',
                width: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 150,
                  color: Colors.grey.shade100,
                  child: const Center(
                    child: Text("ไม่สามารถโหลดรูปภาพได้"),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // --- Section: ใบอนุญาตธุรกิจนำเที่ยว ---
            const Text(
              "ใบอนุญาตธุรกิจนำเที่ยว",
              style: TextStyle(
                fontSize: 18,
                color: textGray,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Image.network(
                guide?['business_license'] ?? '',
                width: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 250,
                  color: Colors.grey.shade100,
                  child: const Center(
                    child: Text("ไม่สามารถโหลดรูปภาพได้"),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 50),

            // --- Buttons ---
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: isLoading ? null : rejectGuide,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: borderRed,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "ยกเลิก",
                        style: TextStyle(
                          color: borderRed,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 20),

                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : approveGuide,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBlue,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Text(
                              "ตรวจสอบแล้ว",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> fetchGuideDetail() async {
    try {
      final uri = Uri.parse(
        ApiEndpoints.getGuideById(
          int.parse(widget.guideId.toString()),
        ),
      );

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final raw = jsonDecode(response.body)['data'];

        setState(() {
          guide = {
            'name': raw['guides_name'],
            'phone': raw['guides_phonenumber'],
            'email': raw['guides_email'],
            'language': raw['guides_language'],
            'profile_image': raw['guides_imageprofile'] ?? raw['guides_image'],
            'guide_license': raw['guides_imagelicense'],
            'business_license': raw['guides_image_business_license'],
            'province': raw['guides_province'],
            'max_cus': raw['guides_maxcus'],
            'price': raw['guides_pricepercusperday'],
          };

          isPageLoading = false;
        });
      }
    } catch (e) {
      setState(() => isPageLoading = false);
    }
  }

  // ✅ approve
  Future<void> approveGuide() async {
    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(
          ApiEndpoints.approveGuide(
            widget.guideId.toString(),
          ),
        ),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("อนุมัติไกด์สำเร็จ และส่งอีเมลแจ้งเตือนแล้ว"),
          ),
        );

        await Future.delayed(const Duration(milliseconds: 800));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("ไม่สามารถอนุมัติไกด์ได้")),
        );
      }
    } catch (e) {
      debugPrint("approve error: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("เกิดข้อผิดพลาด: $e")),
      );
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  // ❌ reject
  Future<void> rejectGuide() async {
    setState(() => isLoading = true);

    try {
      final response = await http.put(
        Uri.parse(
          ApiEndpoints.rejectGuide(
            widget.guideId.toString(),
          ),
        ),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("ปฏิเสธไกด์และส่งอีเมลแจ้งเตือนแล้ว"),
          ),
        );

        await Future.delayed(const Duration(milliseconds: 800));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("ไม่สามารถปฏิเสธไกด์ได้")),
        );
      }
    } catch (e) {
      debugPrint("reject error: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("เกิดข้อผิดพลาด: $e")),
      );
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }
}