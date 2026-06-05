import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/customer/Guide_Booking_Page.dart'; // ตรวจสอบ Path ให้ตรงกับโปรเจกต์ของคุณ
import 'package:http/http.dart' as http;

class GuideDetailPage extends StatefulWidget {
  final int guideId;
  final int locationId;
  final String locationName;
  

  const GuideDetailPage({
    super.key,
    required this.guideId,
    required this.locationId,
    required this.locationName,
  });

  @override
  State<GuideDetailPage> createState() => _GuideDetailPageState();
}

class _GuideDetailPageState extends State<GuideDetailPage> {
  Map<String, dynamic>? guide;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchGuide();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7CA6EC)),
          ),
        ),
      );
    }

    final String name = guide?['guides_name'] ?? '-';
    final String languages = guide?['guides_language'] ?? '-';
    final String province = guide?['guides_province'] ?? '-';
    final String image = guide?['guides_imageprofile'] ?? '';

    final int maxPeople =
        int.tryParse(guide?['guides_maxcus']?.toString() ?? '0') ?? 0;

    final int pricePerDay =
        int.tryParse(guide?['guides_pricepercusperday']?.toString() ?? '0') ??
        0;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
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
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),
            const Text(
              "ข้อมูลพื้นฐาน",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 15),

            // ส่วนการ์ดโปรไฟล์ไกด์
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 25),
              padding: const EdgeInsets.all(15),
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
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7CA6EC),
                      borderRadius: BorderRadius.circular(12),
                      image: image.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(image),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: image.isEmpty
                        ? const Icon(
                            Icons.person_pin,
                            color: Colors.white,
                            size: 45,
                          )
                        : null,
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "คุณ $name",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D2D2D),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "ภาษาสื่อสาร : $languages",
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 60),
            const Text(
              "รายละเอียด",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 30),

            // ตารางแสดงรายละเอียด
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 45),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "จังหวัดที่ให้บริการ",
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF333333),
                        ),
                      ),
                      Text(
                        province,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "จำนวนคนสูงสุด",
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF333333),
                        ),
                      ),
                      Text(
                        "$maxPeople คน",
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "ราคาต่อคน",
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF333333),
                        ),
                      ),
                      Text(
                        "$pricePerDay บาท",
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 80),

            // ปุ่มกดจอง (แก้ Error ตรงนี้ให้แล้ว โดยส่งค่าไปครบทั้งหมด)
            Container(
              width: 160,
              height: 48,
              margin: const EdgeInsets.only(bottom: 40),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GuideBookingPage(
                        guideId: widget.guideId,
                        guideName: name,
                        languages: languages,
                        province: province,
                        guideImage: image,
                        locationId: widget.locationId,
                        locationName: widget.locationName,
                        pricePerDay: pricePerDay,
                        maxPeople: maxPeople,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7CA6EC),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text(
                  "จอง",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> fetchGuide() async {
    try {
      final url = Uri.parse(ApiEndpoints.getGuideDetail(widget.guideId));
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (mounted) {
          setState(() {
            guide = data['data'];
            isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("ERROR FETCH GUIDE : $e");
      if (mounted) setState(() => isLoading = false);
    }
  }
}
