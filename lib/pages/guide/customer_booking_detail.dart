import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_completed_screen.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_detail_screen.dart';
// 🔥 Import หน้าเริ่มทริปเข้ามาใช้งาน
import 'package:guide_finder_application/pages/guide/customer_booking_start_trip_screen.dart';
import 'package:guide_finder_application/pages/guide/edit_profile_screen.dart';
import 'package:guide_finder_application/pages/register/login.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class CustomerBookingDetail extends StatefulWidget {
  const CustomerBookingDetail({super.key});

  @override
  State<CustomerBookingDetail> createState() => _CustomerBookingDetailState();
}

class _CustomerBookingDetailState extends State<CustomerBookingDetail> {
  List bookings = [];
  bool isLoading = true;

  // 🔘 เพิ่มตัวแปรเช็คสถานะปุ่มฟิลเตอร์ที่ถูกเลือก (หน้าปัจจุบันคือ 'จอง')
  String selectedFilter = 'จอง';

  @override
  void initState() {
    super.initState();
    fetchBookings();
  }

  // ================= FETCH BOOKINGS =================
  Future<void> fetchBookings() async {
    try {
      setState(() => isLoading = true);
      final guideId = await Session.getGuideId();
      if (guideId == null) {
        setState(() => isLoading = false);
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
          bookings = bookingData;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("FETCH ERROR => $e");
    }
  }

  // ================= ACCEPT BOOKING =================
  Future<void> acceptBooking(int bookingId) async {
    try {
      final response = await http.patch(
        Uri.parse(ApiEndpoints.acceptBooking(bookingId.toString())),
      );
      final data = jsonDecode(response.body);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["message"] ?? "รับงานสำเร็จ")),
      );

      if (response.statusCode == 200) {
        await fetchBookings();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const CustomerBookingDetailScreen(),
          ),
        );
      }
    } catch (e) {
      debugPrint("ACCEPT ERROR => $e");
    }
  }

  Future<void> cancelBooking(int bookingId) async {
    try {
      final response = await http.patch(
        Uri.parse(ApiEndpoints.guideCancelBooking(bookingId.toString())),
      );

      final data = jsonDecode(response.body);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["message"] ?? "ยกเลิกสำเร็จ")),
      );

      if (response.statusCode == 200) {
        await fetchBookings(); // รีเฟรช list
      }
    } catch (e) {
      debugPrint("CANCEL ERROR => $e");
    }
  }

  String formatDate(String date) {
    if (date.isEmpty) return "-";
    try {
      final parsed = DateTime.parse(date);
      return DateFormat('dd/MM/yyyy').format(parsed);
    } catch (e) {
      return "-";
    }
  }

  // ================= STATUS TEXT =================
  String bookingStatusText(int status) {
    switch (status) {
      case 0:
        return "รอการยืนยันจากไกด์";
      case 1:
        return "รับงานแล้ว";
      case 2:
        return "ยกเลิก";
      case 3:
        return "เริ่มทริป";
      case 4:
        return "จบงานแล้ว";
      default:
        return "-";
    }
  }

  // ================= FILTER BUTTON WIDGET =================
  Widget _buildFilterButton(String text, {required VoidCallback onTap}) {
    // เช็คว่าข้อความตรงกับฟิลเตอร์ที่เลือกอยู่หรือไม่เพื่อแสดงไฮไลท์สี
    final bool isSelected = selectedFilter == text;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = text; // อัปเดตสีปุ่มเมื่อถูกกด
        });
        onTap(); // เรียกทำงาน Navigation ต่อไป
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          // เปลี่ยนสีพื้นหลังเป็นเทาอ่อนเมื่อกดเลือก เพื่อให้ตรงตาม UI ไฮไลท์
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
            color: isSelected ? Colors.black : Colors.black54,
          ),
        ),
      ),
    );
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
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchBookings,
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
                          'การจองของลูกค้า',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF555555),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // ================= แถบปุ่มฟิลเตอร์สลับสีตามการเลือก =================
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterButton(
                            'จอง',
                            onTap: () {
                              // อยู่หน้าเดิม ไม่ต้อง Push ซ้ำ
                            },
                          ),
                          const SizedBox(width: 10),
                          _buildFilterButton(
                            'รับ',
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
                            'เริ่มทริป',
                            onTap: () {
                              // 🔥 เพิ่มเส้นทางนำทางไปหน้าเริ่มทริปตามต้องการ
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const CustomerBookingStartTripScreen(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 10),
                          _buildFilterButton(
                            'จบงาน',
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

                    if (bookings.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.only(top: 80),
                          child: Text(
                            'ไม่มีรายการจอง',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ),
                      ),

                    // ================= รายการการ์ดจองข้อมูลลูกค้า =================
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: bookings.length,
                      itemBuilder: (context, index) {
                        final booking = bookings[index];
                        final int currentStatus =
                            booking["booking_status"] ?? 0;

                        if (currentStatus != 0) return const SizedBox();

                        final customerName = booking["cus_name"] ?? "ลูกค้า 1";
                        final location =
                            booking["travel_name"] ?? "วัดพุทธวนาราม";
                        final province =
                            booking["location_province"] ?? "มหาสารคาม";
                        final price =
                            booking["booking_total_price"]?.toString() ??
                            "1500";
                        final status = bookingStatusText(currentStatus);
                        final travelPeriod =
                            "${formatDate(booking["booking_start_date"] ?? '')} - ${formatDate(booking["booking_end_date"] ?? '')}";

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
                              const SizedBox(height: 12),

                              Row(
                                children: [
                                  Text(
                                    'สถานะ:',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    status,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFFFFB057),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 22),

                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () async {
                                        await cancelBooking(
                                          booking["booking_queue_id"],
                                        );
                                      },
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(
                                          0xFFE96B56,
                                        ),
                                        side: const BorderSide(
                                          color: Color(0xFFE96B56),
                                          width: 1,
                                        ),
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
                                        'ยกเลิก',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () async {
                                        await acceptBooking(
                                          booking["booking_queue_id"],
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF7EAAEC,
                                        ),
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
                                        'รับงาน',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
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
