class IncreaseBidModel {
  int? statusCode;
  bool? success;
  String? message;

  IncreaseBidModel({this.statusCode, this.success, this.message});

  IncreaseBidModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['status_code'];
    success = json['success'];
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status_code'] = this.statusCode;
    data['success'] = this.success;
    data['message'] = this.message;
    return data;
  }
}
