import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_detail.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_detail_screen.dart';
import 'package:guide_finder_application/pages/guide/edit_profile_screen.dart';
import 'package:guide_finder_application/pages/register/login.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class CustomerBookingCompletedScreen extends StatefulWidget {
  const CustomerBookingCompletedScreen({super.key});

  @override
  State<CustomerBookingCompletedScreen> createState() =>
      _CustomerBookingCompletedScreenState();
}

class _CustomerBookingCompletedScreenState
    extends State<CustomerBookingCompletedScreen> {
  bool isLoading = true;
  List bookings = [];

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  // ================= LOAD BOOKINGS =================
  Future<void> loadBookings() async {
    try {
      setState(() {
        isLoading = true;
      });

      final guideId = await Session.getGuideId();
      if (guideId == null) {
        setState(() {
          isLoading = false;
        });
        return;
      }

      final url = ApiEndpoints.getGuideBookings(guideId.toString());
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List bookingData = data["data"] ?? [];

        setState(() {
          // ดึงข้อมูลเฉพาะรายการที่จบงานแล้ว (status == 3)
          bookings = bookingData
              .where((b) => b["booking_status"] == 3)
              .toList();
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("LOAD ERROR => $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  // ================= FORMAT DATE =================
  String formatDate(String? date) {
    if (date == null || date.isEmpty) {
      return '-';
    }
    try {
      final parsed = DateTime.parse(date);
      return DateFormat('dd/MM/yyyy').format(parsed);
    } catch (e) {
      return '-';
    }
  }

  // ================= FILTER BUTTON WIDGET =================
  Widget _buildFilterButton(
    String text, {
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          // สีพื้นหลังของปุ่มตอนที่ถูกเลือก
          color: isSelected ? Colors.grey.shade300 : Colors.white,
          // เส้นขอบของปุ่มฟิลเตอร์
          border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            // สีตัวอักษรของปุ่มตอนที่ไม่ได้ถูกเลือก / ถูกเลือก
            color: isSelected ? Colors.black87 : const Color(0xFF9E9E9E),
          ),
        ),
      ),
    );
  }

  // ================= BUILD =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🟢 ปรับพื้นหลังของทั้งหน้าจอเป็นสีเทาอ่อน เพื่อให้การ์ดสีขาวดูเด่นและลอยขึ้นมา
      backgroundColor: const Color(0xFFFAFAFA),
      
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
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(
                Icons.person_outline,
                color: Colors.black54,
                size: 28,
              ),
              onPressed: () {
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),

      // ================= DRAWER =================
      endDrawer: Drawer(
        child: Container(
          color: const Color(0xFF8BB5F1),
          child: SafeArea(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  title: const Text(
                    'แก้ไขโปรไฟล์',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EditProfileScreen(),
                      ),
                    );
                  },
                ),
                const Divider(color: Colors.white54, thickness: 1),
                ListTile(
                  title: const Text(
                    'ออกจากระบบ',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  onTap: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const Login()),
                      (route) => false,
                    );
                  },
                ),
                const Divider(color: Colors.white54, thickness: 1),
              ],
            ),
          ),
        ),
      ),

      // ================= BODY =================
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadBookings,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 30, bottom: 30),
                      child: Center(
                        child: Text(
                          'การจองของลูกค้า',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF616161),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    
                    // แถบปุ่ม Filter ตัวเลือก
                    Row(
                      children: [
                        _buildFilterButton(
                          'จอง',
                          isSelected: false,
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CustomerBookingDetail(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 14),
                        _buildFilterButton(
                          'รับ',
                          isSelected: false,
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CustomerBookingDetailScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 14),
                        _buildFilterButton(
                          'จบงาน',
                          isSelected: true,
                          onTap: () {
                            loadBookings();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    
                    // แสดงผลข้อมูลการจอง
                    bookings.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.only(top: 80),
                            child: Center(
                              child: Text(
                                "ไม่มีรายการจบงาน\n(กรุณากดเสร็จสิ้นจากหน้าสถานะรับงานก่อน)",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: bookings.length,
                            itemBuilder: (context, index) {
                              final booking = bookings[index];

                              final customerName = booking['cus_name'] ?? "ลูกค้า ${index + 1}";
                              final location = booking['travel_name'] ?? '-';
                              final province = booking['location_province'] ?? '-';
                              final travelPeriod = "${formatDate(booking['booking_start_date'])} - ${formatDate(booking['booking_end_date'])}";
                              final price = booking['booking_total_price']?.toString() ?? '0';

                              return Container(
                                margin: const EdgeInsets.only(bottom: 20),
                                width: double.infinity,
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white, // การ์ดข้อมูลยังคงใช้สีขาวบริสุทธิ์เพื่อความเด่นชัด
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      offset: const Offset(0, 4),
                                      blurRadius: 12,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      customerName,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      location,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Color(0xFF757575),
                                      ),
                                    ),
                                    Text(
                                      province,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Color(0xFF757575),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'ช่วงเวลาเดินทาง',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Color(0xFF9E9E9E),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      travelPeriod,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Color(0xFF616161),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        const Text(
                                          'ราคารวมราคา/วัน/คน',
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Color(0xFF9E9E9E),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          price,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFF4DB6AC),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ),
    );
  }
}