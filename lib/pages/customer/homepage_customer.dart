import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:guide_finder_application/Modeldata/session.dart';
import 'package:guide_finder_application/Modeldata/travel_location_model.dart';
import 'package:http/http.dart' as http;
import 'package:guide_finder_application/config/apiendpoint.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class HomepageCustomer extends StatefulWidget {
  final VoidCallback onSearchTap;
  final VoidCallback onNotiTap;
  final Function(TravelLocation) onPlaceTap;

  const HomepageCustomer({
    super.key,
    required this.onSearchTap,
    required this.onNotiTap,
    required this.onPlaceTap,
  });

  @override
  State<HomepageCustomer> createState() => _HomepageCustomerState();
}

class _HomepageCustomerState extends State<HomepageCustomer> {
  List<TravelLocation> allLocations = [];
  List<TravelLocation> filteredByRating = [];
  Map<String, double> locationRatings = {}; // เก็บเฉพาะคะแนนเฉลี่ยดาว

  bool isLoading = true;
  int selectedTypeId = 3;
  String selectedRating = "ดาว";
  int unreadCount = 0;
  IO.Socket? socket;

  @override
  void initState() {
    super.initState();
    loadAllData(selectedTypeId);
    _initNotificationSystem();
  }

  @override
  void dispose() {
    socket?.disconnect();
    socket?.dispose();
    super.dispose();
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
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF6A1B9A), Color(0xFF1976D2), Color(0xFF00BCD4)],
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
            padding: const EdgeInsets.only(right: 12),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  onPressed: () async {
                    final cusId = await Session.getCustomerId();
                    if (cusId != null) {
                      await http.patch(
                        Uri.parse(
                          ApiEndpoints.markNotificationRead(cusId.toString()),
                        ),
                      );
                    }
                    setState(() {
                      unreadCount = 0;
                    });
                    widget.onNotiTap();
                  },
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
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 20,
                        minHeight: 20,
                      ),
                      child: Text(
                        unreadCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => loadAllData(selectedTypeId),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ส่วนหัวข้อแนะนำ
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                      child: Row(
                        children: [
                          Text(
                            "สถานที่แนะนำ",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(width: 10),
                          InkWell(
                            onTap: widget.onSearchTap,
                            child: const Icon(Icons.search, size: 28),
                          ),
                        ],
                      ),
                    ),

                    // ส่วนหมวดหมู่ (Category)
                    Container(
                      height: 50,
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        children: cats.map((cat) {
                          bool isSelected = selectedTypeId == cat['id'];
                          return GestureDetector(
                            onTap: () => loadAllData(cat['id'] as int),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.blue.withOpacity(0.05)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.blue
                                      : Colors.grey.shade300,
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  cat['name'] as String,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.blue
                                        : Colors.black87,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    // 1. รายการแนะนำแนวนอน (ปรับความสูงลดลงเหลือ 225 เพราะไม่มีคอมเมนต์)
                    SizedBox(
                      height: 225, 
                      child: allLocations.isEmpty
                          ? const Center(child: Text("ไม่มีข้อมูล"))
                          : ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 5,
                              ),
                              itemCount: allLocations.length,
                              itemBuilder: (context, index) {
                                final place = allLocations[index];
                                final placeId = place.id.toString();
                                double avgRating = locationRatings[placeId] ?? 0.0;

                                return Padding(
                                  padding: const EdgeInsets.only(right: 18),
                                  child: Container(
                                    width: 170,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.06),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: InkWell(
                                      onTap: () => widget.onPlaceTap(place),
                                      borderRadius: BorderRadius.circular(20),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(20),
                                            child: Image.network(
                                              place.travelImage.isNotEmpty
                                                  ? place.travelImage
                                                  : "https://via.placeholder.com/150",
                                              height: 115, // ลดความสูงรูปภาพให้กระชับขึ้น
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                              errorBuilder: (c, e, s) =>
                                                  Container(
                                                    height: 115,
                                                    color: Colors.grey.shade200,
                                                    child: const Icon(
                                                      Icons.image,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  place.travelName,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 15,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  "จังหวัด${place.locationProvince}",
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                Row(
                                                  children: [
                                                    const Icon(
                                                      Icons.star,
                                                      color: Colors.amber,
                                                      size: 16,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      avgRating > 0 
                                                          ? avgRating.toStringAsFixed(1) 
                                                          : "ไม่มีรีวิว",
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.bold,
                                                        color: avgRating > 0 ? Colors.black87 : Colors.grey,
                                                      ),
                                                    ),
                                                  ],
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

                    // ส่วนตัวกรองดาวรีวิว
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 25, 20, 15),
                      child: Row(
                        children: [
                          const Text(
                            "ยอดนิยมจากดาวรีวิว",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedRating,
                                items: ["ดาว", "5 ดาว", "4 ดาว", "3 ดาว", "2 ดาว", "1 ดาว"]
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Row(
                                          children: [
                                            Text(s),
                                            if (s != "ดาว") const SizedBox(width: 4),
                                            if (s != "ดาว")
                                              const Icon(
                                                Icons.star,
                                                color: Colors.amber,
                                                size: 16,
                                              ),
                                          ],
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() {
                                      selectedRating = val;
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

                    // 2. ตารางกริดด้านล่าง (ปรับสัดส่วนกล่อง childAspectRatio เป็น 0.82 เพื่อให้กล่องสั้นลงพอดีกับเนื้อหา ไม่มีคอมเมนต์โผล่มา)
                    filteredByRating.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(40),
                              child: Text("ไม่พบข้อมูล"),
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 0.82, // 🪄 บีบกล่องให้กระชับพอดีกับข้อมูลดาว
                                    crossAxisSpacing: 18,
                                    mainAxisSpacing: 18,
                                  ),
                              itemCount: filteredByRating.length,
                              itemBuilder: (context, index) {
                                final place = filteredByRating[index];
                                final placeId = place.id.toString();
                                double avgRating = locationRatings[placeId] ?? 0.0;

                                return Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.06),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: InkWell(
                                    onTap: () => widget.onPlaceTap(place),
                                    borderRadius: BorderRadius.circular(20),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(20),
                                          child: Image.network(
                                            place.travelImage.isNotEmpty
                                                ? place.travelImage
                                                : "https://via.placeholder.com/150",
                                            height: 115, // ลดความสูงรูปภาพเพื่อให้เท่ากับด้านบน
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder: (c, e, s) =>
                                                Container(
                                                  height: 115,
                                                  color: Colors.grey.shade200,
                                                  child: const Icon(
                                                    Icons.image,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                place.travelName,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                "จังหวัด${place.locationProvince}",
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.star,
                                                    color: Colors.amber,
                                                    size: 16,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    avgRating > 0 
                                                        ? avgRating.toStringAsFixed(1) 
                                                        : "ไม่มีรีวิว",
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.bold,
                                                      color: avgRating > 0 ? Colors.black87 : Colors.grey,
                                                    ),
                                                  ),
                                                ],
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
      var uri = Uri.parse(ApiEndpoints.locationTravelByType(typeId));
      var response = await http.get(
        uri,
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final data = travelLocationFromJson(response.body);

        setState(() {
          allLocations = data;
        });

        // ดึงรีวิวมาคำนวณดาวเฉลี่ย
        await _fetchAndCalculateRatings();

        // เรียงลำดับดาวสูงสุดขึ้นก่อน
        allLocations.sort((a, b) {
          double ratingA = locationRatings[a.id.toString()] ?? 0.0;
          double ratingB = locationRatings[b.id.toString()] ?? 0.0;
          return ratingB.compareTo(ratingA);
        });

        setState(() {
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
    List<TravelLocation> tempResult = [];

    if (selectedRating == "ดาว") {
      tempResult = List.from(allLocations);
    } else {
      int targetStars = int.parse(selectedRating.split(' ')[0]);

      tempResult = allLocations.where((item) {
        final placeId = item.id.toString();
        double currentRating = locationRatings[placeId] ?? 0.0;
        return currentRating >= targetStars && currentRating < (targetStars + 1);
      }).toList();
    }

    tempResult.sort((a, b) {
      double ratingA = locationRatings[a.id.toString()] ?? 0.0;
      double ratingB = locationRatings[b.id.toString()] ?? 0.0;
      return ratingB.compareTo(ratingA);
    });

    setState(() {
      filteredByRating = tempResult;
    });
  }

  Future<void> _initNotificationSystem() async {
    try {
      final cusId = await Session.getCustomerId();
      if (cusId == null) return;

      // 🪄 จุดที่แก้ไข: เปลี่ยนมาเรียก Endpoint นับเฉพาะรายการที่ยังไม่ได้อ่าน
      final url = ApiEndpoints.unreadNotification(cusId.toString());
      final response = await http.get(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        
        setState(() {
          // 🪄 จุดที่แก้ไข: ดึงค่าจากฟิลด์ "unread" ที่หลังบ้านส่งกลับมาตรงๆ
          unreadCount = decoded["unread"] ?? 0; 
        });
      }

      // ส่วนของ Socket.io ทำงานเหมือนเดิม
      socket = IO.io("https://guidefinder-api.onrender.com", {
        "transports": ["websocket"],
        "autoConnect": false,
      });

      socket!.connect();
      socket!.onConnect((_) {
        debugPrint("🟢 Home Socket Connected!");
        socket!.emit("join_room", cusId.toString());
      });

      socket!.on("job_finished_notification", (data) {
        debugPrint("🔔 Home Received Socket Data: $data");
        if (!mounted) return;
        setState(() {
          unreadCount++;
        });
      });
    } catch (e) {
      debugPrint("Notification Error on Home: $e");
    }
  }

  Future<void> _fetchAndCalculateRatings() async {
    Map<String, double> tempRatings = {};

    for (var place in allLocations) {
      final placeId = place.id.toString();

      try {
        final url = ApiEndpoints.getPlaceReviews(placeId);
        final response = await http.get(
          Uri.parse(url.toString()),
          headers: {"Content-Type": "application/json"},
        );

        if (response.statusCode == 200) {
          final decoded = json.decode(response.body);
          List reviews = [];

          if (decoded is Map && decoded["data"] != null) {
            reviews = decoded["data"];
          } else if (decoded is List) {
            reviews = decoded;
          }

          if (reviews.isNotEmpty) {
            double totalScore = 0;
            for (var rev in reviews) {
              var scoreValue = rev["location_star"] ?? 0;
              totalScore += ConvertToDouble(scoreValue);
            }
            double avg = totalScore / reviews.length;
            tempRatings[placeId] = avg; 
          } else {
            tempRatings[placeId] = 0.0;
          }
        } else {
          tempRatings[placeId] = 0.0;
        }
      } catch (e) {
        debugPrint("Error fetching review for place $placeId: $e");
        tempRatings[placeId] = 0.0;
      }
    }

    if (mounted) {
      setState(() {
        locationRatings = tempRatings;
      });
    }
  }

  double ConvertToDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }
}