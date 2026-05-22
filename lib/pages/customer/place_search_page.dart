import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/travel_location_model.dart';
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:http/http.dart' as http;

class PlaceSearchPage extends StatefulWidget {
  final VoidCallback onBack;
  final Function(dynamic) onPlaceTap;

  const PlaceSearchPage({
    super.key,
    required this.onBack,
    required this.onPlaceTap,
  });

  @override
  State<PlaceSearchPage> createState() => _PlaceSearchPageState();
}

class _PlaceSearchPageState extends State<PlaceSearchPage> {
  List<TravelLocation> _locations = [];
  bool _isLoading = false;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchLocations("");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: Column(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Row(
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) {
                      return const LinearGradient(
                        colors: [
                          Color(0xFF6A1B9A),
                          Color(0xFF1976D2),
                          Color(0xFF00BCD4),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ).createShader(bounds);
                    },
                    child: const Text(
                      'GuideFinderApp',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            child: TextField(
              controller: _searchController,
              onChanged: fetchLocations,

              decoration: InputDecoration(
                hintText: "ค้นหาจากจังหวัด",

                prefixIcon: const Icon(Icons.search, color: Colors.blue),

                filled: true,
                fillColor: Colors.grey[50],

                contentPadding: const EdgeInsets.symmetric(vertical: 0),

                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),

                  borderSide: const BorderSide(
                    color: Color(0xFF90CAF9),
                    width: 1.5,
                  ),
                ),

                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),

                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _locations.isEmpty
                ? const Center(
                    child: Text(
                      "ไม่พบข้อมูล",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(25),

                    itemCount: _locations.length,

                    separatorBuilder: (context, index) {
                      return const Divider(
                        height: 40,
                        color: Color(0xFFF5F5F5),
                      );
                    },

                    itemBuilder: (context, index) {
                      final item = _locations[index];

                      return InkWell(
                        onTap: () {
                          widget.onPlaceTap(item);
                        },

                        child: Row(
                          children: [
                            /// IMAGE
                            ClipRRect(
                              borderRadius: BorderRadius.circular(15),

                              child: Image.network(
                                item.locationImage1 ?? "",

                                width: 90,
                                height: 90,

                                fit: BoxFit.cover,

                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 90,
                                    height: 90,

                                    color: Colors.grey[200],

                                    child: const Icon(
                                      Icons.image_not_supported,
                                      color: Colors.grey,
                                    ),
                                  );
                                },
                              ),
                            ),

                            const SizedBox(width: 20),

                            /// DETAIL
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  Text(
                                    item.travelName,

                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),

                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),

                                  const SizedBox(height: 5),

                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        size: 16,
                                        color: Colors.redAccent,
                                      ),

                                      const SizedBox(width: 4),

                                      Text(
                                        "จังหวัด${item.locationProvince}",

                                        style: TextStyle(
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            /// ARROW
                            const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> fetchLocations(String query) async {
    setState(() => _isLoading = true);

    try {
      var url = Uri.parse(
        "${ApiEndpoints.locationTravel}?search=${Uri.encodeComponent(query)}",
      );

      var response = await http.get(url);

      if (response.statusCode == 200) {
        setState(() {
          _locations = travelLocationFromJson(response.body);
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }
}
