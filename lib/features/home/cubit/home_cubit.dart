import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:AUC.RAK/const/colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ntp/ntp.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../services/shared_preference.dart';
import '../models/GetAuctionVideosModel.dart';
import '../models/WhatsNumModel.dart';
import '../models/about_model.dart';
import '../models/auction_in_home_model.dart';
import '../models/bid_model.dart';
import '../models/bidder_model.dart';
import '../models/categories_model.dart';
import '../models/check_code_model.dart';
import '../models/fav_model.dart';
import '../models/home_image_model.dart';
import '../models/increase_bid_model.dart';

import '../models/sliders_model.dart';
import '../models/terms_model.dart';
import '../repo/home_repository.dart';
import 'home_states.dart';
import 'package:http/http.dart' as http;

class HomeCubit extends Cubit<HomeStates> {
  HomeCubit() : super(HomeInitialState());

  static HomeCubit of(context) => BlocProvider.of(context);

  final HomeRepository _homeRepository = HomeRepository();
  CategoriesModel? categoriesModel;
  SlidersInHomeModel? slidersInHomeModel;
  CheckCodeModel? checkCodeModel;
  // MazadsInHomeModel? mazadsInHomeModel;
  AuctionInHomeModel? auctionInHomeModel;
  AuctionInHomeModel? auctionDetailsModel;
  AuctionInHomeModel? auctionInCatModel;
  AuctionInHomeModel? currentAuctions;
  AuctionInHomeModel? pastAuctions;
  AuctionInHomeModel? favAuctions;
  AuctionInHomeModel? winAuctions;
  IncreaseBidModel? increaseBidModel;
  HomeImageModel? homeImageModel;
  FavModel? addFavModel;
  FavModel? removeFavModel;
  final TextEditingController bidController = TextEditingController();
  // MazadDetailsModel? mazadDetailsModel;
  TermsModel? termsModel;
  double? latitude;
  double? longitude;
  // User? user = FirebaseAuth.instance.currentUser;
  String selectedCat = "details";
  String selectedAuctions = "current_bids";
  late GoogleMapController mapController;
  // String? userName;
  num bid = 0;

  // Future<void> fetchUserData() async {
  //   DatabaseEvent event = await FirebaseDatabase.instance.ref().child("users").child(user?.uid ?? "").once();
  //   DataSnapshot snapshot = event.snapshot;
  //
  //   if (snapshot.value != null && snapshot.value is Map) {
  //     Map<dynamic, dynamic> userData = snapshot.value as Map;
  //     userName = userData["name"] ?? "No Name";
  //   }
  // }
  Future<String> shortenUrl(String longUrl) async {
    final response = await http.get(Uri.parse('https://tinyurl.com/api-create.php?url=$longUrl'));

    if (response.statusCode == 200) {
      return response.body;
    } else {
      throw Exception('Failed to shorten URL');
    }
  }

  void shareAuction({required AuctionData auction}) async {
    try {
      // Convert object to JSON
      String jsonString = jsonEncode(auction.toJson());

      // Encode in URL-safe Base64
      String encodedData = base64UrlEncode(utf8.encode(jsonString));

      // Construct deep link
      String deepLinkUrl = "https://codevance.org/AUCRAC/Users/Auction?data=$encodedData";

      // Shorten the URL
      String shortUrl = await shortenUrl(deepLinkUrl);

      // Share the short URL
      SharePlus.instance.share(ShareParams(uri: Uri.parse(shortUrl)));
    } catch (e) {
      print("Error sharing auction: $e");
    }
  }

