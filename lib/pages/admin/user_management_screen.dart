import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/pages/admin/profile_edit_guide.dart';
import 'package:http/http.dart' as http;

import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/admin/license_check_screen.dart';
import 'package:guide_finder_application/pages/register/login.dart';
import 'package:guide_finder_application/pages/admin/profile_edit_customer.dart';

class UserManagementScreen extends StatefulWidget {
  final String role;

  const UserManagementScreen({super.key, required this.role});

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

  bool get isAdmin => widget.role == 'admin' || widget.role == 'superadmin';
  bool get isSuperAdmin => widget.role == 'superadmin';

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

  // 🛠️ ฟังก์ชันสำหรับใส่ขีดให้เบอร์โทรศัพท์ (เช่น 0872219988 -> 087-221-9988)
  String formatPhoneNumber(String phone) {
    String cleaned = phone.trim();
    if (cleaned.length == 10) {
      return "${cleaned.substring(0, 3)}-${cleaned.substring(3, 6)}-${cleaned.substring(6)}";
    } else if (cleaned.length == 9) {
      return "${cleaned.substring(0, 2)}-${cleaned.substring(2, 5)}-${cleaned.substring(5)}";
    }
    return cleaned;
  }

  @override
  Widget build(BuildContext context) {
    final query = searchController.text.trim().toLowerCase();
    final currentList = selectedRole == 'ลูกค้า' ? customerList : guideList;

    final filteredList = currentList.where((user) {
      final name = (user['name'] ?? '').toString().toLowerCase();
      final phone = (user['phone'] ?? '').toString().toLowerCase();
      final email = (user['email'] ?? '').toString().toLowerCase();
      final facebook = (user['facebook'] ?? '').toString().toLowerCase();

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
              fontSize: 26,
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
          color: const Color(0xFF8BB5F1),
          child: Column(
            children: [
              const SizedBox(height: 50),
              if (isAdmin) ...[
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 24,
                  ),
                  title: const Text(
                    "ตรวจสอบใบอนุญาต (ไกด์)",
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
                  indent: 16,
                  endIndent: 16,
                ),
              ],
              if (isSuperAdmin) ...[
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 24,
                  ),
                  leading: const Icon(Icons.person_add, color: Colors.white),
                  title: const Text(
                    "เพิ่มแอดมิน",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  onTap: () => Navigator.pop(context),
                ),
                const Divider(
                  color: Colors.white24,
                  thickness: 0.5,
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 24,
                  ),
                  leading: const Icon(Icons.edit, color: Colors.white),
                  title: const Text(
                    "แก้ไขแอดมิน",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  onTap: () => Navigator.pop(context),
                ),
                const Divider(
                  color: Colors.white24,
                  thickness: 0.5,
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 24,
                  ),
                  leading: const Icon(Icons.delete, color: Colors.white),
                  title: const Text(
                    "ลบแอดมิน",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  onTap: () => Navigator.pop(context),
                ),
                const Divider(
                  color: Colors.white24,
                  thickness: 0.5,
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 24,
                  ),
                  leading: const Icon(
                    Icons.manage_accounts,
                    color: Colors.white,
                  ),
                  title: const Text(
                    "แก้ไขข้อมูลตัวเอง",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  onTap: () => Navigator.pop(context),
                ),
                const Divider(
                  color: Colors.white24,
                  thickness: 0.5,
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                ),
              ],
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 24,
                ),
                title: const Text(
                  "ออกจากระบบ",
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
              const Divider(color: Colors.white24, thickness: 0.5, height: 1),
            ],
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: fetchAllUsers,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: const Color(0xFF90CAF9),
                    width: 1.5,
                  ),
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => selectedRole = "ลูกค้า"),
                    child: Container(
                      width: 100,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        border: selectedRole == "ลูกค้า"
                            ? Border.all(color: Colors.blue.shade200)
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          "ลูกค้า",
                          style: TextStyle(
                            fontWeight: selectedRole == "ลูกค้า"
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => setState(() => selectedRole = "ไกด์"),
                    child: Container(
                      width: 100,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        border: selectedRole == "ไกด์"
                            ? Border.all(color: Colors.blue.shade200)
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          "ไกด์",
                          style: TextStyle(
                            fontWeight: selectedRole == "ไกด์"
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 80),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (filteredList.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 100),
                child: Center(child: Text("ไม่พบข้อมูล")),
              )
            else
              ...filteredList.map((user) {
                // 🛠️ ดึงเบอร์โทรศัพท์ดิบออกมา แล้วจัดฟอร์แมตใส่ขีดคั่นกลาง
                final String rawPhone = user['phone'] ?? '';
                final displayPhone = rawPhone.isNotEmpty
                    ? formatPhoneNumber(rawPhone)
                    : '-';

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
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          if (widget.role == 'admin')
                            GestureDetector(
                              onTap: () async {
                                if (selectedRole == 'ลูกค้า') {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ProfileEditCustomer(
                                        userId: user['id'],
                                      ),
                                    ),
                                  );
                                  if (result == true) {
                                    fetchAllUsers();
                                  }
                                } else {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          EditProfileGuidePage(
                                            guideId: user['id'],
                                          ),
                                    ),
                                  );
                                  if (result == true) {
                                    fetchAllUsers();
                                  }
                                }
                              },
                              child: const Text(
                                "ดูรายละเอียด",
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        displayPhone,
                        style: const TextStyle(color: Colors.grey),
                      ), // 🛠️ แสดงเบอร์โทรแบบ 087-221-9988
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
              }),
          ],
        ),
      ),
    );
  }

  Future<void> fetchAllUsers() async {
    setState(() {
      isLoading = true;
      customerList = []; // ✨ ล้างข้อมูลเก่าทิ้งก่อนโหลดใหม่ ป้องกันข้อมูลซ้อน
      guideList = []; // ✨ ล้างข้อมูลเก่าทิ้งก่อนโหลดใหม่ ป้องกันข้อมูลซ้อน
    });

    try {
      final responses = await Future.wait([
        http.get(Uri.parse(ApiEndpoints.getAllCustomers)),
        http.get(Uri.parse(ApiEndpoints.getAllGuides)),
      ]);

      // ตัวแปรชั่วคราวเก็บค่าที่ดึงมาใหม่
      List<dynamic> fetchedCustomers = [];
      List<dynamic> fetchedGuides = [];

      if (responses[0].statusCode == 200) {
        final data = json.decode(responses[0].body);
        fetchedCustomers = (data['data'] ?? [])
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
        fetchedGuides = (data['data'] ?? [])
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

      if (!mounted) return;
      setState(() {
        customerList = fetchedCustomers; // ✨ อัปเดตข้อมูลชุดจริง
        guideList = fetchedGuides; // ✨ อัปเดตข้อมูลชุดจริง
        isLoading = false;
      });
    } catch (e) {
      debugPrint("fetch error: $e");
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
    }
  }
}
