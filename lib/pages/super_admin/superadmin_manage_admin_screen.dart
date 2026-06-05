import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/pages/register/login.dart';
import 'package:http/http.dart' as http;

import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/super_admin/add_admin.dart';
import 'edit_admin_profile_page.dart';
import 'edit_profile_superadmin_screen.dart';

class AdminManagementScreen extends StatefulWidget {
  const AdminManagementScreen({super.key});

  @override
  State<AdminManagementScreen> createState() => _AdminManagementScreenState();
}

class _AdminManagementScreenState extends State<AdminManagementScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController searchController = TextEditingController();
  Timer? _debounce;

  List<Map<String, dynamic>> adminList = [];

  bool isLoading = false;
  bool isSearching = false;

  @override
  void initState() {
    super.initState();
    fetchAdmins();
  }

  @override
  void dispose() {
    searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // ================= FETCH ALL ADMINS =================
  Future<void> fetchAdmins() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.get(Uri.parse(ApiEndpoints.getAllAdmins));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (mounted) {
          setState(() {
            adminList = List<Map<String, dynamic>>.from(data['data'] ?? []);
          });
        }
      }
    } catch (e) {
      debugPrint("Error: $e");
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  // ================= SEARCH API =================
  Future<List<Map<String, dynamic>>> searchAdmin(String keyword) async {
    try {
      final response = await http
          .get(Uri.parse(ApiEndpoints.searchAdminBySuperAdmin(keyword)))
          .timeout(
            const Duration(seconds: 5),
          ); // ดักไว้เผื่อ Server ค้างเกิน 5 วินาที

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['data'] ?? []);
        }
      }
      return [];
    } catch (e) {
      debugPrint("API Error: $e");
      return [];
    }
  }

  // ================= DEBOUNCE SEARCH (แก้ไขลดเวลาให้ไวขึ้น และเคลียร์ข้อมูลเก่า) =================
  void onSearchChanged(String keyword) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    // ลดเวลาหน่วงเหลือ 250ms เพื่อการตอบสนองที่กระชับและไวขึ้น
    _debounce = Timer(const Duration(milliseconds: 250), () async {
      if (keyword.isEmpty) {
        fetchAdmins();
        return;
      }

      if (mounted) {
        setState(() {
          isSearching = true;
          adminList =
              []; // เคลียร์รายชื่อเก่าออกทันที ป้องกัน UI ซ้อนทับตอนโหลด
        });
      }

      final result = await searchAdmin(keyword);

      if (mounted) {
        setState(() {
          adminList = result;
          isSearching = false;
        });
      }
    });
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,

      // ================= APPBAR =================
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF6A1B9A), Color(0xFF1976D2), Color(0xFF00BCD4)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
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
      // ================= DRAWER =================
      endDrawer: Drawer(
        child: Container(
          color: const Color(0xFF8BB5F1),
          padding: const EdgeInsets.only(top: 80),
          child: Column(
            children: [
              ListTile(
                title: const Text(
                  "แก้ไขโปรไฟล์",
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EditProfileSuperAdminScreen(),
                    ),
                  );
                },
              ),
              const Divider(color: Colors.white30),
              ListTile(
                title: const Text(
                  "ออกจากระบบ",
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const Login()),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),

      // ================= BODY =================
      body: RefreshIndicator(
        onRefresh: fetchAdmins,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),

                    // ================= SEARCH BOX =================
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: const Color(0xFF6CA6F2),
                            width: 1.2,
                          ),
                        ),
                        child: TextField(
                          controller: searchController,
                          onChanged: onSearchChanged,
                          style: const TextStyle(color: Colors.black87),
                          decoration: const InputDecoration(
                            hintText: "Find things to do",
                            hintStyle: TextStyle(
                              color: Colors.black38,
                              fontSize: 15,
                            ),
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(left: 14, right: 8),
                              child: Icon(
                                Icons.search,
                                color: Colors.black38,
                                size: 24,
                              ),
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ),

                    // ================= TITLE =================
                    const Padding(
                      padding: EdgeInsets.only(left: 28, top: 12, bottom: 12),
                      child: Text(
                        "ผู้ใช้ระบบ",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                    ),

                    // ================= ADD BUTTON =================
                    Padding(
                      padding: const EdgeInsets.only(left: 24, bottom: 25),
                      child: GestureDetector(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddAdminPage(),
                            ),
                          );
                          fetchAdmins();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Text(
                            "เพิ่มแอดมิน",
                            style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // ================= LOADING / ADMIN LIST (ปรับโครงสร้างเช็กเงื่อนไขใหม่) =================
                    if (isSearching)
                      // 1. ถ้ากำลังค้นหา ให้แสดงตัวหมุนตรงกลาง ไม่ให้ทับซ้อนกับข้อมูลเก่า
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (adminList.isEmpty)
                      // 2. ถ้าค้นหาเสร็จแล้วและไม่พบข้อมูลใดๆ
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Text(
                            "ไม่พบข้อมูลแอดมิน",
                            style: TextStyle(
                              color: Colors.black45,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      )
                    else
                      // 3. ถ้ามีข้อมูลให้แสดงรายการแบบ List ลื่นๆ ปกติ
                      ...adminList.map((admin) {
                        return Column(
                          children: [
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        admin['admin_name'] ?? '',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () async {
                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  EditAdminProfilePage(
                                                    adminId: admin['admin_id'],
                                                  ),
                                            ),
                                          );
                                          fetchAdmins();
                                        },
                                        child: const Text(
                                          "แก้ไข",
                                          style: TextStyle(
                                            color: Color(0xFFE5A088),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    admin['admin_phonenumber'] ?? '',
                                    style: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    admin['admin_email'] ?? '',
                                    style: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 14,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24),
                              child: Divider(color: Colors.black12, height: 1),
                            ),
                          ],
                        );
                      }),
                  ],
                ),
              ),
      ),
    );
  }
}
