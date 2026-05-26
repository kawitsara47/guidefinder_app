import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:http/http.dart' as http;

class BookingDetailPage extends StatefulWidget {
  final String bookingId;
  final VoidCallback? onBackToHome;

  const BookingDetailPage({
    super.key,
    required this.bookingId,
    this.onBackToHome,
  });

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage> {
  Map<String, dynamic>? bookingData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBookingDetail();
  }

  Future<void> fetchBookingDetail() async {
    try {
      final url = ApiEndpoints.bookingDetail(widget.bookingId);

      final response = await http.get(
        Uri.parse(url),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          bookingData = data['data'];
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint(e.toString());

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color greyTitle = Colors.grey.shade600;
    final Color greyDetail = Colors.grey.shade500;

    final int bookingStatus =
        int.tryParse(
          bookingData?['booking_status']
                  ?.toString() ??
              '0',
        ) ??
        0;

    final bool canShowGuideContact =
        bookingStatus == 1 ||
        bookingStatus == 3;

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false, // ป้องกันไม่ให้ Flutter ใส่ปุ่มย้อนกลับให้อัตโนมัติ

        title: ShaderMask(
          shaderCallback: (bounds) {
            return const LinearGradient(
              colors: [
                Color(0xFF6A1B9A),
                Color(0xFF1976D2),
                Color(0xFF00BCD4),
              ],
            ).createShader(bounds);
          },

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

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : bookingData == null
              ? const Center(
                  child: Text(
                    "ไม่พบข้อมูล",
                  ),
                )
              : SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Center(
                        child: Text(
                          'รายละเอียดการจอง',

                          style: TextStyle(
                            fontSize: 24,
                            fontWeight:
                                FontWeight.w600,

                            color: greyTitle,
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 14,
                      ),

                      Center(
                        child: Container(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),

                          decoration:
                              BoxDecoration(
                            color:
                                bookingStatus == 1
                                    ? Colors
                                        .green
                                        .shade50
                                    : bookingStatus ==
                                            2
                                        ? Colors
                                            .red
                                            .shade50
                                        : bookingStatus ==
                                                3
                                            ? Colors
                                                .blue
                                                .shade50
                                            : Colors
                                                .orange
                                                .shade50,

                            borderRadius:
                                BorderRadius.circular(
                              20,
                            ),
                          ),

                          child: Text(
                            getStatusText(
                              bookingStatus,
                            ),

                            style: TextStyle(
                              fontWeight:
                                  FontWeight.w600,

                              color:
                                  bookingStatus == 1
                                      ? Colors
                                          .green
                                      : bookingStatus ==
                                              2
                                          ? Colors
                                              .red
                                          : bookingStatus ==
                                                  3
                                              ? Colors
                                                  .blue
                                              : Colors
                                                  .orange,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 30,
                      ),

                      const Text(
                        'การจองของคุณ',

                        style: TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight.bold,

                          color:
                              Color(0xFF1976D2),
                        ),
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      _row(
                        "วันที่",

                        "${formatDate(bookingData!['booking_start_date'])} - "
                        "${formatDate(bookingData!['booking_end_date'])}",
                      ),

                      _row(
                        "สถานที่",

                        bookingData!['travel_name']
                                ?.toString() ??
                            '-',
                      ),

                      _row(
                        "จังหวัด",

                        bookingData![
                                    'location_province']
                                ?.toString() ??
                            '-',
                      ),

                      _row(
                        "จำนวนคน",

                        "${bookingData!['booking_cus_amount'] ?? '-'}",
                      ),

                      const SizedBox(
                        height: 20,
                      ),

                      const Divider(),

                      const SizedBox(
                        height: 20,
                      ),

                      const Text(
                        'รายละเอียดราคา',

                        style: TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight.bold,

                          color:
                              Color(0xFF1976D2),
                        ),
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,

                        children: [
                          Text(
                            'ราคารวม(บาท)',

                            style: TextStyle(
                              color:
                                  greyDetail,
                            ),
                          ),

                          Text(
                            "${bookingData!['booking_total_price'] ?? '0'}",

                            style:
                                const TextStyle(
                              fontSize: 18,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 20,
                      ),

                      const Divider(),

                      const SizedBox(
                        height: 20,
                      ),

                      if (canShowGuideContact) ...[
                        const Text(
                          'ช่องทางติดต่อ',

                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                                FontWeight.bold,

                            color:
                                Color(0xFF1976D2),
                          ),
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        _contact(
                          "คุณ ${bookingData!['guides_name'] ?? '-'}",
                        ),

                        _contact(
                          "ภาษาสื่อสาร : ${bookingData!['guides_language'] ?? '-'}",
                        ),

                        _contact(
                          bookingData!['guides_email']
                                  ?.toString() ??
                              '-',
                        ),

                        _contact(
                          "Facebook : ${bookingData!['guides_facebook'] ?? '-'}",
                        ),

                        _contact(
                          bookingData!['guides_phonenumber']
                                  ?.toString() ??
                              '-',
                        ),
                      ] else ...[
                        Container(
                          width:
                              double.infinity,

                          padding:
                              const EdgeInsets.all(
                            16,
                          ),

                          decoration:
                              BoxDecoration(
                            color: const Color(
                              0xFFF5F5F5,
                            ),

                            borderRadius:
                                BorderRadius.circular(
                              12,
                            ),
                          ),

                          child: const Text(
                            "รอไกด์ยืนยันรับงานก่อน จึงจะแสดงข้อมูลติดต่อ",

                            textAlign:
                                TextAlign.center,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }

  // --- ย้ายฟังก์ชันและ Widget ย่อยทั้งหมดมาไว้ล่างสุดของคลาส ---

  Widget _row(
    String label,
    String value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 6,
      ),

      child: Row(
        mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,

        children: [
          Text(label),

          Flexible(
            child: Text(
              value,

              textAlign:
                  TextAlign.right,

              style:
                  const TextStyle(
                color: greyText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _contact(String text) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 7,
      ),

      child: Text(text),
    );
  }

  String formatDate(String? date) {
    if (date == null) {
      return "-";
    }

    try {
      final dt = DateTime.parse(date);

      return "${dt.day.toString().padLeft(2, '0')}/"
          "${dt.month.toString().padLeft(2, '0')}/"
          "${dt.year + 543}";
    } catch (e) {
      return date;
    }
  }

  String getStatusText(int status) {
    switch (status) {
      case 1:
        return "รับงานแล้ว";

      case 2:
        return "ยกเลิกการจอง";

      case 3:
        return "เสร็จสิ้น";

      default:
        return "รอไกด์รับงาน";
    }
  }
}

const Color greyText = Color(0xFF555555);