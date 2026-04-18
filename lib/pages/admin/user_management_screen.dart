import 'package:flutter/material.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/register/login.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:guide_finder_application/pages/admin/license_check_screen.dart';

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
      final name = (user['name'] ?? '').toString().toLowerCase();
      final phone = (user['phone'] ?? '').toString().toLowerCase();
      return name.contains(query) || phone.contains(query);
    }).toList();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: RichText(
          text: const TextSpan(
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            children: [
              TextSpan(text: 'Guide', style: TextStyle(color: Color(0xFF673AB7))),
              TextSpan(text: 'Finder', style: TextStyle(color: Color(0xFF4FC3F7))),
              TextSpan(text: 'App', style: TextStyle(color: Color(0xFF4FC3F7))),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.grey, size: 30),
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),
      endDrawer: Drawer(
        child: Container(
          color: const Color(0xFF8BB5F1),
          child: Column(
            children: [
              const SizedBox(height: 60),
              ListTile(
                title: const Text(
                  "ตรวจสอบใบอนุญาต (ไกด์)",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const LicenseCheckScreen()));
                },
              ),
              const Divider(color: Colors.white54, thickness: 1, indent: 20, endIndent: 20),
              ListTile(
                title: const Text(
                  "ออกจากระบบ",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                onTap: () {
                  Navigator.pushAndRemoveUntil(
                    context, 
                    MaterialPageRoute(builder: (_) => const Login()), 
                    (r) => false
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------------- ช่องค้นหา ----------------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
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
                  hintStyle: TextStyle(color: Colors.grey),
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),

          const Padding(
            padding: EdgeInsets.only(left: 25, bottom: 10),
            child: Text(
              "ผู้ใช้ระบบ",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          // ---------------- ปุ่มเลือก ลูกค้า/ไกด์ ----------------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _buildRoleTab("ลูกค้า"),
                const SizedBox(width: 15),
                _buildRoleTab("ไกด์"),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ---------------- รายการผู้ใช้ ----------------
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
                              border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      user['name'] ?? '',
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                                    ),
                                    GestureDetector(
                                      onTap: () => removeUser(user),
                                      child: const Text(
                                        "ลบ",
                                        style: TextStyle(color: Colors.redAccent, fontSize: 14),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                RichText(
                                  text: TextSpan(
                                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                                    children: [
                                      const TextSpan(text: "สถานะ : "),
                                      TextSpan(
                                        text: selectedRole,
                                        style: const TextStyle(color: Colors.orangeAccent),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  user['phone'] ?? '',
                                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                                ),
                                Text(
                                  user['email'] ?? '',
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 14,
                                    decoration: TextDecoration.underline,
                                  ),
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
        customerList = (data['data'] ?? []).map((e) => {
              'id': e['cus_id'],
              'name': e['cus_name'],
              'phone': e['cus_phonenumber']?.toString(),
              'email': e['cus_email']?.toString(),
            }).toList();
      }

      if (responses[1].statusCode == 200) {
        final data = json.decode(responses[1].body);
        guideList = (data['data'] ?? [])
            .where((e) =>
                e['guides_status'] == 'approved' || e['guides_status'] == 1)
            .map((e) => {
                  'id': e['guides_id'],
                  'name': e['guides_name'],
                  'phone': e['guides_phonenumber']?.toString(),
                  'email': e['guides_email']?.toString(),
                })
            .toList();
      }
    } catch (e) {
      debugPrint("error $e");
    }
    setState(() => isLoading = false);
  }

  void removeUser(user) {
    setState(() {
      selectedRole == 'ลูกค้า'
          ? customerList.remove(user)
          : guideList.remove(user);
    });
  }

  Widget _buildRoleTab(String label) {
    bool isActive = selectedRole == label;
    return GestureDetector(
      onTap: () => setState(() => selectedRole = label),
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
          border: isActive ? Border.all(color: Colors.blue.shade200, width: 1) : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              color: isActive ? Colors.black : Colors.black54,
            ),
          ),
        ),
      ),
    );
  }
}