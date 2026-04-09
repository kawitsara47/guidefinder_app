import 'dart:convert';

class GuideModel {
  final int? guides_id;
  final String guides_name;
  final String guides_phonenumber;
  final String guides_email;
  final String guides_password;
  final String? guides_language;
  final String? guides_facebook;
  final String? guides_imageprofile;
  final String guides_imagelicense;
  final String guides_image_business_license;
  final String guides_province;
  final int guides_maxcus;
  final double guides_pricepercusperday;
  final int guides_status;

  GuideModel({
    this.guides_id,
    required this.guides_name,
    required this.guides_phonenumber,
    required this.guides_email,
    required this.guides_password,
    this.guides_language,
    this.guides_facebook,
    this.guides_imageprofile,
    required this.guides_imagelicense,
    required this.guides_image_business_license,
    required this.guides_province,
    required this.guides_maxcus,
    required this.guides_pricepercusperday,
    required this.guides_status,
  });

  // 1. แปลงจาก Map (JSON จาก API/DB) มาเป็น Object ใน Flutter
  factory GuideModel.fromMap(Map<String, dynamic> map) {
    return GuideModel(
      guides_id: map['guides_id'],
      guides_name: map['guides_name'] ?? '',
      guides_phonenumber: map['guides_phonenumber'] ?? '',
      guides_email: map['guides_email'] ?? '',
      guides_password: map['guides_password'] ?? '',
      guides_language: map['guides_language'],
      guides_facebook: map['guides_facebook'],
      guides_imageprofile: map['guides_imageprofile'],
      guides_imagelicense: map['guides_imagelicense'] ?? '',
      guides_image_business_license: map['guides_image_business_license'] ?? '',
      guides_province: map['guides_province'] ?? '',
      guides_maxcus: map['guides_maxcus']?.toInt() ?? 0,
      guides_pricepercusperday: map['guides_pricepercusperday']?.toDouble() ?? 0.0,
      guides_status: map['guides_status']?.toInt() ?? 0,
    );
  }

  // 2. แปลงจาก Object ใน Flutter ไปเป็น Map (เพื่อส่งไปเก็บใน DB/API)
  Map<String, dynamic> toMap() {
    return {
      'guides_id': guides_id,
      'guides_name': guides_name,
      'guides_phonenumber': guides_phonenumber,
      'guides_email': guides_email,
      'guides_password': guides_password,
      'guides_language': guides_language,
      'guides_facebook': guides_facebook,
      'guides_imageprofile': guides_imageprofile,
      'guides_imagelicense': guides_imagelicense,
      'guides_image_business_license': guides_image_business_license,
      'guides_province': guides_province,
      'guides_maxcus': guides_maxcus,
      'guides_pricepercusperday': guides_pricepercusperday,
      'guides_status': guides_status,
    };
  }

  // แปลงเป็น JSON String
  String toJson() => json.encode(toMap());

  // แปลงจาก JSON String กลับมาเป็น Object
  factory GuideModel.fromJson(String source) => GuideModel.fromMap(json.decode(source));

  copyWith({required String guides_imagelicense, required String guides_image_business_license}) {}
}