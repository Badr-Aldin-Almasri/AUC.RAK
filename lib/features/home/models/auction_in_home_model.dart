class AuctionInHomeModel {
  int? statusCode;
  bool? success;
  String? message;
  List<AuctionData>? data;

  AuctionInHomeModel({this.statusCode, this.success, this.message, this.data});

  AuctionInHomeModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['status_code'];
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <AuctionData>[];
      json['data'].forEach((v) {
        data!.add(new AuctionData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status_code'] = this.statusCode;
    data['success'] = this.success;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class AuctionData {
  int? auctionID;
  int? mainCategoryID;
  String? auctionMainPicture;
  DateTime? auctionStartDate;
  DateTime? auctionEndDate;
  String? auctionPrice;
  String? auctionMinIncrement;
  int? countOfBidders;
  String? maxAuctionPriceFromBidders;
  String? auctionFav;
  String? auctioLat;
  String? auctioLongt;
  String? auctioDocumentName;
  String? auctioDocumentValue;
  String? auctionName;
  String? auctionNameAr;
  String? auctionNameEn;
  String? auctionSubNameAr;
  String? auctionSubNameEn;
  String? auctionSubName;
  String? auctionDescription;
  String? auctionDescriptionAr;
  String? auctionDescriptionEn;
  String? canBid;
  List<Images>? images;
  List<Spec>? spec;
  List<Bids>? bids;
  int currentIndex = 0;
  AuctionData(
      {this.auctionID,
      this.mainCategoryID,
      this.auctionMainPicture,
      this.auctionStartDate,
      this.auctionEndDate,
      this.auctionPrice,
      this.auctionMinIncrement,
      this.countOfBidders,
      this.maxAuctionPriceFromBidders,
      this.auctionFav,
      this.auctioLat,
      this.auctioLongt,
      this.canBid,
      this.auctioDocumentName,
      this.auctioDocumentValue,
      this.auctionName,
      this.auctionNameAr,
      this.auctionNameEn,
      this.auctionSubNameAr,
      this.auctionSubNameEn,
      this.auctionSubName,
      this.auctionDescription,
      this.auctionDescriptionAr,
      this.auctionDescriptionEn,
      this.images,
      this.bids,
      this.spec});

  AuctionData.fromJson(Map<String, dynamic> json) {
    auctionID = json['AuctionID'];
    mainCategoryID = json['MainCategoryID'];
    auctionMainPicture = json['AuctionMainPicture'];
    auctionStartDate = DateTime.parse(json['AuctionStartDateTime']);
    auctionEndDate = DateTime.parse( json['AuctionEndDateTime']);
    auctionPrice = json['AuctionPrice'];
    auctionMinIncrement = json['AuctionMinIncrement'];
    countOfBidders = json['CountOfBidders'];
    maxAuctionPriceFromBidders = json['MaxAuctionPriceFromBidders'];
    auctionFav = json['AuctionFav'];
    auctioLat = json['AuctioLat'];
    auctioLongt = json['AuctioLongt'];
    auctioDocumentName = json['AuctioDocumentName'];
    auctioDocumentValue = json['AuctioDocumentValue'];
    auctionName = json['AuctionName'];
    auctionNameAr = json['AuctionNameAr'];
    auctionNameEn = json['AuctionNameEn'];
    auctionSubNameAr = json['AuctionSubNameAr'];
    auctionSubNameEn = json['AuctionSubNameEn'];
    auctionSubName = json['AuctionSubName'];
    auctionDescription = json['AuctionDescription'];
    auctionDescriptionAr = json['AuctionDescriptionAr'];
    auctionDescriptionEn = json['AuctionDescriptionEn'];
    canBid = json['CanBid'];
    if (json['images'] != null) {
      images = <Images>[];
      json['images'].forEach((v) {
        images!.add(new Images.fromJson(v));
      });
    }
    if (json['Spec'] != null) {
      spec = <Spec>[];
      json['Spec'].forEach((v) {
        spec!.add(new Spec.fromJson(v));
      });
    }
    if (json['bids'] != null) {
      bids = <Bids>[];
      json['bids'].forEach((v) {
        bids!.add(new Bids.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['AuctionID'] = this.auctionID;
    data['MainCategoryID'] = this.mainCategoryID;
    data['AuctionMainPicture'] = this.auctionMainPicture;
    data['AuctionStartDate'] = this.auctionStartDate;
    data['AuctionEndDate'] = this.auctionEndDate;
    data['AuctionPrice'] = this.auctionPrice;
    data['AuctionMinIncrement'] = this.auctionMinIncrement;
    data['CountOfBidders'] = this.countOfBidders;
    data['MaxAuctionPriceFromBidders'] = this.maxAuctionPriceFromBidders;
    data['AuctionFav'] = this.auctionFav;
    data['AuctioLat'] = this.auctioLat;
    data['AuctioLongt'] = this.auctioLongt;
    data['AuctioDocumentName'] = this.auctioDocumentName;
    data['AuctioDocumentValue'] = this.auctioDocumentValue;
    data['AuctionName'] = this.auctionName;
    data['AuctionNameAr'] = this.auctionNameAr;
    data['AuctionNameEn'] = this.auctionNameEn;
    data['AuctionSubNameAr'] = this.auctionSubNameAr;
    data['AuctionSubNameEn'] = this.auctionSubNameEn;
    data['AuctionSubName'] = this.auctionSubName;
    data['AuctionDescription'] = this.auctionDescription;
    data['AuctionDescriptionAr'] = this.auctionDescriptionAr;
    data['AuctionDescriptionEn'] = this.auctionDescriptionEn;
    data['CanBid'] = this.canBid;
    if (this.images != null) {
      data['images'] = this.images!.map((v) => v.toJson()).toList();
    }
    if (this.spec != null) {
      data['Spec'] = this.spec!.map((v) => v.toJson()).toList();
    }
    if (this.bids != null) {
      data['bids'] = this.bids!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Images {
  String? imageURL;

  Images({this.imageURL});

  Images.fromJson(Map<String, dynamic> json) {
    imageURL = json['ImageURL'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ImageURL'] = this.imageURL;
    return data;
  }
}

class Spec {
  int? specificationWithAuctionsID;
  String? specificationWithAuctions;
  String? specificationName;
  String? specificationIcon;

  Spec({this.specificationWithAuctionsID, this.specificationWithAuctions, this.specificationName});

  Spec.fromJson(Map<String, dynamic> json) {
    specificationWithAuctionsID = json['SpecificationWithAuctionsID'];
    specificationWithAuctions = json['SpecificationWithAuctions'];
    specificationName = json['SpecificationName'];
    specificationIcon = json['SpecificationIcon'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['SpecificationWithAuctionsID'] = this.specificationWithAuctionsID;
    data['SpecificationWithAuctions'] = this.specificationWithAuctions;
    data['SpecificationName'] = this.specificationName;
    data['SpecificationIcon'] = this.specificationIcon;
    return data;
  }
}

class Bids {
  int? usersID;
  String? thePriceOfBidder;
  String? lastUpdated;

  Bids({this.usersID, this.thePriceOfBidder, this.lastUpdated});

  Bids.fromJson(Map<String, dynamic> json) {
    usersID = json['UsersID'];
    thePriceOfBidder = json['thePriceOfBidder'];
    lastUpdated = json['lastUpdated'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['UsersID'] = this.usersID;
    data['thePriceOfBidder'] = this.thePriceOfBidder;
    data['lastUpdated'] = this.lastUpdated;
    return data;
  }
}
