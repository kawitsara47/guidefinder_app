import 'package:flutter/material.dart';
import 'package:guide_finder_application/pages/customer/navber.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  final List<Map<String, String>> _mockBookings = [
    {
      'locationName': 'วัดพุทธวนาราม',
      'province': 'มหาสารคาม',
      'startDate': '12/04/2568',
      'endDate': '12/04/2568',
      'status': 'รอการยืนยันจากไกด์',
      'imageUrl':
          'https://mahasarakham.prd.go.th/th/file/get/type/thumbnail/file/20221123c81e728d9d4c2f636f067f89cc14862c091342.jpg',
    },
  ];

  int _selectedIndex = 0;

  void _onCancelBooking(Map<String, String> booking) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ส่งคำขอยกเลิกการจอง: ${booking['locationName']}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onDestinationSelected(int index) {
    setState(() {
      _selectedIndex = index;
      // TODO: เพิ่ม logic การนำทางไปหน้าต่างๆ ตาม index
    });
  }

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
              color: Colors.white, // ต้องเป็นสีขาวเพื่อให้ Gradient ทำงาน
            ),
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 24, bottom: 24),
            child: Text(
              'การจองของฉัน',
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: _mockBookings.length,
              itemBuilder: (context, index) {
                final booking = _mockBookings[index];

                Color statusColor = Colors.grey.shade700;
                if (booking['status'] == 'รอการยืนยันจากไกด์') {
                  statusColor = Colors.orange.shade700;
                } else if (booking['status'] == 'ยืนยันการจองแล้ว') {
                  statusColor = Colors.green.shade700;
                } else if (booking['status'] == 'ยกเลิกแล้ว') {
                  statusColor = Colors.red.shade700;
                }

                bool showCancelButton = booking['status'] == 'รอการยืนยันจากไกด์';

                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            image: DecorationImage(
                              image: NetworkImage(booking['imageUrl']!),
                              fit: BoxFit.cover,
                              onError: (exception, stackTrace) =>
                                  const Icon(Icons.broken_image, color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                booking['locationName']!,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                booking['province']!,
                                style: TextStyle(
                                    fontSize: 14, color: Colors.grey.shade600),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'ช่วงเวลาเดินทาง',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey.shade500),
                              ),
                              Text(
                                '${booking['startDate']} - ${booking['endDate']}',
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'สถานะ: ',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey.shade500),
                              ),
                              Text(
                                booking['status']!,
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: statusColor),
                              ),
                              const SizedBox(height: 10),
                              if (showCancelButton)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: OutlinedButton(
                                    onPressed: () => _onCancelBooking(booking),
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(
                                          color: Colors.red.shade400, width: 1.5),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 20, vertical: 8),
                                    ),
                                    child: Text(
                                      'ยกเลิก',
                                      style: TextStyle(
                                          color: Colors.red.shade400,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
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
}
