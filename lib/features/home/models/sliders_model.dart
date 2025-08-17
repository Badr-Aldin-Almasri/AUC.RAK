class SlidersInHomeModel {
  int? statusCode;
  bool? success;
  List<SlidersData>? data2;
  String? message;

  SlidersInHomeModel({this.statusCode, this.success, this.data2, this.message});

  SlidersInHomeModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['status_code'];
    success = json['success'];
    if (json['data2'] != null) {
      data2 = <SlidersData>[];
      json['data2'].forEach((v) {
        data2!.add(new SlidersData.fromJson(v));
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

class SlidersData {
  List<Mazad>? mazad;
  String? sliderID;
  String? mAZADID;
  String? sliderImage;
  String? sliderStatus;

  SlidersData({this.mazad, this.sliderID, this.mAZADID, this.sliderImage, this.sliderStatus});

  SlidersData.fromJson(Map<String, dynamic> json) {
    if (json['0'] != null) {
      mazad = <Mazad>[];
      json['0'].forEach((v) {
        mazad!.add(new Mazad.fromJson(v));
      });
    }
    sliderID = json['SliderID'];
    mAZADID = json['MAZADID'];
    sliderImage = json['SliderImage'];
    sliderStatus = json['SliderStatus'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.mazad != null) {
      data['0'] = this.mazad!.map((v) => v.toJson()).toList();
    }
    data['SliderID'] = this.sliderID;
    data['MAZADID'] = this.mAZADID;
    data['SliderImage'] = this.sliderImage;
    data['SliderStatus'] = this.sliderStatus;
    return data;
  }
}

class Mazad {
  String? mazadName;
  String? mazadPrice;
  String? endTime;
  String? mazadSubName;
  String? location;
  String? landArea;

  Mazad({this.mazadName, this.mazadPrice, this.endTime, this.mazadSubName, this.location, this.landArea});

  Mazad.fromJson(Map<String, dynamic> json) {
    mazadName = json['MazadName'];
    mazadPrice = json['MazadPrice'];
    endTime = json['EndTime'];
    mazadSubName = json['MazadSubName'];
    location = json['Location'];
    landArea = json['LandArea'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['MazadName'] = this.mazadName;
    data['MazadPrice'] = this.mazadPrice;
    data['EndTime'] = this.endTime;
    data['MazadSubName'] = this.mazadSubName;
    data['Location'] = this.location;
    data['LandArea'] = this.landArea;
    return data;
  }
}
