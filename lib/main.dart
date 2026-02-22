import 'package:flutter/material.dart';
import 'package:guide_finder_application/pages/admin/guide_license_screen.dart';
import 'package:guide_finder_application/pages/admin/license_check_screen.dart';
import 'package:guide_finder_application/pages/change_password/forgot_your_password.dart';
import 'package:guide_finder_application/pages/change_password/newpassword.dart';
import 'package:guide_finder_application/pages/change_password/pin.dart';
import 'package:guide_finder_application/pages/customer/Guide_Booking_Page.dart';
import 'package:guide_finder_application/pages/customer/booking_detail_page.dart';
import 'package:guide_finder_application/pages/customer/edit_profile_page.dart';
import 'package:guide_finder_application/pages/customer/favorite_places_page.dart';
import 'package:guide_finder_application/pages/customer/guide_detail_page.dart';
import 'package:guide_finder_application/pages/customer/homepage_customer.dart';
import 'package:guide_finder_application/pages/customer/my_bookings_page.dart';
import 'package:guide_finder_application/pages/customer/notification_page.dart';
import 'package:guide_finder_application/pages/customer/place_detail_page.dart';
import 'package:guide_finder_application/pages/customer/place_search_page.dart';
import 'package:guide_finder_application/pages/customer/register_customer.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_completed_screen.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_detail.dart';
import 'package:guide_finder_application/pages/guide/customer_booking_detail_screen.dart';
import 'package:guide_finder_application/pages/guide/edit_profile_screen.dart';
import 'package:guide_finder_application/pages/guide/register.dart';
import 'package:guide_finder_application/pages/guide/register_select_province.dart';
import 'package:guide_finder_application/pages/register/homepage.dart';



void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'demo', home: NotificationPage());
  }
}
