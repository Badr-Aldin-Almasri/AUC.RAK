import 'dart:io';
import 'package:AUC.RAK/const/colors.dart';
import 'package:AUC.RAK/features/home/screens/products_screen.dart';
import 'package:AUC.RAK/features/home/screens/settings_screen.dart';
import 'package:AUC.RAK/services/shared_preference.dart';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

import '../../../const/image_manager.dart';
import '../../../widgets/primary_btn_widget.dart';
import 'my_bids_screen.dart';

final PersistentTabController controller =
    PersistentTabController(initialIndex: 0);

class TemplateScreen extends StatefulWidget {
  const TemplateScreen({super.key});

  @override
  State<TemplateScreen> createState() => _TemplateScreenState();
}

class _TemplateScreenState extends State<TemplateScreen> {
  var buildScreens = [
    const ProductsScreen(),
    if (SharedPreferenceHelper.loadUserData().token != null)
      const MyBidsScreen(),
    const SettingsScreen(),
  ];

  void changeCurrentIndex(index) {
    setState(() {
      currentIndex = index;
    });
  }

  int currentIndex = 0;
  final List<String> iconPaths = [
    ImageManager.homeHome,
    if (SharedPreferenceHelper.loadUserData().token != null)
      ImageManager.auction,
    ImageManager.userHome,
  ];
  final List<String> pathNames = [
    "home".tr(),
    if (SharedPreferenceHelper.loadUserData().token != null) "my_bids".tr(),
    "account".tr(),
  ];

  // List<PersistentBottomNavBarItem> _navBarsItems(context) {
  //   return [
  //     PersistentBottomNavBarItem(
  //       icon: Image.asset(
  //         ImageManager.home,
  //         color: ColorManager.thirdColor,
  //       ),
  //       title: "Home".tr(),
  //       contentPadding: 0,
  //       inactiveIcon: Image.asset(
  //         ImageManager.home,
  //         color: ColorManager.sub,
  //       ),
  //       textStyle: const TextStyle(color: ColorManager.primaryColor, fontSize: 12),
  //       activeColorSecondary: ColorManager.thirdColor,
  //       inactiveColorSecondary: ColorManager.sub,
  //       activeColorPrimary: ColorManager.thirdColor,
  //       inactiveColorPrimary: ColorManager.sub,
  //     ),
  //     // PersistentBottomNavBarItem(
  //     //   icon: BlocListener<OrderCubit,OrderStates>(
  //     //     listener: (context, state) {
  //     //       if(state is AddOrderLoadedState){
  //     //         CartCubit.of(context).getCartCount();
  //     //       }
  //     //     },
  //     //     child: Badge(label: Text("${CartCubit.of(context).cartCount}"),isLabelVisible: CartCubit.of(context).cartCount > 0,child: Image.asset(ImageManager.cartIcon , width: 25, height: 25, color: UiColor.btnColor,))
  //     //
  //     //   ),
  //     //   title: "Cart".tr(),
  //     //   textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
  //     //   activeColorSecondary: Colors.white,
  //     //   inactiveColorSecondary: UiColor.btnColor,
  //     //   activeColorPrimary: UiColor.greyOnBlackColor,
  //     //   inactiveColorPrimary: Colors.white,
  //     // ),
  //     PersistentBottomNavBarItem(
  //       inactiveIcon: Image.asset(
  //         ImageManager.logo,
  //         color: ColorManager.sub,
  //       ),
  //       icon: Image.asset(
  //         ImageManager.logo,
  //         color: ColorManager.thirdColor,
  //       ),
  //       contentPadding: 0,
  //       title: "Settings".tr(),
  //       textStyle: const TextStyle(color: ColorManager.thirdColor, fontSize: 14),
  //       activeColorSecondary: ColorManager.thirdColor,
  //       inactiveColorSecondary: ColorManager.sub,
  //       activeColorPrimary: ColorManager.thirdColor,
  //       inactiveColorPrimary: ColorManager.sub,
  //     ),
  //   ];
  // }

  @override
  void initState() {
    controller.jumpToTab(0);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: WillPopScope(
        onWillPop: () async {
          bool? shouldExit = await showModalBottomSheet<bool>(
            backgroundColor: ColorManager.white,
            context: context,
            builder: (context) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 20),
                  Image.asset(
                    ImageManager.logo,
                    width: double.infinity,
                    height: 100,
                  ),
                  const SizedBox(height: 20),
                  Text("are_you_want_to_exit_app".tr()),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: PrimaryBtn(
                            onTap: () {
                              Navigator.pop(
                                  context, true); // Return true to exit
                            },
                            borderRadius: 12,
                            color: Colors.transparent,
                            textColor: ColorManager.primaryColor,
                            title: "yes".tr(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PrimaryBtn(
                            color: ColorManager.activeColor,
                            onTap: () {
                              Navigator.pop(
                                  context, false); // Return false to stay
                            },
                            title: "no".tr(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );

          if (shouldExit == true) {
            // Properly exit the app
            if (Platform.isAndroid) {
              exit(0); // Closes the app properly on Android
            } else if (Platform.isIOS) {
              exit(0); // Force closes the app on iOS
            }
          }

          return shouldExit ?? false; // Prevent accidental exits
        },
        child: buildScreens[currentIndex],
      ),
      bottomNavigationBar: AnimatedBottomNavigationBar.builder(
        itemCount: iconPaths.length,
        tabBuilder: (int index, bool isActive) {
          return Column(
            children: [
              Image.asset(
                width: 25,
                height: 25,
                iconPaths[index],
                fit: BoxFit.contain,
                color: isActive ? ColorManager.activeColor : Colors.grey,
              ),
              Text(
                pathNames[index],
                style: GoogleFonts.alexandria(
                    textStyle: TextStyle(
                        color:
                            isActive ? ColorManager.activeColor : Colors.grey,
                        fontSize: 12)),
              )
            ],
          );
        },
        activeIndex: currentIndex,
        gapLocation: GapLocation.none,
        notchSmoothness: NotchSmoothness.verySmoothEdge,
        leftCornerRadius: 10,
        rightCornerRadius: 10,
        backgroundColor: ColorManager.white,
        elevation: 0,
        onTap: (index) {
          changeCurrentIndex(index);
        },
      ),
    );
  }
}
