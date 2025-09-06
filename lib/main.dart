import 'package:flutter/material.dart';
import 'package:guide_finder_application/pages/change_password/forgot_your_password.dart';
import 'package:guide_finder_application/pages/change_password/newpassword.dart';
import 'package:guide_finder_application/pages/change_password/pin.dart';
import 'package:guide_finder_application/pages/customer/homepage_customer.dart';
import 'package:guide_finder_application/pages/customer/register_customer.dart';
import 'package:guide_finder_application/pages/guide/register_select_province.dart';
import 'package:guide_finder_application/pages/register/homepage.dart';
import 'package:guide_finder_application/pages/register/login.dart';
import 'package:guide_finder_application/pages/guide/register_tourism_guide_license.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'demo', home: Login());
  }
}
