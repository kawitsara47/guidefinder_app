import 'package:flutter/material.dart';
import 'package:guide_finder_application/pages/customer/navber.dart';

class FavoritePlacesPage extends StatefulWidget {
  const FavoritePlacesPage({super.key});

  @override
  State<FavoritePlacesPage> createState() => _FavoritePlacesPageState();
}

class _FavoritePlacesPageState extends State<FavoritePlacesPage> {
  int _selectedIndex = 2; // ค่า default tab "favorite"

  void _onDestinationSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
    // TODO: เพิ่ม logic การเปลี่ยนหน้า ตาม index ที่เลือก
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
                'สถานที่ท่องเที่ยวที่ถูกใจ',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // น้ำตกทีลอซู จังหวัดตาก
            Column(
              children: [
                ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      "https://s359.kapook.com/pagebuilder/7fb0976d-5275-4588-8a4e-1144b0af60e1.jpg",
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: const Text("น้ำตกทีลอซู จังหวัดตาก"),
                ),
                const Divider(),
              ],
            ),

            // อุทยานพระพิฆเนศ จังหวัดนครนายก
            Column(
              children: [
                ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSkN_UWqVVVTIQJ5nOZ_Bw2Mr0mNF1lxZeqMg&s",
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: const Text("อุทยานพระพิฆเนศ จังหวัดนครนายก"),
                ),
                const Divider(),
              ],
            ),

            // วัดไตรมิตรวิทยารามวรวิหาร กรุงเทพมหานคร
            Column(
              children: [
                ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      "https://travel.mthai.com/app/uploads/2012/01/DPP-0037.jpg",
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: const Text("วัดไตรมิตรวิทยารามวรวิหาร กรุงเทพมหานคร"),
                ),
                const Divider(),
              ],
            ),

            // หาดถ้ำพระนาง จังหวัดกระบี่
            Column(
              children: [
                ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      "https://teawlay.com/wp-content/uploads/4-island-14-700x450.jpg",
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: const Text("หาดถ้ำพระนาง จังหวัดกระบี่"),
                ),
                const Divider(),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomNavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationSelected,
        screenSize: MediaQuery.of(context).size,
      ),
    );
  }
}
