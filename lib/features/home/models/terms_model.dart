class TermsModel {
  int? statusCode;
  bool? success;
  List<Data2>? data2;
  String? message;

  TermsModel({this.statusCode, this.success, this.data2, this.message});

  TermsModel.fromJson(Map<String, dynamic> json) {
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
  String? auctionTermsID;
  String? auctionTermsArab;

  Data2({this.auctionTermsID, this.auctionTermsArab});

  Data2.fromJson(Map<String, dynamic> json) {
    auctionTermsID = json['AuctionTermsID'];
    auctionTermsArab = json['AuctionTermsArab'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['AuctionTermsID'] = this.auctionTermsID;
    data['AuctionTermsArab'] = this.auctionTermsArab;
    return data;
  }
}
