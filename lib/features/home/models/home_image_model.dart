class HomeImageModel {
  int? statusCode;
  bool? success;
  String? message;
  List<Data>? data;

  HomeImageModel({this.statusCode, this.success, this.message, this.data});

  HomeImageModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['status_code'];
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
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

class Data {
  String? photoOfMainID;
  String? imgeUrl;
  String? status;

  Data({this.photoOfMainID, this.imgeUrl, this.status});

  Data.fromJson(Map<String, dynamic> json) {
    photoOfMainID = json['PhotoOfMainID'];
    imgeUrl = json['imgeUrl'];
    status = json['Status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['PhotoOfMainID'] = this.photoOfMainID;
    data['imgeUrl'] = this.imgeUrl;
    data['Status'] = this.status;
    return data;
  }
}
