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
      final response = await http.get(Uri.parse(url));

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

  String formatPhoneNumber(String phone) {
    String cleaned = phone.trim();
    if (cleaned.length == 10) {
      return "${cleaned.substring(0, 3)}-${cleaned.substring(3, 6)}-${cleaned.substring(6)}";
    } else if (cleaned.length == 9) {
      return "${cleaned.substring(0, 2)}-${cleaned.substring(2, 5)}-${cleaned.substring(5)}";
    }
    return cleaned;
  }

  String formatDate(String? date) {
    if (date == null) return "-";
    try {
      final dt = DateTime.parse(date);
      return "${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year + 543}";
    } catch (e) {
      return date;
    }
  }

  String bookingStatusText(int status) {
    switch (status) {
      case 0: return "รอการยืนยันจากไกด์";
      case 1: return "รับงานแล้ว";
      case 2: return "ยกเลิก";
      case 3: return "เริ่มทริป";
      case 4: return "จบงานแล้ว";
      default: return "-";
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color greyTitle = Colors.grey.shade600;
    final Color greyDetail = Colors.grey.shade500;
    const Color greyText = Color(0xFF555555); // ย้ายเข้ามาด้านในเพื่อให้เรียกใช้ได้ง่ายขึ้น

    final int bookingStatus = int.tryParse(bookingData?['booking_status']?.toString() ?? '0') ?? 0;
    final bool canShowGuideContact = [1, 3, 4].contains(bookingStatus);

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
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : bookingData == null
          ? const Center(child: Text("ไม่พบข้อมูล"))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      'รายละเอียดการจอง',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: greyTitle),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: bookingStatus == 1
                            ? Colors.green.shade50
                            : bookingStatus == 2
                            ? Colors.red.shade50
                            : bookingStatus == 3
                            ? Colors.blue.shade50
                            : Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        bookingStatusText(bookingStatus),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: bookingStatus == 1
                              ? Colors.green
                              : bookingStatus == 2
                              ? Colors.red
                              : bookingStatus == 3
                              ? Colors.blue
                              : Colors.orange,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'การจองของคุณ',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1976D2)),
                  ),
                  const SizedBox(height: 12),

                  // 🔄 ปรับจาก _row() เดิม มาใช้ Padding, Row โดยตรง
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("วันที่"),
                        Flexible(
                          child: Text(
                            "${formatDate(bookingData!['booking_start_date'])} - ${formatDate(bookingData!['booking_end_date'])}",
                            textAlign: TextAlign.right,
                            style: const TextStyle(color: greyText),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("สถานที่"),
                        Flexible(
                          child: Text(
                            bookingData!['travel_name']?.toString() ?? '-',
                            textAlign: TextAlign.right,
                            style: const TextStyle(color: greyText),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("จังหวัด"),
                        Flexible(
                          child: Text(
                            bookingData!['location_province']?.toString() ?? '-',
                            textAlign: TextAlign.right,
                            style: const TextStyle(color: greyText),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("จำนวนคน"),
                        Flexible(
                          child: Text(
                            "${bookingData!['booking_cus_amount'] ?? '-'}",
                            textAlign: TextAlign.right,
                            style: const TextStyle(color: greyText),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 20),
                  const Text(
                    'รายละเอียดราคา',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1976D2)),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('ราคารวม(บาท)', style: TextStyle(color: greyDetail)),
                      Text(
                        "${bookingData!['booking_total_price'] ?? '0'}",
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 20),

                  if (canShowGuideContact) ...[
                    const Text(
                      'ช่องทางติดต่อ',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1976D2)),
                    ),
                    const SizedBox(height: 12),

                    // 🔄 ปรับจาก _contact() เดิม มาใช้ Padding ตรงๆ
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Text("คุณ ${bookingData!['guides_name'] ?? '-'}", style: const TextStyle(fontSize: 15, color: Colors.black87)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Text("ภาษาสื่อสาร : ${bookingData!['guides_language'] ?? '-'}", style: const TextStyle(fontSize: 15, color: Colors.black87)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Text(bookingData!['guides_email']?.toString() ?? '-', style: const TextStyle(fontSize: 15, color: Colors.black87)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Text("Facebook : ${bookingData!['guides_facebook'] ?? '-'}", style: const TextStyle(fontSize: 15, color: Colors.black87)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Text(
                        bookingData!['guides_phonenumber'] != null
                            ? "เบอร์โทรศัพท์ : ${formatPhoneNumber(bookingData!['guides_phonenumber'].toString())}"
                            : "เบอร์โทรศัพท์ : -",
                        style: const TextStyle(fontSize: 15, color: Colors.black87),
                      ),
                    ),
                  ] else ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        "รอไกด์ยืนยันรับงานก่อน จึงจะแสดงข้อมูลติดต่อ",
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}