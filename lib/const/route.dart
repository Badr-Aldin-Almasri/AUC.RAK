// import 'dart:developer';
// import 'package:flutter/material.dart';
//
// class RouteManager {
//   static const String aboutAppScreen = '/AboutAppScreen';
//   static const String termsScreen = '/TermsScreen';
//   static const String addNewAddressScreen = '/AddNewAddressScreen';
//   static const String addressScreen = '/AddressScreen';
//   static const String categoryScreen = '/CategoryScreen';
//   static const String foodCartScreen = '/CartScreen';
//   static const String categoryDetailsScreen = '/CategoryDetailsScreen';
//   static const String chooseLanguageScreen = '/ChooseLanguageScreen';
//   static const String contactUsScreen = '/ContactUsScreen';
//   static const String editProfileScreen = '/EditProfileScreen';
//   static const String emptyStateScreen = '/EmptyStateScreen';
//   static const String favoriteScreen = '/FavoriteScreen';
//   static const String filterCategoryScreen = '/FilterCategoryScreen';
//   static const String filterPriceScreen = '/FilterPriceScreen';
//   static const String filterScreen = '/FilterScreen';
//   static const String forgetPasswordScreen = '/ForgetPasswordScreen';
//   static const String homeScreen = '/HomeScreen';
//   static const String loginScreen = '/LoginScreen';
//   static const String myOrderScreen = '/MyOrderScreen';
//   static const String noInternetScreen = '/NoInternetScreen';
//   static const String phoneLoginScreen = '/PhoneLoginScreen';
//   static const String superMarketProductDetailsScreen =
//       '/SuperMarketProductDetailsScreen';
//   static const String foodProductDetailsScreen = '/FoodProductDetailsScreen';
//   static const String profileLanguageScreen = '/ProfileLanguageScreen';
//   static const String profileSecScreen = '/ProfileSecScreen';
//   static const String foodProfileSecScreen = '/FoodProfileSecScreen';
//   static const String ratingDriverScreen = '/RatingDriverScreen';
//   static const String resetPasswordScreen = '/ResetPasswordScreen';
//   static const String editProfileFoodScreen = '/EditProfileFoodScreen';
//   static const String searchScreen = '/SearchScreen';
//   static const String signUpScreen = '/SignUpScreen';
//   static const String splashScreen = '/';
//   static const String templateScreen = '/TemplateScreen';
//   static const String thankYouScreen = '/ThankYouScreen';
//   static const String verifyAccountScreen = '/VerifyAccountScreen';
//   static const String templateFoodScreen = '/TemplateFoodScreen';
//   static const String foodThankYouScreen = '/FoodThankYouScreen';
//   static const String restaurantDetailsScreen = '/RestaurantDetailsScreen';
//   static const String searchFoodScreen = '/SearchFoodScreen';
//   static const String favoriteFoodScreen = '/FavoriteFoodScreen';
//   static const String myOrderFoodScreen = '/MyOrderFoodScreen';
//   static const String categoryFoodScreen = '/CategoryFoodScreen';
//   static const String verifyForgetPasswordScreen =
//       '/VerifyForgetPasswordScreen';
//   static const String orderDetailsFoodScreen = '/OrderDetailsFoodScreen';
//   static const String orderDetailsScreen = '/OrderDetailsScreen';
//   static const String locationPermissionDeniedScreen =
//       '/LocationPermissionDeniedScreen';
//   static const String verifyUpdatedPhoneScreen = '/VerifyUpdatedPhoneScreen';
//   static const String filterResultScreen = '/FilterResultScreen';
//   static const String basketScreen = '/BasketScreen';
//   static const String expressScreen = '/ExpressScreen';
//   static const String orderMapScreen = '/OrderMapScreen';
//   static const String notificationScreen = '/NotificationScreen';
//   static const String selectLocationScreen = '/SelectLocationScreen';
//   static const String myFastOrdersScreen = '/MyFastOrdersScreen';
//   static const String expressNavigationScreen = '/ExpressNavigationScreen';
//   static const String expressThankYouScreen = '/ExpressThankYouScreen';
//   static const String subCategoryDetailsScreen = '/SubcategoryDetailsScreen';
//   static const String sectionDetailsScreen = '/SectionDetailsScreen';
//   static const String creditsScreen = '/CreditsScreen';
//   static const String pickLocationScreen = '/PickLocationScreen';
//
//   static Route<dynamic> generateRoute(RouteSettings settings) {
//     log("Route Name:${settings.name}");
//     log("Route arg:${settings.arguments}");
//
//     switch (settings.name) {
//       case splashScreen:
//         return MaterialPageRoute(
//           builder: (context) => const SplashScreen(),
//         );
//       case loginScreen:
//         return MaterialPageRoute(
//           builder: (context) => const LoginScreen(),
//         );
//       case signUpScreen:
//         return MaterialPageRoute(
//           builder: (context) => const SignUpScreen(),
//         );
//       case forgetPasswordScreen:
//         return MaterialPageRoute(
//           builder: (context) => const ForgetPasswordScreen(),
//         );
//       case phoneLoginScreen:
//         return MaterialPageRoute(
//           builder: (context) =>
//               PhoneLoginScreen(isNavigateBack: settings.arguments as bool),
//         );
//
//       case templateFoodScreen:
//         return MaterialPageRoute(
//           builder: (context) => const FoodNavigationScreen(),
//         );
//       case verifyAccountScreen:
//         return MaterialPageRoute(
//           builder: (context) =>
//               VerifyAccountScreen(userModel: settings.arguments as UserModel),
//         );
//       case aboutAppScreen:
//         return MaterialPageRoute(
//           builder: (context) => const AboutAppScreen(),
//         );
//       case termsScreen:
//         return MaterialPageRoute(
//           builder: (context) => const TermsScreen(),
//         );
//       case addNewAddressScreen:
//         return MaterialPageRoute(
//           builder: (context) => const AddNewAddressScreen(),
//         );
//       case addressScreen:
//         return MaterialPageRoute(
//           builder: (context) => const AddressScreen(),
//         );
//       // case categoryScreen:
//       //   return MaterialPageRoute(
//       //     builder: (context) =>
//       //         CategoryScreen(categoryId: settings.arguments as int),
//       //   );
//
//       case chooseLanguageScreen:
//         return MaterialPageRoute(
//           builder: (context) => const ChooseLanguageScreen(),
//         );
//       case contactUsScreen:
//         return MaterialPageRoute(
//           builder: (context) => const ContactUsScreen(),
//         );
//       case editProfileScreen:
//         return MaterialPageRoute(
//           builder: (context) => const EditProfileScreen(),
//         );
//       case favoriteScreen:
//         return MaterialPageRoute(
//           builder: (context) => const FavoriteScreen(),
//         );
//       case filterCategoryScreen:
//         return MaterialPageRoute(
//           builder: (context) => const FilterCategoryScreen(),
//         );
//       case filterPriceScreen:
//         return MaterialPageRoute(
//           builder: (context) => const FilterPriceScreen(),
//         );
//       case filterScreen:
//         return MaterialPageRoute(
//           builder: (context) => const FilterScreen(),
//         );
//       case homeScreen:
//         return MaterialPageRoute(
//           builder: (context) => const HomeScreen(),
//         );
//
//       case myOrderFoodScreen:
//         return MaterialPageRoute(
//           builder: (context) => const MyOrderFoodScreen(),
//         );
//       case noInternetScreen:
//         return MaterialPageRoute(
//           builder: (context) => const NoInternetScreen(),
//         );
//       case superMarketProductDetailsScreen:
//         return MaterialPageRoute(
//           builder: (context) => SuperMarketProductDetailsScreen(
//             productModel: (settings.arguments as Map)["product"],
//
//           ),
//         );
//
//       case profileLanguageScreen:
//         return MaterialPageRoute(
//           builder: (context) => const ProfileLanguageScreen(),
//         );
//       case profileSecScreen:
//         return MaterialPageRoute(
//           builder: (context) => const ProfileSecScreen(),
//         );
//       case foodProfileSecScreen:
//         return MaterialPageRoute(
//           builder: (context) => const FoodProfileSecScreen(),
//         );
//       case ratingDriverScreen:
//         return MaterialPageRoute(
//           builder: (context) => const RatingDriverScreen(),
//         );
//       case editProfileFoodScreen:
//         return MaterialPageRoute(
//           builder: (context) => const EditProfileFoodScreen(),
//         );
//       case searchScreen:
//         return MaterialPageRoute(
//           builder: (context) => const SearchScreen(),
//         );
//
//
//       case foodThankYouScreen:
//         return MaterialPageRoute(
//           builder: (context) => const FoodThankYouScreen(),
//         );
//       case RouteManager.restaurantDetailsScreen:
//         return MaterialPageRoute(
//           builder: (context) => RestaurantDetailsScreen(
//             args: settings.arguments as Map,
//           ),
//         );
//       case RouteManager.searchFoodScreen:
//         return MaterialPageRoute(
//           builder: (context) => const SearchFoodScreen(),
//         );
//       case RouteManager.favoriteFoodScreen:
//         return MaterialPageRoute(
//           builder: (context) => const FavoriteFoodScreen(),
//         );
//       case RouteManager.categoryFoodScreen:
//         return MaterialPageRoute(
//           builder: (context) => CategoryFoodScreen(
//               mainCategoryModel: settings.arguments as MainCategoryModel),
//         );
//
//       case RouteManager.orderDetailsFoodScreen:
//         return MaterialPageRoute(
//           builder: (context) => OrderDetailsFoodScreen(
//               orderModel: settings.arguments as OrderModel),
//         );
//
//       case RouteManager.foodCartScreen:
//         return MaterialPageRoute(
//           builder: (context) =>
//               CartScreen(isNavigate: settings.arguments as bool),
//         );
//       case RouteManager.locationPermissionDeniedScreen:
//         return MaterialPageRoute(
//           builder: (context) => const LocationPermissionDeniedScreen(),
//         );
//       case RouteManager.categoryDetailsScreen:
//         return MaterialPageRoute(
//           builder: (context) => CategoryDetailsScreen(
//               mainCategoryModel: settings.arguments as MainCategoryModel),
//         );
//       case RouteManager.filterResultScreen:
//         return MaterialPageRoute(
//           builder: (context) => FilterResultScreen(
//               args: settings.arguments as Map<String, dynamic>),
//         );
//       case RouteManager.basketScreen:
//         return MaterialPageRoute(
//           builder: (context) =>
//               BasketScreen(isNavigate: settings.arguments as bool),
//         );
//
//
//       case RouteManager.notificationScreen:
//         return MaterialPageRoute(
//           builder: (context) => const NotificationsScreen(),
//         );
//       case RouteManager.selectLocationScreen:
//         return MaterialPageRoute(
//           builder: (context) => const SelectLocationScreen(),
//         );
//
//       case RouteManager.sectionDetailsScreen:
//         return MaterialPageRoute(
//           builder: (context) => SectionDetailsScreen(
//               sectionInSuperMarketModel:
//                   settings.arguments as SectionInSuperMarketModel),
//         );
//       case RouteManager.subCategoryDetailsScreen:
//         return MaterialPageRoute(
//           builder: (context) => SubCategoryDetailsScreen(
//               subCategoryInSuperMarketModel:
//                   settings.arguments as SubCategoryInSuperMarketModel),
//         );
//       case RouteManager.creditsScreen:
//         return MaterialPageRoute(
//           builder: (context) => const CreditsScreen(),
//         );
//       default:
//         return MaterialPageRoute(
//             builder: (context) => Scaffold(
//                   body: Center(
//                     child: Text("no path for ${settings.name}"),
//                   ),
//                 ));
//     }
//   }
// }
