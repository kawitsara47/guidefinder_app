/// ===========================
/// MAIN SCREEN
/// ===========================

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
      _userId = prefs.getInt('user_id') ?? widget.userId ?? 0;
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

  /// กลับหน้า Home
  void _goToHome() {
    setState(() {
      _currentIndex = 0;
      _activeSubPage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final int effectiveUserId = _userId;

    final List<Widget> mainPages = [
      /// HOME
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
            ),
          );
        },
      ),

      /// BOOKINGS
      MyBookingsPage(
        goHome: _goToHome,
      ),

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
      body: PopScope(
        canPop: _activeSubPage == null,

        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;

          if (_activeSubPage != null) {
            _closeSubPage();
          }
        },

        child: Stack(
          children: [
            IndexedStack(
              index: _currentIndex,
              children: mainPages,
            ),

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

      bottomNavigationBar: CustomNavigationBar(
        selectedIndex: _currentIndex,
        screenSize: MediaQuery.of(context).size,

        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
            _activeSubPage = null;
          });
        },
      ),
    );
  }
}