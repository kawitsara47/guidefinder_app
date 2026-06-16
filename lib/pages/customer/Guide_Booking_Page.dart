import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/customer/my_bookings_page.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:guide_finder_application/pages/customer/main_screen.dart';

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
  final VoidCallback onBookingSuccess;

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
    required this.onBookingSuccess,
  });

  @override
  State<GuideBookingPage> createState() => _GuideBookingPageState();
}

class _GuideBookingPageState extends State<GuideBookingPage> {
  final DateRangePickerController _datePickerController = DateRangePickerController();
  final TextEditingController _peopleController = TextEditingController(text: "1");

  final Color primaryBlue = const Color(0xFF1976D2);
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
    _datePickerController.dispose();
    _peopleController.dispose();
    super.dispose();
  }

  DateTime normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  bool isUnavailable(DateTime date) {
    final d = normalize(date);
    return unavailableDates.any((x) => x == d);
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
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("ไกด์รับได้สูงสุด ${widget.maxPeople} คน"),
          backgroundColor: Colors.red,
        ),
      );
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
      final res = await http.get(Uri.parse(ApiEndpoints.getUnavailableDates(widget.guideId)));
      final data = jsonDecode(res.body);
      List temp = data["data"] ?? [];
      List<DateTime> dates = [];

      for (var item in temp) {
        DateTime start = DateTime.parse(item["booking_start_date"]).toLocal();
        DateTime end = DateTime.parse(item["booking_end_date"]).toLocal();

        for (DateTime d = start; !d.isAfter(end); d = d.add(const Duration(days: 1))) {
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

  /*Future<void> saveBooking() async {
    final people = int.tryParse(_peopleController.text) ?? 1;

    if (people > widget.maxPeople) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("ไกด์รับได้สูงสุด ${widget.maxPeople} คน"),
          backgroundColor: Colors.black,
        ),
      );
      return;
    }

    final userId = await Session.getUserId();
    final body = {
      "gid": widget.guideId,
      "cid": userId,
      "travel_id": widget.locationId,
      "people": people,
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

      if (!mounted) return;

      if (res.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("ส่งคำขอการจองสำเร็จแล้ว"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MyBookingsPage()),
        );
      } else {
        final msg = jsonDecode(res.body)["message"] ?? "จองไม่สำเร็จ";
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }*/

  Future<void> saveBooking() async {
    final people = int.tryParse(_peopleController.text) ?? 1;

    if (people > widget.maxPeople) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("ไกด์รับได้สูงสุด ${widget.maxPeople} คน"),
          backgroundColor: Colors.black,
        ),
      );
      return;
    }

    final userId = await Session.getUserId();
    final body = {
      "gid": widget.guideId,
      "cid": userId,
      "travel_id": widget.locationId,
      "people": people,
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

      if (!mounted) return;

      if (res.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("ส่งคำขอการจองสำเร็จแล้ว"),
            backgroundColor: Colors.green,
          ),
        );
        
        // ✨ [แก้ไขจุดสำคัญ] สั่งให้ทำงานผ่าน Callback ที่ส่งมาจาก MainScreen
        // ฟังก์ชันนี้จะสลับ Index ไปที่หน้าประวัติการจอง (Index 1) และสั่งดึงข้อมูล API ใหม่ให้ทันที
        widget.onBookingSuccess();

        // ↩️ ถอยหลังกลับออกจากหน้าจอง เพื่อกลับเข้าสู่หน้าหลัก (MainScreen) ที่มี Navbar ด้านล่าง
        Navigator.pop(context);
        
      } else {
        final msg = jsonDecode(res.body)["message"] ?? "จองไม่สำเร็จ";
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Center(
              child: Text(
                "การจอง",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: widget.guideImage.isNotEmpty
                        ? Image.network(
                            widget.guideImage,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: buttonBlue.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(Icons.person, color: primaryBlue, size: 32),
                            ),
                          )
                        : Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: buttonBlue.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.person, color: primaryBlue, size: 32),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "คุณ ${widget.guideName}",
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "ภาษาสื่อสาร : ${widget.languages}",
                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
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
                controller: _datePickerController,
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
                selectableDayPredicate: (date) => !isUnavailable(date),
                cellBuilder: (BuildContext context, DateRangePickerCellDetails details) {
                  final date = normalize(details.date);
                  final unavailable = isUnavailable(date);

                  return Container(
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: unavailable ? Colors.black.withOpacity(0.20) : Colors.transparent,
                      border: unavailable ? Border.all(color: Colors.black, width: 1) : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      date.day.toString(),
                      style: TextStyle(
                        color: unavailable ? Colors.black : Colors.black,
                        fontWeight: unavailable ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  );
                },
                onSelectionChanged: (args) {
                  if (args.value is PickerDateRange) {
                    final range = args.value;

                    if (range.startDate != null) {
                      if (isUnavailable(range.startDate!)) {
                        _datePickerController.selectedRange = const PickerDateRange(null, null);
                        return;
                      }

                      if (range.endDate != null) {
                        if (isUnavailable(range.endDate!)) {
                          _datePickerController.selectedRange = const PickerDateRange(null, null);
                          return;
                        }

                        DateTime checkDate = range.startDate!;
                        bool containsUnavailable = false;

                        while (!checkDate.isAfter(range.endDate!)) {
                          if (isUnavailable(checkDate)) {
                            containsUnavailable = true;
                            break;
                          }
                          checkDate = checkDate.add(const Duration(days: 1));
                        }

                        if (containsUnavailable) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('ไม่สามารถเลือกช่วงเวลาที่ทับวันจองแล้วได้')),
                          );
                          _datePickerController.selectedRange = const PickerDateRange(null, null);
                          return;
                        }

                        setState(() {
                          startDate = range.startDate!;
                          endDate = range.endDate!;
                        });
                        calculatePrice();
                      } else {
                        setState(() {
                          startDate = range.startDate!;
                          endDate = range.startDate!;
                        });
                        calculatePrice();
                      }
                    }
                  }
                },
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "จำนวน คน",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: decreasePeople,
                      icon: Icon(Icons.remove_circle, color: primaryBlue, size: 32),
                    ),
                    SizedBox(
                      width: 60,
                      child: TextField(
                        controller: _peopleController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(border: InputBorder.none),
                        onChanged: (value) {
                          int people = int.tryParse(value) ?? 1;

                          if (people > widget.maxPeople) {
                            _peopleController.text = widget.maxPeople.toString();
                            _peopleController.selection = TextSelection.fromPosition(
                              TextPosition(offset: _peopleController.text.length),
                            );

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("ไกด์รับได้สูงสุด ${widget.maxPeople} คน"),
                                backgroundColor: Colors.black,
                              ),
                            );
                          }
                          calculatePrice();
                        },
                      ),
                    ),
                    IconButton(
                      onPressed: increasePeople,
                      icon: Icon(Icons.add_circle, color: primaryBlue, size: 32),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            // 🔄 ปรับจาก _info() มาเป็น Padding และ Row โดยตรง
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("สถานที่", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
                  Text(widget.locationName, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("จังหวัด", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
                  Text(widget.province, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                ],
              ),
            ),

            const SizedBox(height: 16),
            const Text(
              "รายละเอียดการชำระเงิน",
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black),
            ),
            const Divider(height: 20, thickness: 1, color: Color(0xFFE0E0E0)),

            // 🔄 ปรับรายละเอียดราคามาเป็น Padding และ Row โดยตรงเช่นกัน
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("การชำระเงินทั้งหมด(บาท)", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
                  Text(NumberFormat('#,###').format(totalPrice), style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                ],
              ),
            ),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: saveBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttonBlue,
                  shadowColor: buttonBlue.withOpacity(0.3),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  "ส่งคำขอการจอง",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}