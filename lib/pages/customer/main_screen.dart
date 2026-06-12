import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:guide_finder_application/pages/customer/edit_profile_page.dart';
import 'package:guide_finder_application/pages/customer/favorite_places_page.dart';
import 'package:guide_finder_application/pages/customer/homepage_customer.dart';
import 'package:guide_finder_application/pages/customer/my_bookings_page.dart';
import 'package:guide_finder_application/pages/customer/navber.dart';
import 'package:guide_finder_application/pages/customer/place_search_page.dart';
import 'package:guide_finder_application/pages/customer/notification_page.dart';
import 'package:guide_finder_application/pages/customer/place_detail_page.dart';

class MainScreen extends StatefulWidget {
  final int? userId;

  const MainScreen({
    super.key,
    this.userId,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  /// รายการเก็บหน้าย่อยซ้อนกันหลายชั้น
  final List<Widget> _subPagesStack = [];

  int _userId = 0;

  /// ✨ ตัวกุญแจสำคัญ: เอาไว้ส่งคำสั่งควบคุมหน้า MyBookingsPage จากระยะไกล
  final GlobalKey<MyBookingsPageState> _bookingPageKey = GlobalKey<MyBookingsPageState>();

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userId = prefs.getInt('user_id') ?? widget.userId ?? 0;
    });
  }

  /// เปิด SubPage (แอดเข้า Stack ชั้นใหม่)
  void _openSubPage(Widget page) {
    setState(() {
      _subPagesStack.add(page);
    });
  }

  /// ปิด SubPage ชั้นบนสุด (ถอยกลับ 1 หน้า)
  void _closeSubPage() {
    if (_subPagesStack.isNotEmpty) {
      setState(() {
        _subPagesStack.removeLast();
      });
    }
  }

  /// ล้างหน้าย่อยทั้งหมด และกลับหน้า Home
  void _goToHome() {
    setState(() {
      _currentIndex = 0;
      _subPagesStack.clear();
    });
  }

  /// ✨ เรียกใช้เมื่อจองสำเร็จ: ล้างหน้าย่อยที่ค้างทั้งหมด แล้วดีดกลับไปหน้าประวัติการจอง (Index 1) ทันที
  void _onBookingSuccess() {
    setState(() {
      _subPagesStack.clear(); // ล้างกองหน้าซ้อนทั้งหมด ป้องกันข้อมูลค้างสเต็กเก่า
      _currentIndex = 1;      // สลับไปแท็บคำขอจอง "การจองของฉัน"
    });

    // ✨ สั่งให้หน้าประวัติกดยิงรีโหลด API ดึงข้อมูลใหม่ล่าสุดทันทีหลังสลับหน้าจอเสร็จสิ้น
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bookingPageKey.currentState?.fetchUserBookings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final int effectiveUserId = _userId;

    final List<Widget> mainPages = [
      /// HOME (Index 0)
      HomepageCustomer(
        onSearchTap: () {
          _openSubPage(
            PlaceSearchPage(
              onBack: _closeSubPage,
              onPlaceTap: (placeData) {
                _openSubPage(
                  PlaceDetailPage(
                    locationId: placeData.id,
                    onBack: _closeSubPage,
                    onBookingSuccess: _onBookingSuccess,
                  ),
                );
              },
            ),
          );
        },
        onNotiTap: () {
          _openSubPage(
            const NotificationPage(),
          );
        },
        onPlaceTap: (placeData) {
          _openSubPage(
            PlaceDetailPage(
              locationId: placeData.id,
              onBack: _closeSubPage,
              onBookingSuccess: _onBookingSuccess,
            ),
          );
        },
      ),

      /// BOOKINGS (Index 1)
      MyBookingsPage(
        key: _bookingPageKey, // ✨ ผูก Key เข้าระบบคุมระยะไกล
        goHome: _goToHome,
      ),

      /// FAVORITE (Index 2)
      FavoritePlacesPage(
        onOpenPage: _openSubPage,
        onBookingSuccess: _onBookingSuccess,
      ),

      /// PROFILE (Index 3)
      effectiveUserId == 0
          ? const Center(
              child: Text("User not found"),
            )
          : EditProfilePage(
              userId: effectiveUserId,
            ),
    ];

    return Scaffold(
      body: PopScope(
        canPop: _subPagesStack.isEmpty,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (_subPagesStack.isNotEmpty) {
            _closeSubPage(); // กดปุ่ม Back ของโทรศัพท์ให้ค่อยๆ ถอยออกทีละหน้า
          }
        },
        child: IndexedStack(
          index: _currentIndex,
          children: mainPages.map((page) {
            final pageIndex = mainPages.indexOf(page);

            return Stack(
              children: [
                page,
                // ✨ จุดที่แก้ไข: เพิ่มเงื่อนไข `pageIndex == 0` เพื่อให้หน้าย่อยโผล่เฉพาะตอนอยู่หน้า Home เท่านั้น
                if (_subPagesStack.isNotEmpty && pageIndex == _currentIndex && pageIndex == 0)
                  Positioned.fill(
                    child: Container(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      child: _subPagesStack.last,
                    ),
                  ),
              ],
            );
          }).toList(),
        ),
      ),
      bottomNavigationBar: CustomNavigationBar(
        selectedIndex: _currentIndex,
        screenSize: MediaQuery.of(context).size,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
            _subPagesStack.clear(); // สลับแท็บใหญ่ตรงๆ ให้เคลียร์หน้าย่อยเก่าทิ้ง
          });
        },
      ),
    );
  }
}