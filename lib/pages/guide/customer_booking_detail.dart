import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_completed_screen.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_detail_screen.dart';
import 'package:guide_finder_application/pages/guide/edit_profile_screen.dart';
import 'package:guide_finder_application/pages/register/login.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class CustomerBookingDetail extends StatefulWidget {
  const CustomerBookingDetail({super.key});

  @override
  State<CustomerBookingDetail> createState() =>
      _CustomerBookingDetailState();
}

class _CustomerBookingDetailState
    extends State<CustomerBookingDetail> {
  List bookings = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBookings();
  }

  // ================= FETCH BOOKINGS =================

  Future<void> fetchBookings() async {
  try {

    setState(() {
      isLoading = true;
    });

    final guideId = await Session.getGuideId();

    debugPrint(
      "GUIDE ID => $guideId",
    );

    if (guideId == null) {

      setState(() {
        isLoading = false;
      });

      debugPrint(
        "GUIDE ID IS NULL",
      );

      return;
    }

    // ================= URL =================

    final url =
        ApiEndpoints.getGuideBookings(
      guideId.toString(),
    );

    debugPrint(
      "FETCH URL => $url",
    );

    // ================= API =================

    final response = await http
        .get(Uri.parse(url))
        .timeout(
          const Duration(seconds: 10),
        );

    debugPrint(
      "STATUS CODE => ${response.statusCode}",
    );

    debugPrint(
      "RESPONSE BODY => ${response.body}",
    );

    // ================= SUCCESS =================

    if (response.statusCode == 200) {

      final data =
          jsonDecode(response.body);

      final List bookingData =
          data["data"] ?? [];

      debugPrint(
        "BOOKING COUNT => ${bookingData.length}",
      );

      setState(() {
        bookings = bookingData;
        isLoading = false;
      });

    } else {

      setState(() {
        isLoading = false;
      });

      debugPrint(
        "API ERROR => ${response.statusCode}",
      );
    }

  } catch (e) {

    setState(() {
      isLoading = false;
    });

    debugPrint(
      "FETCH ERROR => $e",
    );
  }
}

  // ================= ACCEPT BOOKING =================

  Future<void> acceptBooking(
    int bookingId,
  ) async {
    try {
      final response = await http.patch(
        Uri.parse(
          ApiEndpoints.acceptBooking(
            bookingId.toString(),
          ),
        ),
      );

      final data = jsonDecode(response.body);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            data["message"] ?? "รับงานสำเร็จ",
          ),
        ),
      );

      if (response.statusCode == 200) {
        fetchBookings();
      }
    } catch (e) {
      debugPrint("ACCEPT ERROR => $e");
    }
  }

  // ================= FORMAT DATE =================

  String formatDate(String date) {
    if (date.isEmpty) return "-";

    try {
      final parsed = DateTime.parse(date);

      return DateFormat(
        'dd/MM/yyyy',
      ).format(parsed);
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
        return "จบงานแล้ว";

      default:
        return "-";
    }
  }

  // ================= FILTER BUTTON =================

  Widget _buildFilterButton(
    String text, {
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 8,
        ),

        decoration: BoxDecoration(
          color: isSelected
              ? Colors.grey.shade300
              : Colors.white,

          border: Border.all(
            color: const Color(0xFFE0E0E0),
            width: 1,
          ),

          borderRadius: BorderRadius.circular(
            30,
          ),
        ),

        child: Text(
          text,

          style: TextStyle(
            fontSize: 16,

            fontWeight: isSelected
                ? FontWeight.bold
                : FontWeight.normal,

            color: isSelected
                ? Colors.black87
                : const Color(0xFF9E9E9E),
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
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        automaticallyImplyLeading: false,

        title: Padding(
          padding: const EdgeInsets.only(left: 8),

          child: ShaderMask(
            blendMode: BlendMode.srcIn,

            shaderCallback: (bounds) =>
                const LinearGradient(
              colors: [
                Color(0xFF8E44AD),
                Color(0xFF1976D2),
                Color(0xFF00BCD4),
              ],
            ).createShader(bounds),

            child: const Text(
              'GuideFinderApp',

              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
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
                Scaffold.of(
                  context,
                ).openEndDrawer();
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

                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const EditProfileScreen(),
                      ),
                    );
                  },
                ),

                const Divider(
                  color: Colors.white54,
                  thickness: 1,
                ),

                ListTile(
                  title: const Text(
                    'ออกจากระบบ',

                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),

                  onTap: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const Login(),
                      ),
                      (route) => false,
                    );
                  },
                ),

                const Divider(
                  color: Colors.white54,
                  thickness: 1,
                ),
              ],
            ),
          ),
        ),
      ),

      // ================= BODY =================

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: fetchBookings,

              child: SingleChildScrollView(
                physics:
                    const AlwaysScrollableScrollPhysics(),

                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    const Padding(
                      padding: EdgeInsets.only(
                        top: 20,
                        bottom: 10,
                      ),

                      child: Center(
                        child: Text(
                          'การจองของลูกค้า',

                          style: TextStyle(
                            fontSize: 24,
                            fontWeight:
                                FontWeight.bold,
                            color:
                                Color(0xFF616161),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // ================= STATUS BUTTONS =================

                    Row(
                      children: [
                        _buildFilterButton(
                          'จอง',
                          isSelected: true,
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

                    const SizedBox(height: 20),

                    // ================= EMPTY =================

                    if (bookings.isEmpty)
                      const Center(
                        child: Padding(
                          padding:
                              EdgeInsets.only(
                            top: 100,
                          ),

                          child: Text(
                            'ไม่มีรายการจอง',

                            style: TextStyle(
                              fontSize: 18,
                              color:
                                  Colors.grey,
                            ),
                          ),
                        ),
                      ),

                    // ================= LIST =================

                    ListView.builder(
                      shrinkWrap: true,

                      physics:
                          const NeverScrollableScrollPhysics(),

                      itemCount:
                          bookings.length,

                      itemBuilder:
                          (context, index) {
                        final booking =
                            bookings[index];

                        final int currentStatus =
                            booking[
                                    "booking_status"] ??
                                0;

                        // 🔥 แสดงเฉพาะ status 0
                        if (currentStatus !=
                            0) {
                          return const SizedBox();
                        }

                        final customerName =
                            booking["cus_name"] ??
                                "-";

                        final location =
                            booking[
                                    "travel_name"] ??
                                "-";

                        final province =
                            booking[
                                    "location_province"] ??
                                "-";

                        final price = booking[
                                    "booking_total_price"]
                                ?.toString() ??
                            "0";

                        final status =
                            bookingStatusText(
                          currentStatus,
                        );

                        final travelPeriod =
                            "${formatDate(booking["booking_start_date"] ?? '')} - ${formatDate(booking["booking_end_date"] ?? '')}";

                        return Container(
                          margin:
                              const EdgeInsets.only(
                            bottom: 20,
                          ),

                          width: double.infinity,

                          padding:
                              const EdgeInsets.all(
                            20,
                          ),

                          decoration:
                              BoxDecoration(
                            color: Colors.white,

                            borderRadius:
                                BorderRadius.circular(
                              10,
                            ),

                            boxShadow: const [
                              BoxShadow(
                                color:
                                    Color.fromRGBO(
                                  0,
                                  0,
                                  0,
                                  0.05,
                                ),

                                offset:
                                    Offset(0, 2),

                                blurRadius: 4,
                              ),
                            ],
                          ),

                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [
                              Text(
                                customerName,

                                style:
                                    const TextStyle(
                                  fontSize: 18,
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                  color: Color(
                                    0xff424242,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height: 10,
                              ),

                              Text(
                                location,
                                style:
                                    const TextStyle(
                                  fontSize: 16,
                                ),
                              ),

                              Text(
                                province,
                                style:
                                    const TextStyle(
                                  fontSize: 16,
                                ),
                              ),

                              const SizedBox(
                                height: 15,
                              ),

                              const Text(
                                'ช่วงเวลาเดินทาง',

                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(
                                    0xff616161,
                                  ),
                                ),
                              ),

                              Text(
                                travelPeriod,

                                style:
                                    const TextStyle(
                                  fontSize: 16,
                                  fontWeight:
                                      FontWeight
                                          .w500,
                                ),
                              ),

                              const SizedBox(
                                height: 15,
                              ),

                              Row(
                                children: [
                                  const Text(
                                    'ราคารวม/วัน/คน',

                                    style:
                                        TextStyle(
                                      fontSize: 16,
                                      color:
                                          Color(
                                        0xff616161,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(
                                    width: 5,
                                  ),

                                  Text(
                                    price,

                                    style:
                                        const TextStyle(
                                      fontSize: 16,
                                      fontWeight:
                                          FontWeight
                                              .bold,
                                      color: Colors
                                          .green,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(
                                height: 15,
                              ),

                              Row(
                                children: [
                                  const Text(
                                    'สถานะ:',

                                    style:
                                        TextStyle(
                                      fontSize: 16,
                                      color:
                                          Color(
                                        0xff616161,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(
                                    width: 5,
                                  ),

                                  Text(
                                    status,

                                    style:
                                        const TextStyle(
                                      fontSize: 16,
                                      fontWeight:
                                          FontWeight
                                              .w500,
                                      color: Color(
                                        0xFFFFA500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(
                                height: 20,
                              ),

                              Row(
                                children: [
                                  Expanded(
                                    child:
                                        OutlinedButton(
                                      onPressed:
                                          () {},

                                      style:
                                          OutlinedButton.styleFrom(
                                        foregroundColor:
                                            const Color(
                                          0xFFFF5252,
                                        ),

                                        side:
                                            const BorderSide(
                                          color:
                                              Color(
                                            0xFFFF5252,
                                          ),
                                          width:
                                              1.5,
                                        ),

                                        shape:
                                            RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(
                                            8,
                                          ),
                                        ),

                                        padding:
                                            const EdgeInsets.symmetric(
                                          vertical:
                                              12,
                                        ),

                                        backgroundColor:
                                            Colors
                                                .white,
                                      ),

                                      child:
                                          const Text(
                                        'ยกเลิก',

                                        style:
                                            TextStyle(
                                          fontSize:
                                              16,
                                          fontWeight:
                                              FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(
                                    width: 15,
                                  ),

                                  Expanded(
                                    child:
                                        ElevatedButton(
                                      onPressed:
                                          () async {
                                        await acceptBooking(
                                          booking[
                                              "booking_queue_id"],
                                        );
                                      },

                                      style:
                                          ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(
                                          0xFF1976D2,
                                        ),

                                        foregroundColor:
                                            Colors
                                                .white,

                                        elevation:
                                            0,

                                        shape:
                                            RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(
                                            8,
                                          ),
                                        ),

                                        padding:
                                            const EdgeInsets.symmetric(
                                          vertical:
                                              12,
                                        ),
                                      ),

                                      child:
                                          const Text(
                                        'รับงาน',

                                        style:
                                            TextStyle(
                                          fontSize:
                                              16,
                                          fontWeight:
                                              FontWeight.bold,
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