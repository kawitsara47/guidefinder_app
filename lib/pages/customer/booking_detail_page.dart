import 'package:flutter/material.dart';

class BookingDetailPage extends StatelessWidget {
  const BookingDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     backgroundColor: Colors.grey.shade100,
     appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [
              Color(0xFF6A1B9A),
              Color(0xFF1976D2),
              Color(0xFF00BCD4),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ).createShader(bounds),
          child: const Text(
            'GuideFinderApp',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white, 
            ),
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                'รายละเอียดการจอง',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 20),

            // การจองของคุณ
            const Text(
              'การจองของคุณ',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: Colors.blue),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('วันที่'),
                Text('12/04/2568 - 12/04/2568',
                    style: TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('สถานที่'),
                Text('วัดพุทธวนาราม',
                    style: TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('จังหวัด'),
                Text('มหาสารคาม',
                    style: TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('จำนวนคน'),
                Text('5', style: TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),

            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),

            // รายละเอียดราคา
            const Text(
              'รายละเอียดราคา',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: Colors.blue),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('ราคารวม(บาท)'),
                Text('1500', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),

            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),

            // ช่องทางติดต่อ
            const Text(
              'ช่องทางติดต่อ',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: Colors.blue),
            ),
            const SizedBox(height: 8),
            const Text('คุณ ไกด์ ขยันทำ'),
            const Text('ภาษาสื่อสาร : ไทย จีน'),
            const Text('guide@gmail.com'),
            const Text('Facebook : ไกด์ ขยันทำ'),
            const Text('0917894561'),
          ],
        ),
      ),
    );
  }
}
