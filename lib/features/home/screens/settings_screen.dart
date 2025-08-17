import 'package:AUC.RAK/const/colors.dart';
import 'package:AUC.RAK/const/image_manager.dart';
import 'package:AUC.RAK/features/auth/screens/splash_screen.dart';
import 'package:AUC.RAK/features/home/screens/about_screen.dart';
import 'package:AUC.RAK/features/home/screens/all_my_bids_screen.dart';
import 'package:AUC.RAK/features/home/screens/terms_screen.dart';
import 'package:AUC.RAK/features/home/screens/winning_bids_screen.dart';
import 'package:AUC.RAK/widgets/primary_btn_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../const/app_contants.dart';
import '../../../services/shared_preference.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/screens/login.dart';
import 'dart:ui' as ui;
import '../../auth/widgets/profile_card.dart';
import 'account_details_screen.dart';
import 'favourite_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool isSwitched = false;

  void changeLang(String lang, BuildContext context) {
    context.setLocale(Locale(lang));
    SharedPreferenceHelper.setData(key: AppConstants.userLang, value: lang);

    // Reset selectedAuctions after changing the language

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const SplashScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.white,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(
                      height: 30,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "my_profile".tr(),
                          style: GoogleFonts.alexandria(
                              textStyle: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 18)),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 30,
                    ),
                    Directionality(
                      textDirection: ui.TextDirection.rtl,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        height: 50,
                        width: 200,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            color: ColorManager.white1),
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  changeLang("en", context);
                                  setState(() {});
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 10, horizontal: 10),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(50),
                                      border: Border.all(
                                          color: context.locale.languageCode ==
                                                  "en"
                                              ? ColorManager.sub
                                              : ColorManager.white1),
                                      color: context.locale.languageCode == "en"
                                          ? ColorManager.activeColor
                                          : ColorManager.white1),
                                  child: Center(
                                      child: Text(
                                    "EN",
                                    style: GoogleFonts.alexandria(
                                      textStyle: TextStyle(
                                          color: context.locale.languageCode ==
                                                  "en"
                                              ? ColorManager.white
                                              : ColorManager.grey),
                                    ),
                                  )),
                                ),
                              ),
                            ),
                            const SizedBox(
                              width: 20,
                            ),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  changeLang("ar", context);
                                  setState(() {});
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 10, horizontal: 10),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(50),
                                      border: Border.all(
                                          color: context.locale.languageCode ==
                                                  "ar"
                                              ? ColorManager.sub
                                              : ColorManager.white1),
                                      color: context.locale.languageCode == "ar"
                                          ? ColorManager.activeColor
                                          : ColorManager.white1),
                                  child: Center(
                                      child: Text(
                                    "AR",
                                    style: GoogleFonts.alexandria(
                                      textStyle: TextStyle(
                                          color: context.locale.languageCode ==
                                                  "ar"
                                              ? ColorManager.white
                                              : ColorManager.grey),
                                    ),
                                  )),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Directionality(
                    //   textDirection: ui.TextDirection.rtl,
                    //   child: Row(
                    //     mainAxisAlignment: MainAxisAlignment.center,
                    //     children: [
                    //       InkWell(
                    //         onTap: () {
                    //           changeLang("en", context);
                    //           setState(() {});
                    //         },
                    //         child: Container(
                    //           decoration: BoxDecoration(
                    //               borderRadius: BorderRadius.circular(16),
                    //               color: context.locale.languageCode == "en" ? ColorManager.primaryColor : ColorManager.white),
                    //           padding: const EdgeInsets.all(10),
                    //           child: Text(
                    //             "EN",
                    //             style: GoogleFonts.alexandria(
                    //                 textStyle: TextStyle(color: context.locale.languageCode == "en" ? ColorManager.white : ColorManager.grey)),
                    //           ),
                    //         ),
                    //       ),
                    //       const SizedBox(
                    //         width: 10,
                    //       ),
                    //       InkWell(
                    //         onTap: () {
                    //           changeLang("ar", context);
                    //           setState(() {});
                    //         },
                    //         child: Container(
                    //           decoration: BoxDecoration(
                    //               borderRadius: BorderRadius.circular(16),
                    //               color: context.locale.languageCode == "ar" ? ColorManager.primaryColor : ColorManager.white),
                    //           padding: const EdgeInsets.all(10),
                    //           child: Text(
                    //             "AR",
                    //             style: GoogleFonts.alexandria(
                    //                 textStyle: TextStyle(color: context.locale.languageCode == "ar" ? ColorManager.white : ColorManager.grey)),
                    //           ),
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),
                    const SizedBox(
                      height: 20,
                    ),
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // Row(
                          //   children: [
                          //     Container(
                          //       width: 50,
                          //       height: 50,
                          //       decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ColorManager.primaryColor)),
                          //       child: ClipRRect(
                          //         borderRadius: BorderRadius.circular(50),
                          //         child: CachedNetworkImage(
                          //           imageUrl: SharedPreferenceHelper.loadUserData().userPhoto ?? "",
                          //           fit: BoxFit.fill,
                          //           progressIndicatorBuilder: (context, url, downloadProgress) => Center(
                          //             child: CircularProgressIndicator(
                          //               value: downloadProgress.progress,
                          //             ),
                          //           ),
                          //           errorWidget: (context, url, error) => Image.asset(
                          //             ImageManager.logo,
                          //             fit: BoxFit.cover,
                          //           ),
                          //         ),
                          //       ),
                          //     ),
                          //     const SizedBox(width: 10),
                          //     Expanded(
                          //       child: Text("${"Welcome".tr()}${SharedPreferenceHelper.loadUserData().fName ?? "user"}",
                          //           style: const TextStyle(color: Colors.black, fontSize: 20)),
                          //     ),
                          //   ],
                          // ),
                          Text(
                            "${SharedPreferenceHelper.loadUserData().fName ?? ""} ${SharedPreferenceHelper.loadUserData().lName ?? ""}",
                            style: GoogleFonts.alexandria(
                                textStyle: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 30),
                          // ProfileCardWidget(
                          //     imgPath: ImageManager.nav5E,
                          //     title: 'Notification'.tr(),
                          //     imgColor: UiColor.btnColor,
                          //     onTap: () {
                          //       Navigator.pushNamed(
                          //           context, RouteManager.notificationScreen);
                          //     },
                          //     withBorder: true),
                          if (SharedPreferenceHelper.loadUserData().token !=
                              null)
                            ProfileCardWidget(
                                imgColor: ColorManager.black,
                                iconColor: ColorManager.iconsColor,
                                imgPath: ImageManager.auction,
                                title: 'all_my_bids'.tr(),
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                        const AllMyBidsScreen(),
                                      ));
                                },
                                withBorder: true),
                          if (SharedPreferenceHelper.loadUserData().token !=
                              null)
                            ProfileCardWidget(
                                imgColor: ColorManager.black,
                                iconColor: ColorManager.iconsColor,
                                imgPath: ImageManager.auction,
                                title: 'my_bids'.tr(),
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const WinningBidsScreen(),
                                      ));
                                },
                                withBorder: true),
                          if (SharedPreferenceHelper.loadUserData().token !=
                              null)
                            ProfileCardWidget(
                                imgColor: ColorManager.black,
                                iconColor: ColorManager.black,
                                imgPath: ImageManager.walletProfile,
                                title: 'my_profile'.tr(),
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const AccountDetailsScreen(),
                                      ));
                                },
                                withBorder: true),
                          if (SharedPreferenceHelper.loadUserData().token !=
                              null)
                            ProfileCardWidget(
                                imgColor: ColorManager.black,
                                iconColor: ColorManager.black,
                                imgPath: ImageManager.fav,
                                title: 'my_favourites'.tr(),
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const FavouriteScreen(),
                                      ));
                                },
                                withBorder: true),
                          if (SharedPreferenceHelper.loadUserData().token !=
                              null)
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              height: 70,
                              // decoration: BoxDecoration(border: withBorder ? Border(bottom: BorderSide(color: Colors.black.withOpacity(0.10))) : null),
                              child: Column(
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                          width: 32,
                                          height: 32,
                                          child: Image.asset(
                                              ImageManager.notification,
                                              color: ColorManager.iconsColor,
                                              fit: BoxFit.fill)),
                                      const SizedBox(width: 27.55),
                                      Expanded(
                                        child: Text(
                                          "receive_notifications".tr(),
                                          style: GoogleFonts.alexandria(
                                              textStyle: const TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500)),
                                        ),
                                      ),
                                      FlutterSwitch(
                                        value: isSwitched,
                                        onToggle: (val) {
                                          setState(() {
                                            isSwitched = val;
                                          });
                                        },
                                        activeColor: ColorManager.activeColor,
                                        // Background color when ON
                                        inactiveColor: Colors.grey,
                                        // Background color when OFF
                                        toggleColor: Colors.grey.shade300,
                                        // Toggle button color
                                        width: 50.0,
                                        height: 30.0,
                                        toggleSize: 20.0,
                                      ),
                                    ],
                                  ),
                                  Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                        start: 45, end: 70),
                                    child: Divider(
                                        color: Colors.black.withOpacity(0.10)),
                                  ),
                                ],
                              ),
                            ),
                          if (SharedPreferenceHelper.loadUserData().token !=
                              null)
                            const SizedBox(
                              height: 5,
                            ),
                          // Container(
                          //   padding: const EdgeInsets.symmetric(horizontal: 12),
                          //   height: 50,
                          //   decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.black.withOpacity(0.10)))),
                          //   child: Row(
                          //     crossAxisAlignment: CrossAxisAlignment.center,
                          //     children: [
                          //       SizedBox(
                          //           width: 16,
                          //           height: 16,
                          //           child: Image.asset(ImageManager.notification, color: ColorManager.black, fit: BoxFit.contain)),
                          //       const SizedBox(width: 27.55),
                          //       Expanded(
                          //         child: Text(
                          //           "receive_notifications".tr(),
                          //           style: GoogleFonts.alexandria(
                          //               textStyle: const TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.w600)),
                          //         ),
                          //       ),
                          //       Directionality(
                          //         textDirection: ui.TextDirection.ltr,
                          //         child: Switch(
                          //           value: isSwitched,
                          //           onChanged: (value) {
                          //             setState(() {
                          //               isSwitched = value;
                          //             });
                          //           },
                          //           activeTrackColor: ColorManager.primaryColor.withOpacity(.5),
                          //           activeColor: ColorManager.primaryColor,
                          //           inactiveTrackColor: Colors.grey.shade300,
                          //           inactiveThumbColor: Colors.grey.shade400,
                          //         ),
                          //       )
                          //     ],
                          //   ),
                          // ),
                          // ProfileCardWidget(
                          //     imgColor: UiColor.redColor,
                          //     imgPath: ImageManager.favIcon,
                          //     title: 'Favorites'.tr(),
                          //     onTap: () {
                          //       Navigator.pushNamed(context, RouteManager.favoriteFoodScreen);
                          //     },
                          //     withBorder: true),
                          // ProfileCardWidget(
                          //     imgColor: UiColor.primaryColor,
                          //     imgPath: ImageManager.addressIcon,
                          //     title: 'Addresses'.tr(),
                          //     onTap: () {
                          //       // Navigator.pushNamed(context, RouteManager.addressScreen);
                          //     },
                          //     withBorder: true),
                          // ProfileCardWidget(
                          //     imgPath: ImageManager.creditCard,
                          //     title: 'my credits'.tr(),
                          //     onTap: () {
                          //       Navigator.pushNamed(context, RouteManager.creditsScreen);
                          //     },
                          //     withBorder: true),
                          // ProfileCardWidget(
                          //     imgColor: ColorManager.primaryColor,
                          //     imgPath: ImageManager.languageIcon,
                          //     title: 'Language APP'.tr(),
                          //     onTap: () {
                          //       Navigator.pushNamed(context, RouteManager.chooseLanguageScreen).then((value) {
                          //         setState(() {});
                          //       });
                          //     },
                          //     withBorder: true),
                          // ProfileCardWidget(
                          //     imgColor: null,
                          //     imgPath: ImageManager.appWorkHours,
                          //     title: 'App Working Hours'.tr(),
                          //     onTap: () {
                          //       ModelBtmSheet.showModelBtmSheet(
                          //           child: AppWorkTimeWidget(
                          //               times: HomeCubit.of(context).appWorkingTime),
                          //           context: context,
                          //           initialSize: 0.5);
                          //     },
                          //     withBorder: true),
                          ProfileCardWidget(
                              imgColor: ColorManager.black,
                              iconColor: ColorManager.black,
                              imgPath: ImageManager.about,
                              title: 'about_app'.tr(),
                              onTap: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const AboutScreen(),
                                    ));
                              },
                              withBorder: true),
                          ProfileCardWidget(
                              imgColor: ColorManager.black,
                              iconColor: ColorManager.black,
                              imgPath: ImageManager.terms,
                              title: 'terms_conditions'.tr(),
                              onTap: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const TermsScreen(),
                                    ));
                              },
                              withBorder: true),
                          // ProfileCardWidget(
                          //     imgColor: ColorManager.black,
                          //     iconColor: ColorManager.black,
                          //     imgPath: ImageManager.phoneIcon,
                          //     title: 'contact_us'.tr(),
                          //     onTap: () {
                          //       // Navigator.pushNamed(context, RouteManager.contactUsScreen);
                          //     },
                          //     withBorder: true),
                          // ProfileCardWidget(
                          //     imgColor: UiColor.primaryColor,
                          //     imgPath: ImageManager.rateIcon,
                          //     title: 'Rate App'.tr(),
                          //     onTap: () async {
                          //       // final InAppReview inAppReview = InAppReview.instance;
                          //       //
                          //       // if (await inAppReview.isAvailable()) {
                          //       //   inAppReview.openStoreListing(appStoreId: AppConstants.appAppleStoreId);
                          //       //   // inAppReview.requestReview();
                          //       // }
                          //     },
                          //     withBorder: true),

                          SharedPreferenceHelper.loadUserData().token != null
                              ? ProfileCardWidget(
                                  imgColor: ColorManager.black,
                                  iconColor: ColorManager.redColor,
                                  imgPath: ImageManager.logout,
                                  title: 'sign_out'.tr(),
                                  onTap: () {
                                    showModalBottomSheet(
                                      backgroundColor: ColorManager.white,
                                      context: context,
                                      builder: (context) {
                                        return Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const SizedBox(
                                              height: 20,
                                            ),
                                            Image.asset(
                                              ImageManager.logo,
                                              width: double.infinity,
                                              height: 100,
                                            ),
                                            const SizedBox(
                                              height: 20,
                                            ),
                                            Text("sign_out_warning".tr()),
                                            const SizedBox(
                                              height: 20,
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(16),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                      child: PrimaryBtn(
                                                          onTap: () async{
                                                            AuthCubit.of(context)
                                                                .logout(
                                                                    context);

                                                            // destroy all data in shared pref
                                                            SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
                                                            sharedPreferences.clear();


                                                            Navigator.of(context)
                                                                .pushAndRemoveUntil(MaterialPageRoute(
                                                              builder: (context) => const LoginScreen(),
                                                            ),
                                                                  (route) => false,
                                                            );

                                                          },
                                                          borderRadius: 12,
                                                          color: Colors
                                                              .transparent,
                                                          textColor:
                                                              ColorManager
                                                                  .primaryColor,
                                                          title: "yes".tr())),
                                                  const SizedBox(
                                                    width: 10,
                                                  ),
                                                  Expanded(
                                                      child: PrimaryBtn(
                                                          onTap: () {
                                                            Navigator.pop(
                                                                context);
                                                          },
                                                          color: ColorManager
                                                              .activeColor,
                                                          title: "no".tr())),
                                                ],
                                              ),
                                            )
                                          ],
                                        );
                                      },
                                    );
                                    // showQuestionDialog(
                                    //     context: context,
                                    //     title: "sign_out_warning".tr(),
                                    //     onTap: () {
                                    //       AuthCubit.of(context).logout(context);
                                    //       // AuthCubit.of(context).logout();
                                    //       // Navigator.pushNamedAndRemoveUntil(context, RouteManager.phoneLoginScreen, (route) => false);
                                    //     });
                                  },
                                  withBorder: true)
                              : ProfileCardWidget(
                                  imgColor: ColorManager.black,
                                  iconColor: ColorManager.redColor,
                                  imgPath: ImageManager.logout,
                                  title: 'login'.tr(),
                                  onTap: () {
                                    Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const LoginScreen(),
                                        ));
                                  },
                                  withBorder: true),
                          if (SharedPreferenceHelper.loadUserData().token !=
                              null)
                            ProfileCardWidget(
                                imgColor: ColorManager.black,
                                iconColor: ColorManager.redColor,
                                imgPath: ImageManager.removeUser,
                                title: 'delete_acc'.tr(),
                                onTap: () {
                                  showModalBottomSheet(
                                    backgroundColor: ColorManager.white,
                                    context: context,
                                    builder: (context) {
                                      return Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const SizedBox(
                                            height: 20,
                                          ),
                                          Image.asset(
                                            ImageManager.logo,
                                            width: double.infinity,
                                            height: 100,
                                          ),
                                          const SizedBox(
                                            height: 20,
                                          ),
                                          Text("delete_acc_warning".tr()),
                                          const SizedBox(
                                            height: 20,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(16),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                    child: PrimaryBtn(
                                                        onTap: () {
                                                          AuthCubit.of(context)
                                                              .deleteAcc(
                                                                  context);
                                                        },
                                                        borderRadius: 12,
                                                        color:
                                                            Colors.transparent,
                                                        textColor: ColorManager
                                                            .primaryColor,
                                                        title: "yes".tr())),
                                                const SizedBox(
                                                  width: 10,
                                                ),
                                                Expanded(
                                                    child: PrimaryBtn(
                                                        onTap: () {
                                                          Navigator.pop(
                                                              context);
                                                        },
                                                        color: ColorManager
                                                            .activeColor,
                                                        title: "no".tr())),
                                              ],
                                            ),
                                          )
                                        ],
                                      );
                                    },
                                  );
                                  // showQuestionDialog(
                                  //     context: context,
                                  //     title: "delete_acc_warning".tr(),
                                  //     onTap: () {
                                  //       AuthCubit.of(context).deleteAcc(context);
                                  //     });
                                },
                                withBorder: true),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
