class MazadDetailsModel {
  int? statusCode;
  bool? success;
  List<Data2>? data2;
  String? message;

  MazadDetailsModel({this.statusCode, this.success, this.data2, this.message});

  MazadDetailsModel.fromJson(Map<String, dynamic> json) {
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
  List<DetailsImages>? images;
  String? mAZADID;
  String? mazadName;
  String? mazadSubName;
  String? mainPicture;
  String? mazadPrice;
  String? mazadMinIncrement;
  String? endTime;
  String? description;
  String? realEstateNumber;
  String? landArea;
  String? inSlider;
  String? typeOfOwnership;
  String? landUse;
  String? location;
  String? mazadLat;
  String? mazadLongt;
  String? theCityName;
  String? theDocument;
  String? theDocumentName;
  String? mAZADStatus;
  String? lastUpdatedMAZAD;
  String? createdAtMAZAD;

  Data2(
      {this.images,
      this.mAZADID,
      this.mazadName,
      this.mazadSubName,
      this.mainPicture,
      this.mazadPrice,
      this.mazadMinIncrement,
      this.endTime,
      this.description,
      this.realEstateNumber,
      this.landArea,
      this.inSlider,
      this.typeOfOwnership,
      this.landUse,
      this.location,
      this.mazadLat,
      this.mazadLongt,
      this.theCityName,
      this.theDocument,
      this.theDocumentName,
      this.mAZADStatus,
      this.lastUpdatedMAZAD,
      this.createdAtMAZAD});

  Data2.fromJson(Map<String, dynamic> json) {
    if (json['0'] != null) {
      images = <DetailsImages>[];
      json['0'].forEach((v) {
        images!.add(new DetailsImages.fromJson(v));
      });
    }
    mAZADID = json['MAZADID'];
    mazadName = json['MazadName'];
    mazadSubName = json['MazadSubName'];
    mainPicture = json['MainPicture'];
    mazadPrice = json['MazadPrice'];
    mazadMinIncrement = json['MazadMinIncrement'];
    endTime = json['EndTime'];
    description = json['Description'];
    realEstateNumber = json['RealEstateNumber'];
    landArea = json['LandArea'];
    inSlider = json['InSlider'];
    typeOfOwnership = json['TypeOfOwnership'];
    landUse = json['LandUse'];
    location = json['Location'];
    mazadLat = json['MazadLat'];
    mazadLongt = json['MazadLongt'];
    theCityName = json['TheCityName'];
    theDocument = json['TheDocument'];
    mAZADStatus = json['MAZADStatus'];
    lastUpdatedMAZAD = json['lastUpdatedMAZAD'];
    createdAtMAZAD = json['CreatedAtMAZAD'];
    theDocumentName = json['TheDocumentName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.images != null) {
      data['0'] = this.images!.map((v) => v.toJson()).toList();
    }
    data['MAZADID'] = this.mAZADID;
    data['MazadName'] = this.mazadName;
    data['MazadSubName'] = this.mazadSubName;
    data['MainPicture'] = this.mainPicture;
    data['MazadPrice'] = this.mazadPrice;
    data['MazadMinIncrement'] = this.mazadMinIncrement;
    data['EndTime'] = this.endTime;
    data['Description'] = this.description;
    data['RealEstateNumber'] = this.realEstateNumber;
    data['LandArea'] = this.landArea;
    data['InSlider'] = this.inSlider;
    data['TypeOfOwnership'] = this.typeOfOwnership;
    data['LandUse'] = this.landUse;
    data['Location'] = this.location;
    data['MazadLat'] = this.mazadLat;
    data['MazadLongt'] = this.mazadLongt;
    data['TheCityName'] = this.theCityName;
    data['TheDocument'] = this.theDocument;
    data['MAZADStatus'] = this.mAZADStatus;
    data['lastUpdatedMAZAD'] = this.lastUpdatedMAZAD;
    data['CreatedAtMAZAD'] = this.createdAtMAZAD;
    data['TheDocumentName'] = this.theDocumentName;
    return data;
  }
}

class DetailsImages {
  String? photoOfMazadID;
  String? mAZADID;
  String? mazadPhoto;

  DetailsImages({this.photoOfMazadID, this.mAZADID, this.mazadPhoto});

  DetailsImages.fromJson(Map<String, dynamic> json) {
    photoOfMazadID = json['PhotoOfMazadID'];
    mAZADID = json['MAZADID'];
    mazadPhoto = json['MazadPhoto'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['PhotoOfMazadID'] = this.photoOfMazadID;
    data['MAZADID'] = this.mAZADID;
    data['MazadPhoto'] = this.mazadPhoto;
    return data;
  }
}
