import 'dart:io';

class GuideRegistrationModel {
  // 1. ข้อมูลพื้นฐาน (ตามชื่อ Column ใน DB)
  int? guides_id;
  String? guides_name;
  String? guides_phonenumber;
  String? guides_email;
  String? guides_password;
  String? guides_language;
  String? guides_facebook;
  
  // 2. ส่วนของรูปภาพ (แยก File กับ String)
  // ใช้ชื่อ file_... เพื่อเอาไว้เก็บข้อมูลจาก ImagePicker ใน App
  File? file_guides_imageprofile; 
  File? file_guides_imagelicense;
  File? file_guides_image_business_license;

  // ใช้ชื่อตาม DB เป๊ะๆ เพื่อเก็บ Path หรือ URL (String)
  String? guides_imageprofile;
  String? guides_imagelicense;
  String? guides_image_business_license;
  
  // 3. ข้อมูลรายละเอียดอื่นๆ
  String? guides_province;
  int? guides_maxcus;
  int? guides_pricepercusperday;
  int guides_status = 0; // Default เป็น 0 ตาม DB

  // Constructor แบบว่างเพื่อให้ใช้ Cascade Operator (..) ได้
  GuideRegistrationModel();

  // ฟังก์ชันแปลงเป็น Map สำหรับส่งไป API/Database
  Map<String, dynamic> toJson() {
    return {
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
}