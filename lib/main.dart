import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/pages/customer/main_screen.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_detail.dart';
import 'package:guide_finder_application/pages/register/homepage.dart';
import 'package:guide_finder_application/pages/admin/user_management_screen.dart';
import 'package:guide_finder_application/pages/super_admin/superadmin_manage_admin_screen.dart'; 


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  int userId = await Session.getUserId();
  String role = await Session.getRole();

  // ตัวแปรสำหรับเก็บหน้าแรกที่แอปจะเปิด
  Widget initialScreen;

  if (userId != 0 && role.isNotEmpty) {
    // ถ้าเคยล็อกอินค้างไว้ (userId ไม่เป็น 0 และมี role) -> เช็กบทบาทเพื่อส่งไปหน้าหลักของแต่ละกลุ่ม
    
    if (role == "superadmin") {
      initialScreen = const AdminManagementScreen(); 
    } else if (role == "admin") {
      initialScreen = const UserManagementScreen(role: '',); 
    } else if (role == "guide") {
      initialScreen = const CustomerBookingDetail(); 
    } else if (role == "customers") {
      initialScreen = const MainScreen(); 
    } else {
      initialScreen = const Homepage(); // ป้องกัน Error ถ้า Role ไม่ตรงกับระบบ
    }

  } else {
    // ถ้าไม่มีข้อมูล Session (เพิ่งเปิดแอปครั้งแรก หรือกด Logout ไปแล้ว) -> ส่งไปหน้าล็อกอินเริ่มต้น
    initialScreen = const Homepage(); 
  }

  runApp(MyApp(initialScreen: initialScreen));
}

class MyApp extends StatelessWidget {
  final Widget initialScreen;

  // รับค่าหน้าแรกที่ถูกเช็กแล้วผ่าน Constructor
  const MyApp({super.key, required this.initialScreen});
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Guide Finder Application', 
      debugShowCheckedModeBanner: false,
      home: initialScreen, //ใช้หน้าเริ่มต้นที่ผ่านการเช็ก Session แล้ว
    );
  }
}