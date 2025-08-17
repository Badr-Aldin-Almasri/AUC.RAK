import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../../const/app_contants.dart';
import '../../../helper/app_endpoints.dart';
import '../../../helper/dio_helper.dart';
import '../../../models/user_model.dart';
import '../../../services/shared_preference.dart';
import '../../home/models/increase_bid_model.dart';
import '../models/countries_model.dart';
import '../models/signup_model.dart';

class AuthRepository {
  Future<String?> getDeviceToken() async {
    FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
    final String? token = await firebaseMessaging.getToken();
    return token;
  }

  Future<Either<String, bool>> checkPhoneIsExisted(String phoneKey, String phone) async {
    try {
      print("objectobject checkPhoneIsExisted${{"PhoneKey": phoneKey, "Phone": phone}}");
      final response = await DioHelper.postData(endPoint: AppEndpoints.checkPhone, data: {"PhoneKey": phoneKey, "Phone": phone});
      var result = json.decode(response.data);

      if (result['success'] == true && result['status_code'] == 200) {
        bool found = result["data"] == "NOTFOUND" ? false : true;
        log("checkPhoneIsExisted  $found");
        return Right(found);
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return const Left("oops error");
    }
  }

  Future<Either<String, bool>> checkOtp(String phoneKey, String phone, String otp) async {
    try {
      print("objectobject checkOtp ${{"PhoneKey": phoneKey, "Phone": phone, "OTP": otp}}");
      final response = await DioHelper.postData(
        endPoint: AppEndpoints.checkOtp,
        data: {"PhoneKey": phoneKey, "Phone": phone, "OTP": otp},
      );
      var result = json.decode(response.data);

      if (result['success'] == true && result['status_code'] == 200) {
        return const Right(true);
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return const Left("oops error");
    }
  }

  Future<Either<String, bool>> checkPhoneAndPassword(String phoneKey, String phone, String password) async {
    try {
      print("objectobject checkPhoneAndPassword ${{"PhoneKey": phoneKey, "Phone": phone, "Password": password}}");
      final response = await DioHelper.postData(
        endPoint: AppEndpoints.checkPhoneAndPassword,
        data: {"PhoneKey": phoneKey, "Phone": phone, "Password": password},
      );
      var result = json.decode(response.data);

      if (result['success'] == true && result['status_code'] == 200) {
        return const Right(true);
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return const Left("oops error");
    }
  }

  Future<Either<String, CountriesModel>> getCountries() async {
    try {
      final response = await DioHelper.getData(endPoint: AppEndpoints.getCountries);
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(CountriesModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, UserModel>> login(String phone, String otp, String phoneKey) async {
    try {
      String? deviceToken = await getDeviceToken();
      print(deviceToken);
      print("objectobject ${{"Phone": phone, "OTP": otp, "PhoneKey": phoneKey, "FirebaseToken": deviceToken ?? ""}}");
      final response = await DioHelper.postData(
        endPoint: AppEndpoints.login,
        data: {"Phone": phone, "Password": otp, "PhoneKey": phoneKey, "FirebaseToken": deviceToken ?? ""},
      );
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        var userModel = UserModel.fromJson(result["data"]);
        print("objectobject ${SharedPreferenceHelper.getData(key: AppConstants.userToken)}");
        return Right(userModel);
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return const Left("oops error");
    }
  }

  Future<Either<String, SignupModel>> register(
    UserModel userModel,
    File? profilePhoto,
    File? bankAccountPhoto,
    File? passportPhoto,
  ) async {
    try {
      String? deviceToken = await getDeviceToken();
      userModel.firebaseToken = deviceToken;
      print(
        "objectobject ${{"FName": userModel.fName, "LName": userModel.lName, "Phone": userModel.phone, "Password": userModel.password, "Email": userModel.email, "FirebaseToken": deviceToken, "Token": deviceToken, if (profilePhoto != null) "UserPhoto": MultipartFile.fromFileSync(profilePhoto.path, filename: profilePhoto.path.split("/").last), if (bankAccountPhoto != null) "PhotoBankAccountNumber": MultipartFile.fromFileSync(bankAccountPhoto.path, filename: bankAccountPhoto.path.split("/").last), if (passportPhoto != null) "PhotoPassport": MultipartFile.fromFileSync(passportPhoto.path, filename: passportPhoto.path.split("/").last), "PhoneKey": userModel.phoneKey, "CountryID": userModel.countryID, "UserPassportNumber": userModel.userPassportNumber, "InternationalBankAccountNumber": userModel.internationalBankAccountNumber, "BankName": userModel.bankName}}",
      );
      final response = await DioHelper.postData(
        endPoint: AppEndpoints.register,
        data: {
          "FName": userModel.fName,
          "LName": userModel.lName,
          "Phone": userModel.phone,
          "Password": userModel.password,
          "Email": userModel.email,
          "FirebaseToken": deviceToken,
          "Token": deviceToken,
          if (profilePhoto != null)
            "UserPhoto": MultipartFile.fromFileSync(profilePhoto.path, filename: profilePhoto.path.split("/").last),
          if (bankAccountPhoto != null)
            "PhotoBankAccountNumber": MultipartFile.fromFileSync(
              bankAccountPhoto.path,
              filename: bankAccountPhoto.path.split("/").last,
            ),
          if (passportPhoto != null)
            "PhotoPassport": MultipartFile.fromFileSync(passportPhoto.path, filename: passportPhoto.path.split("/").last),
          "PhoneKey": userModel.phoneKey,
          "CountryID": userModel.countryID,
          "UserPassportNumber": userModel.userPassportNumber,
          "InternationalBankAccountNumber": userModel.internationalBankAccountNumber,
          "BankName": userModel.bankName,
        },
      );
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        var userModel = SignupModel.fromJson(result);
        return Right(userModel);
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return const Left("oops error");
    }
  }

  Future<Either<String, bool>> resetPassword(String phoneKey, String phone, String password) async {
    try {
      final response = await DioHelper.postData(
        endPoint: AppEndpoints.resetPassword,
        data: {
          "UserID": (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString(),
          "Phone": phone,
          "PhoneKey": phoneKey,
          "Password": password,
        },
      );

      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return const Right(true);
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return const Left("oops error");
    }
  }

  // Future<Either<String, UserModel>> register(
  //   UserModel userModel,
  //   File? profilePhoto,
  // ) async {
  //   try {
  //     String? deviceToken = await getDeviceToken();
  //     userModel.firebaseToken = deviceToken;
  //     final response = await DioHelper.postData(
  //       endPoint: AppEndpoints.register,
  //       data: {
  //         "FName": userModel.fName,
  //         "LName": userModel.lName,
  //         "Phone": userModel.phone,
  //         "Password": userModel.password,
  //         "Email": userModel.email,
  //         "FirebaseToken": deviceToken,
  //         "Token": deviceToken,
  //         if (profilePhoto != null) "UserPhoto": MultipartFile.fromFileSync(profilePhoto.path, filename: profilePhoto.path.split("/").last),
  //         "PhoneKey": userModel.phoneKey,
  //         "UserType": SharedPreferenceHelper.getData(key: AppConstants.userType),
  //       },
  //     );
  //     var result = json.decode(response.data);
  //     if (result['success'] == true && result['status_code'] == 200) {
  //       var userModel = UserModel.fromJson(result["data"]);
  //       return Right(userModel);
  //     } else {
  //       return Left(result['message']);
  //     }
  //   } catch (e) {
  //     print(e);
  //     return const Left("oops error");
  //   }
  // }
  //
  // Future<Either<String, UserModel>> editProfile(
  //   UserModel userModel,
  //   File? profilePhoto,
  // ) async {
  //   try {
  //     String? deviceToken = await getDeviceToken();
  //     userModel.firebaseToken = deviceToken;
  //     final response = await DioHelper.postData(
  //       endPoint: AppEndpoints.updateProfile,
  //       data: {
  //         "UserID": SharedPreferenceHelper.loadUserData().userID ?? "",
  //         "FName": userModel.fName,
  //         "LName": userModel.lName,
  //         "Phone": userModel.phone,
  //         "Password": userModel.password,
  //         "Email": userModel.email,
  //         if (profilePhoto != null) "UserPhoto": MultipartFile.fromFileSync(profilePhoto.path, filename: profilePhoto.path.split("/").last),
  //         "PhoneKey": userModel.phoneKey,
  //         "UserType": SharedPreferenceHelper.getData(key: AppConstants.userType),
  //       },
  //     );
  //     var result = json.decode(response.data);
  //     if (result['success'] == true && result['status_code'] == 200) {
  //       var userModel = UserModel.fromJson(result["data"]);
  //       return Right(userModel);
  //     } else {
  //       return Left(result['message']);
  //     }
  //   } catch (e) {
  //     print(e);
  //     return const Left("oops error");
  //   }
  // }

  // Future<Either<String, UserModel>> loginWithSocial(
  //     {required String firstName,
  //     required String lastName,
  //     required String email,
  //     required String phoneNumber,
  //     required String loginType,
  //     required String socialId,
  //     required String userPhoto}) async {
  //   try {
  //     String? deviceToken = await getDeviceToken();
  //
  //     final response = await DioHelper.postData(endPoint: AppEndpoints.loginWithSocial, data: {
  //       "FName": firstName,
  //       "LName": lastName,
  //       "Phone": phoneNumber,
  //       "Email": email,
  //       "FirebaseToken": deviceToken,
  //       "LoginType": loginType,
  //       "SocialID": socialId,
  //       "UserPhoto": userPhoto
  //     });
  //     log(response.data);
  //     var result = json.decode(response.data);
  //     if (result['success'] == true && result['status_code'] == 200) {
  //       var userModel = UserModel.fromJson(result["data"]);
  //       return Right(userModel);
  //     } else {
  //       return Left(result['message']);
  //     }
  //   } catch (e) {
  //     return const Left("oops error");
  //   }
  // }

  Future<Either<String, IncreaseBidModel>> logout() async {
    try {
      final response = await DioHelper.postData(
        endPoint: AppEndpoints.logout,
        data: {"UsersID": (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString()},
      );
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(IncreaseBidModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return const Left("oops error");
    }
  }

  //
  Future<Either<String, IncreaseBidModel>> deleteAccount() async {
    try {
      final response = await DioHelper.postData(
        endPoint: AppEndpoints.deleteAcc,
        data: {"UsersID": (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString()},
      );
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(IncreaseBidModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return const Left("oops error");
    }
  }

  Future<Either<String, String>> mobileOTP(String countryCode, String phone) async {
    try {
      print("objectobject mobileOTP ${{"PhoneKey": countryCode, "Phone": phone}}");
      final response = await DioHelper.postData(
        endPoint: AppEndpoints.mobileOTP,
        data: {"PhoneKey": countryCode, "Phone": phone},
      );
      var result = json.decode(response.data);
      print("mobileOTP  : $result");
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(result["data"].toString());
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  // Future<Either<String, String>> getCode(String phoneKey, String phoneNumber) async {
  //   try {
  //     final response = await DioHelper.postData(endPoint: AppEndpoints.whatsappOTP, data: {
  //       "PhoneNumber": phoneKey + phoneNumber,
  //     });
  //
  //     var result = json.decode(response.data);
  //     print(result);
  //     if (result['success'] == true && result['status_code'] == 200) {
  //       return Right(result["data"].toString());
  //     } else {
  //       return Left(result['message']);
  //     }
  //   } catch (e) {
  //     print(e);
  //     return const Left("oops error");
  //   }
  // }
}
