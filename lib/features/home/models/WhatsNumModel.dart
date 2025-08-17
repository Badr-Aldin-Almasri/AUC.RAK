/// status_code : 200
/// success : true
/// data : {"WhatsNumberID":1,"NUMBERSS":"+971588338662"}
/// message : "Successfully retrieved cities"

class WhatsNumModel {
  WhatsNumModel({
      num? statusCode, 
      bool? success, 
      WhatsNumInfoModel? data,
      String? message,}){
    _statusCode = statusCode;
    _success = success;
    _data = data;
    _message = message;
}

  WhatsNumModel.fromJson(dynamic json) {
    _statusCode = json['status_code'];
    _success = json['success'];
    _data = json['data'] != null ? WhatsNumInfoModel.fromJson(json['data']) : null;
    _message = json['message'];
  }
  num? _statusCode;
  bool? _success;
  WhatsNumInfoModel? _data;
  String? _message;

  num? get statusCode => _statusCode;
  bool? get success => _success;
  WhatsNumInfoModel? get data => _data;
  String? get message => _message;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status_code'] = _statusCode;
    map['success'] = _success;
    if (_data != null) {
      map['data'] = _data?.toJson();
    }
    map['message'] = _message;
    return map;
  }

}

/// WhatsNumberID : 1
/// NUMBERSS : "+971588338662"

class WhatsNumInfoModel {
  WhatsNumInfoModel({
      num? whatsNumberID, 
      String? numberss,}){
    _whatsNumberID = whatsNumberID;
    _numberss = numberss;
}

  WhatsNumInfoModel.fromJson(dynamic json) {
    _whatsNumberID = json['WhatsNumberID'];
    _numberss = json['NUMBERSS'];
  }
  num? _whatsNumberID;
  String? _numberss;

  num? get whatsNumberID => _whatsNumberID;
  String? get numberss => _numberss;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['WhatsNumberID'] = _whatsNumberID;
    map['NUMBERSS'] = _numberss;
    return map;
  }

}