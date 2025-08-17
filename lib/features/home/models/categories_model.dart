class CategoriesModel {
  int? statusCode;
  bool? success;
  String? message;
  List<Data>? data;

  CategoriesModel({this.statusCode, this.success, this.message, this.data});

  CategoriesModel.fromJson(Map<String, dynamic> json) {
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
  String? mainCategoryID;
  String? mainCategoryImage;
  String? mainCatStatus;
  String? createdAt;
  String? lastUpdated;
  String? categoryName;

  Data({this.mainCategoryID, this.mainCategoryImage, this.mainCatStatus, this.createdAt, this.lastUpdated, this.categoryName});

  Data.fromJson(Map<String, dynamic> json) {
    mainCategoryID = json['MainCategoryID'];
    mainCategoryImage = json['MainCategoryImage'];
    mainCatStatus = json['mainCatStatus'];
    createdAt = json['CreatedAt'];
    lastUpdated = json['lastUpdated'];
    categoryName = json['CategoryName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['MainCategoryID'] = this.mainCategoryID;
    data['MainCategoryImage'] = mainCategoryImage;
    data['mainCatStatus'] = this.mainCatStatus;
    data['CreatedAt'] = this.createdAt;
    data['lastUpdated'] = this.lastUpdated;
    data['CategoryName'] = this.categoryName;
    return data;
  }
}
