// To parse this JSON data, do
//
//     final AboutAndTermsModel = AboutAndTermsModelFromJson(jsonString);

import 'dart:convert';

AboutAndTermsModel AboutAndTermsModelFromJson(String str) => AboutAndTermsModel.fromJson(json.decode(str));

String AboutAndTermsModelToJson(AboutAndTermsModel data) => json.encode(data.toJson());

class AboutAndTermsModel {
  int statusCode;
  bool success;
  Data data;
  String message;

  AboutAndTermsModel({
    required this.statusCode,
    required this.success,
    required this.data,
    required this.message,
  });

  factory AboutAndTermsModel.fromJson(Map<String, dynamic> json) => AboutAndTermsModel(
    statusCode: json["status_code"],
    success: json["success"],
    data: Data.fromJson(json["data"]),
    message: json["message"],
  );

  Map<String, dynamic> toJson() => {
    "status_code": statusCode,
    "success": success,
    "data": data.toJson(),
    "message": message,
  };
}

class Data {
  int aboutAndTermsId;
  String aboutName;
  String termsName;

  Data({
    required this.aboutAndTermsId,
    required this.aboutName,
    required this.termsName,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    aboutAndTermsId: json["AboutAndTermsID"],
    aboutName: json["AboutName"],
    termsName: json["TermsName"],
  );

  Map<String, dynamic> toJson() => {
    "AboutAndTermsID": aboutAndTermsId,
    "AboutName": aboutName,
    "TermsName": termsName,
  };
}
