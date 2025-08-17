class CountriesModel {
  int? statusCode;
  bool? success;
  List<CountryData>? data;
  String? message;

  CountriesModel({this.statusCode, this.success, this.data, this.message});

  CountriesModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['status_code'];
    success = json['success'];
    if (json['data'] != null) {
      data = <CountryData>[];
      json['data'].forEach((v) {
        data!.add(new CountryData.fromJson(v));
      });
    }
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status_code'] = this.statusCode;
    data['success'] = this.success;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['message'] = this.message;
    return data;
  }
}

class CountryData {
  int? countryID;
  String? countryName;

  CountryData({this.countryID, this.countryName});

  CountryData.fromJson(Map<String, dynamic> json) {
    countryID = json['CountryID'];
    countryName = json['CountryName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['CountryID'] = this.countryID;
    data['CountryName'] = this.countryName;
    return data;
  }
}
