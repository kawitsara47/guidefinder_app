import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/pages/customer/guide_detail_page.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:http/http.dart' as http;
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class PlaceDetailPage extends StatefulWidget {
  final int locationId;
  final VoidCallback onBack;

  const PlaceDetailPage({
    super.key,
    required this.locationId,
    required this.onBack,
  });

  @override
  State<PlaceDetailPage> createState() => _PlaceDetailPageState();
}

class _PlaceDetailPageState extends State<PlaceDetailPage> {
  Map<String, dynamic>? _locationData;
  List<dynamic> _guides = [];

  bool _isLoading = true;
  bool _isFavorite = false;
  int? _favoriteId;

  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _fetchLocationDetail();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_locationData == null) {
      return const Scaffold(
        body: Center(child: Text("ไม่พบข้อมูลสถานที่")),
      );
    }

    final images = <String>[];
    for (int i = 1; i <= 5; i++) {
      final img = _locationData?['location_image_$i'];
      if (img != null && img.toString().isNotEmpty) {
        images.add(img.toString());
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF6A1B9A), Color(0xFF1976D2), Color(0xFF00BCD4)],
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
      body: RefreshIndicator(
        onRefresh: _fetchLocationDetail,
        child: ListView(
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 250,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: images.isEmpty ? 1 : images.length,
                    itemBuilder: (_, i) {
                      if (images.isEmpty) {
                        return Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.image),
                        );
                      }
                      return Image.network(images[i], fit: BoxFit.cover);
                    },
                  ),
                ),

                Positioned(
                  right: 20,
                  bottom: 20,
                  child: GestureDetector(
                    onTap: _toggleFavorite,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(
                        _isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ),

                if (images.length > 1)
                  Positioned(
                    bottom: 10,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: SmoothPageIndicator(
                        controller: _pageController,
                        count: images.length,
                        effect: const ExpandingDotsEffect(),
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _locationData?['travel_name'] ?? '',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _locationData?['travel_detail'] ?? '',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Text(
                "ไกด์แนะนำในพื้นที่",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 10),

            _guides.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(30),
                    child: Center(child: Text("ไม่พบไกด์ในพื้นที่นี้")),
                  )
                : Column(
                    children: _guides.map((g) {
                      return ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 30),
                        leading: CircleAvatar(
                          backgroundImage:
                              (g['guides_imageprofile'] != null &&
                                      g['guides_imageprofile']
                                          .toString()
                                          .isNotEmpty)
                                  ? NetworkImage(g['guides_imageprofile'])
                                  : null,
                          child:
                              (g['guides_imageprofile'] == null ||
                                      g['guides_imageprofile']
                                          .toString()
                                          .isEmpty)
                                  ? const Icon(Icons.person)
                                  : null,
                        ),
                        title: Text(g['guides_name'] ?? ''),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => GuideDetailPage(
                                guideId: g['guides_id'],
                                locationId:
                                    _locationData?['location_id'] ?? 0,
                                locationName:
                                    _locationData?['travel_name'] ?? '',
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),

            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Future<void> _fetchLocationDetail() async {
    setState(() => _isLoading = true);

    try {
      final cusId = await Session.getCustomerId();

      final response = await http.get(
        Uri.parse(
          "${ApiEndpoints.locationTravel}/detail/${widget.locationId}",
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _locationData = data['data'] ?? data;

        final province =
            (_locationData?['location_province'] ??
                    _locationData?['province'] ??
                    '')
                .toString()
                .trim();

        await _checkFavoriteStatus(cusId);

        if (province.isNotEmpty) {
          await _fetchGuidesByProvince(province);
        }
      }
    } catch (e) {
      debugPrint("ERROR: $e");
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _checkFavoriteStatus(int cusId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiEndpoints.getFavoritePlaces(cusId)),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final List favList = data["data"] ?? [];

        final match = favList.firstWhere(
          (item) => item["location_id"] == widget.locationId,
          orElse: () => null,
        );

        if (match != null) {
          _isFavorite = true;
          _favoriteId = match["favorite_id"];
        } else {
          _isFavorite = false;
          _favoriteId = null;
        }
      }
    } catch (e) {
      debugPrint("ERROR FAVORITE: $e");
    }
  }

  Future<void> _fetchGuidesByProvince(String province) async {
    try {
      final response = await http.get(
        Uri.parse(ApiEndpoints.guidesByProvince(province)),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _guides = data['data'] ?? [];
      }
    } catch (e) {
      debugPrint("ERROR GUIDE: $e");
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isFavorite) {
      if (_favoriteId == null) return;

      final response = await http.delete(
        Uri.parse(ApiEndpoints.deleteFavoritePlace(_favoriteId!)),
      );

      if (response.statusCode == 200) {
        setState(() {
          _isFavorite = false;
          _favoriteId = null;
        });
      }
    } else {
      final cusId = await Session.getCustomerId();

      final response = await http.post(
        Uri.parse(ApiEndpoints.addFavoritePlace),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "cus_id": cusId,
          "location_id": widget.locationId,
        }),
      );

      if (response.statusCode == 201) {
        await _checkFavoriteStatus(cusId);
        setState(() {});
      }
    }
  }
}