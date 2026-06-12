import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_completed_screen.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_detail.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_start_trip_screen.dart';
import 'package:guide_finder_application/pages/guide/edit_profile_screen.dart';
import 'package:guide_finder_application/pages/register/login.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class CustomerBookingDetailScreen extends StatefulWidget {
  const CustomerBookingDetailScreen({super.key});

  @override
  State<CustomerBookingDetailScreen> createState() =>
      _CustomerBookingDetailScreenState();
}

class _CustomerBookingDetailScreenState
    extends State<CustomerBookingDetailScreen> {
  bool isLoading = true;
  bool isUpdating = false;
  List bookings = [];
  String selectedFilter = 'รับ';

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  Future<void> loadBookings() async {
    try {
      final guideId = await Session.getGuideId();
      final response = await http.get(
        Uri.parse(ApiEndpoints.getGuideBookings(guideId.toString())),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          bookings = data["data"] ?? [];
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

  Future<void> startTripJob(int bookingId) async {
    if (isUpdating) return;

    setState(() {
      isUpdating = true;
    });

    try {
      final response = await http.patch(
        Uri.parse(ApiEndpoints.startBooking(bookingId)),
      );

      if (response.statusCode == 200) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("เริ่มทริปสำเร็จ")),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const CustomerBookingStartTripScreen(),
          ),
        );
      } else {
        final data = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "เริ่มทริปไม่สำเร็จ")),
        );
      }
    } catch (e) {
      debugPrint("START TRIP ERROR => $e");
    } finally {
      if (mounted) {
        setState(() {
          isUpdating = false;
        });
      }
    }
  }

  String formatDate(String? date) {
    if (date == null || date.isEmpty) {
      return "-";
    }
    final parsed = DateTime.parse(date);
    return DateFormat('dd/MM/yyyy').format(parsed);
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
          : Stack(
              children: [
                SingleChildScrollView(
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

                      // 🔄 ปรับจาก _buildStatusIndicator() เดิม มาเขียนโครงสร้างปุ่มเลือกฟิลเตอร์ตรงๆ
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                setState(() => selectedFilter = 'จอง');
                                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CustomerBookingDetail()));
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                decoration: BoxDecoration(
                                  color: selectedFilter == 'จอง' ? Colors.grey.shade200 : Colors.white,
                                  border: Border.all(color: selectedFilter == 'จอง' ? Colors.grey.shade400 : const Color(0xFFEAEAEA), width: 1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text('จอง', style: TextStyle(fontSize: 15, fontWeight: selectedFilter == 'จอง' ? FontWeight.bold : FontWeight.normal, color: selectedFilter == 'จอง' ? Colors.black87 : Colors.black54)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: () {
                                setState(() => selectedFilter = 'รับ');
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                decoration: BoxDecoration(
                                  color: selectedFilter == 'รับ' ? Colors.grey.shade200 : Colors.white,
                                  border: Border.all(color: selectedFilter == 'รับ' ? Colors.grey.shade400 : const Color(0xFFEAEAEA), width: 1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text('รับ', style: TextStyle(fontSize: 15, fontWeight: selectedFilter == 'รับ' ? FontWeight.bold : FontWeight.normal, color: selectedFilter == 'รับ' ? Colors.black87 : Colors.black54)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: () {
                                setState(() => selectedFilter = 'เริ่มทริป');
                                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CustomerBookingStartTripScreen()));
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                decoration: BoxDecoration(
                                  color: selectedFilter == 'เริ่มทริป' ? Colors.grey.shade200 : Colors.white,
                                  border: Border.all(color: selectedFilter == 'เริ่มทริป' ? Colors.grey.shade400 : const Color(0xFFEAEAEA), width: 1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text('เริ่มทริป', style: TextStyle(fontSize: 15, fontWeight: selectedFilter == 'เริ่มทริป' ? FontWeight.bold : FontWeight.normal, color: selectedFilter == 'เริ่มทริป' ? Colors.black87 : Colors.black54)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: () {
                                setState(() => selectedFilter = 'จบงาน');
                                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CustomerBookingCompletedScreen()));
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                decoration: BoxDecoration(
                                  color: selectedFilter == 'จบงาน' ? Colors.grey.shade200 : Colors.white,
                                  border: Border.all(color: selectedFilter == 'จบงาน' ? Colors.grey.shade400 : const Color(0xFFEAEAEA), width: 1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text('จบงาน', style: TextStyle(fontSize: 15, fontWeight: selectedFilter == 'จบงาน' ? FontWeight.bold : FontWeight.normal, color: selectedFilter == 'จบงาน' ? Colors.black87 : Colors.black54)),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      // 🔄 ปรับจาก ListView.builder เดิม เปลี่ยนมาใช้ลูป .map() ร่วมกับการเช็คสถานะงานโดยตรง
                      if (bookings.where((b) => b["booking_status"] == 1 || b["booking_status"] == 2).isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: 80),
                            child: Text('ไม่มีรายการรับงาน', style: TextStyle(fontSize: 16, color: Colors.grey)),
                          ),
                        )
                      else
                        ...bookings.where((b) => b["booking_status"] == 1 || b["booking_status"] == 2).map((booking) {
                          final int currentStatus = booking["booking_status"] ?? 0;
                          final customerName = booking["cus_name"] ?? "ลูกค้า 1";
                          final String rawPhone = booking["cus_phonenumber"]?.toString() ?? "";
                          final customerPhone = rawPhone.isNotEmpty ? formatPhoneNumber(rawPhone) : "-";
                          final location = booking["travel_name"] ?? "วัดพุทธวนาราม";
                          final province = booking["location_province"] ?? "มหาสารคาม";
                          final price = booking["booking_total_price"]?.toString() ?? "1500";
                          final travelPeriod = "${formatDate(booking["booking_start_date"])} - ${formatDate(booking["booking_end_date"])}";

                          return Container(
                            margin: const EdgeInsets.only(bottom: 20),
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
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black87),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.phone_android, size: 16, color: Colors.grey.shade500),
                                    const SizedBox(width: 6),
                                    Text(
                                      customerPhone,
                                      style: TextStyle(fontSize: 15, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(location, style: const TextStyle(fontSize: 15, color: Colors.black87)),
                                Text(province, style: const TextStyle(fontSize: 15, color: Colors.black87)),
                                const SizedBox(height: 12),
                                Text('ช่วงเวลาเดินทาง', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                                const SizedBox(height: 2),
                                Text(travelPeriod, style: const TextStyle(fontSize: 15, color: Colors.black87)),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Text('ราคารวมราคา/วัน/คน', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                                    const SizedBox(width: 8),
                                    Text(
                                      price,
                                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF49D4A7)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 22),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: SizedBox(
                                    width: 160,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        if (currentStatus == 2) ...[
                                          Container(
                                            margin: const EdgeInsets.only(bottom: 8),
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: Colors.red.shade50,
                                              border: Border.all(color: Colors.red),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: const Text(
                                              "❌ ลูกค้ายกเลิกงานนี้แล้ว",
                                              textAlign: TextAlign.center,
                                              style: TextStyle(color: Colors.red, fontSize: 12),
                                            ),
                                          ),
                                          const Text(
                                            "ไม่สามารถเริ่มทริปได้",
                                            textAlign: TextAlign.end,
                                            style: TextStyle(color: Colors.red, fontSize: 13),
                                          ),
                                        ] else
                                          ElevatedButton(
                                            onPressed: isUpdating
                                                ? null
                                                : () async {
                                                    await startTripJob(booking["booking_queue_id"]);
                                                  },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(0xFF6BAAF7),
                                              foregroundColor: Colors.white,
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(14),
                                              ),
                                              padding: const EdgeInsets.symmetric(vertical: 14),
                                            ),
                                            child: const Text(
                                              "เริ่มทริป",
                                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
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