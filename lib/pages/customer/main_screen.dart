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

  Widget? _activeSubPage;

  int _userId = 0;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _userId =
          prefs.getInt('user_id') ??
          widget.userId ??
          0;
    });
  }

  /// เปิด SubPage
  void _openSubPage(Widget page) {
    setState(() {
      _activeSubPage = page;
    });
  }

  /// ปิด SubPage
  void _closeSubPage() {
    setState(() {
      _activeSubPage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final int effectiveUserId = _userId;

    /// ===== Main Pages =====
    final List<Widget> mainPages = [

      /// HOME
      HomepageCustomer(

        /// เปิด Search Page
        onSearchTap: () {
          _openSubPage(
            PlaceSearchPage(

              /// ปุ่มย้อนกลับ
              onBack: _closeSubPage,

              /// เปิดหน้า Detail
              onPlaceTap: (placeData) {
                _openSubPage(
                  PlaceDetailPage(
                    locationId: placeData.id,

                    /// ปุ่มย้อนกลับจาก Detail
                    onBack: _closeSubPage,
                  ),
                );
              },
            ),
          );
        },

        /// Notification
        onNotiTap: () {
          _openSubPage(
            const NotificationPage(),
          );
        },

        /// Detail จากหน้า Home
        onPlaceTap: (placeData) {
          _openSubPage(
            PlaceDetailPage(
              locationId: placeData.id,
              onBack: _closeSubPage,
            ),
          );
        },
      ),

      /// BOOKINGS
      const MyBookingsPage(),

      /// FAVORITE
      const FavoritePlacesPage(),

      /// PROFILE
      effectiveUserId == 0
          ? const Center(
              child: Text("User not found"),
            )
          : EditProfilePage(
              userId: effectiveUserId,
            ),
    ];

    return Scaffold(

      /// ===== BODY =====
      body: PopScope(
        canPop: _activeSubPage == null,

        onPopInvokedWithResult: (
          didPop,
          result,
        ) {
          if (didPop) return;

          /// กด Back เครื่องแล้วปิด SubPage
          if (_activeSubPage != null) {
            _closeSubPage();
          }
        },

        child: Stack(
          children: [

            /// Main Page
            IndexedStack(
              index: _currentIndex,
              children: mainPages,
            ),

            /// SubPage Overlay
            if (_activeSubPage != null)
              Positioned.fill(
                child: Container(
                  color: Theme.of(context)
                      .scaffoldBackgroundColor,

                  child: _activeSubPage!,
                ),
              ),
          ],
        ),
      ),

      /// ===== Bottom Navigation =====
      bottomNavigationBar: CustomNavigationBar(
        selectedIndex: _currentIndex,

        screenSize: MediaQuery.of(context).size,

        onDestinationSelected: (index) {
          setState(() {

            /// เปลี่ยนหน้า Bottom Nav
            _currentIndex = index;

            /// ปิด SubPage ทุกครั้ง
            _activeSubPage = null;
          });
        },
      ),
    );
  }
}