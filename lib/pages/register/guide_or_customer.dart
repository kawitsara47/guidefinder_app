import 'package:flutter/material.dart';
import 'package:guide_finder_application/pages/customer/register_customer.dart';
import 'package:guide_finder_application/pages/guide/register.dart';

class Guide_or_customer extends StatefulWidget {
  const Guide_or_customer({super.key});

  @override
  State<Guide_or_customer> createState() => _GuideOrCustomerState();
}

class _GuideOrCustomerState extends State<Guide_or_customer> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffafafa),
      body: SizedBox.expand(
        child: Card(
          margin: EdgeInsets.zero,
          color: const Color(0xfffafafa),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(),

                const Text(
                  'ลงทะเบียนสมาชิก',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3629B7),
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'กรุณาเลือกประเภทของผู้ใช้ที่ต้องการลงทะเบียน',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xff343434),
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 50),

                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 180,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const RegisterCustomer(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff71B1F2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            elevation: 4,
                            padding: EdgeInsets.zero,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment:
                                CrossAxisAlignment.center,
                            children: [
                              const Text(
                                'ผู้ใช้สมาชิก',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              const SizedBox(height: 10),

                              Image.asset(
                                'assets/images/add.png',
                                width: 80,
                                height: 100,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 20),

                    Expanded(
                      child: SizedBox(
                        height: 180,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const RegisterGuide(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xfffafafa),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            elevation: 4,
                            padding: EdgeInsets.zero,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment:
                                CrossAxisAlignment.center,
                            children: [
                              const Text(
                                'ไกด์',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xff71B1F2),
                                ),
                                textAlign: TextAlign.center,
                              ),

                              const SizedBox(height: 10),

                              Image.asset(
                                'assets/images/tour-guide.png',
                                width: 80,
                                height: 100,
                                color: const Color(0xff71B1F2),
                                colorBlendMode: BlendMode.srcIn,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}