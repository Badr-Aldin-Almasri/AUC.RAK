class MazadsInHomeModel {
  int? statusCode;
  bool? success;
  List<Data2>? data2;
  String? message;

  MazadsInHomeModel({this.statusCode, this.success, this.data2, this.message});

  MazadsInHomeModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['status_code'];
    success = json['success'];
    if (json['data2'] != null) {
      data2 = <Data2>[];
      json['data2'].forEach((v) {
        data2!.add(new Data2.fromJson(v));
      });
    }
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status_code'] = this.statusCode;
    data['success'] = this.success;
    if (this.data2 != null) {
      data['data2'] = this.data2!.map((v) => v.toJson()).toList();
    }
    data['message'] = this.message;
    return data;
  }
}

class Data2 {
  String? mAZADID;
  String? mazadName;
  String? mazadSubName;
  String? mainPicture;
  String? mazadPrice;
  String? mazadMinIncrement;
  String? endTime;
  String? landArea;
  String? realEstateNumber;
  bool isFavourite = false;

  Data2(
      {this.mAZADID,
      this.mazadName,
      this.mazadSubName,
      this.mainPicture,
      this.mazadPrice,
      this.mazadMinIncrement,
      this.endTime,
      this.landArea,
      this.realEstateNumber});

  Data2.fromJson(Map<String, dynamic> json) {
    mAZADID = json['MAZADID'];
    mazadName = json['MazadName'];
    mazadSubName = json['MazadSubName'];
    mainPicture = json['MainPicture'];
    mazadPrice = json['MazadPrice'];
    mazadMinIncrement = json['MazadMinIncrement'];
    endTime = json['EndTime'];
    landArea = json['LandArea'];
    realEstateNumber = json['RealEstateNumber'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['MAZADID'] = this.mAZADID;
    data['MazadName'] = this.mazadName;
    data['MazadSubName'] = this.mazadSubName;
    data['MainPicture'] = this.mainPicture;
    data['MazadPrice'] = this.mazadPrice;
    data['MazadMinIncrement'] = this.mazadMinIncrement;
    data['EndTime'] = this.endTime;
    data['LandArea'] = this.landArea;
    data['RealEstateNumber'] = this.realEstateNumber;
    return data;
  }
}
