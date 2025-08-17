/// status_code : 200
/// success : true
/// data : [{"AuctionVideosID":2,"AuctionID":"24","VideoURL":"https://codevance.org/AUCRAC/RealDash/dash/light-rtl/Videos/-118562.mp4"},{"AuctionVideosID":3,"AuctionID":"24","VideoURL":"https://codevance.org/AUCRAC/RealDash/dash/light-rtl/Videos/-118562.mp4"}]
/// message : "تم جلب الفيديوهات بنجاح"

class GetAuctionVideosModel {
  GetAuctionVideosModel({
      num? statusCode, 
      bool? success, 
      List<AuctionVideosInfoModel>? data,
      String? message,}){
    _statusCode = statusCode;
    _success = success;
    _data = data;
    _message = message;
}

  GetAuctionVideosModel.fromJson(dynamic json) {
    _statusCode = json['status_code'];
    _success = json['success'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(AuctionVideosInfoModel.fromJson(v));
      });
    }
    _message = json['message'];
  }
  num? _statusCode;
  bool? _success;
  List<AuctionVideosInfoModel>? _data;
  String? _message;

  num? get statusCode => _statusCode;
  bool? get success => _success;
  List<AuctionVideosInfoModel>? get data => _data;
  String? get message => _message;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status_code'] = _statusCode;
    map['success'] = _success;
    if (_data != null) {
      map['data'] = _data?.map((v) => v.toJson()).toList();
    }
    map['message'] = _message;
    return map;
  }

}

/// AuctionVideosID : 2
/// AuctionID : "24"
/// VideoURL : "https://codevance.org/AUCRAC/RealDash/dash/light-rtl/Videos/-118562.mp4"

class AuctionVideosInfoModel {
  AuctionVideosInfoModel({
      num? auctionVideosID, 
      String? auctionID, 
      String? videoURL,}){
    _auctionVideosID = auctionVideosID;
    _auctionID = auctionID;
    _videoURL = videoURL;
}

  AuctionVideosInfoModel.fromJson(dynamic json) {
    _auctionVideosID = json['AuctionVideosID'];
    _auctionID = json['AuctionID'];
    _videoURL = json['VideoURL'];
  }
  num? _auctionVideosID;
  String? _auctionID;
  String? _videoURL;

  num? get auctionVideosID => _auctionVideosID;
  String? get auctionID => _auctionID;
  String? get videoURL => _videoURL;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['AuctionVideosID'] = _auctionVideosID;
    map['AuctionID'] = _auctionID;
    map['VideoURL'] = _videoURL;
    return map;
  }

}