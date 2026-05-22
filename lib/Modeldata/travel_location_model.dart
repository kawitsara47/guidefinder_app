import 'dart:convert';

List<TravelLocation> travelLocationFromJson(String str) =>
    List<TravelLocation>.from(
      json.decode(str).map(
            (x) => TravelLocation.fromJson(x),
          ),
    );

class TravelLocation {
  final int id;
  final int locationtypeId;
  final int locationId;

  final String travelName;
  final String travelDetail;
  final String travelImage;

  final String locationTypeName;
  final String locationProvince;

  // ⭐ เปลี่ยนมาดึงค่าจาก attraction_rating
  final double reviewScore;

  // 💬 เปลี่ยนมาดึงค่าจาก attraction_comment
  final String reviewComment;

  final String? locationImage1;
  final String? locationImage2;
  final String? locationImage3;
  final String? locationImage4;
  final String? locationImage5;

  TravelLocation({
    required this.id,
    required this.locationtypeId,
    required this.locationId,
    required this.travelName,
    required this.travelDetail,
    required this.travelImage,
    required this.locationTypeName,
    required this.locationProvince,
    required this.reviewScore,
    required this.reviewComment,
    this.locationImage1,
    this.locationImage2,
    this.locationImage3,
    this.locationImage4,
    this.locationImage5,
  });

  factory TravelLocation.fromJson(
    Map<String, dynamic> json,
  ) =>
      TravelLocation(
        id: int.tryParse(json["id"].toString()) ?? 0,

        locationtypeId: int.tryParse(json["localtiontype_id"].toString()) ?? 0,

        locationId: int.tryParse(json["location_id"].toString()) ?? 0,

        travelName: json["travel_name"]?.toString() ??
            json["location_name"]?.toString() ??
            "ไม่มีชื่อ",

        travelDetail: json["travel_detail"]?.toString() ?? "",

        travelImage: json["travel_image"]?.toString() ?? "",

        locationTypeName: json["location_type_name"]?.toString() ?? "",

        locationProvince: json["location_province"]?.toString() ?? "ไม่ระบุ",

        // ⭐ ดึงข้อมูลจากฟิลด์ตารางรีวิวจริง: attraction_rating
        reviewScore: double.tryParse(
              json["attraction_rating"]?.toString() ?? 
              json["review_score"]?.toString() ?? "0",
            ) ?? 0.0,

        // 💬 ดึงข้อมูลจากฟิลด์ตารางรีวิวจริง: attraction_comment
        reviewComment: json["attraction_comment"]?.toString() ?? 
            json["latest_comment"]?.toString() ?? "",

        locationImage1: json["location_image_1"]?.toString(),
        locationImage2: json["location_image_2"]?.toString(),
        locationImage3: json["location_image_3"]?.toString(),
        locationImage4: json["location_image_4"]?.toString(),
        locationImage5: json["location_image_5"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "localtiontype_id": locationtypeId,
        "location_id": locationId,
        "travel_name": travelName,
        "travel_detail": travelDetail,
        "travel_image": travelImage,
        "location_type_name": locationTypeName,
        "location_province": locationProvince,
        
        // ⭐ ส่งออกด้วย Key ที่ถูกต้อง
        "attraction_rating": reviewScore,
        "attraction_comment": reviewComment,

        "location_image_1": locationImage1,
        "location_image_2": locationImage2,
        "location_image_3": locationImage3,
        "location_image_4": locationImage4,
        "location_image_5": locationImage5,
      };
}