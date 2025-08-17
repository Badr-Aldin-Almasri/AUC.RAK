class BidderModel {
  String? userID;
  String? userName;
  String? userEmail;
  String? bidAmount;
  String? createdAt;

  BidderModel({
    this.userID,
    this.userName,
    this.userEmail,
    this.bidAmount,
    this.createdAt,
  });

  BidderModel.fromJson(Map<dynamic, dynamic> json) {
    try {
      userID = json['userID'];
      userName = json['userName'];
      userEmail = json['userEmail'];
      bidAmount = json['bidAmount'];
      createdAt = json['createdAt'];
    } catch (e) {
      print("eeeeeeee $e");
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'userID': userID,
      'userName': userName,
      'userEmail': userEmail,
      'bidAmount': bidAmount,
      'createdAt': createdAt,
    };
  }
}
