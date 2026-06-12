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
  final VoidCallback onBookingSuccess; // ✨ 1. เพิ่มตัวแปรนี้เพื่อรับค่าจาก MainScreen

  const PlaceDetailPage({
    super.key,
    required this.locationId,
    required this.onBack,
    required this.onBookingSuccess, // ✨ 2. บังคับรับค่าผ่าน Constructor เพื่อแก้ปัญหา Error
  });

  @override
  State<PlaceDetailPage> createState() => _PlaceDetailPageState();
}

class _PlaceDetailPageState extends State<PlaceDetailPage> {
  Map<String, dynamic>? _locationData;
  List<dynamic> _guides = [];
  List<dynamic> _locationReviews = [];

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

  // ==========================================
  // 📥 ส่วนของ Logics & API Methods
  // ==========================================

  Future<void> _fetchLocationDetail() async {
    setState(() => _isLoading = true);
    try {
      final cusId = await Session.getCustomerId();
      final response = await http.get(
        Uri.parse("${ApiEndpoints.locationTravel}/detail/${widget.locationId}"),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _locationData = data['data'] ?? data;

        final province = (_locationData?['location_province'] ??
                _locationData?['province'] ??
                '')
            .toString()
            .trim();

        await _checkFavoriteStatus(cusId);
        await _fetchPlaceReviews();

        if (province.isNotEmpty) {
          await _fetchGuidesByProvince(province);
        }
      }
    } catch (e) {
      debugPrint("ERROR MAIN FETCH: $e");
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchPlaceReviews() async {
    try {
      final response = await http.get(
        Uri.parse(ApiEndpoints.getPlaceReviews(widget.locationId.toString())),
      );
      if (response.statusCode == 200) {
        final decodedData = json.decode(response.body);
        if (decodedData['success'] == true) {
          setState(() {
            _locationReviews = decodedData['data'] ?? [];
          });
        }
      }
    } catch (e) {
      debugPrint("ERROR FETCH PLACE REVIEWS: $e");
    }
  }

  Future<List<dynamic>> _fetchGuideReviews(int guideId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiEndpoints.getGuideReviews(guideId.toString())),
      );
      if (response.statusCode == 200) {
        final decodedData = json.decode(response.body);
        if (decodedData['success'] == true) {
          return decodedData['data'] ?? [];
        }
      }
      return [];
    } catch (e) {
      debugPrint("ERROR FETCH GUIDE REVIEWS: $e");
      return [];
    }
  }

  Future<void> _checkFavoriteStatus(int cusId) async {
    try {
      final response = await http.get(Uri.parse(ApiEndpoints.getFavoritePlaces(cusId)));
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
      final response = await http.get(Uri.parse(ApiEndpoints.guidesByProvince(province)));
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
      final response = await http.delete(Uri.parse(ApiEndpoints.deleteFavoritePlace(_favoriteId!)));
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
        body: jsonEncode({"cus_id": cusId, "location_id": widget.locationId}),
      );
      if (response.statusCode == 201) {
        await _checkFavoriteStatus(cusId);
        setState(() {});
      }
    }
  }

  Widget _buildStarRating(double rating) {
    List<Widget> stars = [];
    int floorRating = rating.floor();
    for (int i = 0; i < 5; i++) {
      if (i < floorRating) {
        stars.add(const Icon(Icons.star, color: Colors.amber, size: 16));
      } else if (i < rating) {
        stars.add(const Icon(Icons.star_half, color: Colors.amber, size: 16));
      } else {
        stars.add(const Icon(Icons.star_border, color: Colors.grey, size: 16));
      }
    }
    return Row(mainAxisSize: MainAxisSize.min, children: stars);
  }

  // ==========================================
  // 🎨 ส่วนของ User Interface (UI)
  // ==========================================

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_locationData == null) {
      return const Scaffold(body: Center(child: Text("ไม่พบข้อมูลสถานที่")));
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
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchLocationDetail,
        child: ListView(
          children: [
            // สไลด์รูปภาพสถานที่
            Stack(
              children: [
                SizedBox(
                  height: 250,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: images.isEmpty ? 1 : images.length,
                    itemBuilder: (_, i) {
                      if (images.isEmpty) {
                        return Container(color: Colors.grey.shade200, child: const Icon(Icons.image));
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
                      child: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.red),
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

            // ชื่อและรายละเอียดสถานที่
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_locationData?['travel_name'] ?? '', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(_locationData?['travel_detail'] ?? '', style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // เซกชัน: รายชื่อไกด์แนะนำ
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Text("ไกด์แนะนำในพื้นที่", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 10),

            _guides.isEmpty
                ? const Padding(padding: EdgeInsets.all(30), child: Center(child: Text("ไม่พบไกด์ในพื้นที่นี้")))
                : Column(
                    children: _guides.map((g) {
                      final int currentGuideId = g['guide_id'] ?? g['guides_id'] ?? 0;

                      return FutureBuilder<List<dynamic>>(
                        future: _fetchGuideReviews(currentGuideId),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 8),
                              child: LinearProgressIndicator(),
                            );
                          }

                          List<dynamic> guideReviews = snapshot.data ?? [];
                          double avgRating = 0.0;
                          if (guideReviews.isNotEmpty) {
                            double totalScore = 0.0;
                            for (var r in guideReviews) {
                              totalScore += double.tryParse(r['guide_star']?.toString() ?? '0') ?? 0.0;
                            }
                            avgRating = totalScore / guideReviews.length;
                          }

                          return InkWell(
                            onTap: () {
                              // ✨ ปรับปรุงจุดนำทาง: ส่งผ่าน widget.onBookingSuccess ทะลุต่อไปยังหน้ารายละเอียดไกด์ด้วย
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => GuideDetailPage(
                                    guideId: currentGuideId,
                                    locationId: _locationData?['location_id'] ?? 0,
                                    locationName: _locationData?['travel_name'] ?? '',
                                    onBookingSuccess: widget.onBookingSuccess, // 👈 ส่งต่อ Callback นี้ไปหน้าจองคำขอของไกด์
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 24,
                                        backgroundImage: (g['guides_imageprofile'] != null && g['guides_imageprofile'].toString().isNotEmpty)
                                            ? NetworkImage(g['guides_imageprofile'])
                                            : null,
                                        child: (g['guides_imageprofile'] == null || g['guides_imageprofile'].toString().isEmpty)
                                            ? const Icon(Icons.person)
                                            : null,
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              g['guides_name'] ?? '', 
                                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                _buildStarRating(avgRating),
                                                const SizedBox(width: 6),
                                                Text(
                                                  avgRating > 0 ? "${avgRating.toStringAsFixed(1)} (${guideReviews.length} รีวิว)" : "ไม่มีรีวิว",
                                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                                    ],
                                  ),
                                  
                                  if (guideReviews.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 62.0), 
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: guideReviews.take(3).map((r) { 
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 3.0),
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                CircleAvatar(
                                                  radius: 10,
                                                  backgroundImage: (r['cus_imageprofile'] != null && r['cus_imageprofile'].toString().isNotEmpty)
                                                      ? NetworkImage(r['cus_imageprofile'])
                                                      : null,
                                                  child: (r['cus_imageprofile'] == null || r['cus_imageprofile'].toString().isEmpty)
                                                      ? const Icon(Icons.person, size: 10)
                                                      : null,
                                                ),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: RichText(
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    text: TextSpan(
                                                      style: const TextStyle(fontSize: 12, color: Colors.black),
                                                      children: [
                                                        TextSpan(text: "${r['cus_name'] ?? 'ผู้ใช้งานทั่วไป'}: ", style: const TextStyle(fontWeight: FontWeight.bold)),
                                                        TextSpan(text: "\"${r['guide_comment'] ?? ''}\"", style: TextStyle(color: Colors.grey.shade600, fontStyle: FontStyle.italic)),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    )
                                  ],
                                  const SizedBox(height: 12),
                                  Divider(color: Colors.grey.shade100, height: 1),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),

            const SizedBox(height: 25),

            // เซกชัน: รีวิวสถานที่
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Text("รีวิวจากผู้เข้าชมสถานที่", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 10),

            _locationReviews.isEmpty
                ? const Padding(padding: EdgeInsets.all(30), child: Center(child: Text("ยังไม่มีรีวิวสำหรับสถานที่นี้")))
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(), 
                    itemCount: _locationReviews.length,
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    separatorBuilder: (_, __) => Divider(color: Colors.grey.shade100, height: 24),
                    itemBuilder: (context, index) {
                      final review = _locationReviews[index];
                      
                      final double score = double.tryParse(review['location_star']?.toString() ?? '0') ?? 0.0;
                      final String comment = review['location_comment'] ?? 'ไม่มีข้อความรีวิว';
                      final String customerName = review['cus_name'] ?? 'ผู้ใช้งานทั่วไป'; 
                      final String? customerImage = review['cus_imageprofile'];

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundImage: (customerImage != null && customerImage.isNotEmpty)
                                    ? NetworkImage(customerImage)
                                    : null,
                                child: (customerImage == null || customerImage.isEmpty)
                                    ? const Icon(Icons.person, size: 14)
                                    : null,
                              ),
                              const SizedBox(width: 8),
                              Text(customerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              const Spacer(),
                              _buildStarRating(score),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.only(left: 36.0),
                            child: Text(comment, style: TextStyle(color: Colors.grey.shade800, fontSize: 14)),
                          ),
                        ],
                      );
                    },
                  ),

            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}