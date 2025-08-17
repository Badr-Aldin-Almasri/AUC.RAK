import 'dart:convert';
import 'dart:io';
import 'package:AUC.RAK/features/home/models/GetAuctionVideosModel.dart';
import 'package:AUC.RAK/services/shared_preference.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../../helper/app_endpoints.dart';
import '../../../helper/dio_helper.dart';
import 'package:dartz/dartz.dart';

import '../models/WhatsNumModel.dart';
import '../models/about_model.dart';
import '../models/auction_in_home_model.dart';
import '../models/categories_model.dart';
import '../models/check_code_model.dart';
import '../models/fav_model.dart';
import '../models/home_image_model.dart';
import '../models/increase_bid_model.dart';
import '../models/mazad_details_model.dart';
import '../models/sliders_model.dart';
import '../models/terms_model.dart';

class HomeRepository {
  Future<String?> getDeviceToken() async {
    FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
    return Platform.isIOS
        ? await firebaseMessaging.getAPNSToken()
        : await firebaseMessaging.getToken();
  }

  Future<Either<String, CategoriesModel>> getMainCategory() async {
    try {
      final response =
          await DioHelper.getData(endPoint: AppEndpoints.getMainCategory);
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(CategoriesModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, AuctionInHomeModel>> getAuctionInHome() async {
    try {
      final response =
          await DioHelper.getData(endPoint: AppEndpoints.getAuctionInHome);
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(AuctionInHomeModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, AuctionInHomeModel>> getAuctionDetails(
      String auctionID) async {
    try {
      final response = await DioHelper.postData(
          endPoint: AppEndpoints.getAuctionDetails,
          data: {"AuctionID": auctionID});
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(AuctionInHomeModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, SlidersInHomeModel>> getMainSliders() async {
    try {
      final response =
          await DioHelper.getData(endPoint: AppEndpoints.getSlidersHome);
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(SlidersInHomeModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, TermsModel>> getTermsOfAuctions() async {
    try {
      final response =
          await DioHelper.getData(endPoint: AppEndpoints.getTermsOfAuctions);
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(TermsModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, AboutAndTermsModel>> getAboutAndTerms() async {
    try {
      final response =
          await DioHelper.getData(endPoint: AppEndpoints.getAboutAndTerms);
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(AboutAndTermsModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, CheckCodeModel>> getCodeOfMazad(String code) async {
    try {
      final response = await DioHelper.postData(
          endPoint: AppEndpoints.getCodeOfMazad, data: {'CodeValue': code});
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(CheckCodeModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, CheckCodeModel>> generateCodeForAuction(
      String auctionID) async {
    try {
      final response = await DioHelper.postData(
          endPoint: AppEndpoints.generateCodeForAuction,
          data: {
            'UsersID': SharedPreferenceHelper.loadUserData().usersID ?? "",
            'AuctionID': auctionID
          });
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(CheckCodeModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, CheckCodeModel>> checkAuctionCode(
      String auctionID, String code) async {
    try {
      final response = await DioHelper.postData(
          endPoint: AppEndpoints.checkAuctionCode,
          data: {
            'UsersID': SharedPreferenceHelper.loadUserData().usersID ?? "",
            'AuctionID': auctionID,
            'Code': code
          });
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(CheckCodeModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, AuctionInHomeModel>> getAuctionOfMainCat(
      String mainCategoryID) async {
    try {
      final response = await DioHelper.postData(
          endPoint: AppEndpoints.getAuctionOfMainCat,
          data: {'MainCategoryID': mainCategoryID});
      var result = json.decode(response.data);
      print("objjj ${response.data}");
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(AuctionInHomeModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }



  Future<Either<String, AuctionInHomeModel>> getAllAucctions() async {
    try {
      final response = await DioHelper.postData(
          endPoint: AppEndpoints.getAllAucations,
          data: {'MainCategoryID': 20});
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(AuctionInHomeModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }
  Future<Either<String, FavModel>> addAuctionToFav(String auctionID) async {
    try {
      print("objectobject ${{
        'UsersID':
            (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString(),
        "AuctionID": auctionID
      }}");
      final response = await DioHelper.postData(
          endPoint: AppEndpoints.addAuctionToFav,
          data: {
            'UsersID':
                (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString(),
            "AuctionID": auctionID
          });
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(FavModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, FavModel>> removeAuctionFromFav(
      String auctionID) async {
    try {
      final response = await DioHelper.postData(
          endPoint: AppEndpoints.removeAuctionFromFav,
          data: {
            'UsersID':
                (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString(),
            "AuctionID": auctionID
          });
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(FavModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, IncreaseBidModel>> increaseBid(
      String auctionID, String thePriceOfBidder) async {
    try {
      print("objectobject ${{
        'UsersID':
            (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString(),
        "AuctionID": auctionID,
        "thePriceOfBidder": thePriceOfBidder
      }}");
      final response = await DioHelper.postData(
          endPoint: AppEndpoints.increaseMyBidForAuction,
          data: {
            'UsersID':
                (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString(),
            "AuctionID": auctionID,
            "thePriceOfBidder":
                int.parse(thePriceOfBidder.replaceAll(',', '')).toString()
          });
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(IncreaseBidModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, AuctionInHomeModel>> getMyCurrentAuctions() async {
    try {
      final response =
          await DioHelper.getData(endPoint: AppEndpoints.getMyCurrentAuctions);
      var result = json.decode(response.data);
      if (result['status_code'] == 200) {
        return Right(AuctionInHomeModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, AuctionInHomeModel>> getMyPastAuctions() async {
    try {
      final response =
          await DioHelper.getData(endPoint: AppEndpoints.getMyPastAuctions);
      var result = json.decode(response.data);
      if (result['status_code'] == 200) {
        return Right(AuctionInHomeModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, AuctionInHomeModel>> getFavAuction() async {
    try {
      final response =
          await DioHelper.postData(endPoint: AppEndpoints.getFavAuction, data: {
        'UsersID':
            (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString(),
      });
      var result = json.decode(response.data);
      if (result['status_code'] == 200) {
        return Right(AuctionInHomeModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, HomeImageModel>> getImageHome() async {
    try {
      final response =
          await DioHelper.getData(endPoint: AppEndpoints.getImageHome);
      var result = json.decode(response.data);
      if (result['status_code'] == 200) {
        return Right(HomeImageModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, AuctionInHomeModel>> getMyWinAuction() async {
    try {
      final response = await DioHelper.postData(
          endPoint: AppEndpoints.getMyWinAuction,
          data: {
            'UsersID':
                (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString(),
          });
      var result = json.decode(response.data);
      if (result['status_code'] == 200) {
        return Right(AuctionInHomeModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, MazadDetailsModel>> getMazadDetails(
      String mazadID) async {
    try {
      final response = await DioHelper.postData(
          endPoint: AppEndpoints.getMazadDetails, data: {'MAZADID': mazadID});
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        return Right(MazadDetailsModel.fromJson(result));
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

  Future<Either<String, WhatsNumInfoModel>> getWhatsNum() async {
    try {
      final response = await DioHelper.postData(
          endPoint: AppEndpoints.getWhatsNum,
        data: {}
      );
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        WhatsNumModel whatsNumModel = WhatsNumModel.fromJson(result);
        return Right(whatsNumModel.data!);
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }
  Future<Either<String, List<AuctionVideosInfoModel>>> getAuctionVideos({required String auctionID}) async {
    try {
      final response = await DioHelper.postData(
          endPoint: AppEndpoints.getAuctionVideos,
          data: {
            "AuctionID":auctionID
          }
      );
      var result = json.decode(response.data);
      if (result['success'] == true && result['status_code'] == 200) {
        GetAuctionVideosModel getAuctionVideosModel = GetAuctionVideosModel.fromJson(result);
        return Right(getAuctionVideosModel.data!);
      } else {
        return Left(result['message']);
      }
    } catch (e) {
      print(e);
      return Left("No Data Found".tr());
    }
  }

// Future<Either<String, bool>> checkPhoneIsExisted(String phoneKey, String phone) async {
//   try {
//     final response = await DioHelper.postData(endPoint: AppEndpoints.checkPhone, data: {
//       "PhoneKey": phoneKey,
//       "Phone": phone,
//     });
//     var result = json.decode(response.data);
//     print(result);
//     if (result['success'] == true && result['status_code'] == 200) {
//       bool found = result["data"] == "NOTFOUND" ? false : true;
//       return Right(found);
//     } else {
//       return Left(result['message']);
//     }
//   } catch (e) {
//     print(e);
//     return const Left("oops error");
//   }
// }
//
// Future<Either<String, UserModel>> login(String phone, String password, String phoneKey) async {
//   try {
//     String? deviceToken = await getDeviceToken();
//     print(deviceToken);
//     print("${{"Phone": phone, "Password": password, "PhoneKey": phoneKey, "FirebaseToken": deviceToken ?? ""}}");
//     final response = await DioHelper.postData(
//         endPoint: AppEndpoints.login, data: {"Phone": phone, "Password": password, "PhoneKey": phoneKey, "FirebaseToken": deviceToken ?? ""});
//     var result = json.decode(response.data);
//     if (result['success'] == true && result['status_code'] == 200) {
//       var userModel = UserModel.fromJson(result["data"]);
//       print("objectobject ${SharedPreferenceHelper.getData(key: AppConstants.userToken)}");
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
// Future<Either<String, bool>> resetPassword(String phoneKey, String phone, String password) async {
//   try {
//     final response = await DioHelper.postData(endPoint: AppEndpoints.resetPassword, data: {
//       "UserID": SharedPreferenceHelper.loadUserData().userID ?? "",
//       "Phone": phone,
//       "PhoneKey": phoneKey,
//       "Password": password,
//     });
//
//     var result = json.decode(response.data);
//     if (result['success'] == true && result['status_code'] == 200) {
//       return const Right(true);
//     } else {
//       return Left(result['message']);
//     }
//   } catch (e) {
//     print(e);
//     return const Left("oops error");
//   }
// }
//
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

// Future<Either<String, bool>> logout() async {
//   try {
//     final response = await DioHelper.postData(endPoint: AppEndpoints.logout, data: {"UserID": SharedPreferenceHelper.loadUserData().userID});
//     var result = json.decode(response.data);
//     if (result['success'] == true && result['status_code'] == 200) {
//       return const Right(true);
//     } else {
//       return Left(result['message']);
//     }
//   } catch (e) {
//     print(e);
//     return const Left("oops error");
//   }
// }
//
// Future<Either<String, bool>> deleteAccount() async {
//   try {
//     final response = await DioHelper.postData(endPoint: AppEndpoints.deleteAcc, data: {"UserID": SharedPreferenceHelper.loadUserData().userID});
//     var result = json.decode(response.data);
//     if (result['success'] == true && result['status_code'] == 200) {
//       return const Right(true);
//     } else {
//       return Left(result['message']);
//     }
//   } catch (e) {
//     print(e);
//     return const Left("oops error");
//   }
// }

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
