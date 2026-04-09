import 'package:flutter/material.dart';

import 'package:guide_finder_application/pages/register/homepage.dart';




void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'demo', home: Homepage());
  }
}
