import 'dart:io';

class GuideRegistrationModel {

  // BASIC INFO

  int? guides_id;
  String? guides_name;
  String? guides_phonenumber;
  String? guides_email;
  String? guides_password;
  String? guides_language;
  String? guides_facebook;

  // IMAGE FILES (FOR PICKER)

  File? file_guides_imageprofile;
  File? file_guides_imagelicense;
  File? file_guides_image_business_license;

  // IMAGE URL / PATH

  String? guides_imageprofile;
  String? guides_imagelicense;
  String? guides_image_business_license;

  // OTHER DETAILS

  String? guides_province;
  int? guides_maxcus;
  int? guides_pricepercusperday;
  int guides_status = 0;

  // EMPTY CONSTRUCTOR

  GuideRegistrationModel();

  // FROM JSON

  GuideRegistrationModel.fromJson(Map<String, dynamic> json) {

    guides_id = json['guides_id'];

    guides_name = json['guides_name'];
    guides_phonenumber = json['guides_phonenumber'];
    guides_email = json['guides_email'];
    guides_password = json['guides_password'];

    guides_language = json['guides_language'];
    guides_facebook = json['guides_facebook'];

    guides_imageprofile = json['guides_imageprofile'];
    guides_imagelicense = json['guides_imagelicense'];

    guides_image_business_license =
        json['guides_image_business_license'];

    guides_province = json['guides_province'];

    guides_maxcus =
        int.tryParse(json['guides_maxcus'].toString()) ?? 0;

    guides_pricepercusperday =
        int.tryParse(
          json['guides_pricepercusperday'].toString(),
        ) ??
        0;

    guides_status =
        int.tryParse(json['guides_status'].toString()) ?? 0;
  }

  // TO JSON

  Map<String, dynamic> toJson() {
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

      'guides_image_business_license':
          guides_image_business_license,

      'guides_province': guides_province,

      'guides_maxcus': guides_maxcus,

      'guides_pricepercusperday':
          guides_pricepercusperday,

      'guides_status': guides_status,
    };
  }


  // COPY WITH

  GuideRegistrationModel copyWith({

    int? guides_id,

    String? guides_name,
    String? guides_phonenumber,
    String? guides_email,
    String? guides_password,
    String? guides_language,
    String? guides_facebook,

    File? file_guides_imageprofile,
    File? file_guides_imagelicense,
    File? file_guides_image_business_license,

    String? guides_imageprofile,
    String? guides_imagelicense,
    String? guides_image_business_license,

    String? guides_province,

    int? guides_maxcus,
    int? guides_pricepercusperday,
    int? guides_status,

  }) {

    GuideRegistrationModel model =
        GuideRegistrationModel();

    model.guides_id =
        guides_id ?? this.guides_id;

    model.guides_name =
        guides_name ?? this.guides_name;

    model.guides_phonenumber =
        guides_phonenumber ??
        this.guides_phonenumber;

    model.guides_email =
        guides_email ?? this.guides_email;

    model.guides_password =
        guides_password ?? this.guides_password;

    model.guides_language =
        guides_language ?? this.guides_language;

    model.guides_facebook =
        guides_facebook ?? this.guides_facebook;

    model.file_guides_imageprofile =
        file_guides_imageprofile ??
        this.file_guides_imageprofile;

    model.file_guides_imagelicense =
        file_guides_imagelicense ??
        this.file_guides_imagelicense;

    model.file_guides_image_business_license =
        file_guides_image_business_license ??
        this.file_guides_image_business_license;

    model.guides_imageprofile =
        guides_imageprofile ??
        this.guides_imageprofile;

    model.guides_imagelicense =
        guides_imagelicense ??
        this.guides_imagelicense;

    model.guides_image_business_license =
        guides_image_business_license ??
        this.guides_image_business_license;

    model.guides_province =
        guides_province ??
        this.guides_province;

    model.guides_maxcus =
        guides_maxcus ??
        this.guides_maxcus;

    model.guides_pricepercusperday =
        guides_pricepercusperday ??
        this.guides_pricepercusperday;

    model.guides_status =
        guides_status ??
        this.guides_status;

    return model;
  }
}