import 'dart:convert';
import 'dart:io';

import 'package:AUC.RAK/features/auth/models/countries_model.dart';
import 'package:AUC.RAK/features/home/screens/template_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../const/app_contants.dart';
import '../../../const/colors.dart';
import '../../../models/user_model.dart';
import '../../../services/shared_preference.dart';
import '../../home/models/increase_bid_model.dart';
import '../models/signup_model.dart';
import '../repo/auth_repository.dart';
import '../screens/login.dart';
import 'auth_states.dart';

class AuthCubit extends Cubit<AuthStates> {
  AuthCubit() : super(AuthInitialState());

  static AuthCubit of(context) => BlocProvider.of(context);

  final AuthRepository _authRepository = AuthRepository();
  String? verificationId;
  int index = 0;
  CountriesModel? countriesModel;
  IncreaseBidModel? increaseBidModel;
  IncreaseBidModel? increaseBidModelLogout;
  SignupModel? signupModel;

  Future<void> sendCode(String phone) async {
    emit(SendCodeLoadingState());
    return await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phone,
      verificationCompleted: (PhoneAuthCredential phoneCredential) {},
      verificationFailed: (FirebaseAuthException e) {
        emit(SendCodeErrorState(e.message ?? ""));
      },
      codeSent: (String verificationId, int? resendToken) {
        this.verificationId = verificationId;
        emit(SendCodeLoadedState());
      },
      timeout: const Duration(seconds: 120),
      codeAutoRetrievalTimeout: (String verificationId) {
        this.verificationId = verificationId;
      },
    );
  }

  bool? isFound;
  Future<void> checkPhone(
      {required String phone, required String phoneKey}) async {
    try {
      emit(CheckPhoneLoadingState());
      final res = await _authRepository.checkPhoneIsExisted(phoneKey, phone);
      res.fold(
        (err) {
          emit(CheckPhoneErrorState(err));
        },
        (res) {
          isFound = null;
          isFound = res;
          emit(CheckPhoneLoadedState());
        },
      );
    } catch (e) {
      print(e.toString());
      emit(CheckPhoneErrorState("error happened".tr()));
    }
  }

  Future<void> checkOtp(
      {required String phone,
      required String phoneKey,
      required String otp,
      required BuildContext context}) async {
    try {
      emit(CheckOtpLoadingState());
      final res = await _authRepository.checkOtp(phoneKey, phone, otp);
      res.fold(
        (err) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            behavior: SnackBarBehavior.floating,
            content: Text(err),
            backgroundColor: Colors.red,
          ));
          emit(CheckOtpErrorState(err));
        },
        (res) {
          emit(CheckOtpLoadedState());
        },
      );
    } catch (e) {
      print(e.toString());
      emit(CheckPhoneErrorState("error happened".tr()));
    }
  }

  Future<void> checkPhoneAndPassword(
      {required String phone,
      required String phoneKey,
      required String password,
      required BuildContext context}) async {
    try {
      emit(CheckPhoneAndPasswordLoadingState());
      final res = await _authRepository.checkPhoneAndPassword(
          phoneKey, phone, password);
      res.fold(
        (err) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            behavior: SnackBarBehavior.floating,
            content: Text(err),
            backgroundColor: Colors.red,
          ));
          emit(CheckPhoneAndPasswordErrorState(err));
        },
        (res) {
          isFound = null;
          isFound = res;
          print("object isFound $isFound");
          emit(CheckPhoneAndPasswordLoadedState());
        },
      );
    } catch (e) {
      print(e.toString());
      emit(CheckPhoneAndPasswordErrorState("error happened".tr()));
    }
  }

  Future<void> login(
      {required String phone,
      required String otp,
      required String phoneKey,
      required BuildContext context}) async {
    try {
      emit(LoginLoadingState());
      final res = await _authRepository.login(phone, otp, phoneKey);
      res.fold(
        (err) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            behavior: SnackBarBehavior.floating,
            content: Text(err),
            backgroundColor: Colors.red,
          ));
          emit(LoginErrorState(err));
        },
        (res) {
          SharedPreferenceHelper.setData(
              key: AppConstants.userData, value: jsonEncode(res));
          SharedPreferenceHelper.setData(
              key: AppConstants.userToken, value: res.token);
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => const TemplateScreen(),
            ),
            (route) => false,
          );
          emit(LoginLoadedState());
        },
      );
    } catch (e) {
      print(e.toString());
      emit(LoginErrorState("error happened".tr()));
    }
  }

  Future<void> register(UserModel userModel, File? profilePhoto,
      File? bankAccountPhoto, File? passportPhoto, BuildContext context) async {
    try {
      emit(RegisterLoadingState());
      final res = await _authRepository.register(
          userModel, profilePhoto, bankAccountPhoto, passportPhoto);
      res.fold(
        (err) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            behavior: SnackBarBehavior.floating,
            content: Text(err),
            backgroundColor: Colors.red,
          ));
          emit(RegisterErrorState(err));
        },
        (res) {
          signupModel = res;
          SharedPreferenceHelper.setData(
              key: AppConstants.userData, value: jsonEncode(signupModel?.data));
          SharedPreferenceHelper.setData(
              key: AppConstants.userToken, value: signupModel?.data?.token);
          // showToast(message: "Data saved successfully".tr());
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            behavior: SnackBarBehavior.floating,
            content: Text(signupModel?.message ?? ""),
            backgroundColor: Colors.green,
          ));
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => const TemplateScreen(),
            ),
            (route) => false,
          );
          emit(RegisterLoadedState());
        },
      );
    } catch (e) {
      print(e.toString());
      emit(RegisterErrorState("error happened".tr()));
    }
  }

  List<CountryData> cities = [];
  Future getCountries() async {
    emit(GetCountriesLoadingState());
    final res = await _authRepository.getCountries();
    res.fold(
      (err) {
        emit(GetCountriesErrorState(err));
      },
      (res) {
        countriesModel = res;
        cities = countriesModel?.data ?? [];
        filteredCities = cities;
        emit(GetCountriesLoadedState());
      },
    );
  }

  List<CountryData> filteredCities = [];

  CountryData? selectedCity;

  void filterCities(String query) {
    filteredCities = cities
        .where((city) =>
            city.countryName!.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  Future<void> resetPassword(
      {required String phoneKey,
      required String phone,
      required String password,
      required BuildContext context}) async {
    try {
      emit(ResetPasswordLoadingState());
      final res =
          await _authRepository.resetPassword(phoneKey, phone, password);
      res.fold(
        (err) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            behavior: SnackBarBehavior.floating,
            content: Text(err),
            backgroundColor: Colors.red,
          ));
          emit(ResetPasswordErrorState(err));
        },
        (res) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            behavior: SnackBarBehavior.floating,
            content: Text("updated_successfully".tr()),
            backgroundColor: ColorManager.switchColor,
          ));
          Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const LoginScreen(),
              ),
              (route) => false);
          emit(ResetPasswordLoadedState());
        },
      );
    } catch (e) {
      print(e.toString());
      emit(ResetPasswordErrorState("error happened".tr()));
    }
  }
