import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_completed_screen.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_detail.dart';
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

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  // ================= LOAD BOOKINGS =================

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

  // ================= FINISH BOOKING =================

  Future<void> finishBookingJob(int bookingId) async {
  if (isUpdating) return;

  setState(() {
    isUpdating = true;
  });

  try {
    final response = await http.patch(
      Uri.parse(ApiEndpoints.finishBooking(bookingId.toString())),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"booking_status": 3}),
    );

    if (response.statusCode == 200) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("จบงานสำเร็จ")),
      );

      await loadBookings();

      // 🔥 FIX: เด้งไปหน้าจบงาน
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const CustomerBookingCompletedScreen(),
        ),
      );
    } else {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("เกิดข้อผิดพลาด")),
      );
    }
  } catch (e) {
    debugPrint("FINISH ERROR => $e");

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("ERROR : $e")),
    );
  } finally {
    if (mounted) {
      setState(() {
        isUpdating = false;
      });
    }
  }
}

  // ================= FORMAT DATE =================

  String formatDate(String? date) {
    if (date == null || date.isEmpty) {
      return "-";
    }

    final parsed = DateTime.parse(date);

    return DateFormat('dd/MM/yyyy').format(parsed);
  }

  // ================= STATUS BUTTON =================

  // ================= STATUS BUTTON =================

  Widget _buildStatusIndicator(
    String text, {
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),

        decoration: BoxDecoration(
          color: isSelected ? Colors.grey.shade300 : Colors.white,

          border: Border.all(color: const Color(0xFFE0E0E0), width: 1),

          borderRadius: BorderRadius.circular(30),
        ),

        child: Text(
          text,

          style: TextStyle(
            fontSize: 16,

            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,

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
      backgroundColor: Colors.grey.shade100,

      // ================= APPBAR =================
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
          : Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Center(
                        child: Text(
                          "การจองของลูกค้า",

                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF616161),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ================= STATUS BUTTONS =================
                      Row(
                        children: [
                          _buildStatusIndicator(
                            "จอง",

                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CustomerBookingDetail(),
                                ),
                              );
                            },
                          ),

                          const SizedBox(width: 10),

                          _buildStatusIndicator("รับ", isSelected: true),

                          const SizedBox(width: 10),

                          _buildStatusIndicator(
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

                      const SizedBox(height: 20),

                      // ================= EMPTY =================
                      if (bookings.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: 100),

                            child: Text(
                              'ไม่มีรายการรับงาน',

                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),

                      // ================= LIST =================
                      ListView.builder(
                        shrinkWrap: true,

                        physics: const NeverScrollableScrollPhysics(),

                        itemCount: bookings.length,

                        itemBuilder: (context, index) {
                          final booking = bookings[index];

                          final int currentStatus =
                              booking["booking_status"] ?? 0;

                          // 🔥 หน้า "รับงาน" แสดงเฉพาะ status 1
                          if (currentStatus != 1) {
                            return const SizedBox();
                          }

                          final customerName = booking["cus_name"] ?? "-";

                          final location = booking["travel_name"] ?? "-";

                          final province = booking["location_province"] ?? "-";

                          final price =
                              booking["booking_total_price"]?.toString() ?? "0";

                          final travelPeriod =
                              "${formatDate(booking["booking_start_date"])} - ${formatDate(booking["booking_end_date"])}";

                          return Container(
                            margin: const EdgeInsets.only(bottom: 20),

                            padding: const EdgeInsets.all(20),

                            decoration: BoxDecoration(
                              color: Colors.white,

                              borderRadius: BorderRadius.circular(10),

                              boxShadow: const [
                                BoxShadow(
                                  color: Color.fromRGBO(0, 0, 0, 0.05),

                                  blurRadius: 4,
                                ),
                              ],
                            ),

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Text(
                                  customerName,

                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Text(location),

                                Text(province),

                                const SizedBox(height: 15),

                                const Text(
                                  'ช่วงเวลาเดินทาง',

                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Color(0xff616161),
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(travelPeriod),

                                const SizedBox(height: 15),

                                Row(
                                  children: [
                                    const Text(
                                      'ราคารวม/วัน/คน',

                                      style: TextStyle(
                                        fontSize: 16,

                                        color: Color(0xff616161),
                                      ),
                                    ),

                                    const SizedBox(width: 5),

                                    Text(
                                      price,

                                      style: const TextStyle(
                                        color: Colors.green,

                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 20),

                                Align(
                                  alignment: Alignment.centerRight,

                                  child: SizedBox(
                                    width: 160,

                                    child: ElevatedButton(
                                      onPressed: isUpdating
                                          ? null
                                          : () async {
                                              await finishBookingJob(
                                                booking["booking_queue_id"],
                                              );
                                            },

                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF8BB5F1,
                                        ),

                                        foregroundColor: Colors.white,

                                        elevation: 0,

                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),

                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                      ),

                                      child: const Text(
                                        "เสร็จสิ้น",

                                        style: TextStyle(
                                          fontSize: 16,

                                          fontWeight: FontWeight.bold,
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

                // ================= LOADING OVERLAY =================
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
