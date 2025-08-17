import 'dart:convert';

import 'package:AUC.RAK/features/home/screens/product_details_screen.dart';
import 'package:AUC.RAK/services/shared_preference.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'const/app_contants.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/home/cubit/home_cubit.dart';
import 'features/home/models/auction_in_home_model.dart';
import 'firebase_options.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_links/app_links.dart';
import 'helper/dio_helper.dart';
import 'package:country_picker/country_picker.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await SharedPreferenceHelper.init();
  timeago.setLocaleMessages('ar', timeago.ArMessages());
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('ar'),
      startLocale: Locale(SharedPreferenceHelper.getData(key: AppConstants.userLang) ?? "ar"),
      child: const MyApp(),
    ),
  );
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    DioHelper.init();
    _initDeepLinking();
    super.initState();
  }

  late final AppLinks _appLinks;

  Future<void> _initDeepLinking() async {
    _appLinks = AppLinks();

    // Listen for incoming deep links when the app is running
    _appLinks.uriLinkStream.listen((Uri? uri) {
      if (uri != null) {
        _handleDeepLink(uri);
      }
    });

    // Check for deep link when the app is launched from a cold start
    Uri? initialUri = await _appLinks.getInitialLink();
    if (initialUri != null) {
      _handleDeepLink(initialUri);
    }
  }

  AuctionData? parseAuctionFromDeepLink(String deepLink) {
    try {
      Uri uri = Uri.parse(deepLink);

      String? encodedData = uri.queryParameters['data'];
      if (encodedData == null || encodedData.isEmpty) return null;

      // Ensure proper Base64 padding before decoding
      String normalizedEncodedData = base64.normalize(encodedData);

      // Decode Base64 to JSON string
      String jsonString = utf8.decode(base64Decode(normalizedEncodedData));

      // Convert JSON string to DoctorsModel
      return AuctionData.fromJson(jsonDecode(jsonString));
    } catch (e) {
      print("Error parsing deep link: $e");
      return null;
    }
  }

  void _handleDeepLink(Uri uri) {
    print("Received deep link: $uri");
    AuctionData? auction = parseAuctionFromDeepLink(uri.toString());
    print("parseDoctorFromDeepLink: $auction");

    if (auction != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.push(navigatorKey.currentState!.context, MaterialPageRoute(builder: (context) => ProductDetailsScreen(auctionData: auction)));
      });
    }

    // if (uri.pathSegments.length == 2 && uri.pathSegments.first == 'Post') {
    //   String postId = uri.pathSegments[1];
    //   print("Navigating to PostScreen with postId: $postId");
    //
    //   // Trigger navigation
    //   WidgetsBinding.instance.addPostFrameCallback((_) {
    //     Navigator.push(
    //       navigatorKey.currentState!.context,
    //       MaterialPageRoute(
    //         builder: (context) => PostScreen(
    //           postID: postId,
    //         ),
    //       ),
    //     );
    //   });
    // } else if (uri.pathSegments.length == 2 && uri.pathSegments.first == 'Group') {
    //   String groupId = uri.pathSegments[1];
    //   WidgetsBinding.instance.addPostFrameCallback((_) {
    //     Navigator.pushNamed(
    //       navigatorKey.currentState!.context,
    //       RouteManager.groupScreen,
    //       arguments: {
    //         "groupId": groupId,
    //       },
    //     );
    //   });
    // } else if (page != null) {
    //   WidgetsBinding.instance.addPostFrameCallback((_) {
    //     Navigator.pushNamed(
    //       navigatorKey.currentState!.context,
    //       RouteManager.pageScreen,
    //       arguments: {
    //         "page": page,
    //       },
    //     );
    //   });
    // } else if (doctor != null) {
    //   WidgetsBinding.instance.addPostFrameCallback((_) {
    //     Navigator.push(
    //         navigatorKey.currentState!.context,
    //         MaterialPageRoute(
    //           builder: (context) => DoctorDetailsConsultingScreen(doctorDetailsModel: doctor),
    //         ));
    //   });
    // }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthCubit()),
        BlocProvider(create: (context) => HomeCubit()),
      ],
      child: SafeArea(
        top: false,
        bottom: true,
        left: false,
        right: false,
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'AUC.RAK',
              localizationsDelegates: [
                ...context.localizationDelegates,
                CountryLocalizations.delegate,
                // MonthYearPickerLocalizations.delegate
              ],
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              // onGenerateRoute: (settings) => RouteManager.generateRoute(settings),
              navigatorKey: navigatorKey,
              // initialRoute: RouteManager.splashScreen,
              theme: ThemeData(
                primarySwatch: Colors.blue,
                visualDensity: VisualDensity.adaptivePlatformDensity,
                textTheme: context.locale == const Locale("en") ? GoogleFonts.poppinsTextTheme() : GoogleFonts.alexandriaTextTheme(),
              ),
              home: const SplashScreen(),
            );
          },
        ),
      ),
    );
  }
}
