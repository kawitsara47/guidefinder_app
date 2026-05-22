import 'package:flutter/material.dart';
import 'package:guide_finder_application/pages/admin/guide_license_screen.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/admin/license_check_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:guide_finder_application/pages/register/login.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  String selectedRole = 'ลูกค้า';
  List<dynamic> customerList = [];
  List<dynamic> guideList = [];
  bool isLoading = false;

  final TextEditingController searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    fetchAllUsers();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = searchController.text.trim().toLowerCase();
    final currentList = selectedRole == 'ลูกค้า' ? customerList : guideList;

    final filteredList = currentList.where((user) {
      final name = (user['name'] ?? '').toLowerCase();
      final phone = (user['phone'] ?? '').toLowerCase();
      final email = (user['email'] ?? '').toLowerCase();
      final facebook = (user['facebook'] ?? '').toLowerCase();

      if (selectedRole == 'ลูกค้า') {
        return name.contains(query) ||
            phone.contains(query) ||
            email.contains(query);
      } else {
        return name.contains(query) ||
            phone.contains(query) ||
            email.contains(query) ||
            facebook.contains(query);
      }
    }).toList();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      appBar: AppBar(
         automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.white,
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF6A1B9A), Color(0xFF1976D2), Color(0xFF00BCD4)],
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
        actions: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.grey, size: 28),
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),

      endDrawer: Drawer(
        child: Container(
          color: const Color(0xFF8BB5F1), // สีฟ้าตามรูป
          child: Column(
            children: [
              // ปรับระยะห่างด้านบนให้พอดีกับแถบ Status bar
              const SizedBox(height: 50),

              // รายการแรก: ตรวจสอบใบอนุญาต
              ListTile(
                // เพิ่ม horizontal: 24 หรือตามความเหมาะสมเพื่อให้ห่างจากขอบซ้าย
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 24,
                ),
                title: const Text(
                  "ตรวจสอบใบอนุญาต (ไกด์)",
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LicenseCheckScreen(),
                    ),
                  );
                },
              ),

              const Divider(
                color: Colors.white24,
                thickness: 0.5,
                height: 1,
                // ถ้าอยากให้เส้นคั่นเว้นระยะจากขอบด้วย ให้ใช้ indent และ endIndent
                indent: 16,
                endIndent: 16,
              ),

              // รายการที่สอง: ออกจากระบบ
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 24,
                ),
                title: const Text(
                  "ออกจากระบบ",
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                onTap: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const Login()),
                    (r) => false,
                  );
                },
              ),

              // เส้นคั่นปิดท้ายรายการที่สอง
              const Divider(color: Colors.white24, thickness: 0.5, height: 1),
            ],
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔍 SEARCH
          Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFF90CAF9), width: 1.5),
              ),
              child: TextField(
                controller: searchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: "Find things to do",
                  prefixIcon: Icon(Icons.search),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),

          const Padding(
            padding: EdgeInsets.only(left: 25),
            child: Text(
              "ผู้ใช้ระบบ",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(height: 10),

          // 🔘 ROLE
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _buildRoleTab("ลูกค้า"),
                const SizedBox(width: 10),
                _buildRoleTab("ไกด์"),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredList.isEmpty
                ? const Center(child: Text("ไม่พบข้อมูล"))
                : ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, i) {
                      final user = filteredList[i];

                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Color(0xFFEEEEEE)),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  user['name'] ?? '',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => removeUser(user),
                                  child: const Text(
                                    "ลบ",
                                    style: TextStyle(color: Colors.redAccent),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              user['phone'] ?? '',
                              style: const TextStyle(color: Colors.grey),
                            ),
                            Text(
                              user['email'] ?? '',
                              style: const TextStyle(color: Colors.grey),
                            ),
                            if (selectedRole == 'ไกด์')
                              Text(
                                user['facebook'] ?? '',
                                style: const TextStyle(color: Colors.blue),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void fetchAllUsers() async {
    setState(() => isLoading = true);

    try {
      final responses = await Future.wait([
        http.get(Uri.parse(ApiEndpoints.getAllCustomers)),
        http.get(Uri.parse(ApiEndpoints.getAllGuides)),
      ]);

      if (responses[0].statusCode == 200) {
        final data = json.decode(responses[0].body);
        customerList = (data['data'] ?? [])
            .map(
              (e) => {
                'id': e['cus_id'],
                'name': e['cus_name'],
                'phone': e['cus_phonenumber']?.toString(),
                'email': e['cus_email']?.toString(),
              },
            )
            .toList();
      }

      if (responses[1].statusCode == 200) {
        final data = json.decode(responses[1].body);
        guideList = (data['data'] ?? [])
            .where(
              (e) =>
                  e['guides_status'] == 'approved' || e['guides_status'] == 1,
            )
            .map(
              (e) => {
                'id': e['guides_id'],
                'name': e['guides_name'],
                'phone': e['guides_phonenumber']?.toString(),
                'email': e['guides_email']?.toString(),
                'facebook': e['guides_facebook']?.toString(),
              },
            )
            .toList();
      }
    } catch (e) {
      debugPrint("fetch error: $e");
    }

    setState(() => isLoading = false);
  }

  void removeUser(Map user) async {
    final isCustomer = selectedRole == 'ลูกค้า';
    final id = user['id'];

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("ยืนยันการลบ"),
        content: const Text("คุณแน่ใจหรือไม่?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("ยกเลิก"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("ลบ"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // 🔥 FIX สำคัญ: ต้อง "เรียก function"
    final uri = isCustomer
        ? Uri.parse(ApiEndpoints.deleteCustomer(id))
        : Uri.parse(ApiEndpoints.deleteGuide(id));

    try {
      print("🔴 DELETE URL: $uri");

      final res = await http.delete(
        uri,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      );

      print("🟡 STATUS: ${res.statusCode}");
      print("🟢 BODY: ${res.body}");

      if (res.statusCode == 200 || res.statusCode == 204) {
        if (!mounted) return;

        fetchAllUsers();

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("ลบสำเร็จ")));
      } else {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("ลบไม่สำเร็จ (${res.statusCode})")),
        );
      }
    } catch (e) {
      print("❌ DELETE ERROR: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("เชื่อมต่อเซิร์ฟเวอร์ไม่ได้")),
      );
    }
  }

  Widget _buildRoleTab(String label) {
    final isActive = selectedRole == label;

    return GestureDetector(
      onTap: () => setState(() => selectedRole = label),
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: isActive ? Border.all(color: Colors.blue.shade200) : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
