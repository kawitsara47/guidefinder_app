import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_detail.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_detail_screen.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_start_trip_screen.dart';
import 'package:guide_finder_application/pages/guide/edit_profile_screen.dart';
import 'package:guide_finder_application/pages/register/login.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class CustomerBookingCompletedScreen extends StatefulWidget {
  // 🛠️ ป้องกัน Error เวลาเปลี่ยนหน้าข้ามไปข้ามมาจากหน้าอื่นในระบบเก่า
  const CustomerBookingCompletedScreen({
    super.key,
    int? guideId,
    String? guideName,
    String? languages,
    String? province,
    String? guideImage,
    int? locationId,
    String? locationName,
    int? pricePerDay,
    int? maxPeople,
  });

  @override
  State<CustomerBookingCompletedScreen> createState() =>
      _CustomerBookingCompletedScreenState();
}

class _CustomerBookingCompletedScreenState
    extends State<CustomerBookingCompletedScreen> {
  bool isLoading = true;
  List bookings = [];
  String selectedFilter = 'จบงาน';

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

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

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List bookingData = data["data"] ?? [];

        setState(() {
          bookings = bookingData
              .where((b) => b["booking_status"]?.toString() == "4")
              .toList();
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("LOAD ERROR => $e");
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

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

  String formatPhoneNumber(String phone) {
    String cleaned = phone.trim();
    if (cleaned.length == 10) {
      return "${cleaned.substring(0, 3)}-${cleaned.substring(3, 6)}-${cleaned.substring(6)}";
    } else if (cleaned.length == 9) {
      return "${cleaned.substring(0, 2)}-${cleaned.substring(2, 5)}-${cleaned.substring(5)}";
    }
    return cleaned;
  }

  Widget _buildFilterButton(String text, {required VoidCallback onTap}) {
    final bool isSelected = selectedFilter == text;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.grey.shade200 : Colors.white,
          border: Border.all(
            color: isSelected ? Colors.grey.shade400 : const Color(0xFFEAEAEA),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 15,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.black87 : Colors.black54,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBookingCards() {
    if (bookings.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 80),
          child: Center(
            child: Text(
              "ไม่มีรายการจบงาน",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),
        ),
      ];
    }

    return bookings.map((booking) {
      final customerName = booking['cus_name'] ?? "ลูกค้า 1";
      final String rawPhone = booking["cus_phonenumber"]?.toString() ?? "";
      final customerPhone = rawPhone.isNotEmpty ? formatPhoneNumber(rawPhone) : "-";

      final location = booking['travel_name'] ?? '-';
      final province = booking['location_province'] ?? '-';
      final travelPeriod =
          "${formatDate(booking['booking_start_date'])} - ${formatDate(booking['booking_end_date'])}";
      final price = booking['booking_total_price']?.toString() ?? '0';

      // 🛠️ คืนค่าโครงสร้างตำแหน่งเดิม 100% แต่ใช้ Container, Row, Column, Padding จัดสัดส่วนตามที่ขอ
      return Container(
        margin: const EdgeInsets.only(bottom: 20),
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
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
            // ชื่อลูกค้า
            Container(
              child: Text(
                customerName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
            const Padding(padding: EdgeInsets.only(top: 4)),
            Container(
              child: Row(
                children: [
                  Icon(Icons.phone_android, size: 16, color: Colors.grey.shade500),
                  const Padding(padding: EdgeInsets.only(left: 6)),
                  Text(
                    customerPhone,
                    style: TextStyle(
                      fontSize: 15, 
                      color: Colors.grey.shade700, 
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Padding(padding: EdgeInsets.only(top: 8)),
            Container(
              child: Text(
                location, 
                style: const TextStyle(fontSize: 15, color: Colors.black87)
              ),
            ),
            Container(
              child: Text(
                province, 
                style: const TextStyle(fontSize: 15, color: Colors.black87)
              ),
            ),
            
            // เว้นระยะห่างก่อนแสดงหัวข้อช่วงเวลา
            const Padding(padding: EdgeInsets.only(top: 12)),
            
            Container(
              child: Text(
                'ช่วงเวลาเดินทาง', 
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600)
              ),
            ),
            
            const Padding(padding: EdgeInsets.only(top: 2)),
            
            Container(
              child: Text(
                travelPeriod, 
                style: const TextStyle(fontSize: 15, color: Colors.black87)
              ),
            ),
            
            // เว้นระยะห่างก่อนแสดงราคารวม
            const Padding(padding: EdgeInsets.only(top: 12)),
            
            // แถวราคารวม
            Container(
              child: Row(
                children: [
                  Text(
                    'ราคารวมราคา/วัน/คน', 
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600)
                  ),
                  const Padding(padding: EdgeInsets.only(left: 8)),
                  Text(
                    price,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF49D4A7),
                    ),
                  ),
                ],
              ),
            ),
            
            const Padding(padding: EdgeInsets.only(top: 12)),
          
            Container(
              child: Row(
                children: [
                  Text(
                    'สถานะ:', 
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600)
                  ),
                  const Padding(padding: EdgeInsets.only(left: 8)),
                  const Text(
                    'จบงานแล้ว',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
                Icons.account_circle_outlined,
                color: Colors.black26,
                size: 36,
              ),
              onPressed: () {
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
          const SizedBox(width: 14),
        ],
      ),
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
                    Navigator.pop(context);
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
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadBookings,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 10, bottom: 20),
                        child: Text(
                          "การจองของลูกค้า",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF555555),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterButton(
                            'จอง',
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => const CustomerBookingDetail()),
                              );
                            },
                          ),
                          const SizedBox(width: 10),
                          _buildFilterButton(
                            'รับ',
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => const CustomerBookingDetailScreen()),
                              );
                            },
                          ),
                          const SizedBox(width: 10),
                          _buildFilterButton(
                            'เริ่มทริป',
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => const CustomerBookingStartTripScreen()),
                              );
                            },
                          ),
                          const SizedBox(width: 10),
                          _buildFilterButton(
                            'จบงาน',
                            onTap: () {
                              // หน้าปัจจุบัน
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                    ..._buildBookingCards(),
                  ],
                ),
              ),
            ),
    );
  }
}