// Future<dynamic> verifyOtp(String otp) async {
//   try {
//     emit(VerifyCodeLoadingState());
//     var userCredential = await FirebaseAuth.instance.signInWithCredential(PhoneAuthProvider.credential(
//       verificationId: verificationId ?? "",
//       smsCode: otp,
//     ));
//
//     if (userCredential.user != null) {
//       emit(VerifyCodeLoadedState());
//     } else {
//       emit(VerifyCodeErrorState("error happened".tr()));
//     }
//   } catch (e) {
//     print(e.toString());
//     emit(VerifyCodeErrorState("error happened".tr()));
//   }
// }
//
// Future<void> register(UserModel userModel, File? profilePhoto, BuildContext context) async {
//   try {
//     emit(RegisterLoadingState());
//     final res = await _authRepository.register(
//       userModel,
//       profilePhoto,
//     );
//     res.fold(
//       (err) {
//         emit(RegisterErrorState(err));
//       },
//       (res) {
//         SharedPreferenceHelper.setData(key: AppConstants.userData, value: jsonEncode(res));
//         SharedPreferenceHelper.setData(key: AppConstants.userToken, value: res.token);
//         // showToast(message: "Data saved successfully".tr());
//         ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//           padding: const EdgeInsets.all(16),
//           margin: const EdgeInsets.all(16),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           behavior: SnackBarBehavior.floating,
//           content: Text("Data saved successfully".tr()),
//           backgroundColor: Colors.green,
//         ));
//         emit(RegisterLoadedState());
//       },
//     );
//   } catch (e) {
//     print(e.toString());
//     emit(RegisterErrorState("error happened".tr()));
//   }
// }
//
// Future<void> editProfile(
//   UserModel userModel,
//   File? profilePhoto,
// ) async {
//   try {
//     emit(RegisterLoadingState());
//     final res = await _authRepository.editProfile(userModel, profilePhoto);
//     res.fold(
//       (err) {
//         emit(RegisterErrorState(err));
//       },
//       (res) {
//         SharedPreferenceHelper.setData(key: AppConstants.userData, value: jsonEncode(res));
//         SharedPreferenceHelper.setData(key: AppConstants.userToken, value: res.token);
//         emit(RegisterLoadedState());
//       },
//     );
//   } catch (e) {
//     print(e.toString());
//     emit(RegisterErrorState("error happened".tr()));
//   }
// }
//
// // Future<void> loginWithSocial(
// //     {required String firstName,
// //     required String lastName,
// //     required String email,
// //     required String phoneNumber,
// //     required String loginType,
// //     required String socialId,
// //     required String userPhoto}) async {
// //   try {
// //     emit(LoginWithSocialLoadingState());
// //     final res = await _authRepository.loginWithSocial(
// //         email: email,
// //         phoneNumber: phoneNumber,
// //         firstName: firstName,
// //         lastName: lastName,
// //         loginType: loginType,
// //         socialId: socialId,
// //         userPhoto: userPhoto);
// //     res.fold(
// //       (err) {
// //         emit(LoginWithSocialErrorState(err));
// //       },
// //       (res) {
// //         SharedPreferenceHelper.setData(key: AppConstants.userData, value: jsonEncode(res));
// //         SharedPreferenceHelper.setData(key: AppConstants.userToken, value: res.token);
// //         emit(LoginWithSocialLoadedState());
// //       },
// //     );
// //   } catch (e) {
// //     print(e.toString());
// //     emit(LoginWithSocialErrorState("error happened".tr()));
// //   }
// // }
//
// Future<void> checkPhone({required String phone, required String phoneKey}) async {
//   try {
//     emit(CheckPhoneLoadingState());
//     final res = await _authRepository.checkPhoneIsExisted(phoneKey, phone);
//     res.fold(
//       (err) {
//         emit(CheckPhoneErrorState(err));
//       },
//       (res) {
//         emit(CheckPhoneLoadedState(res));
//       },
//     );
//   } catch (e) {
//     print(e.toString());
//     emit(CheckPhoneErrorState("error happened".tr()));
//   }
// }
//
// Future<void> login({required String phone, required String password, required String phoneKey, required BuildContext context}) async {
//   try {
//     emit(LoginLoadingState());
//     final res = await _authRepository.login(phone, password, phoneKey);
//     res.fold(
//       (err) {
//         emit(LoginErrorState(err));
//       },
//       (res) async {
//         SharedPreferenceHelper.setData(key: AppConstants.userData, value: jsonEncode(res));
//         SharedPreferenceHelper.setData(key: AppConstants.userToken, value: res.token);
//         SharedPreferenceHelper.setData(key: AppConstants.firstTime, value: "NO");
//         Navigator.pushReplacementNamed(context, RouteManager.templateScreen);
//         DatabaseReference userStatusRef =
//             FirebaseDatabase.instance.ref().child('users_status').child(SharedPreferenceHelper.loadUserData().userID ?? "");
//         await userStatusRef.set({
//           "online": true,
//           "lastSeen": ServerValue.timestamp, // Firebase server time
//         });
//         emit(LoginLoadedState());
//       },
//     );
//   } catch (e) {
//     print(e.toString());
//     emit(LoginErrorState("error happened".tr()));
//   }
// }
//
// Future<void> resetPassword({required String phoneKey, required String phone, required String password}) async {
//   try {
//     emit(ResetPasswordLoadingState());
//     final res = await _authRepository.resetPassword(phoneKey, phone, password);
//     res.fold(
//       (err) {
//         emit(ResetPasswordErrorState(err));
//       },
//       (res) {
//         emit(ResetPasswordLoadedState());
//       },
//     );
//   } catch (e) {
//     print(e.toString());
//     emit(ResetPasswordErrorState("error happened".tr()));
//   }
// }
//
// String? whatsappNumber;

