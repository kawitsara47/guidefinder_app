import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/pages/customer/place_detail_page.dart';

class FavoritePlacesPage extends StatefulWidget {
  const FavoritePlacesPage({super.key});

  @override
  State<FavoritePlacesPage> createState() =>
      _FavoritePlacesPageState();
}

class _FavoritePlacesPageState
    extends State<FavoritePlacesPage> {
  List favorites = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchFavorites();
    });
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
          shaderCallback: (bounds) =>
              const LinearGradient(
            colors: [
              Color(0xFF6A1B9A),
              Color(0xFF1976D2),
              Color(0xFF00BCD4),
            ],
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

      body: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 20),

            child: Center(
              child: Text(
                "สถานที่ท่องเที่ยวที่ถูกใจ",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
          ),

          Expanded(
            child: isLoading
                ? const Center(
                    child:
                        CircularProgressIndicator(),
                  )
                : favorites.isEmpty
                    ? RefreshIndicator(
                        onRefresh: fetchFavorites,

                        child: ListView(
                          physics:
                              const AlwaysScrollableScrollPhysics(),

                          children: const [
                            SizedBox(height: 150),

                            Center(
                              child: Text(
                                "ไม่มีสถานที่โปรด",
                                style: TextStyle(
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: fetchFavorites,

                        child: ListView.builder(
                          physics:
                              const AlwaysScrollableScrollPhysics(),

                          itemCount: favorites.length,

                          itemBuilder:
                              (context, index) {
                            final item =
                                favorites[index];

                            return Column(
                              children: [
                                Dismissible(
                                  key: Key(
                                    item["favorite_id"]
                                        .toString(),
                                  ),

                                  direction:
                                      DismissDirection
                                          .endToStart,

                                  background:
                                      Container(
                                    alignment:
                                        Alignment
                                            .centerRight,

                                    padding:
                                        const EdgeInsets
                                            .only(
                                      right: 20,
                                    ),

                                    color: Colors.red,

                                    child: const Icon(
                                      Icons.delete,
                                      color:
                                          Colors.white,
                                    ),
                                  ),

                                  confirmDismiss:
                                      (_) async {
                                    return await showDialog(
                                      context:
                                          context,

                                      builder:
                                          (_) =>
                                              AlertDialog(
                                        title:
                                            const Text(
                                          "ยืนยันลบ",
                                        ),

                                        content:
                                            const Text(
                                          "ต้องการลบรายการนี้หรือไม่?",
                                        ),

                                        actions: [
                                          TextButton(
                                            onPressed:
                                                () {
                                              Navigator.pop(
                                                context,
                                                false,
                                              );
                                            },

                                            child:
                                                const Text(
                                              "ยกเลิก",
                                            ),
                                          ),

                                          TextButton(
                                            onPressed:
                                                () {
                                              Navigator.pop(
                                                context,
                                                true,
                                              );
                                            },

                                            child:
                                                const Text(
                                              "ลบ",
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },

                                  onDismissed: (_) {
                                    deleteFavorite(
                                      item[
                                          "favorite_id"],
                                    );
                                  },

                                  child: ListTile(
                                    leading:
                                        ClipRRect(
                                      borderRadius:
                                          BorderRadius
                                              .circular(
                                        10,
                                      ),

                                      child:
                                          Image.network(
                                        item["travel_image"] ??
                                            "",

                                        width: 60,
                                        height: 60,
                                        fit: BoxFit.cover,

                                        errorBuilder:
                                            (_, __,
                                                    ___) =>
                                                Container(
                                          width: 60,
                                          height: 60,

                                          color: Colors
                                              .grey
                                              .shade200,

                                          child:
                                              const Icon(
                                            Icons
                                                .image,
                                          ),
                                        ),
                                      ),
                                    ),

                                    title: Text(
                                      item["travel_name"] ??
                                          "ไม่มีชื่อ",
                                    ),

                                    subtitle: Text(
                                      item["travel_detail"] ??
                                          "",

                                      maxLines: 1,

                                      overflow:
                                          TextOverflow
                                              .ellipsis,
                                    ),

                                    trailing:
                                        const Icon(
                                      Icons
                                          .arrow_forward_ios,
                                      size: 16,
                                      color:
                                          Colors.grey,
                                    ),

                                    onTap:
                                        () async {
                                      final result =
                                          await Navigator
                                              .push(
                                        context,

                                        MaterialPageRoute(
                                          builder:
                                              (_) =>
                                                  PlaceDetailPage(
                                            locationId:
                                                item[
                                                    "location_id"],

                                            onBack:
                                                fetchFavorites,
                                          ),
                                        ),
                                      );

                                      if (result ==
                                          true) {
                                        fetchFavorites();
                                      }
                                    },
                                  ),
                                ),

                                Divider(
                                  color: Colors
                                      .grey
                                      .shade300,
                                  height: 1,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Future<void> fetchFavorites() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    try {
      final cusId =
          await Session.getCustomerId();

      print("Customer ID: $cusId");

      if (cusId == null) {
        setState(() {
          favorites = [];
          isLoading = false;
        });

        return;
      }

      final response = await http.get(
        Uri.parse(
          ApiEndpoints.getFavoritePlaces(
            cusId,
          ),
        ),
      );

      print(response.body);

      if (response.statusCode == 200) {
        final data =
            jsonDecode(response.body);

        if (!mounted) return;

        setState(() {
          if (data["success"] == true) {
            favorites =
                List.from(data["data"]);
          } else {
            favorites = [];
          }

          isLoading = false;
        });
      } else {
        if (!mounted) return;

        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print(
        "ERROR FETCH FAVORITES: $e",
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> deleteFavorite(
    int favoriteId,
  ) async {
    final oldFavorites =
        List.from(favorites);

    setState(() {
      favorites.removeWhere(
        (e) =>
            e["favorite_id"] ==
            favoriteId,
      );
    });

    try {
      final response = await http.delete(
        Uri.parse(
          ApiEndpoints.deleteFavoritePlace(
            favoriteId,
          ),
        ),
      );

      if (response.statusCode == 200) {
        if (!mounted) return;

        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content:
                Text("ลบรายการสำเร็จ"),
          ),
        );
      } else {
        if (!mounted) return;

        setState(() {
          favorites = oldFavorites;
        });

        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content:
                Text("ลบไม่สำเร็จ"),
          ),
        );
      }
    } catch (e) {
      print("DELETE ERROR: $e");

      if (!mounted) return;

      setState(() {
        favorites = oldFavorites;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
              Text("เกิดข้อผิดพลาด"),
        ),
      );
    }
  }
}