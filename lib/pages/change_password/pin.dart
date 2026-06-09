import 'dart:async'; // ⭐ เพิ่มตัวนี้เข้ามาเพื่อใช้งาน Timer
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/change_password/newpassword.dart';
import 'package:http/http.dart' as http;

class Pin extends StatefulWidget {
  final String email;
  final String
  expiresAt; // ⭐ รับเวลาหมดอายุ (ISO String) ส่งมาจากหน้าลืมรหัสผ่าน

  const Pin({super.key, required this.email, required this.expiresAt});

  @override
  State<Pin> createState() => _PinState();
}

class _PinState extends State<Pin> {
  final TextEditingController pinController = TextEditingController();
  bool isLoading = false;

  // ===== ส่วนของระบบนับถอยหลัง =====
  Timer? _countdownTimer;
  String _timeDisplay = "02:00"; // ข้อความที่จะแสดงผลบนหน้าจอ
  bool _isTimeExpired = false; // สเตตัสเช็คว่าหมดเวลาหรือยัง

  @override
  void initState() {
    super.initState();
    _startCountdown(); // ⭐ เริ่มทำงานจับเวลาทันทีที่หน้านี้เปิดขึ้นมา
  }

  void _startCountdown() {
    // แปลงเวลา ISO String จากหลังบ้านมาเป็นเวลาของเครื่องโทรศัพท์
    final expiryTime = DateTime.parse(widget.expiresAt).toLocal();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      final difference = expiryTime.difference(now);

      // ถ้าเวลาหมดแล้ว หรือติดลบ
      if (difference.isNegative || difference.inSeconds <= 0) {
        setState(() {
          _timeDisplay = "00:00";
          _isTimeExpired = true;
          _countdownTimer?.cancel(); // หยุดการทำงานของ Timer
        });
      } else {
        // คำนวณนาทีและวินาทีที่เหลืออยู่
        final minutes = difference.inMinutes
            .remainder(60)
            .toString()
            .padLeft(2, '0');
        final seconds = difference.inSeconds
            .remainder(60)
            .toString()
            .padLeft(2, '0');

        setState(() {
          _timeDisplay = "$minutes:$seconds";
        });
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer
        ?.cancel(); // ⭐ ล้างระบบ Timer ออกจากหน่วยความจำเมื่อย้ายหน้า ป้องกัน App ค้าง
    pinController.dispose();
    super.dispose();
  }

  Future<void> verifyPin() async {
    FocusScope.of(context).unfocus();

    // ดักไว้ก่อน: ถ้าเวลาถอยหลังหมดแล้ว ห้ามทำงานต่อ
    if (_isTimeExpired) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("PIN หมดอายุแล้ว กรุณากดย้อนกลับเพื่อขอรหัสใหม่"),
        ),
      );
      return;
    }

    final pin = pinController.text.trim();

    if (pin.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("กรุณากรอก PIN")));
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(ApiEndpoints.verifypinPassword),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": widget.email, "pin": pin}),
      );

      final data = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 200) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                Newpassword(email: widget.email, resetId: data["reset_id"]),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "PIN ไม่ถูกต้อง")),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("เชื่อมต่อเซิร์ฟเวอร์ไม่ได้")),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFC),
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenHeight * 0.25,
            child: Container(color: const Color(0xFFFAFAFA)),
          ),

          Positioned(
            top: screenHeight * 0.22,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 40,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pin ความปลอดภัย',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3B2FA9),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'ยืนยันหมายเลขของคุณ',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E3A34),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // ⭐ การแสดงผลตัวเลขนับถอยหลังแบบ Real-time บนหน้าจอ
                    Center(
                      child: Column(
                        children: [
                          Text(
                            _isTimeExpired
                                ? 'รหัส PIN หมดอายุแล้ว'
                                : 'รหัส PIN จะหมดอายุในอีก',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: _isTimeExpired
                                  ? Colors.red
                                  : const Color(0xFF2C3E50),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _timeDisplay,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: _isTimeExpired
                                  ? Colors.red
                                  : const Color(0xFF3B2FA9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    const Text(
                      'ป้อน PIN ของคุณที่นี่เพื่อเข้าสู่ระบบ',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: pinController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => verifyPin(),
                      textAlign: TextAlign.center,
                      enabled:
                          !_isTimeExpired, // ⭐ ถ้าหมดเวลาแล้ว จะสั่งล็อกไม่ให้พิมพ์ข้อความเพิ่ม
                      style: TextStyle(
                        fontSize: 18,
                        letterSpacing: 4,
                        color: _isTimeExpired ? Colors.grey : Colors.black,
                      ),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 15,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: Colors.black12,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: Color(0xFF7FA9ED),
                            width: 2,
                          ),
                        ),
                        disabledBorder: OutlineInputBorder(
                          // รูปแบบเส้นขอบตอนโดนบล็อกพิมพ์
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: Colors.black12,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    Center(
                      child: SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          // ⭐ เงื่อนไขเปิด/ปิดปุ่ม: หากโหลดอยู่ หรือเวลาหมดไปแล้ว จะคลิกปุ่มไม่ได้ (เป็น null)
                          onPressed: (isLoading || _isTimeExpired)
                              ? null
                              : verifyPin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7FA9ED),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                Colors.grey[300], // สีปุ่มตอนกดไม่ได้
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  "ยืนยัน",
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}