// Future<dynamic> getCode(String phoneKey, String phone) async {
//   try {
//     emit(GetCodeLoadingState());
//     final res = await _authRepository.getCode(phoneKey, phone);
//     res.fold(
//       (err) {
//         emit(GetCodeErrorState(err));
//       },
//       (res) {
//         whatsappNumber = res;
//
//         emit(GetCodeLoadedState());
//       },
//     );
//   } catch (e) {
//     emit(GetCodeErrorState("error happened".tr()));
//   }
// }

  Future<void> logout(BuildContext context) async {
    try {
       emit(LogoutLoadingState());
      final res = await _authRepository.logout();

      res.fold(
        (err) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            behavior: SnackBarBehavior.floating,
            content: Text(err),
            backgroundColor: Colors.red,
          ));
          emit(LogoutErrorState(err));
        },
        (res) async {
         // increaseBidModelLogout = res;
          SharedPreferenceHelper.removeData(key: AppConstants.userToken);
          SharedPreferenceHelper.removeData(key: AppConstants.userData);
          SharedPreferenceHelper.clearCache();
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            behavior: SnackBarBehavior.floating,
            content: Text(increaseBidModelLogout?.message ?? ""),
            backgroundColor: ColorManager.switchColor,
          ));

          emit(DeleteAccLoadedState());
        },
      );
    } catch (e) {
      print(e.toString());
      emit(LogoutErrorState("error happened".tr()));
    }
  }

  Future<void> deleteAcc(BuildContext context) async {
    try {
      emit(DeleteAccLoadingState());
      final res = await _authRepository.deleteAccount();

      res.fold(
        (err) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            behavior: SnackBarBehavior.floating,
            content: Text(err),
            backgroundColor: Colors.red,
          ));
          emit(DeleteAccErrorState(err));
        },
        (res) async {
          increaseBidModel = res;
          SharedPreferenceHelper.removeData(key: AppConstants.userToken);
          SharedPreferenceHelper.removeData(key: AppConstants.userData);
          SharedPreferenceHelper.clearCache();
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            behavior: SnackBarBehavior.floating,
            content: Text(increaseBidModel?.message ?? ""),
            backgroundColor: ColorManager.switchColor,
          ));
          Navigator.of(context, rootNavigator: true)
              .pushReplacement(MaterialPageRoute(
            builder: (context) => const LoginScreen(),
          ));
          emit(DeleteAccLoadedState());
        },
      );
    } catch (e) {
      print(e.toString());
      emit(DeleteAccErrorState("error happened".tr()));
    }
  }

  Future<void> mobileOTP(
      {required String countryCode,
      required String phone,
      required BuildContext context}) async {
    try {
      emit(GetMobileOTPLoadingState());
      final res = await _authRepository.mobileOTP(countryCode, phone);
      res.fold(
        (err) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            behavior: SnackBarBehavior.floating,
            content: Text(err),
            backgroundColor: Colors.red,
          ));
          emit(GetMobileOTPErrorState(err));
        },
        (res) {
          emit(GetMobileOTPLoadedState(res));
        },
      );
    } catch (e) {
      print(e.toString());
      emit(GetMobileOTPErrorState("error happened".tr()));
    }
  }
}
