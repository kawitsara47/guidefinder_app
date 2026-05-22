import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:http/http.dart' as http;

class PopupReview extends StatefulWidget {
  final dynamic bookingQueueId;

  const PopupReview({super.key, required this.bookingQueueId});

  @override
  State<PopupReview> createState() => _PopupReviewState();
}

class _PopupReviewState extends State<PopupReview> {
  int _attractionRating = 0;
  int _guideRating = 0;
  bool _isLoading = false;

  final TextEditingController _attractionController = TextEditingController();
  final TextEditingController _guideController = TextEditingController();

  @override
  void dispose() {
    _attractionController.dispose();
    _guideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.3),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(35),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // วงกลมเครื่องหมายคำถาม ด้านบนสุด
                Container(
                  width: 95,
                  height: 95,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFE94560),
                      width: 5,
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      '?',
                      style: TextStyle(
                        fontSize: 60,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE94560),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
                const Text(
                  'รีวิวสถานที่ท่องเที่ยว',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  'ทริปนี้ถูกใจแค่ไหน?',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 1; i <= 5; i++)
                      GestureDetector(
                        onTap: _isLoading
                            ? null
                            : () => setState(() => _attractionRating = i),
                        child: Icon(
                          i <= _attractionRating
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: const Color(0xFFFFD54F),
                          size: 55,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  height: 120,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.grey.shade300, width: 1.5),
                  ),
                  child: TextField(
                    controller: _attractionController,
                    maxLines: null,
                    enabled: !_isLoading,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'เขียนรีวิวสถานที่ท่องเที่ยว...',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ),
                ),

                const SizedBox(height: 40),
                const Text(
                  'รีวิวไกด์',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  'ไกด์ดูแลเป็นอย่างไรบ้าง?',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 1; i <= 5; i++)
                      GestureDetector(
                        onTap: _isLoading
                            ? null
                            : () => setState(() => _guideRating = i),
                        child: Icon(
                          i <= _guideRating
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: const Color(0xFFFFD54F),
                          size: 55,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  height: 120,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.grey.shade300, width: 1.5),
                  ),
                  child: TextField(
                    controller: _guideController,
                    maxLines: null,
                    enabled: !_isLoading,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'เขียนรีวิวไกด์...',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ),
                ),

                const SizedBox(height: 45),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 55,
                        child: OutlinedButton(
                          onPressed: _isLoading
                              ? null
                              : () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: Color(0xFFE94560),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              color: Color(0xFFE94560),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: SizedBox(
                        height: 55,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _submitReviewData,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3F51B5),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  'Submit',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// LOGIC & FUNCTIONS
  Future<void> _submitReviewData() async {
    print("submit button clicked");

    final int? bookingId = int.tryParse(widget.bookingQueueId.toString());

    if (bookingId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking ID ไม่ถูกต้อง'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final int placeStars = _attractionRating;
    final int guideStars = _guideRating;
    final String placeComment = _attractionController.text.trim();
    final String guideComment = _guideController.text.trim();

    if (placeStars == 0 || guideStars == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรุณาให้คะแนนดาวให้ครบ'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final String apiUrl = ApiEndpoints.saveReview();
      print("API URL : $apiUrl");
      print("Booking ID : $bookingId");

      final Uri url = Uri.parse(apiUrl);

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode({
              'booking_queue_id': bookingId,
              'attraction_rating': placeStars,
              'attraction_comment': placeComment.isEmpty ? null : placeComment,
              'guide_rating': guideStars,
              'guide_comment': guideComment.isEmpty ? null : guideComment,
            }),
          )
          .timeout(const Duration(seconds: 10));

      print("statusCode : ${response.statusCode}");
      print("response : ${response.body}");

      final dynamic resData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resData['message'] ?? 'บันทึกรีวิวเรียบร้อย'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      } else {
        throw Exception(resData['message'] ?? 'เกิดข้อผิดพลาดจากเซิร์ฟเวอร์');
      }
    } on TimeoutException {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('เชื่อมต่อเซิร์ฟเวอร์ช้าเกินไป'),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      print("ERROR : $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('เกิดข้อผิดพลาด : $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
