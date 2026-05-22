import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/customer/my_bookings_page.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class GuideBookingPage extends StatefulWidget {
  final int guideId;
  final String guideName;
  final String languages;
  final String province;
  final String guideImage;
  final int locationId;
  final String locationName;
  final int pricePerDay;
  final int maxPeople;

  const GuideBookingPage({
    super.key,
    required this.guideId,
    required this.guideName,
    required this.languages,
    required this.province,
    required this.guideImage,
    required this.locationId,
    required this.locationName,
    required this.pricePerDay,
    required this.maxPeople,
  });

  @override
  State<GuideBookingPage> createState() => _GuideBookingPageState();
}

class _GuideBookingPageState extends State<GuideBookingPage> {
  final TextEditingController _peopleController = TextEditingController(
    text: "1",
  );

  final Color primaryBlue = const Color(0xFF1976D2);
  // 🩵 กำหนดสีฟ้าอ่อนสำหรับปุ่มด้านล่าง
  final Color buttonBlue = const Color(0xFF90CAF9);

  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();

  int totalPrice = 0;
  int totalDays = 1;

  List<DateTime> unavailableDates = [];

  @override
  void initState() {
    super.initState();
    calculatePrice();
    fetchUnavailableDates();
  }

  @override
  void dispose() {
    _peopleController.dispose();
    super.dispose();
  }

  // ================= NORMALIZE DATE & CHECKER =================
  DateTime normalize(DateTime d) {
    return DateTime(d.year, d.month, d.day);
  }

  bool isUnavailable(DateTime date) {
    final d = normalize(date);
    return unavailableDates.any((x) => x == d);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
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

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 20),

            const Text(
              "การจอง",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 20),

            // ================= CALENDAR =================
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(12),
              child: SfDateRangePicker(
                backgroundColor: Colors.white,

                selectionMode: DateRangePickerSelectionMode.range,
                minDate: DateTime.now(),
                enablePastDates: false,

                selectionShape: DateRangePickerSelectionShape.circle,
                selectionRadius: 18,

                selectionColor: primaryBlue,
                startRangeSelectionColor: primaryBlue,
                endRangeSelectionColor: primaryBlue,
                rangeSelectionColor: primaryBlue.withOpacity(0.2),

                selectableDayPredicate: (date) {
                  return !isUnavailable(date);
                },

                cellBuilder:
                    (BuildContext context, DateRangePickerCellDetails details) {
                      final date = normalize(details.date);
                      final unavailable = isUnavailable(date);

                      return Container(
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: unavailable
                              ? Colors.red.withOpacity(0.20)
                              : Colors.transparent,
                          border: unavailable
                              ? Border.all(color: Colors.red, width: 1)
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          date.day.toString(),
                          style: TextStyle(
                            color: unavailable ? Colors.red : Colors.black,
                            fontWeight: unavailable
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      );
                    },

                onSelectionChanged: (args) {
                  if (args.value is PickerDateRange) {
                    final range = args.value;

                    if (range.startDate != null && range.endDate != null) {
                      setState(() {
                        startDate = range.startDate!;
                        endDate = range.endDate!;
                      });
                      calculatePrice();
                    }
                  }
                },
              ),
            ),

            const SizedBox(height: 25),

            // ================= PEOPLE =================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "จำนวนคน",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: decreasePeople,
                      icon: Icon(
                        Icons.remove_circle,
                        color: primaryBlue,
                        size: 32,
                      ),
                    ),
                    SizedBox(
                      width: 60,
                      child: TextField(
                        controller: _peopleController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                        ),
                        onChanged: (_) => calculatePrice(),
                      ),
                    ),
                    IconButton(
                      onPressed: increasePeople,
                      icon: Icon(
                        Icons.add_circle,
                        color: primaryBlue,
                        size: 32,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ================= INFO =================
            _info("สถานที่", widget.locationName),
            _info("จังหวัด", widget.province),
            _info("สูงสุด", "${widget.maxPeople} คน"),
            _info(
              "ราคาต่อวัน",
              "${NumberFormat('#,###').format(widget.pricePerDay)} บาท",
            ),
            _info("จำนวนวัน", "$totalDays วัน"),

            const Divider(height: 35),

            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "${NumberFormat('#,###').format(totalPrice)} บาท",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // ================= BUTTON (สีฟ้าอ่อน) =================
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: saveBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttonBlue, // เปลี่ยนเป็นสีฟ้าอ่อนแล้ว
                  shadowColor: buttonBlue.withOpacity(0.3),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "ส่งคำขอการจอง",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors
                        .white, // ตัวหนังสือสีขาวตัดกับพื้นหลังฟ้าอ่อนชัดเจน
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _info(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void calculatePrice() {
    int people = int.tryParse(_peopleController.text) ?? 1;
    int days = endDate.difference(startDate).inDays + 1;

    setState(() {
      totalDays = days < 1 ? 1 : days;
      totalPrice = widget.pricePerDay * people * totalDays;
    });
  }

  void increasePeople() {
    int p = int.tryParse(_peopleController.text) ?? 1;
    if (p < widget.maxPeople) {
      _peopleController.text = (p + 1).toString();
      calculatePrice();
    }
  }

  void decreasePeople() {
    int p = int.tryParse(_peopleController.text) ?? 1;
    if (p > 1) {
      _peopleController.text = (p - 1).toString();
      calculatePrice();
    }
  }

  Future<void> fetchUnavailableDates() async {
    try {
      final res = await http.get(
        Uri.parse(ApiEndpoints.getUnavailableDates(widget.guideId)),
      );

      final data = jsonDecode(res.body);
      List temp = data["data"] ?? [];

      List<DateTime> dates = [];

      for (var item in temp) {
        DateTime start = DateTime.parse(item["booking_start_date"]).toLocal();
        DateTime end = DateTime.parse(item["booking_end_date"]).toLocal();

        for (
          DateTime d = start;
          !d.isAfter(end);
          d = d.add(const Duration(days: 1))
        ) {
          dates.add(normalize(d));
        }
      }

      setState(() {
        unavailableDates = dates;
      });
    } catch (e) {
      debugPrint("ERROR: $e");
    }
  }

  Future<void> saveBooking() async {
    final userId = await Session.getUserId();

    final body = {
      "gid": widget.guideId,
      "cid": userId,
      "travel_id": widget.locationId,
      "people": int.tryParse(_peopleController.text) ?? 1,
      "start_date": DateFormat('yyyy-MM-dd').format(startDate),
      "end_date": DateFormat('yyyy-MM-dd').format(endDate),
      "total_price": totalPrice,
    };

    try {
      final res = await http.post(
        Uri.parse(ApiEndpoints.booking),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      debugPrint("STATUS: ${res.statusCode}");
      debugPrint("BODY: ${res.body}");

      if (!mounted) return;

      if (res.statusCode == 201) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MyBookingsPage()),
        );
      } else {
        final msg = jsonDecode(res.body)["message"] ?? "จองไม่สำเร็จ";
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }
}
