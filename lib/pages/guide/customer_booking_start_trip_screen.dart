import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_completed_screen.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_detail.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_detail_screen.dart';
import 'package:guide_finder_application/pages/guide/edit_profile_screen.dart';
import 'package:guide_finder_application/pages/register/login.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class CustomerBookingStartTripScreen extends StatefulWidget {
  const CustomerBookingStartTripScreen({super.key});

  @override
  State<CustomerBookingStartTripScreen> createState() =>
      _CustomerBookingStartTripScreenState();
}

class _CustomerBookingStartTripScreenState
    extends State<CustomerBookingStartTripScreen> {
  bool isLoading = true;
  bool isUpdating = false;
  List bookings = [];

  // 🔘 ตัวแปรเช็คสถานะปุ่มฟิลเตอร์ที่ถูกเลือก (หน้าปัจจุบันคือ 'เริ่มทริป')
  String selectedFilter = 'เริ่มทริป';

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  // ================= LOAD BOOKINGS =================
  Future<void> loadBookings() async {
  try {
    setState(() => isLoading = true);

    final guideId = await Session.getGuideId();

    if (guideId == null) {
      setState(() => isLoading = false);
      return;
    }

    final url = ApiEndpoints.getGuideBookings(
      guideId.toString(),
    );

    final response = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 10));

    print("STATUS CODE => ${response.statusCode}");
    print("BODY => ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final List bookingData = data["data"] ?? [];

      // Debug ดูสถานะทั้งหมด
      for (var item in bookingData) {
        print(
          "BOOKING ID=${item['booking_queue_id']} STATUS=${item['booking_status']}",
        );
      }

      setState(() {
        bookings = bookingData.where((b) {
          return int.tryParse(
                b["booking_status"].toString(),
              ) ==
              3;
        }).toList();

        isLoading = false;
      });

      print("START TRIP COUNT => ${bookings.length}");
    } else {
      setState(() => isLoading = false);
    }
  } catch (e) {
    debugPrint("LOAD ERROR => $e");
    setState(() => isLoading = false);
  }
}

  // ================= FINISH BOOKING JOB (จบงาน) =================
  Future<void> finishBookingJob(int bookingId) async {
    if (isUpdating) return;

    setState(() => isUpdating = true);

    try {
      final response = await http.patch(
        Uri.parse(ApiEndpoints.finishBooking(bookingId.toString())),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"booking_status": 4}),
      );

      if (response.statusCode == 200) {
        if (!mounted) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("จบงานสำเร็จ")));

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const CustomerBookingCompletedScreen(),
          ),
        );
      }
    } catch (e) {
      debugPrint("FINISH ERROR => $e");
    } finally {
      if (mounted) setState(() => isUpdating = false);
    }
  }

  // ================= FORMAT DATE =================
  String formatDate(String? date) {
    if (date == null || date.isEmpty) {
      return "-";
    }
    try {
      final parsed = DateTime.parse(date);
      return DateFormat('dd/MM/yyyy').format(parsed);
    } catch (e) {
      return "-";
    }
  }

  // ================= FILTER BUTTON WIDGET =================
  Widget _buildFilterButton(String text, {required VoidCallback onTap}) {
    final bool isSelected = selectedFilter == text;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = text;
        });
        onTap();
      },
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

  // ================= BUILD =================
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
          : Stack(
              children: [
                RefreshIndicator(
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
                                "จอง",
                                onTap: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const CustomerBookingDetail(),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 10),
                              _buildFilterButton(
                                "รับ",
                                onTap: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const CustomerBookingDetailScreen(),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 10),
                              _buildFilterButton(
                                "เริ่มทริป",
                                onTap: () {
                                  // หน้าปัจจุบัน
                                },
                              ),
                              const SizedBox(width: 10),
                              _buildFilterButton(
                                "จบงาน",
                                onTap: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const CustomerBookingCompletedScreen(),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 25),

                        // ================= EMPTY STATE =================
                        if (bookings.isEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.only(top: 80),
                              child: Text(
                                "ไม่มีรายการเริ่มทริป\n(กรุณากดเริ่มทริปจากหน้าสถานะรับงานก่อน)",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),

                        // ================= LIST CARD รายการที่เริ่มทริปแล้ว =================
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: bookings.length,
                          itemBuilder: (context, index) {
                            final booking = bookings[index];

                            final customerName =
                                booking['cus_name'] ?? "ลูกค้า 1";
                            final location = booking["travel_name"] ?? "-";
                            final province =
                                booking["location_province"] ?? "-";
                            final price =
                                booking["booking_total_price"]?.toString() ??
                                "0";
                            final travelPeriod =
                                "${formatDate(booking["booking_start_date"])} - ${formatDate(booking["booking_end_date"])}";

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
                                  Text(
                                    customerName,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    location,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  Text(
                                    province,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  Text(
                                    'ช่วงเวลาเดินทาง',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    travelPeriod,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  Row(
                                    children: [
                                      Text(
                                        'ราคารวมราคา/วัน/คน',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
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
                                  const SizedBox(height: 22),

                                  // ปุ่มกดส่งสเตตัสเสร็จสิ้น/จบงาน ย้ายไปอยู่ขวาล่างคู่สีพาสเทล
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: SizedBox(
                                      width: 160,
                                      child: ElevatedButton(
                                        onPressed: isUpdating
                                            ? null
                                            : () {
                                                finishBookingJob(
                                                  int.parse(
                                                    booking["booking_queue_id"]
                                                        .toString(),
                                                  ),
                                                );
                                              },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFF7EAAEC,
                                          ), // ใช้สีฟ้านมพาสเทลตัวเดียวกัน
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                          ),
                                        ),
                                        child: const Text(
                                          "เสร็จสิ้น",
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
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

                // หน้ากากโหลดดิ้งความโปร่งใสขณะเซฟงานลงระบบ API
                if (isUpdating)
                  Container(
                    color: Colors.black12,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
    );
  }
}
