import 'dart:io';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/pages/guide/register.dart';

class Select_a_province extends StatefulWidget {
  const Select_a_province({super.key});

  @override
  State<Select_a_province> createState() => _Select_a_provinceState();
}

class _Select_a_provinceState extends State<Select_a_province> {
  File? image;
  String? selectedProvince;
  String? selectedSubProvince;

  final List<String> provinceList = [
    'เลย',
    'กรุงเทพฯ',
    'เชียงใหม่',
    'ภูเก็ต',
    'ขอนแก่น',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
        title: const Text(
          'ลงทะเบียน',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const Register_guide()),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 50),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'เลือกจังหวัดที่ให้บริการหลัก',
                style: TextStyle(color: Color(0xff616161), fontSize: 15),
              ),
              SizedBox(
                width: double.infinity,
                height: 40,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: selectedProvince ?? provinceList.first,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        color: Color(0xffcfd8dc),
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        color: Color.fromARGB(255, 186, 185, 185),
                        width: 1,
                      ),
                    ),
                  ),
                  items: provinceList.map((String province) {
                    return DropdownMenuItem<String>(
                      value: province,
                      child: Text(province),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      selectedProvince = newValue!;
                    });
                  },
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'เลือกจังหวัดเพิ่มเติมที่ท่านต้องการให้บริการ',
                style: TextStyle(color: Color(0xff616161), fontSize: 15),
              ),
              SizedBox(
                width: double.infinity,
                height: 40,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: selectedSubProvince ?? provinceList.first,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        color: Color(0xffcfd8dc),
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        color: Color.fromARGB(255, 186, 185, 185),
                        width: 1,
                      ),
                    ),
                  ),
                  items: provinceList.map((String province) {
                    return DropdownMenuItem<String>(
                      value: province,
                      child: Text(province),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      selectedSubProvince = newValue!;
                    });
                  },
                ),
              ),

              const SizedBox(height: 50),
              Padding(
                padding: const EdgeInsets.only(left: 80),
                child: SizedBox(
                  width: 150,
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff71B1F2),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      'ถัดไป',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
