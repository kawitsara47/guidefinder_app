import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/customer/booking_detail_page.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';

class MyBookingsPage extends StatefulWidget {
  final Function(Widget page)? onOpenPage;
  final VoidCallback? goHome;

  const MyBookingsPage({super.key, this.onOpenPage, this.goHome});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  List<dynamic> _bookings = [];
  bool _isLoading = true;

  final Color greyTitle = Colors.grey.shade600;
  final Color greyDetail = Colors.grey.shade400;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('th');
    _fetchUserBookings();
  }

  // ✅ logic ยกเลิกตามกฎ
  bool canCancelBooking(Map item) {
    final int status = int.tryParse(item['booking_status'].toString()) ?? -1;

    // เริ่มทริป / จบงาน
    if (status >= 3) return false;

    // ยังไม่รับงาน
    if (status == 0) return true;

    // รับงานแล้ว → ต้องเหลือ 3 วัน
    if (status == 1) {
      try {
        final startDate = DateTime.parse(item['booking_start_date'].toString());

        final now = DateTime.now();
        final diffDays = startDate.difference(now).inDays;

        return diffDays >= 3;
      } catch (e) {
        return false;
      }
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: ShaderMask(
          shaderCallback: (bounds) {
            return const LinearGradient(
              colors: [Color(0xFF6A1B9A), Color(0xFF1976D2), Color(0xFF00BCD4)],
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

      body: RefreshIndicator(
        onRefresh: _fetchUserBookings,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 20),

                Center(
                  child: Text(
                    'การจองของฉัน',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      color: greyTitle,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                _isLoading
                    ? const Padding(
                        padding: EdgeInsets.only(top: 100),
                        child: CircularProgressIndicator(),
                      )
                    : _bookings.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(top: 100),
                        child: Text(
                          "ยังไม่มีประวัติการจอง",
                          style: TextStyle(color: greyDetail),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _bookings.length,
                        itemBuilder: (context, index) {
                          final item = _bookings[index];

                          final int status =
                              int.tryParse(item['booking_status'].toString()) ??
                              -1;

                          String statusText;
                          Color statusColor;

                          switch (status) {
                            case 0:
                              statusText = "รอการยืนยันจากไกด์";
                              statusColor = Colors.orange;
                              break;
                            case 1:
                              statusText = "รับงานแล้ว";
                              statusColor = Colors.green;
                              break;
                            case 2:
                              statusText = "ยกเลิก";
                              statusColor = Colors.red;
                              break;
                            case 3:
                              statusText = "เริ่มทริป";
                              statusColor = Colors.blue;
                              break;
                            case 4:
                              statusText = "จบงานแล้ว";
                              statusColor = Colors.grey;
                              break;
                            default:
                              statusText = "-";
                              statusColor = Colors.grey;
                          }

                          return Container(
                            margin: const EdgeInsets.only(bottom: 20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(15),
                              onTap: () {
                                if (widget.onOpenPage != null) {
                                  widget.onOpenPage!(
                                    BookingDetailPage(
                                      bookingId: item['booking_queue_id']
                                          .toString(),
                                      onBackToHome: widget.goHome,
                                    ),
                                  );
                                } else {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => BookingDetailPage(
                                        bookingId: item['booking_queue_id']
                                            .toString(),
                                      ),
                                    ),
                                  );
                                }
                              },

                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          child: Image.network(
                                            item['travel_image'] ?? '',
                                            height: 90,
                                            width: 90,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                Container(
                                                  height: 90,
                                                  width: 90,
                                                  color: Colors.grey.shade100,
                                                  child: Icon(
                                                    Icons.image,
                                                    color: greyDetail,
                                                  ),
                                                ),
                                          ),
                                        ),

                                        const SizedBox(width: 15),

                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item['travel_name'] ?? '',
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: greyTitle,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                item['location_province'] ?? '',
                                                style: TextStyle(
                                                  color: greyDetail,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                "${_formatThaiDate(item['booking_start_date'])} - ${_formatThaiDate(item['booking_end_date'])}",
                                                style: TextStyle(
                                                  color: greyTitle,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                "สถานะ: $statusText",
                                                style: TextStyle(
                                                  color: statusColor,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),

                                    // ✅ ปุ่มยกเลิก (สี่เหลี่ยม)
                                    if (canCancelBooking(item)) ...[
                                      const SizedBox(height: 12),
                                      Align(
                                        alignment: Alignment.bottomRight,
                                        child: SizedBox(
                                          height: 40,
                                          width: 140,
                                          child: OutlinedButton(
                                            onPressed: () => _cancelBooking(
                                              item['booking_queue_id']
                                                  .toString(),
                                            ),
                                            style: OutlinedButton.styleFrom(
                                              side: const BorderSide(
                                                color: Color(0xFFFF4D4D),
                                                width: 1.5,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              backgroundColor: Colors.white,
                                            ),
                                            child: const Text(
                                              "ยกเลิก",
                                              style: TextStyle(
                                                color: Color(0xFFFF4D4D),
                                                fontWeight: FontWeight.w500,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatThaiDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';

    try {
      DateTime dt = DateTime.parse(dateStr);
      int thaiYear = dt.year + 543;

      return "${dt.day.toString().padLeft(2, '0')}/"
          "${dt.month.toString().padLeft(2, '0')}/$thaiYear";
    } catch (e) {
      return '-';
    }
  }

  Future<void> _fetchUserBookings() async {
    setState(() => _isLoading = true);

    try {
      final id = await Session.getUserId();
      final url = ApiEndpoints.getCustomerBookings("$id");

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          if (data is List) {
            _bookings = data;
          } else {
            _bookings = data['data'] ?? [];
          }
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _cancelBooking(String bookingId) async {
  try {
    final url = ApiEndpoints.cancelBooking(bookingId);

    final response = await http.patch(Uri.parse(url));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      _showSnack("ยกเลิกสำเร็จ");

      setState(() {
        _bookings.removeWhere(
          (e) => e['booking_queue_id'].toString() == bookingId,
        );
      });
    } else {
      _showSnack(data['message'] ?? "ยกเลิกไม่สำเร็จ");
    }
  } catch (e) {
    _showSnack("Error: $e");
  }
}

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
