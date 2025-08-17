class SignupModel {
  int? statusCode;
  bool? success;
  Data? data;
  String? message;

  SignupModel({this.statusCode, this.success, this.data, this.message});

  SignupModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['status_code'];
    success = json['success'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status_code'] = this.statusCode;
    data['success'] = this.success;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['message'] = this.message;
    return data;
  }
}

class Data {
  int? usersID;
  String? fName;
  String? lName;
  String? email;
  String? phoneKey;
  String? phone;
  String? password;
  String? firebaseToken;
  String? token;
  int? countryID;
  String? userPassportNumber;
  String? internationalBankAccountNumber;
  String? bankName;
  String? userPhoto;
  String? photoBankAccountNumber;
  String? photoPassport;
  String? loginType;
  String? loged;
  String? socialID;
  String? userStatus;
  String? createdUsersAt;
  String? lastUpdated;

  Data(
      {this.usersID,
      this.fName,
      this.lName,
      this.email,
      this.phoneKey,
      this.phone,
      this.password,
      this.firebaseToken,
      this.token,
      this.countryID,
      this.userPassportNumber,
      this.internationalBankAccountNumber,
      this.bankName,
      this.userPhoto,
      this.photoBankAccountNumber,
      this.photoPassport,
      this.loginType,
      this.loged,
      this.socialID,
      this.userStatus,
      this.createdUsersAt,
      this.lastUpdated});

  Data.fromJson(Map<String, dynamic> json) {
    usersID = json['UsersID'];
    fName = json['FName'];
    lName = json['LName'];
    email = json['Email'];
    phoneKey = json['PhoneKey'];
    phone = json['Phone'];
    password = json['Password'];
    firebaseToken = json['FirebaseToken'];
    token = json['Token'];
    countryID = json['CountryID'];
    userPassportNumber = json['UserPassportNumber'];
    internationalBankAccountNumber = json['InternationalBankAccountNumber'];
    bankName = json['BankName'];
    userPhoto = json['UserPhoto'];
    photoBankAccountNumber = json['PhotoBankAccountNumber'];
    photoPassport = json['PhotoPassport'];
    loginType = json['LoginType'];
    loged = json['Loged'];
    socialID = json['SocialID'];
    userStatus = json['UserStatus'];
    createdUsersAt = json['CreatedUsersAt'];
    lastUpdated = json['lastUpdated'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['UsersID'] = this.usersID;
    data['FName'] = this.fName;
    data['LName'] = this.lName;
    data['Email'] = this.email;
    data['PhoneKey'] = this.phoneKey;
    data['Phone'] = this.phone;
    data['Password'] = this.password;
    data['FirebaseToken'] = this.firebaseToken;
    data['Token'] = this.token;
    data['CountryID'] = this.countryID;
    data['UserPassportNumber'] = this.userPassportNumber;
    data['InternationalBankAccountNumber'] = this.internationalBankAccountNumber;
    data['BankName'] = this.bankName;
    data['UserPhoto'] = this.userPhoto;
    data['PhotoBankAccountNumber'] = this.photoBankAccountNumber;
    data['PhotoPassport'] = this.photoPassport;
    data['LoginType'] = this.loginType;
    data['Loged'] = this.loged;
    data['SocialID'] = this.socialID;
    data['UserStatus'] = this.userStatus;
    data['CreatedUsersAt'] = this.createdUsersAt;
    data['lastUpdated'] = this.lastUpdated;
    return data;
  }
}
