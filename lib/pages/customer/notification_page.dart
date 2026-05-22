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
      backgroundColor: const Color(0xFFF5F5F5),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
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
          const SizedBox(height: 20),

          Text(
            "แจ้งเตือน",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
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

                        return Padding(
                          padding: const EdgeInsets.all(10),
                          child: Container(
                            width: screenWidth * 0.9,
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),

                            child: Row(
                              children: [
                                const Icon(
                                  Icons.notifications_active,
                                  color: Color(0xFF85B1E9),
                                ),

                                const SizedBox(width: 10),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(item['title'] ?? ''),
                                      const SizedBox(height: 5),
                                      Text(item['message'] ?? ''),
                                    ],
                                  ),
                                ),

                                ElevatedButton(
                                  onPressed: () {
                                    _showReviewPopup(item['booking_queue_id']);
                                  },
                                  child: const Text("รีวิว"),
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
        setState(() => isLoading = false);
        return;
      }

      final response = await http.get(
        Uri.parse(ApiEndpoints.getBookingHistory(cusId.toString())),
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);

        List rawList = decoded is List ? decoded : decoded['data'] ?? [];

        final parsed = rawList.map<Map<String, dynamic>>((trip) {
          return {
            "booking_queue_id": trip["booking_queue_id"]?.toString() ?? "",
            "title": "การบริการเสร็จเรียบร้อย",
            "message": trip["attraction_name"] ?? "",
          };
        }).toList();

        setState(() {
          notifications = parsed;
          unreadCount = parsed.length;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("FETCH ERROR: $e");
      setState(() => isLoading = false);
    }
  }

  void initSocket() async {
    final cusId = await Session.getCustomerId();
    if (cusId == null) return;

    socket = IO.io("https://guidefinder-api.onrender.com:443", {
      "transports": ["websocket"],
      "autoConnect": false,
    });

    socket!.connect();

    socket!.onConnect((_) {
      socket!.emit("join_room", cusId.toString());
    });

    socket!.on("job_finished_notification", (data) {
      if (!mounted) return;

      setState(() {
        notifications.insert(0, {
          "booking_queue_id": data["booking_queue_id"]?.toString(),
          "title": data["title"] ?? "การบริการเสร็จเรียบร้อย",
          "message": data["message"] ?? "",
        });

        unreadCount++;
      });
    });
  }

  void _showReviewPopup(dynamic bookingQueueId) {
    if (bookingQueueId == null || bookingQueueId.toString().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("ไม่พบ booking_queue_id")));
      return;
    }

    showDialog(
      context: context,
      builder: (_) => PopupReview(bookingQueueId: bookingQueueId),
    );
  }
}
