import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/pages/customer/place_detail_page.dart';

class FavoritePlacesPage extends StatefulWidget {
  const FavoritePlacesPage({super.key});

  @override
  State<FavoritePlacesPage> createState() => _FavoritePlacesPageState();
}

class _FavoritePlacesPageState extends State<FavoritePlacesPage> {
  List favorites = [];
  bool isLoading = false;
  bool isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    if (favorites.isEmpty && isFirstLoad) {
      isLoading = true;
    }
    fetchFavorites();
  }

  @override
  Widget build(BuildContext context) {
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

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : favorites.isEmpty
              ? RefreshIndicator(
                  onRefresh: fetchFavorites,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 200),
                      Center(child: Text("ไม่มีสถานที่โปรด")),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: fetchFavorites,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Text(
                              "สถานที่ท่องเที่ยวที่ถูกใจ",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ),
                      ),

                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final item = favorites[index];

                            return Column(
                              children: [
                                Dismissible(
                                  key: Key(item["favorite_id"].toString()),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 20),
                                    color: Colors.red,
                                    child: const Icon(Icons.delete, color: Colors.white),
                                  ),
                                  confirmDismiss: (_) async {
                                    return await showDialog(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: const Text("ยืนยันลบ"),
                                        content: const Text("ต้องการลบรายการนี้หรือไม่?"),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(context, false),
                                            child: const Text("ยกเลิก"),
                                          ),
                                          TextButton(
                                            onPressed: () => Navigator.pop(context, true),
                                            child: const Text("ลบ"),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  onDismissed: (_) {
                                    deleteFavorite(
                                      item["favorite_id"],
                                      item["location_id"],
                                    );
                                  },
                                  child: ListTile(
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.network(
                                        item["travel_image"] ?? "",
                                        width: 60,
                                        height: 60,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(Icons.image),
                                      ),
                                    ),
                                    title: Text(item["travel_name"] ?? "ไม่มีชื่อ"),
                                    subtitle: Text(
                                      item["travel_detail"] ?? "",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    trailing: const Icon(
                                      Icons.arrow_forward_ios,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    onTap: () async {
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => PlaceDetailPage(
                                            locationId: item["location_id"],
                                            onBack: fetchFavorites,
                                          ),
                                        ),
                                      );

                                      if (result == true) {
                                        fetchFavorites();
                                      }
                                    },
                                  ),
                                ),
                                Divider(color: Colors.grey.shade300),
                              ],
                            );
                          },
                          childCount: favorites.length,
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Future<void> fetchFavorites() async {
    try {
      final cusId = await Session.getCustomerId();

      final response = await http.get(
        Uri.parse(ApiEndpoints.getFavoritePlaces(cusId)),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["success"] == true) {
          if (!mounted) return;
          setState(() {
            favorites = List.from(data["data"]);
            isLoading = false;
            isFirstLoad = false;
          });
        } else {
          if (!mounted) return;
          setState(() {
            favorites = [];
            isLoading = false;
            isFirstLoad = false;
          });
        }
      } else {
        if (!mounted) return;
        setState(() {
          isLoading = false;
          isFirstLoad = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        isFirstLoad = false;
      });
    }
  }

  Future<void> deleteFavorite(int favoriteId, int locationId) async {
    try {
      setState(() {
        favorites.removeWhere(
          (e) => e["favorite_id"] == favoriteId,
        );
      });

      final response = await http.delete(
        Uri.parse(ApiEndpoints.deleteFavoritePlace(favoriteId)),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("ลบรายการสำเร็จ")),
        );
      } else {
        fetchFavorites();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("ลบไม่สำเร็จ")),
        );
      }
    } catch (e) {
      fetchFavorites();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("เกิดข้อผิดพลาด")),
      );
    }
  }
}