  void openGoogleMaps(double lat, double lng) async {
    String googleMapsUrl = "geo:$lat,$lng?q=$lat,$lng";
    String webUrl = "https://www.google.com/maps/search/?api=1&query=$lat,$lng";

    if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
      await launchUrl(Uri.parse(googleMapsUrl));
    } else {
      await launchUrl(Uri.parse(webUrl));
    }
  }

  Future getMainCategory() async {
    emit(GetMainCategoriesLoadingState());
    final res = await _homeRepository.getMainCategory();
    res.fold(
      (err) {
        emit(GetMainCategoriesErrorState(err));
      },
      (res) {
        categoriesModel = res;
        emit(GetMainCategoriesLoadedState());
      },
    );
  }

  Future getAuctionInHome() async {
    emit(GetAuctionInHomeLoadingState());
    final res = await _homeRepository.getAuctionInHome();
    res.fold(
      (err) {
        emit(GetAuctionInHomeErrorState(err));
      },
      (res) {
        auctionInHomeModel = res;
        emit(GetAuctionInHomeLoadedState());
      },
    );
  }

  WhatsNumInfoModel? whatsNumInfoModel;
  Future getWhatsAppNum() async {
    emit(GetWhatsNumLoadingState());
    final res = await _homeRepository.getWhatsNum();
    res.fold(
      (err) {
        emit(GetWhatsNumErrorState(err));
      },
      (res) {
        whatsNumInfoModel = res;
        emit(GetWhatsNumLoadedState());
      },
    );
  }

  Future getAuctionDetails(String auctionID) async {
    emit(GetAuctionDetailsLoadingState());
    final res = await _homeRepository.getAuctionDetails(auctionID);
    res.fold(
      (err) {
        emit(GetAuctionDetailsErrorState(err));
      },
      (res) {
        auctionDetailsModel = res;
        emit(GetAuctionDetailsLoadedState());
      },
    );
  }

  Future getMainSliders() async {
    emit(GetMainSlidersLoadingState());
    final res = await _homeRepository.getMainSliders();
    res.fold(
      (err) {
        emit(GetMainSlidersErrorState(err));
      },
      (res) {
        slidersInHomeModel = res;
        emit(GetMainSlidersLoadedState());
      },
    );
  }

  Future getTermsOfAuctions() async {
    emit(GetMainSlidersLoadingState());
    final res = await _homeRepository.getTermsOfAuctions();
    res.fold(
      (err) {
        emit(GetMainSlidersErrorState(err));
      },
      (res) {
        termsModel = res;
        emit(GetMainSlidersLoadedState());
      },
    );
  }

  AboutAndTermsModel? aboutAndTermsModel;
  Future getAboutAndTerms() async {
    emit(GetMainSlidersLoadingState());
    final res = await _homeRepository.getAboutAndTerms();
    res.fold(
      (err) {
        emit(GetMainSlidersErrorState(err));
      },
      (res) {
        aboutAndTermsModel = res;
        emit(GetMainSlidersLoadedState());
      },
    );
  }

  Future getCodeOfMazad(String code) async {
    emit(GetCodeLoadingState());
    final res = await _homeRepository.getCodeOfMazad(code);
    res.fold(
      (err) {
        emit(GetCodeErrorState(err));
      },
      (res) {
        checkCodeModel = res;
        emit(GetCodeLoadedState());
      },
    );
  }

  CheckCodeModel? codeModel;
  Future generateCodeForAuction(String auctionID, BuildContext context, {String whatsAppNum = "971509476376"}) async {
    emit(GenerateCodeForAuctionLoadingState());
    final res = await _homeRepository.generateCodeForAuction(auctionID);
    res.fold(
      (err) {
        emit(GenerateCodeForAuctionErrorState(err));
      },
      (res) async {
        codeModel = res;
        // checkCodeModel = res;
        await openWhatsApp(phoneNumber: whatsAppNum);
        emit(GenerateCodeForAuctionLoadedState());
      },
    );
  }

  Future checkAuctionCode(String auctionID, String code, String bidAmount, BuildContext context, AuctionData productModel) async {
    emit(CheckAuctionCodeLoadingState());
    final res = await _homeRepository.checkAuctionCode(auctionID, code);
    res.fold(
      (err) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(behavior: SnackBarBehavior.floating, elevation: 4, content: Text(err), backgroundColor: Colors.red));
        emit(CheckAuctionCodeErrorState(err));
      },
      (res) async {
        // checkCodeModel = res;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(behavior: SnackBarBehavior.floating, elevation: 4, content: Text("correct_code".tr()), backgroundColor: Colors.green));
        Navigator.pop(context);

        HomeCubit.of(context).getAuctionDetails((auctionID).toString()).then((value) {
          HomeCubit.of(context).bid = num.parse(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionPrice ?? "0");
          HomeCubit.of(context).increment = num.parse(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionMinIncrement ?? "0");
        });

        Future<String> getAccurateTimestamp() async {
          DateTime ntpTime = await NTP.now();
          return ntpTime.millisecondsSinceEpoch.toString();
        }

        await HomeCubit.of(context).placeBid(
          productModel: productModel,
          productId: auctionID,
          bidderModel: BidderModel(
            userID: (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString(),
            userEmail: SharedPreferenceHelper.loadUserData().email ?? "",
            userName: SharedPreferenceHelper.loadUserData().fName ?? "",
            bidAmount: bidAmount,
            createdAt: await getAccurateTimestamp(), //DateTime.now().millisecondsSinceEpoch.toString(),
          ),
        );
        await HomeCubit.of(context).increaseBid(auctionID, bidAmount, context);
        // SnackBar(
        //   behavior: SnackBarBehavior.floating,
        //   elevation: 4,
        //   content: Text("correct_code".tr()),
        //   backgroundColor: Colors.green,
        // );
        emit(CheckAuctionCodeLoadedState());
      },
    );
  }

  Future getAuctionOfMainCat(String mainCategoryID) async {
    emit(GetMazadsInHomeLoadingState());
    final res = await _homeRepository.getAuctionOfMainCat(mainCategoryID);
    auctionInCatModel = null;
    res.fold(
      (err) {
        emit(GetMazadsInHomeErrorState(err));
      },
      (res) {
        auctionInCatModel = res;
        emit(GetMazadsInHomeLoadedState());
      },
    );
  }

  Future getAllAuctions() async {
    emit(GetMazadsInHomeLoadingState());
    final res = await _homeRepository.getAllAucctions();
    auctionInCatModel = null;
    res.fold(
      (err) {
        emit(GetMazadsInHomeErrorState(err));
      },
      (res) {
        auctionInCatModel = res;
        emit(GetMazadsInHomeLoadedState());
      },
    );
  }

  Future addAuctionToFav(String auctionID) async {
    emit(AddFavLoadingState());
    final res = await _homeRepository.addAuctionToFav(auctionID);
    res.fold(
      (err) {
        emit(AddFavErrorState(err));
      },
      (res) {
        addFavModel = res;
        emit(AddFavLoadedState());
      },
    );
  }

  Future removeAuctionFromFav(String auctionID) async {
    emit(RemoveFavLoadingState());
    final res = await _homeRepository.removeAuctionFromFav(auctionID);
    res.fold(
      (err) {
        emit(RemoveFavErrorState(err));
      },
      (res) {
        removeFavModel = res;
        emit(RemoveFavLoadedState());
      },
    );
  }

  Future increaseBid(String auctionID, String thePriceOfBidder, BuildContext context) async {
    emit(IncreaseBidLoadingState());
    final res = await _homeRepository.increaseBid(auctionID, thePriceOfBidder);
    res.fold(
      (err) {
        emit(IncreaseBidErrorState(err));
      },
      (res) async {
        increaseBidModel = res;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            behavior: SnackBarBehavior.floating,
            content: Text(
              increaseBidModel?.message ?? "",
              style: GoogleFonts.alexandria(textStyle: TextStyle(color: ColorManager.black)),
            ),
            backgroundColor: ColorManager.auctionBid,
          ),
        );
        await getAuctionDetails(auctionID);
        emit(IncreaseBidLoadedState());
      },
    );
  }

  Future increaseBidFast(String auctionID, String thePriceOfBidder, BuildContext context) async {
    emit(IncreaseBidFastLoadingState());
    final res = await _homeRepository.increaseBid(auctionID, thePriceOfBidder);
    res.fold(
      (err) {
        emit(IncreaseBidFastErrorState(err));
      },
      (res) {
        increaseBidModel = res;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            behavior: SnackBarBehavior.floating,
            content: Text(
              increaseBidModel?.message ?? "",
              style: GoogleFonts.alexandria(textStyle: TextStyle(color: ColorManager.black)),
            ),
            backgroundColor: ColorManager.auctionBid,
          ),
        );
        emit(IncreaseBidFastLoadedState());
      },
    );
  }

  Future getMyCurrentAuctions() async {
    emit(GetCurrentAuctionsLoadingState());
    final res = await _homeRepository.getMyCurrentAuctions();
    res.fold(
      (err) {
        emit(GetCurrentAuctionsErrorState(err));
      },
      (res) {
        currentAuctions = res;
        emit(GetCurrentAuctionsLoadedState());
      },
    );
  }

  Future getMyPastAuctions() async {
    emit(GetPastAuctionsLoadingState());
    final res = await _homeRepository.getMyPastAuctions();
    res.fold(
      (err) {
        emit(GetPastAuctionsErrorState(err));
      },
      (res) {
        pastAuctions = res;
        emit(GetPastAuctionsLoadedState());
      },
    );
  }

  Future getFavAuction() async {
    emit(GetFavAuctionsLoadingState());
    final res = await _homeRepository.getFavAuction();
    res.fold(
      (err) {
        emit(GetFavAuctionsErrorState(err));
      },
      (res) {
        favAuctions = res;
        emit(GetFavAuctionsLoadedState());
      },
    );
  }

  Future getImageHome() async {
    emit(GetImageHomeLoadingState());
    final res = await _homeRepository.getImageHome();
    res.fold(
      (err) {
        emit(GetImageHomeErrorState(err));
      },
      (res) {
        homeImageModel = res;
        emit(GetImageHomeLoadedState());
      },
    );
  }

  List<AuctionVideosInfoModel> listOfAuctionVideosInfoModel = [];
  Future getAuctionVideos({required String auctionID}) async {
    emit(GetAuctionVideosLoadingState());
    final res = await _homeRepository.getAuctionVideos(auctionID: auctionID);
    res.fold(
      (err) {
        emit(GetAuctionVideosErrorState(err));
      },
      (res) {
        listOfAuctionVideosInfoModel = res;
        emit(GetAuctionVideosLoadedState());
      },
    );
  }

  Future getMyWinAuction() async {
    emit(GetWinAuctionsLoadingState());
    final res = await _homeRepository.getMyWinAuction();
    res.fold(
      (err) {
        emit(GetWinAuctionsErrorState(err));
      },
      (res) {
        winAuctions = res;
        emit(GetWinAuctionsLoadedState());
      },
    );
  }

  num increment = 0;
  // Future getMazadDetails(String mazadID) async {
  //   emit(GetMazadDetailsLoadingState());
  //   final res = await _homeRepository.getMazadDetails(mazadID);
  //   res.fold(
  //     (err) {
  //       emit(GetMazadDetailsErrorState(err));
  //     },
  //     (res) {
  //       mazadDetailsModel = res;
  //       bid = num.parse(mazadDetailsModel?.data2?[0].mazadPrice ?? "0");
  //       latitude = double.parse(mazadDetailsModel?.data2?[0].mazadLat ?? "0");
  //       longitude = double.parse(mazadDetailsModel?.data2?[0].mazadLongt ?? "0");
  //       increment = num.parse(mazadDetailsModel?.data2?[0].mazadMinIncrement ?? "0");
  //       emit(GetMazadDetailsLoadedState());
  //     },
  //   );
  // }

  // Cache for Firebase bid streams to avoid re-creating a new stream on every rebuild

  Stream<BidModel> getWaitingListCountStream({required String productId}) {
    final path = 'bids/$productId';
    print('[bids-stream] Subscribing. productId=$productId path=$path');
    final ref = FirebaseDatabase.instance.ref(path);

    // One-time debug read to verify path/value
    ref
        .get()
        .then((snap) {
          final childrenCount = snap.children.length;
          print('[bids-stream] Initial get. exists=${snap.exists} key=${snap.key} childrenCount=$childrenCount');
          if (snap.exists) {
            try {
              print('[bids-stream] Initial value=${snap.value}');
            } catch (e) {
              print('[bids-stream] Error printing initial value: $e');
            }
          }
        })
        .catchError((e) {
          print('[bids-stream] Initial get error: $e');
        });

    final stream = ref.onValue.map((event) {
      try {
        print('[bids-stream] onValue event. key=${event.snapshot.key} exists=${event.snapshot.exists}');
        if (!event.snapshot.exists) {
          print('[bids-stream] No data at $path');
          return BidModel(bidderNumber: 0, bidders: []);
        }

        final raw = event.snapshot.value;
        print('[bids-stream] Raw snapshot value type=${raw.runtimeType} value=$raw');
        final data = raw as Map<dynamic, dynamic>?;
        if (data == null) {
          print('[bids-stream] Snapshot value is null or not a map');
          return BidModel(bidderNumber: 0, bidders: []);
        }

        final normalized = Map<String, dynamic>.from(data);
        final model = BidModel.fromJson(normalized);
        print('[bids-stream] Parsed model: bidderNumber=${model.bidderNumber} biddersLen=${model.bidders?.length ?? 0}');
        return model;
      } catch (e) {
        print('[bids-stream] Error parsing event: $e');
        return BidModel(bidderNumber: 0, bidders: []);
      }
    }).asBroadcastStream();

    // Do not deduplicate by counts; bid amounts can change without length changes
    return stream;
  }

  BidderModel? findHighestBidder(List<BidderModel> bidders) {
    if (bidders.isEmpty) return null;

    BidderModel highest = bidders.first;
    double highestBid = 0;

    for (BidderModel current in bidders) {
      // Remove commas and parse the bid amount
      String cleanAmount = (current.bidAmount ?? '0').replaceAll(',', '');
      double currentBid = double.tryParse(cleanAmount) ?? 0;

      if (currentBid > highestBid) {
        highestBid = currentBid;
        highest = current;
      }
    }
    return highest;
  }

  Future<void> placeBid({required AuctionData productModel, required String productId, required BidderModel bidderModel}) async {
    print("productModel ${productModel.auctionEndDate}");
    print("productModel ${productModel.auctionEndDate}");
    print("productModel ${productModel.auctionEndDate}");
    if (productModel.auctionEndDate != null) {
      DateTime auctionEndTime = productModel.auctionEndDate!;
      DateTime now = DateTime.now();
      print("auctionEndTime ${auctionEndTime}");
      print("now ${now}");
      if (now.difference(auctionEndTime).inMinutes < 10) {
        print("auction will end on 10");
        http.post(Uri.parse("https://codevance.org/AUCRAC/Users/ExtendAuctionEndTime.php"), body: {"AuctionID": productId}).then((value) {
          print("value ${value.body}");
          FirebaseDatabase.instance.ref('auctionTime').set(Random().nextInt(1000000000).toString());
        });
      } else {
        print("auctionEndTime is before now");
      }
    }
    final DatabaseReference ref = FirebaseDatabase.instance.ref('bids/$productId');

    final snapshot = await ref.get();

    if (snapshot.exists) {
      Map<dynamic, dynamic> bidData = snapshot.value as Map<dynamic, dynamic>;

      int currentBidderNumber = bidData['bidderNumber'] ?? 0;

      List<dynamic> currentBiddersData = bidData['bidders'] ?? [];

      List<BidderModel> currentBidders = currentBiddersData.map((user) => BidderModel.fromJson(Map<String, dynamic>.from(user))).toList();

      bool isExistBidder = false;

      for (BidderModel bidder in currentBidders) {
        if (bidder.userID == bidderModel.userID) {
          isExistBidder = true;
          bidder.bidAmount = bidderModel.bidAmount;
          bidder.createdAt = bidderModel.createdAt;
        }
      }
      int updatedBidderNumber = isExistBidder ? currentBidderNumber : currentBidderNumber + 1;

      if (isExistBidder == false) {
        currentBidders.add(bidderModel);
      }

      List<Map<String, dynamic>> updatedBiddersJson = currentBidders.map((user) => user.toJson()).toList();

      await ref.set({'bidderNumber': updatedBidderNumber, 'bidders': updatedBiddersJson});
      print('Tabor incremented and user added successfully 2');
    } else {
      Map<String, dynamic> bidData = {"bidderNumber": 0, "bidders": []};

      // Extract tabor and users from the snapshot
      int currentBidderNumber = bidData['bidderNumber'] ?? 0;
      List<dynamic> currentBiddersData = bidData['bidders'] ?? [];

      // Convert current users data to a list of UserModel (if there are any users)
      List<BidderModel> currentBidders = currentBiddersData.map((user) => BidderModel.fromJson(Map<String, dynamic>.from(user))).toList();

      // Increment the tabor
      int updatedBidderNumber = currentBidderNumber + 1;

      // Add the new user to the current users list
      currentBidders.add(bidderModel);

      // Convert updated users list back to JSON format for Firebase
      List<Map<String, dynamic>> updatedBiddersJson = currentBidders.map((user) => user.toJson()).toList();

      // Update only the tabor and users fields in Firebase
      await ref.set({'bidderNumber': updatedBidderNumber, 'bidders': updatedBiddersJson});
      print('Tabor incremented and user added successfully 1');
    }
  }

  Future<void> openWhatsApp({String phoneNumber = "971509476376"}) async {
    //const String phoneNumber = "971509476376"; // ✅ No "+" or spaces
    final Uri whatsappUrl = Uri.parse("whatsapp://send?phone=$phoneNumber");
    final Uri whatsappBusinessUrl = Uri.parse("whatsapp://send?phone=$phoneNumber&app=business");
    final Uri webUrl = Uri.parse("https://wa.me/$phoneNumber");

    // Try WhatsApp App First
    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.platformDefault);
      return;
    }

    // Try WhatsApp Business App
    if (await canLaunchUrl(whatsappBusinessUrl)) {
      await launchUrl(whatsappBusinessUrl, mode: LaunchMode.platformDefault);
      return;
    }

    // Try WhatsApp Web as Fallback
    if (await canLaunchUrl(webUrl)) {
      await launchUrl(webUrl, mode: LaunchMode.platformDefault);
      return;
    }

    // If not installed, open Play Store / App Store
    if (Platform.isAndroid) {
      final Uri playStoreUrl = Uri.parse("https://play.google.com/store/apps/details?id=com.whatsapp");
      await launchUrl(playStoreUrl, mode: LaunchMode.externalApplication);
    } else if (Platform.isIOS) {
      final Uri appStoreUrl = Uri.parse("https://apps.apple.com/app/whatsapp-messenger/id310633997");
      await launchUrl(appStoreUrl, mode: LaunchMode.externalApplication);
    } else {
      throw "Could not launch WhatsApp.";
    }
  }

  // Future<void> sendCode(String phone) async {
  //   emit(SendCodeLoadingState());
  //   return await FirebaseAuth.instance.verifyPhoneNumber(
  //     phoneNumber: phone,
  //     verificationCompleted: (PhoneAuthCredential phoneCredential) {},
  //     verificationFailed: (FirebaseAuthException e) {
  //       emit(SendCodeErrorState(e.message ?? ""));
  //     },
  //     codeSent: (String verificationId, int? resendToken) {
  //       this.verificationId = verificationId;
  //       emit(SendCodeLoadedState());
  //     },
  //     timeout: const Duration(seconds: 120),
  //     codeAutoRetrievalTimeout: (String verificationId) {
  //       this.verificationId = verificationId;
  //     },
  //   );
  // }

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

  // Future<void> logout() async {
  //   try {
  //     emit(LogoutLoadingState());
  //     final res = await _authRepository.logout();
  //
  //     res.fold(
  //       (err) {
  //         emit(LogoutErrorState(err));
  //       },
  //       (res) async {
  //         DatabaseReference userStatusRef =
  //             FirebaseDatabase.instance.ref().child('users_status').child(SharedPreferenceHelper.loadUserData().userID ?? "");
  //         await userStatusRef.update({
  //           'online': false,
  //           'lastSeen': ServerValue.timestamp,
  //         }).then(
  //           (value) {
  //             SharedPreferenceHelper.removeData(key: AppConstants.userToken);
  //             SharedPreferenceHelper.removeData(key: AppConstants.userData);
  //           },
  //         );
  //         emit(LogoutLoadedState());
  //       },
  //     );
  //   } catch (e) {
  //     print(e.toString());
  //     emit(LogoutErrorState("error happened".tr()));
  //   }
  // }
  //
  // Future<void> deleteAcc() async {
  //   try {
  //     emit(DeleteAccLoadingState());
  //     final res = await _authRepository.deleteAccount();
  //
  //     res.fold(
  //       (err) {
  //         emit(DeleteAccErrorState(err));
  //       },
  //       (res) async {
  //         DatabaseReference userStatusRef =
  //             FirebaseDatabase.instance.ref().child('users_status').child(SharedPreferenceHelper.loadUserData().userID ?? "");
  //         await userStatusRef.update({
  //           'online': false,
  //           'lastSeen': ServerValue.timestamp,
  //         }).then(
  //           (value) {
  //             SharedPreferenceHelper.removeData(key: AppConstants.userToken);
  //             SharedPreferenceHelper.removeData(key: AppConstants.userData);
  //           },
  //         );
  //         emit(DeleteAccLoadedState());
  //       },
  //     );
  //   } catch (e) {
  //     print(e.toString());
  //     emit(DeleteAccErrorState("error happened".tr()));
  //   }
  // }
  //
  // Future<void> loginViaGoogle() async {
  //   GoogleSignIn googleSignIn = GoogleSignIn(scopes: const ["email"]);
  //   var user = await googleSignIn.signIn();
  //
  //   if (user != null) {
  //     loginWithSocial(
  //         firstName: user.displayName ?? "",
  //         lastName: "",
  //         email: user.email,
  //         phoneNumber: "",
  //         loginType: "GOOGLE",
  //         socialId: user.id,
  //         userPhoto: user.photoUrl ?? "");
  //   }
  // }
  //
  // Future<void> loginViaApple() async {
  //   final credential = await SignInWithApple.getAppleIDCredential(
  //     scopes: [
  //       AppleIDAuthorizationScopes.email,
  //       AppleIDAuthorizationScopes.fullName,
  //     ],
  //   );
  //
  //   if (credential.userIdentifier != null) {
  //     loginWithSocial(
  //         firstName: credential.givenName ?? "user",
  //         lastName: credential.familyName ?? "",
  //         email: credential.email ?? "",
  //         phoneNumber: "",
  //         loginType: "APPLE",
  //         socialId: credential.userIdentifier ?? "",
  //         userPhoto: "");
  //   }
  // }
}
