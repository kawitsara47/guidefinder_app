import 'package:flutter/material.dart';
import 'package:guide_finder_application/pages/customer/navber.dart';
// นำเข้าไฟล์ popup ที่เราสร้างไว้
import 'popup_review.dart'; 

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  int _selectedIndex = 0;

  // ฟังก์ชันสำหรับเรียกเปิด Popup
  void _showReviewPopup() {
    showDialog(
      context: context,
      barrierDismissible: true, // คลิกพื้นที่ด้านนอกเพื่อปิดได้
      builder: (BuildContext context) {
        return const PopupReview();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      // พื้นหลัง Body เป็นสีเทาอ่อน (Off-white)
      backgroundColor: const Color(0xFFF5F5F5), 

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        automaticallyImplyLeading: false,
        centerTitle: false,
        title: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => const LinearGradient(
              colors: [
                Color(0xFF8E44AD), // ม่วง
                Color(0xFF1976D2), // น้ำเงิน
                Color(0xFF00BCD4), // เขียวมิ้นต์
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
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
      ),

      body: Column(
        children: [
          const SizedBox(height: 40),
          
          // หัวข้อ "แจ้งเตือน"
          const Center(
            child: Text(
              'แจ้งเตือน',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Color(0xFF5D6D7E),
              ),
            ),
          ),
          
          const SizedBox(height: 25),
          
          Center(
            child: Container(
              width: screenWidth * 0.9,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // ส่วนข้อความ
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'การบริการเสร็จเรียบร้อย',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'หากคุณพอใจ รบกวนช่วยให้คะแนนรีวิว\nวัดพุทธนาราม',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(width: 10),
                  
                  // ✅ ปุ่มรีวิว เชื่อมต่อกับ PopupReview แล้ว
                  SizedBox(
                    width: 75,
                    height: 38,
                    child: ElevatedButton(
                      onPressed: () {
                        // เรียกฟังก์ชันเปิดหน้าต่างรีวิว
                        _showReviewPopup();
                      }, 
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF85B1E9),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text(
                        "รีวิว",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: CustomNavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationSelected,
        screenSize: MediaQuery.of(context).size,
      ),
    );
  }

  void _onDestinationSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
}