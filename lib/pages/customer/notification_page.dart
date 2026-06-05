import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:http/http.dart' as http;
import 'popup_review.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  List<Map<String, dynamic>> notifications = [];
  bool isLoading = true;
  int unreadCount = 0;

  IO.Socket? socket;

  @override
  void initState() {
    super.initState();
    unreadCount = 0;
    _initializePage();
  }

  @override
  void dispose() {
    socket?.disconnect();
    socket?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), 

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        centerTitle: false, 
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF6A1B9A), Color(0xFF1976D2), Color(0xFF00BCD4)],
          ).createShader(bounds),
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

      body: Column(
        children: [
          const SizedBox(height: 30),

          Center(
            child: Text(
              "แจ้งเตือน",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
            ),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : notifications.isEmpty
                ? const Center(child: Text("ไม่มีการแจ้งเตือน"))
                : RefreshIndicator(
                    onRefresh: fetchFinishedTrips,
                    child: ListView.builder(
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        final item = notifications[index];

                        // ดึงค่าสถานะการรีวิว
                        final reviewedPlace = item["reviewed_place"] ?? 0;
                        final reviewedGuide = item["reviewed_guide"] ?? 0;

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          child: Container(
                            width: screenWidth * 0.9,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  spreadRadius: 1,
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start, 
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['title'] ?? 'การบริการเสร็จเรียบร้อย',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        "หากคุณพอใจ รบกวนช่วยให้คะแนนรีวิว\n${item['message'] ?? ''}",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey.shade600,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 10),

                                // เช็คเงื่อนไขแสดงปุ่ม หรือ แสดงข้อความรีวิวแล้ว
                                if (!(reviewedPlace == 1 && reviewedGuide == 1))
                                  ElevatedButton(
                                    onPressed: () {
                                      _showReviewPopup(item['booking_queue_id']);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF7FB0EC), 
                                      foregroundColor: Colors.white,
                                      elevation: 0, 
                                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Text(
                                      "รีวิว",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  )
                                else
                                  const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    child: Text(
                                      "รีวิวแล้ว",
                                      style: TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _initializePage() async {
    await fetchFinishedTrips();
    initSocket();
  }

  Future<void> fetchFinishedTrips() async {
    try {
      final cusId = await Session.getCustomerId();

      if (cusId == null) {
        setState(() {
          isLoading = false;
        });
        return;
      }

      final url = ApiEndpoints.getBookingHistory(
        cusId.toString(),
      );

      debugPrint("REQUEST URL : $url");

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
        },
      );

      debugPrint("STATUS CODE : ${response.statusCode}");
      debugPrint("API RESPONSE : ${response.body}");

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);

        List rawList = decoded["data"] ?? [];

        final parsed = rawList.map<Map<String, dynamic>>((trip) {
          return {
            "booking_queue_id": trip["booking_queue_id"]?.toString() ?? "",
            "title": "การบริการเสร็จเรียบร้อย",
            "message": trip["travel_name"] ?? "ไม่มีชื่อสถานที่",
            "reviewed_place": trip["reviewed_place"] ?? 0,
            "reviewed_guide": trip["reviewed_guide"] ?? 0,
          };
        }).toList();

        setState(() {
          notifications = parsed;
          unreadCount = parsed.length;
          isLoading = false;
        });
      } else {
        debugPrint("API ERROR Status Code : ${response.statusCode}");
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("FETCH ERROR : $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  void initSocket() async {
    final cusId = await Session.getCustomerId();
    if (cusId == null) return;

    socket = IO.io("https://guidefinder-api.onrender.com", {
      "transports": ["websocket"],
      "autoConnect": false,
    });

    socket!.connect();

    socket!.onConnect((_) {
      debugPrint("🟢 Socket Connected Successfully!");
      socket!.emit("join_room", cusId.toString());
    });

    socket!.onConnectError((data) {
      debugPrint("🔴 Socket Connect Error: $data");
    });

    socket!.onDisconnect((_) {
      debugPrint("❌ Socket Disconnected");
    });

    socket!.on("job_finished_notification", (data) {
      debugPrint("🔔 Received Socket Data: $data");
      if (!mounted) return;

      setState(() {
        notifications.insert(0, {
          "booking_queue_id": data["booking_queue_id"]?.toString() ?? "",
          "title": data["title"] ?? "การบริการเสร็จเรียบร้อย",
          "message": data["message"] ?? "ไกด์ได้สิ้นสุดการเดินทางแล้ว",
          "reviewed_place": data["reviewed_place"] ?? 0, // รองรับกรณี Real-time payload มีฟิลด์นี้มาด้วย
          "reviewed_guide": data["reviewed_guide"] ?? 0,
        });
        unreadCount++;
      });
    });
  }

  void _showReviewPopup(dynamic bookingQueueId) {
    if (bookingQueueId == null || bookingQueueId.toString().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("ไม่พบ booking_queue_id")),
      );
      return;
    }

    final idString = bookingQueueId.toString();

    showDialog(
      context: context,
      builder: (_) => PopupReview(
        bookingQueueId: idString,
        onReviewSuccess: () {
          // แทนที่จะลบการ์ดทิ้งทันที เราเปลี่ยนมารีเฟรชสถานะใหม่ให้เป็น "รีวิวแล้ว" บนหน้าจอแทนได้ครับ
          _updateNotificationStatus(idString);
        },
      ),
    );
  }

  // ปรับปรุงฟังก์ชัน: เปลี่ยนจากลบการ์ดทิ้ง เป็นการเปลี่ยนสถานะเป็นรีวิวแล้วบน UI ทันที
  void _updateNotificationStatus(String bookingQueueId) {
    setState(() {
      final index = notifications.indexWhere((item) => item['booking_queue_id'].toString() == bookingQueueId);
      if (index != -1) {
        notifications[index]['reviewed_place'] = 1;
        notifications[index]['reviewed_guide'] = 1;
      }
      if (unreadCount > 0) {
        unreadCount--;
      }
    });
  }
}