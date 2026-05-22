import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/travel_location_model.dart';
import 'package:http/http.dart' as http;
import 'package:guide_finder_application/config/apiendpoint.dart';

import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/travel_location_model.dart';
import 'package:http/http.dart' as http;
import 'package:guide_finder_application/config/apiendpoint.dart';

class HomepageCustomer extends StatefulWidget {
  final VoidCallback onSearchTap;
  final VoidCallback onNotiTap;
  final Function(dynamic) onPlaceTap;

  const HomepageCustomer({
    super.key,
    required this.onSearchTap,
    required this.onNotiTap,
    required this.onPlaceTap,
  });

  @override
  State<HomepageCustomer> createState() =>
      _HomepageCustomerState();
}

class _HomepageCustomerState
    extends State<HomepageCustomer> {

  List<TravelLocation> allLocations = [];
  List<TravelLocation> filteredByRating = [];

  bool isLoading = true;

  int selectedTypeId = 3;

  String selectedRating = "ดาว";

  int unreadCount = 0;

  @override
  void initState() {
    super.initState();
    loadAllData(selectedTypeId);
  }

  @override
  Widget build(BuildContext context) {

    final cats = [
      {"id": 1, "name": "ทะเล"},
      {"id": 2, "name": "ภูเขา"},
      {"id": 3, "name": "วัด"},
      {"id": 4, "name": "อุทยาน"},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),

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
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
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

        actions: [
          Padding(
            padding:
                const EdgeInsets.only(right: 12),

            child: Stack(
              clipBehavior: Clip.none,

              children: [
                IconButton(
                  onPressed: widget.onNotiTap,

                  icon: const Icon(
                    Icons.notifications_none_outlined,
                    color: Colors.orangeAccent,
                    size: 30,
                  ),
                ),

                if (unreadCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,

                    child: Container(
                      padding:
                          const EdgeInsets.all(5),

                      decoration:
                          const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),

                      constraints:
                          const BoxConstraints(
                        minWidth: 20,
                        minHeight: 20,
                      ),

                      child: Text(
                        unreadCount.toString(),

                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight:
                              FontWeight.bold,
                        ),

                        textAlign:
                            TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: () =>
                  loadAllData(selectedTypeId),

              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    // Header
                    Padding(
                      padding:
                          const EdgeInsets.fromLTRB(
                        20,
                        20,
                        20,
                        10,
                      ),

                      child: Row(
                        children: [
                          Text(
                            "สถานที่แนะนำ",

                            style: TextStyle(
                              fontSize: 18,
                              color: Colors
                                  .grey.shade600,
                            ),
                          ),

                          const SizedBox(width: 10),

                          InkWell(
                            onTap:
                                widget.onSearchTap,

                            child: const Icon(
                              Icons.search,
                              size: 28,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Category
                    Container(
                      height: 50,

                      margin:
                          const EdgeInsets.symmetric(
                        vertical: 10,
                      ),

                      child: ListView(
                        scrollDirection:
                            Axis.horizontal,

                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 15,
                        ),

                        children: cats.map((cat) {

                          bool isSelected =
                              selectedTypeId ==
                                  cat['id'];

                          return GestureDetector(
                            onTap: () =>
                                loadAllData(
                              cat['id'] as int,
                            ),

                            child: Container(
                              margin:
                                  const EdgeInsets
                                      .symmetric(
                                horizontal: 6,
                              ),

                              padding:
                                  const EdgeInsets
                                      .symmetric(
                                horizontal: 28,
                              ),

                              decoration:
                                  BoxDecoration(
                                color: isSelected
                                    ? Colors.blue
                                        .withOpacity(
                                            0.05)
                                    : Colors.white,

                                borderRadius:
                                    BorderRadius
                                        .circular(
                                            30),

                                border: Border.all(
                                  color: isSelected
                                      ? Colors.blue
                                      : Colors.grey
                                          .shade300,

                                  width:
                                      isSelected
                                          ? 1.5
                                          : 1,
                                ),
                              ),

                              child: Center(
                                child: Text(
                                  cat['name']
                                      as String,

                                  style:
                                      TextStyle(
                                    color:
                                        isSelected
                                            ? Colors
                                                .blue
                                            : Colors
                                                .black87,

                                    fontWeight:
                                        isSelected
                                            ? FontWeight
                                                .bold
                                            : FontWeight
                                                .normal,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    // Horizontal List
                    SizedBox(
                      height: 230,

                      child: allLocations.isEmpty
                          ? const Center(
                              child: Text(
                                "ไม่มีข้อมูล",
                              ),
                            )
                          : ListView.builder(
                              scrollDirection:
                                  Axis.horizontal,

                              padding:
                                  const EdgeInsets
                                      .symmetric(
                                horizontal: 20,
                                vertical: 5,
                              ),

                              itemCount:
                                  allLocations
                                      .length,

                              itemBuilder:
                                  (context,
                                      index) {

                                final place =
                                    allLocations[
                                        index];

                                return Padding(
                                  padding:
                                      const EdgeInsets
                                          .only(
                                    right: 18,
                                  ),

                                  child: Container(
                                    width: 170,

                                    decoration:
                                        BoxDecoration(
                                      color:
                                          Colors.white,

                                      borderRadius:
                                          BorderRadius
                                              .circular(
                                                  20),

                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors
                                              .black
                                              .withOpacity(
                                                  0.06),

                                          blurRadius:
                                              12,

                                          offset:
                                              const Offset(
                                                  0,
                                                  4),
                                        ),
                                      ],
                                    ),

                                    child: InkWell(
                                      onTap: () =>
                                          widget
                                              .onPlaceTap(
                                                  place),

                                      borderRadius:
                                          BorderRadius
                                              .circular(
                                                  20),

                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,

                                        children: [

                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius
                                                    .circular(
                                                        20),

                                            child:
                                                Image.network(
                                              place.travelImage
                                                      .isNotEmpty
                                                  ? place
                                                      .travelImage
                                                  : "https://via.placeholder.com/150",

                                              height:
                                                  140,

                                              width: double
                                                  .infinity,

                                              fit: BoxFit
                                                  .cover,

                                              errorBuilder:
                                                  (
                                                c,
                                                e,
                                                s,
                                              ) =>
                                                      Container(
                                                height:
                                                    140,

                                                color: Colors
                                                    .grey
                                                    .shade200,

                                                child:
                                                    const Icon(
                                                  Icons
                                                      .image,

                                                  color: Colors
                                                      .grey,
                                                ),
                                              ),
                                            ),
                                          ),

                                          Padding(
                                            padding:
                                                const EdgeInsets
                                                    .all(
                                                        12),

                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment
                                                      .start,

                                              children: [

                                                Text(
                                                  place
                                                      .travelName,

                                                  style:
                                                      const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold,

                                                    fontSize:
                                                        15,
                                                  ),

                                                  maxLines:
                                                      1,

                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),

                                                const SizedBox(
                                                    height:
                                                        4),

                                                Text(
                                                  "จังหวัด${place.locationProvince}",

                                                  style:
                                                      TextStyle(
                                                    fontSize:
                                                        13,

                                                    color: Colors
                                                        .grey
                                                        .shade600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),

                    // Rating Filter
                    Padding(
                      padding:
                          const EdgeInsets.fromLTRB(
                        20,
                        25,
                        20,
                        15,
                      ),

                      child: Row(
                        children: [

                          const Text(
                            "ยอดนิยมจากดาวรีวิว",

                            style: TextStyle(
                              fontSize: 17,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const SizedBox(width: 15),

                          Container(
                            padding:
                                const EdgeInsets
                                    .symmetric(
                              horizontal: 12,
                            ),

                            decoration:
                                BoxDecoration(
                              color: Colors.white,

                              borderRadius:
                                  BorderRadius
                                      .circular(
                                          15),

                              border: Border.all(
                                color: Colors
                                    .grey.shade200,
                              ),
                            ),

                            child:
                                DropdownButtonHideUnderline(
                              child:
                                  DropdownButton<
                                      String>(
                                value:
                                    selectedRating,

                                items: [
                                  "ดาว",
                                  "5 ดาว",
                                  "4 ดาว",
                                  "3 ดาว",
                                ]
                                    .map(
                                      (s) =>
                                          DropdownMenuItem(
                                        value: s,

                                        child: Row(
                                          children: [

                                            Text(s),

                                            if (s !=
                                                "ดาว")
                                              const SizedBox(
                                                  width:
                                                      4),

                                            if (s !=
                                                "ดาว")
                                              const Icon(
                                                Icons
                                                    .star,

                                                color: Colors
                                                    .amber,

                                                size:
                                                    16,
                                              ),
                                          ],
                                        ),
                                      ),
                                    )
                                    .toList(),

                                onChanged:
                                    (val) {

                                  if (val !=
                                      null) {

                                    setState(() {

                                      selectedRating =
                                          val;

                                      _applyFilter();
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Grid
                    filteredByRating.isEmpty
                        ? const Center(
                            child: Padding(
                              padding:
                                  EdgeInsets.all(
                                      40),

                              child: Text(
                                "ไม่พบข้อมูล",
                              ),
                            ),
                          )
                        : Padding(
                            padding:
                                const EdgeInsets
                                    .symmetric(
                              horizontal: 20,
                            ),

                            child: GridView.builder(
                              shrinkWrap: true,

                              physics:
                                  const NeverScrollableScrollPhysics(),

                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio:
                                    0.78,
                                crossAxisSpacing:
                                    18,
                                mainAxisSpacing:
                                    18,
                              ),

                              itemCount:
                                  filteredByRating
                                      .length,

                              itemBuilder:
                                  (context,
                                      index) {

                                final place =
                                    filteredByRating[
                                        index];

                                return Container(
                                  decoration:
                                      BoxDecoration(
                                    color:
                                        Colors.white,

                                    borderRadius:
                                        BorderRadius
                                            .circular(
                                                20),

                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors
                                            .black
                                            .withOpacity(
                                                0.06),

                                        blurRadius:
                                            12,

                                        offset:
                                            const Offset(
                                                0,
                                                4),
                                      ),
                                    ],
                                  ),

                                  child: InkWell(
                                    onTap: () =>
                                        widget
                                            .onPlaceTap(
                                                place),

                                    borderRadius:
                                        BorderRadius
                                            .circular(
                                                20),

                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,

                                      children: [

                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius
                                                  .circular(
                                                      20),

                                          child:
                                              Image.network(
                                            place.travelImage
                                                    .isNotEmpty
                                                ? place
                                                    .travelImage
                                                : "https://via.placeholder.com/150",

                                            height:
                                                140,

                                            width: double
                                                .infinity,

                                            fit: BoxFit
                                                .cover,

                                            errorBuilder:
                                                (
                                              c,
                                              e,
                                              s,
                                            ) =>
                                                    Container(
                                              height:
                                                  140,

                                              color: Colors
                                                  .grey
                                                  .shade200,

                                              child:
                                                  const Icon(
                                                Icons
                                                    .image,

                                                color: Colors
                                                    .grey,
                                              ),
                                            ),
                                          ),
                                        ),

                                        Padding(
                                          padding:
                                              const EdgeInsets
                                                  .all(
                                                      12),

                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment
                                                    .start,

                                            children: [

                                              Text(
                                                place
                                                    .travelName,

                                                style:
                                                    const TextStyle(
                                                  fontWeight:
                                                      FontWeight.bold,

                                                  fontSize:
                                                      15,
                                                ),

                                                maxLines:
                                                    1,

                                                overflow:
                                                    TextOverflow.ellipsis,
                                              ),

                                              const SizedBox(
                                                  height:
                                                      4),

                                              Text(
                                                "จังหวัด${place.locationProvince}",

                                                style:
                                                    TextStyle(
                                                  fontSize:
                                                      13,

                                                  color: Colors
                                                      .grey
                                                      .shade600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> loadAllData(int typeId) async {

    setState(() {
      isLoading = true;
      selectedTypeId = typeId;
    });

    try {

      var uri = Uri.parse(
        ApiEndpoints.locationTravelByType(
          typeId,
        ),
      );

      var response = await http.get(
        uri,

        headers: {
          "Content-Type":
              "application/json",
        },
      );

      if (response.statusCode == 200) {

        final data =
            travelLocationFromJson(
          response.body,
        );

        setState(() {

          allLocations = data;

          _applyFilter();

          isLoading = false;
        });

      } else {

        setState(() {
          isLoading = false;
        });
      }

    } catch (e) {

      debugPrint("API Error: $e");

      setState(() {
        isLoading = false;
      });
    }
  }

  void _applyFilter() {

    if (selectedRating == "ดาว") {

      filteredByRating =
          allLocations;

    } else {

      int stars = int.parse(
        selectedRating.split(' ')[0],
      );

      filteredByRating = allLocations
          .where(
            (item) =>
                item.reviewScore >= stars,
          )
          .toList();
    }

    setState(() {});
  }
}