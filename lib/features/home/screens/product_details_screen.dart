import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:AUC.RAK/const/colors.dart';
import 'package:AUC.RAK/const/image_manager.dart';
import 'package:AUC.RAK/features/home/cubit/home_states.dart';
import 'package:AUC.RAK/services/shared_preference.dart';
import 'package:AUC.RAK/widgets/primary_btn_widget.dart';
import 'package:AUC.RAK/widgets/spin_kit.dart';
import 'package:AUC.RAK/widgets/video_preview.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:readmore/readmore.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../../../helper/app_endpoints.dart';
import '../../../widgets/details_slider.dart';
import '../../../widgets/pin_dialog.dart';
import '../cubit/home_cubit.dart';
import '../models/auction_in_home_model.dart';
import '../models/bid_model.dart';
import '../models/bidder_model.dart';

class ProductDetailsScreen extends StatefulWidget {
  final AuctionData auctionData;

  const ProductDetailsScreen({super.key, required this.auctionData});

  @override
  ProductDetailsScreenState createState() => ProductDetailsScreenState();
}

class ProductDetailsScreenState extends State<ProductDetailsScreen> {
  late Timer timer;
  Duration remainingTimes = Duration.zero;
  bool isFastBidLoading = false;
  bool isBidLoading = false;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  TextEditingController? bidController;
  FocusNode bidFocusNode = FocusNode();

  String _formatDuration(Duration duration) {
    // if (duration.isNegative) {
    //   return "auction_is_over".tr();
    // }

    int days = duration.inDays;
    int hours = duration.inHours % 24;
    int minutes = duration.inMinutes % 60;
    int seconds = duration.inSeconds % 60;

    return "$days ${"d".tr()} $hours ${"h".tr()} $minutes ${"m".tr()} $seconds ${"s".tr()}";
  }

  void _startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      DateTime auctionEndTime = (HomeCubit.of(context).auctionDetailsModel!.data![0].auctionEndDate!);
      Duration timeLeft = auctionEndTime.difference(DateTime.now());
      remainingTimes = timeLeft;

      setState(() {}); // Update UI
    });
  }

  final NumberFormat formatter = NumberFormat('#,##0', 'ar');

  void launchGoogleMaps(String lat, String lng) async {
    var url = 'google.navigation:q=${lat.toString()},${lng.toString()}';
    var fallbackUrl = 'https://www.google.com/maps/search/?api=1&query=${lat.toString()},${lng.toString()}';
    try {
      bool launched = await launchUrl(Uri.parse(url));
      if (!launched) {
        await launchUrl(Uri.parse(fallbackUrl));
      }
    } catch (e) {
      await launchUrl(Uri.parse(fallbackUrl));
    }
  }

  void launchWaze(String lat, String lng) async {
    var url = 'waze://?ll=${lat.toString()},${lng.toString()}';
    var fallbackUrl = 'https://waze.com/ul?ll=${lat.toString()},${lng.toString()}&navigate=yes';
    try {
      bool launched = await launchUrl(Uri.parse(url));
      if (!launched) {
        await launchUrl(Uri.parse(fallbackUrl));
      }
    } catch (e) {
      await launchUrl(Uri.parse(fallbackUrl));
    }
  }

  void openFullScreenImage(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.zero,
          child: FullScreenSlider(images: HomeCubit.of(context).auctionDetailsModel?.data?[0].images ?? [], initialIndex: index),
        );
      },
    );
  }

  String formatDateTime(int date) {
    DateTime? finalDate;
    finalDate = DateTime.fromMillisecondsSinceEpoch(date);

    return DateFormat('EEEE, d MMMM y').format(finalDate);
  }

  String formatDateTimeOnly(int date) {
    DateTime? finalDate;
    finalDate = DateTime.fromMillisecondsSinceEpoch(date);

    return DateFormat('hh:mm a').format(finalDate);
  }

  @override
  void initState() {
    HomeCubit.of(context).getAuctionVideos(auctionID: widget.auctionData.auctionID.toString());
    HomeCubit.of(context).getAuctionDetails((widget.auctionData.auctionID ?? 0).toString()).then((value) {
      HomeCubit.of(context).bid = num.parse(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionPrice ?? "0");
      HomeCubit.of(context).increment = num.parse(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionMinIncrement ?? "0");
      bidController = TextEditingController(text: formatter.format(double.tryParse(HomeCubit.of(context).auctionDetailsModel?.data?[0].maxAuctionPriceFromBidders?.replaceAll(',', '') ?? "0") ?? 0));
      _startTimer();
    });

    super.initState();
  }

  String lastTimeUpdate = "";

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseDatabase.instance.ref('auctionTime').onValue,
      builder: (context, asyncSnapshota) {
        final data = asyncSnapshota.data?.snapshot.value;
        if (data != lastTimeUpdate) {
          lastTimeUpdate = data.toString();
          HomeCubit.of(context).getAuctionDetails((widget.auctionData.auctionID ?? 0).toString());
        }
        return Scaffold(
          backgroundColor: ColorManager.white1,
          appBar: AppBar(
            surfaceTintColor: ColorManager.white,
            shadowColor: ColorManager.white,
            elevation: 0,
            backgroundColor: ColorManager.white1,
            centerTitle: true,
            title: Text(
              'auction_details'.tr(),
              style: GoogleFonts.alexandria(textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ),
            leading: IconButton(icon: const Icon(Icons.arrow_back_ios), onPressed: () => Navigator.pop(context)),
          ),
          body: SafeArea(
            child: BlocBuilder<HomeCubit, HomeStates>(
              builder: (context, state) {
                if (state is GetAuctionDetailsLoadingState) {
                  return const Center(child: CircularProgressIndicator());
                } else {
                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              CarouselSlider(
                                options: CarouselOptions(
                                  height: 300,
                                  viewportFraction: 1,
                                  onPageChanged: (index, reason) {
                                    setState(() {
                                      HomeCubit.of(context).auctionDetailsModel?.data?[0].currentIndex = index;
                                    });
                                  },
                                  autoPlay: true,
                                ),
                                items: [
                                  ...List.generate(
                                    HomeCubit.of(context).auctionDetailsModel?.data?[0].images?.length ?? 0,
                                    (index) => GestureDetector(
                                      onTap: () => openFullScreenImage(index),
                                      child: Stack(
                                        // Wrap image inside Stack
                                        alignment: Alignment.bottomCenter,
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(10),
                                            child: CachedNetworkImage(
                                              width: MediaQuery.of(context).size.width * .90,
                                              height: 300,
                                              imageUrl: "${AppEndpoints.baseImageUrl}${HomeCubit.of(context).auctionDetailsModel?.data?[0].images?[index].imageURL ?? ""}",
                                              fit: BoxFit.cover,
                                              placeholder: (context, url) => Shimmer.fromColors(
                                                baseColor: Colors.grey.shade300,
                                                highlightColor: Colors.grey.shade100,
                                                child: Container(height: 120, color: Colors.grey.shade100),
                                              ),
                                              errorWidget: (context, url, error) => const Icon(Icons.image_not_supported, size: 50),
                                            ),
                                          ),
                                          Positioned(
                                            bottom: 20, // Keep dots within image
                                            child: AnimatedSmoothIndicator(
                                              activeIndex: HomeCubit.of(context).auctionDetailsModel?.data?[0].currentIndex ?? 0,
                                              count: HomeCubit.of(context).auctionDetailsModel?.data?[0].images?.length ?? 0,
                                              effect: const WormEffect(activeDotColor: ColorManager.blueBlackColor, dotHeight: 10, dotWidth: 10),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (SharedPreferenceHelper.loadUserData().token != null)
                                PositionedDirectional(
                                  top: 7,
                                  end: 5,
                                  child: Column(
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          setState(() {
                                            if (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionFav == "NO") {
                                              setState(() {
                                                HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionFav = "YES";
                                              });
                                              HomeCubit.of(context).addAuctionToFav((HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString());
                                            } else {
                                              setState(() {
                                                HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionFav = "NO";
                                              });
                                              HomeCubit.of(context).removeAuctionFromFav((HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString());
                                            }
                                          });
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(5),
                                          decoration: BoxDecoration(shape: BoxShape.circle, color: ColorManager.sub.withOpacity(.05)),
                                          child: Center(
                                            child: Icon(
                                              HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionFav == "YES" ? Icons.favorite_outlined : Icons.favorite_border_outlined,
                                              size: 24,
                                              color: HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionFav == "YES" ? ColorManager.redColor : Colors.black,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      InkWell(
                                        onTap: () {
                                          HomeCubit.of(context).shareAuction(auction: HomeCubit.of(context).auctionDetailsModel!.data![0]);
                                          // Share.share("https://codevance.org/AUCRAC/Users/Auction/${(item?.auctionID ?? 0).toString()}");
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(5),
                                          decoration: BoxDecoration(shape: BoxShape.circle, color: ColorManager.sub.withOpacity(.05)),
                                          child: const Center(child: Icon(Icons.share_outlined, size: 24, color: ColorManager.blueBlackColor)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          BlocBuilder<HomeCubit, HomeStates>(
                            builder: (context, state) {
                              if (state is GetAuctionVideosLoadingState) {
                                return const Center(child: CircularProgressIndicator());
                              } else if (state is GetAuctionVideosErrorState) {
                                return Center(child: Text(state.error));
                              } else {
                                if (HomeCubit.of(context).listOfAuctionVideosInfoModel.isEmpty) {
                                  return const SizedBox();
                                } else {
                                  return const AuctionVideoCarousel();
                                }
                              }
                            },
                          ),

                          // Stack(
                          //   children: [
                          //     CarouselSlider(
                          //         options: CarouselOptions(
                          //           height: 120,
                          //           viewportFraction: 1,
                          //           onPageChanged: (index, reason) {
                          //             setState(() {
                          //               HomeCubit.of(context)
                          //                   .auctionDetailsModel
                          //                   ?.data?[0]
                          //                   .currentIndex = index;
                          //             });
                          //           },
                          //           autoPlay: true,
                          //         ),
                          //         items: [
                          //           ...List.generate(
                          //             HomeCubit.of(context)
                          //                 .auctionDetailsModel
                          //                 ?.data?[0]
                          //                 .images
                          //                 ?.length ??
                          //                 0,
                          //                 (index) => GestureDetector(
                          //               onTap: () => openFullScreenImage(index),
                          //               child: Stack(
                          //                 // Wrap image inside Stack
                          //                 alignment: Alignment.bottomCenter,
                          //                 children: [
                          //                   ClipRRect(
                          //                     borderRadius: BorderRadius.circular(10),
                          //                     child: CachedNetworkImage(
                          //                       width: MediaQuery.of(context)
                          //                           .size
                          //                           .width *
                          //                           .75,
                          //                       height: 120,
                          //                       imageUrl:
                          //                       "${AppEndpoints.baseImageUrl}${HomeCubit.of(context).auctionDetailsModel?.data?[0].images?[index].imageURL ?? ""}",
                          //                       fit: BoxFit.cover,
                          //                       placeholder: (context, url) =>
                          //                           Shimmer.fromColors(
                          //                             baseColor: Colors.grey.shade300,
                          //                             highlightColor:
                          //                             Colors.grey.shade100,
                          //                             child: Container(
                          //                               height: 120,
                          //                               color: Colors.grey.shade100,
                          //                             ),
                          //                           ),
                          //                       errorWidget: (context, url, error) =>
                          //                       const Icon(
                          //                           Icons.image_not_supported,
                          //                           size: 50),
                          //                     ),
                          //                   ),
                          //                   Positioned(
                          //                     bottom: 20, // Keep dots within image
                          //                     child: AnimatedSmoothIndicator(
                          //                       activeIndex: HomeCubit.of(context)
                          //                           .auctionDetailsModel
                          //                           ?.data?[0]
                          //                           .currentIndex ??
                          //                           0,
                          //                       count: HomeCubit.of(context)
                          //                           .auctionDetailsModel
                          //                           ?.data?[0]
                          //                           .images
                          //                           ?.length ??
                          //                           0,
                          //                       effect: const WormEffect(
                          //                         activeDotColor:
                          //                         ColorManager.blueBlackColor,
                          //                         dotHeight: 10,
                          //                         dotWidth: 10,
                          //                       ),
                          //                     ),
                          //                   ),
                          //                 ],
                          //               ),
                          //             ),
                          //           )
                          //         ]),
                          //     if (SharedPreferenceHelper.loadUserData().token != null)
                          //       PositionedDirectional(
                          //         top: 7,
                          //         end: 5,
                          //         child: Column(
                          //           children: [
                          //             InkWell(
                          //               onTap: () {
                          //                 setState(() {
                          //                   if (HomeCubit.of(context)
                          //                       .auctionDetailsModel
                          //                       ?.data?[0]
                          //                       .auctionFav ==
                          //                       "NO") {
                          //                     setState(() {
                          //                       HomeCubit.of(context)
                          //                           .auctionDetailsModel
                          //                           ?.data?[0]
                          //                           .auctionFav = "YES";
                          //                     });
                          //                     HomeCubit.of(context).addAuctionToFav(
                          //                         (HomeCubit.of(context)
                          //                             .auctionDetailsModel
                          //                             ?.data?[0]
                          //                             .auctionID ??
                          //                             0)
                          //                             .toString());
                          //                   } else {
                          //                     setState(() {
                          //                       HomeCubit.of(context)
                          //                           .auctionDetailsModel
                          //                           ?.data?[0]
                          //                           .auctionFav = "NO";
                          //                     });
                          //                     HomeCubit.of(context)
                          //                         .removeAuctionFromFav(
                          //                         (HomeCubit.of(context)
                          //                             .auctionDetailsModel
                          //                             ?.data?[0]
                          //                             .auctionID ??
                          //                             0)
                          //                             .toString());
                          //                   }
                          //                 });
                          //               },
                          //               child: Container(
                          //                 padding: const EdgeInsets.all(5),
                          //                 decoration: BoxDecoration(
                          //                     shape: BoxShape.circle,
                          //                     color:
                          //                     ColorManager.sub.withOpacity(.05)),
                          //                 child: Center(
                          //                   child: Icon(
                          //                     HomeCubit.of(context)
                          //                         .auctionDetailsModel
                          //                         ?.data?[0]
                          //                         .auctionFav ==
                          //                         "YES"
                          //                         ? Icons.favorite_outlined
                          //                         : Icons.favorite_border_outlined,
                          //                     size: 24,
                          //                     color: HomeCubit.of(context)
                          //                         .auctionDetailsModel
                          //                         ?.data?[0]
                          //                         .auctionFav ==
                          //                         "YES"
                          //                         ? ColorManager.redColor
                          //                         : Colors.black,
                          //                   ),
                          //                 ),
                          //               ),
                          //             ),
                          //             const SizedBox(
                          //               height: 10,
                          //             ),
                          //             InkWell(
                          //               onTap: () {
                          //                 HomeCubit.of(context).shareAuction(
                          //                     auction: HomeCubit.of(context)
                          //                         .auctionDetailsModel!
                          //                         .data![0]);
                          //                 // Share.share("https://codevance.org/AUCRAC/Users/Auction/${(item?.auctionID ?? 0).toString()}");
                          //               },
                          //               child: Container(
                          //                 padding: const EdgeInsets.all(5),
                          //                 decoration: BoxDecoration(
                          //                     shape: BoxShape.circle,
                          //                     color:
                          //                     ColorManager.sub.withOpacity(.05)),
                          //                 child: const Center(
                          //                   child: Icon(
                          //                     Icons.share_outlined,
                          //                     size: 24,
                          //                     color: ColorManager.blueBlackColor,
                          //                   ),
                          //                 ),
                          //               ),
                          //             ),
                          //           ],
                          //         ),
                          //       )
                          //   ],
                          // ),
                          const SizedBox(height: 5),
                          Text(
                            HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionName ?? "",
                            style: GoogleFonts.alexandria(
                              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: ColorManager.header),
                            ),
                          ),
                          const SizedBox(height: 15),
                          StreamBuilder<BidModel>(
                            stream: HomeCubit.of(context).getWaitingListCountStream(productId: (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString()),
                            builder: (context, AsyncSnapshot<BidModel> snapshot) {
                              if (!snapshot.hasData) {
                                return Column(
                                  children: [
                                    Shimmer.fromColors(
                                      baseColor: Colors.grey.shade300,
                                      highlightColor: Colors.grey.shade100,
                                      child: Container(
                                        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                                        width: double.infinity,
                                        height: 20,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Shimmer.fromColors(
                                      baseColor: Colors.grey.shade300,
                                      highlightColor: Colors.grey.shade100,
                                      child: Container(
                                        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                                        width: double.infinity,
                                        height: 20,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Shimmer.fromColors(
                                      baseColor: Colors.grey.shade300,
                                      highlightColor: Colors.grey.shade100,
                                      child: Container(
                                        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                                        width: double.infinity,
                                        height: 20,
                                      ),
                                    ),
                                  ],
                                );
                              }
                              var mazad = snapshot.data!;
                              List<BidderModel> allBids = mazad.bidders ?? [];
                              var sortedBids = [...allBids];
                              sortedBids.sort((a, b) {
                                int aTime = int.tryParse(a.createdAt ?? '0') ?? 0;
                                int bTime = int.tryParse(b.createdAt ?? '0') ?? 0;
                                return bTime.compareTo(aTime); // الأحدث أولاً
                              });

                              String cleanNumber(String value) {
                                return value.replaceAll(',', '').trim();
                              }

                              bool isNumeric(String s) {
                                if (s.isEmpty) return false;
                                return double.tryParse(cleanNumber(s)) != null;
                              }

                              final inputText = bidController!.text;
                              final firstBidText = sortedBids.isNotEmpty ? sortedBids[0].bidAmount.toString() : "";

                              if (MediaQuery.of(context).viewInsets.bottom != 0 &&
                                  isNumeric(inputText) &&
                                  isNumeric(firstBidText) &&
                                  double.parse(cleanNumber(inputText)) < double.parse(cleanNumber(firstBidText))) {
                                bidController!.text = cleanNumber(firstBidText);
                              }

                              return Column(
                                children: [
                                  InkWell(
                                    onTap: () {
                                      showModalBottomSheet(
                                        backgroundColor: ColorManager.white,
                                        context: context,
                                        builder: (context) {
                                          return StreamBuilder<BidModel>(
                                            builder: (context, snapshot) {
                                              if (snapshot.connectionState == ConnectionState.waiting) {
                                                return const CircularProgressIndicator();
                                              } else {
                                                final data = snapshot.data ?? BidModel(bidderNumber: 0, bidders: []);
                                                List<BidderModel> allBids = data.bidders ?? [];

                                                // ترتيب المزايدات من الأعلى إلى الأقل
                                                allBids.sort((a, b) {
                                                  double bidA = double.tryParse(a.bidAmount ?? '0') ?? 0;
                                                  double bidB = double.tryParse(b.bidAmount ?? '0') ?? 0;
                                                  return bidB.compareTo(bidA);
                                                });

                                                // تحديد أعلى مزايد (أول واحد بعد الترتيب)
                                                //String? highestBidderId = allBids.isNotEmpty ? allBids.first.userID : null;
                                                var sortedBids = [...allBids];
                                                sortedBids.sort((a, b) {
                                                  int aTime = int.tryParse(a.createdAt ?? '0') ?? 0;
                                                  int bTime = int.tryParse(b.createdAt ?? '0') ?? 0;
                                                  return bTime.compareTo(aTime); // الأحدث أولاً
                                                });

                                                return allBids.isNotEmpty
                                                    ? SingleChildScrollView(
                                                        child: Column(
                                                          children: [
                                                            const SizedBox(height: 20),
                                                            Text("all_bidders".tr()),
                                                            const SizedBox(height: 20),
                                                            SizedBox(
                                                              width: double.infinity,
                                                              child: Container(
                                                                decoration: BoxDecoration(color: ColorManager.white, borderRadius: BorderRadius.circular(12)),
                                                                child: ListView.separated(
                                                                  separatorBuilder: (context, index) => const Divider(),
                                                                  physics: const NeverScrollableScrollPhysics(),
                                                                  shrinkWrap: true,
                                                                  itemCount: sortedBids.length,
                                                                  itemBuilder: (context, index) {
                                                                    var bid = sortedBids[index];

                                                                    ///double currentBid = double.tryParse(bid.bidAmount ?? '0') ?? 0;

                                                                    return Directionality(
                                                                      textDirection: ui.TextDirection.rtl,
                                                                      child: Padding(
                                                                        padding: const EdgeInsets.all(8.0),
                                                                        child: Container(
                                                                          padding: const EdgeInsets.all(20),
                                                                          decoration: BoxDecoration(
                                                                            borderRadius: BorderRadius.circular(12),
                                                                            color: (index == 0) ? ColorManager.lightBlue2 : ColorManager.white,
                                                                          ),
                                                                          child: Row(
                                                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                            children: [
                                                                              Expanded(
                                                                                child: Column(
                                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                                  children: [
                                                                                    Row(
                                                                                      children: [
                                                                                        Text('${bid.bidAmount ?? ""} '),
                                                                                        Text('${"dirhams".tr()} '),
                                                                                        if (index == 0)
                                                                                          Text(
                                                                                            '(${"highest".tr()})',
                                                                                            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                                                                                          ),
                                                                                      ],
                                                                                    ),
                                                                                    const SizedBox(height: 10),
                                                                                    Text(
                                                                                      bid.userID ?? "",
                                                                                      style: GoogleFonts.alexandria(textStyle: const TextStyle(fontWeight: FontWeight.bold)),
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                              ),
                                                                              Column(
                                                                                children: [
                                                                                  Text(formatDateTime(int.parse("${bid.createdAt ?? 0}"))),
                                                                                  const SizedBox(height: 10),
                                                                                  Text(formatDateTimeOnly(int.parse("${bid.createdAt ?? 0}"))),
                                                                                ],
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    );
                                                                  },
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      )
                                                    : Container(
                                                        decoration: BoxDecoration(color: ColorManager.white, borderRadius: BorderRadius.circular(12)),
                                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                                        child: Center(
                                                          child: Text(
                                                            "no_bids_found".tr(),
                                                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: ColorManager.header, fontFamily: "NotoKufiArabic"),
                                                          ),
                                                        ),
                                                      );
                                              }
                                            },
                                            stream: HomeCubit.of(context).getWaitingListCountStream(productId: (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString()),
                                          );
                                        },
                                      );
                                    },
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      children: [
                                        Text(
                                          "participants".tr(),
                                          style: GoogleFonts.alexandria(
                                            textStyle: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                                          ),
                                        ),
                                        SizedBox(width: context.locale.languageCode == "ar" ? 68 : 62),
                                        Text(
                                          "${(mazad.bidderNumber ?? 0) >= (HomeCubit.of(context).auctionDetailsModel?.data?[0].countOfBidders ?? 0) ? mazad.bidderNumber ?? 0 : (HomeCubit.of(context).auctionDetailsModel?.data?[0].countOfBidders ?? 0)}",
                                          style: const TextStyle(color: ColorManager.blueBlackColor, fontWeight: FontWeight.bold, fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Text(
                                        "original_offer_price".tr(),
                                        style: GoogleFonts.alexandria(
                                          textStyle: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                                        ),
                                      ),
                                      SizedBox(width: context.locale.languageCode == "ar" ? 17 : 20),
                                      Text(
                                        "${formatter.format(num.parse(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionPrice ?? "0"))} ${"dirhams".tr()}",
                                        style: const TextStyle(color: ColorManager.blueBlackColor, fontWeight: FontWeight.bold, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Container(
                                    decoration: BoxDecoration(
                                      color:
                                          (allBids.isNotEmpty &&
                                              allBids.reduce((a, b) {
                                                    int timeA = int.tryParse(a.createdAt ?? '0') ?? 0;
                                                    int timeB = int.tryParse(b.createdAt ?? '0') ?? 0;
                                                    return timeA >= timeB ? a : b;
                                                  }).userID ==
                                                  SharedPreferenceHelper.loadUserData().usersID.toString())
                                          ? Colors.amber.shade300
                                          : ColorManager.activeColor.withOpacity(.3),
                                      borderRadius: BorderRadius.circular(0),
                                    ),
                                    padding: const EdgeInsets.all(5),
                                    margin: const EdgeInsetsDirectional.only(end: 80),
                                    child: Stack(
                                      fit: StackFit.passthrough,
                                      clipBehavior: Clip.none,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.max,
                                          children: [
                                            Text(
                                              "current_price".tr(),
                                              style: GoogleFonts.alexandria(
                                                textStyle: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                                              ),
                                            ),
                                            SizedBox(width: context.locale.languageCode == "ar" ? 50 : 50),
                                            Text(
                                              sortedBids.isNotEmpty
                                                  ? sortedBids[0].bidAmount.toString() +
                                                        //                 mazad.bidderNumber == 0
                                                        //                     ? "${formatter.format(num.parse(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionPrice ?? "0"))} ${"dirhams".tr()}"
                                                        //                     : "${formatter.format(
                                                        // double.tryParse(
                                                        // HomeCubit.of(context).auctionDetailsModel?.data?[0].maxAuctionPriceFromBidders?.replaceAll(',', '') ?? "0") ?? 0,
                                                        // )} "
                                                        " ${"dirhams".tr()}"
                                                  : "",
                                              style: TextStyle(color: ColorManager.black, fontWeight: FontWeight.bold, fontSize: 12),
                                            ),
                                          ],
                                        ),
                                        if (allBids.isNotEmpty &&
                                            allBids.reduce((a, b) {
                                                  int timeA = int.tryParse(a.createdAt ?? '0') ?? 0;
                                                  int timeB = int.tryParse(b.createdAt ?? '0') ?? 0;
                                                  return timeA >= timeB ? a : b;
                                                }).userID ==
                                                SharedPreferenceHelper.loadUserData().usersID.toString())
                                          PositionedDirectional(
                                            top: -20,
                                            end: -20,
                                            child: context.locale.languageCode == "en"
                                                ? Transform.rotate(angle: 45 * (math.pi / 180), alignment: AlignmentDirectional.center, child: Image.asset(ImageManager.win, width: 30, height: 30))
                                                : Transform.rotate(angle: -45 * (math.pi / 180), alignment: AlignmentDirectional.center, child: Image.asset(ImageManager.win, width: 30, height: 30)),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Text(
                                        "minimum_bid".tr(),
                                        style: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                                      ),
                                      SizedBox(width: context.locale.languageCode == "ar" ? 15 : 57),
                                      Text(
                                        "${formatter.format(num.parse(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionMinIncrement ?? "0"))} ${"dirhams".tr()}",
                                        style: TextStyle(color: ColorManager.black, fontWeight: FontWeight.bold, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            },
                          ),

                          StreamBuilder<BidModel>(
                            stream: HomeCubit.of(context).getWaitingListCountStream(productId: (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString()),
                            builder: (context, snapshot) {
                              // if (snapshot.connectionState == ConnectionState.waiting) {
                              //   return Container(); // عنصر مخصص للتعامل مع التحميل
                              // }

                              if (!snapshot.hasData || snapshot.data?.bidders == null || snapshot.data!.bidders!.isEmpty) {
                                return const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Text(
                                    //   "no_bids_found".tr(),
                                    //   style: const TextStyle(
                                    //     fontSize: 18,
                                    //     fontWeight: FontWeight.w600,
                                    //     color: ColorManager.header,
                                    //     fontFamily: "NotoKufiArabic",
                                    //   ),
                                    // ),
                                    // const SizedBox(height: 10),
                                  ],
                                );
                              }
                              if (!snapshot.hasData) {
                                return Column(
                                  children: [
                                    Shimmer.fromColors(
                                      baseColor: Colors.grey.shade300,
                                      highlightColor: Colors.grey.shade100,
                                      child: Container(
                                        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                                        width: double.infinity,
                                        height: 20,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Shimmer.fromColors(
                                      baseColor: Colors.grey.shade300,
                                      highlightColor: Colors.grey.shade100,
                                      child: Container(
                                        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                                        width: double.infinity,
                                        height: 20,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Shimmer.fromColors(
                                      baseColor: Colors.grey.shade300,
                                      highlightColor: Colors.grey.shade100,
                                      child: Container(
                                        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                                        width: double.infinity,
                                        height: 20,
                                      ),
                                    ),
                                  ],
                                );
                              }

                              final mazad = snapshot.data!;
                              final allBids = mazad.bidders!;
                              final sortedBids = [...allBids]
                                ..sort((a, b) {
                                  int aTime = int.tryParse(a.createdAt ?? '0') ?? 0;
                                  int bTime = int.tryParse(b.createdAt ?? '0') ?? 0;
                                  return bTime.compareTo(aTime); // الأحدث أولاً
                                });

                              String cleanNumber(String value) => value.replaceAll(',', '').trim();
                              bool isNumeric(String s) => s.isNotEmpty && double.tryParse(cleanNumber(s)) != null;

                              final inputText = bidController!.text;
                              final firstBidText = sortedBids.first.bidAmount ?? "";

                              if (MediaQuery.of(context).viewInsets.bottom != 0 &&
                                  isNumeric(inputText) &&
                                  isNumeric(firstBidText) &&
                                  double.parse(cleanNumber(inputText)) < double.parse(cleanNumber(firstBidText))) {
                                bidController!.text = cleanNumber(firstBidText);
                              }

                              //final latestBid = sortedBids.first;

                              return Container();
                              // return Column(
                              //   crossAxisAlignment: CrossAxisAlignment.start,
                              //   children: [
                              //     // المشاركين
                              //     Row(
                              //       children: [
                              //         Text("participants".tr(), style: GoogleFonts.alexandria(fontSize: 12)),
                              //         const Spacer(),
                              //         Text(
                              //           "${mazad.bidderNumber ?? 0}",
                              //           style: const TextStyle(
                              //             color: ColorManager.blueBlackColor,
                              //             fontWeight: FontWeight.bold,
                              //             fontSize: 12,
                              //           ),
                              //         ),
                              //       ],
                              //     ),
                              //     const SizedBox(height: 5),
                              //
                              //     // السعر الابتدائي
                              //     Row(
                              //       children: [
                              //         Text("original_offer_price".tr(), style: GoogleFonts.alexandria(fontSize: 12)),
                              //         const Spacer(),
                              //         Text(
                              //           "${formatter.format(num.parse(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionPrice ?? "0"))} ${"dirhams".tr()}",
                              //           style: const TextStyle(
                              //             color: ColorManager.blueBlackColor,
                              //             fontWeight: FontWeight.bold,
                              //             fontSize: 12,
                              //           ),
                              //         ),
                              //       ],
                              //     ),
                              //     const SizedBox(height: 5),
                              //
                              //     // السعر الحالي
                              //     Container(
                              //       decoration: BoxDecoration(
                              //         color: ColorManager.activeColor.withOpacity(.3),
                              //         borderRadius: BorderRadius.circular(8),
                              //       ),
                              //       padding: const EdgeInsets.all(8),
                              //       margin: EdgeInsets.only(left: 80),
                              //       child: Row(
                              //         children: [
                              //           Text("current_price".tr(), style: GoogleFonts.alexandria(fontSize: 12)),
                              //           const Spacer(),
                              //           Text(
                              //             "${latestBid.bidAmount ?? "0"} ${"dirhams".tr()}",
                              //             style: TextStyle(
                              //               color: ColorManager.black,
                              //               fontWeight: FontWeight.bold,
                              //               fontSize: 12,
                              //             ),
                              //           ),
                              //         ],
                              //       ),
                              //     ),
                              //     const SizedBox(height: 5),
                              //
                              //     // المزايد الفائز
                              //     if (latestBid.userID == SharedPreferenceHelper.loadUserData().usersID.toString())
                              //       Align(
                              //         alignment: Alignment.topRight,
                              //         child: Transform.rotate(
                              //           angle: context.locale.languageCode == "en" ? 45 * math.pi / 180 : -45 * math.pi / 180,
                              //           child: Image.asset(ImageManager.win, width: 24, height: 24),
                              //         ),
                              //       ),
                              //
                              //     // الحد الأدنى للمزايدة
                              //     Row(
                              //       children: [
                              //         Text("minimum_bid".tr(), style: GoogleFonts.alexandria(fontSize: 12)),
                              //         const Spacer(),
                              //         Text(
                              //           "${formatter.format(num.parse(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionMinIncrement ?? "0"))} ${"dirhams".tr()}",
                              //           style: const TextStyle(
                              //             color: ColorManager.blueBlackColor,
                              //             fontWeight: FontWeight.bold,
                              //             fontSize: 12,
                              //           ),
                              //         ),
                              //       ],
                              //     ),
                              //   ],
                              // );
                            },
                          ),

                          // Column(
                          //   children: [
                          //     Row(
                          //       mainAxisAlignment: MainAxisAlignment.start,
                          //       children: [
                          //         Text("participants".tr(),
                          //             style: GoogleFonts.alexandria(
                          //               textStyle: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                          //             )),
                          //         const SizedBox(
                          //           width: 115,
                          //         ),
                          //         Text(
                          //           "${HomeCubit.of(context).auctionDetailsModel?.data?[0].countOfBidders ?? 0}",
                          //           style: const TextStyle(color: ColorManager.primaryColor, fontWeight: FontWeight.bold, fontSize: 12),
                          //         ),
                          //       ],
                          //     ),
                          //     const SizedBox(
                          //       height: 5,
                          //     ),
                          //     Row(
                          //       mainAxisAlignment: MainAxisAlignment.start,
                          //       children: [
                          //         Text("original_offer_price".tr(),
                          //             style: GoogleFonts.alexandria(
                          //               textStyle: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                          //             )),
                          //         const SizedBox(
                          //           width: 63,
                          //         ),
                          //         Text(
                          //           "${formatter.format(num.parse(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionPrice ?? "0"))} ${"dirhams".tr()}",
                          //           style: const TextStyle(color: ColorManager.primaryColor, fontWeight: FontWeight.bold, fontSize: 12),
                          //         ),
                          //       ],
                          //     ),
                          //     const SizedBox(
                          //       height: 5,
                          //     ),
                          //     Row(
                          //       mainAxisAlignment: MainAxisAlignment.start,
                          //       children: [
                          //         Text("current_price".tr(),
                          //             style: GoogleFonts.alexandria(
                          //               textStyle: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                          //             )),
                          //         const SizedBox(
                          //           width: 100,
                          //         ),
                          //         Text(
                          //           "${formatter.format(num.parse((HomeCubit.of(context).auctionDetailsModel?.data?[0].maxAuctionPriceFromBidders?.isEmpty ?? false) ? HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionPrice ?? "0" : HomeCubit.of(context).auctionDetailsModel?.data?[0].maxAuctionPriceFromBidders ?? "0"))} ${"dirhams".tr()}",
                          //           style: TextStyle(color: ColorManager.black, fontWeight: FontWeight.bold, fontSize: 12),
                          //         ),
                          //       ],
                          //     ),
                          //     const SizedBox(
                          //       height: 5,
                          //     ),
                          //     Row(
                          //       mainAxisAlignment: MainAxisAlignment.start,
                          //       children: [
                          //         Text(
                          //           "minimum_bid".tr(),
                          //           style: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                          //         ),
                          //         const SizedBox(
                          //           width: 61,
                          //         ),
                          //         Text(
                          //           "${formatter.format(num.parse(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionMinIncrement ?? "0"))} ${"dirhams".tr()}",
                          //           style: TextStyle(color: ColorManager.black, fontWeight: FontWeight.bold, fontSize: 12),
                          //         ),
                          //       ],
                          //     ),
                          //   ],
                          // ),
                          const SizedBox(height: 30),
                          Center(
                            child: Text(
                              "time_left_to_end".tr(),
                              style: GoogleFonts.alexandria(
                                textStyle: const TextStyle(fontSize: 12, color: ColorManager.primaryColor, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: ColorManager.sub),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                const Icon(Icons.hourglass_empty_outlined, color: ColorManager.primaryColor),
                                const SizedBox(width: 15),
                                Text(
                                  (remainingTimes != Duration.zero && remainingTimes.inSeconds > 0)
                                      ? _formatDuration(remainingTimes) // ✅ Use the countdown timer
                                      : "auction_is_over".tr(),
                                  style: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 16, color: Colors.black)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Divider(color: Colors.grey),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 40),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: ColorManager.sub),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        HomeCubit.of(context).selectedCat = "details";
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: HomeCubit.of(context).selectedCat == "details" ? ColorManager.sub : ColorManager.white1),
                                      ),
                                      child: Center(
                                        child: Text(
                                          "details".tr(),
                                          style: GoogleFonts.alexandria(textStyle: TextStyle(color: HomeCubit.of(context).selectedCat == "details" ? ColorManager.blueBlackColor : ColorManager.black)),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        HomeCubit.of(context).selectedCat = "specifications";
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: HomeCubit.of(context).selectedCat == "specifications" ? ColorManager.sub : ColorManager.white1),
                                      ),
                                      child: Center(
                                        child: Text(
                                          "specifications".tr(),
                                          style: GoogleFonts.alexandria(
                                            textStyle: TextStyle(color: HomeCubit.of(context).selectedCat == "specifications" ? ColorManager.blueBlackColor : ColorManager.black),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          HomeCubit.of(context).selectedCat == "details"
                              ? SizedBox(
                                  width: double.infinity,
                                  child: Container(
                                    decoration: BoxDecoration(color: ColorManager.white1, borderRadius: BorderRadius.circular(12)),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: ReadMoreText(
                                        HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionDescription ?? "",
                                        trimMode: TrimMode.Line,
                                        trimLines: 3,
                                        colorClickableText: ColorManager.primaryColor,
                                        trimCollapsedText: 'more'.tr(),
                                        trimExpandedText: 'less'.tr(),
                                        style: GoogleFonts.alexandria(textStyle: TextStyle(fontSize: 14, color: ColorManager.grey)),
                                        moreStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 14, color: ColorManager.primaryColor)),
                                      ),
                                    ),
                                  ),
                                )
                              : Column(
                                  children: [
                                    ...HomeCubit.of(context).auctionDetailsModel?.data?[0].spec
                                            ?.map(
                                              (e) => Padding(
                                                padding: const EdgeInsets.only(top: 5),
                                                child: Row(
                                                  children: [
                                                    ClipRRect(
                                                      borderRadius: BorderRadius.circular(12),
                                                      child: CachedNetworkImage(
                                                        width: 40,
                                                        height: 40,
                                                        imageUrl: "${AppEndpoints.baseImageUrl}${e.specificationIcon ?? ""}",
                                                        fit: BoxFit.fill,
                                                        placeholder: (context, url) => Shimmer.fromColors(
                                                          baseColor: Colors.grey.shade300,
                                                          highlightColor: Colors.grey.shade100,
                                                          child: Container(width: 40, height: 40, color: Colors.grey.shade100),
                                                        ),
                                                        errorWidget: (context, url, error) => const Icon(Icons.image_not_supported, size: 50),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 5),
                                                    Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          e.specificationName ?? "",
                                                          style: GoogleFonts.alexandria(textStyle: const TextStyle(color: ColorManager.sub)),
                                                        ),
                                                        const SizedBox(height: 5),
                                                        Text(
                                                          e.specificationWithAuctions ?? "",
                                                          style: GoogleFonts.alexandria(textStyle: const TextStyle(color: ColorManager.header)),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            )
                                            .toList() ??
                                        [],
                                  ],
                                ),
                          const SizedBox(height: 20),
                          const Divider(color: Colors.grey),
                          const SizedBox(height: 20),
                          InkWell(
                            onTap: () {
                              showModalBottomSheet(
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                context: context,
                                builder: (context) {
                                  return Wrap(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              children: [
                                                InkWell(
                                                  onTap: () {
                                                    Navigator.pop(context);
                                                  },
                                                  child: Image.asset(ImageManager.cross, width: 30, height: 30),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 20),
                                            ListTile(
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(12),
                                                side: const BorderSide(color: ColorManager.primaryColor),
                                              ),
                                              leading: Image.asset(ImageManager.googleMap, width: 50, height: 50),
                                              title: Text("google_maps".tr()),
                                              onTap: () {
                                                launchGoogleMaps(
                                                  HomeCubit.of(context).auctionDetailsModel?.data?[0].auctioLat ?? "0",
                                                  HomeCubit.of(context).auctionDetailsModel?.data?[0].auctioLongt ?? "0",
                                                );
                                                Navigator.pop(context);
                                              },
                                            ),
                                            const SizedBox(height: 10),
                                            ListTile(
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(12),
                                                side: const BorderSide(color: ColorManager.primaryColor),
                                              ),
                                              leading: Image.asset(ImageManager.waze, width: 50, height: 50),
                                              title: Text("waze_maps".tr()),
                                              onTap: () {
                                                launchWaze(
                                                  HomeCubit.of(context).auctionDetailsModel?.data?[0].auctioLat ?? "0",
                                                  HomeCubit.of(context).auctionDetailsModel?.data?[0].auctioLongt ?? "0",
                                                );
                                                Navigator.pop(context);
                                              },
                                            ),
                                            const SizedBox(height: 16),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: ColorManager.sub),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "go_to_location".tr(),
                                    style: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 16, color: Colors.black)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Divider(color: Colors.grey),
                          const SizedBox(height: 20),
                          if (SharedPreferenceHelper.loadUserData().token != null && (remainingTimes != Duration.zero && remainingTimes.inSeconds > 0))
                            Container(
                              decoration: BoxDecoration(
                                color: ColorManager.white1,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: ColorManager.sub),
                              ),
                              child: Row(
                                children: [
                                  const SizedBox(width: 20),
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        // Remove commas and parse the number
                                        double currentValue = double.tryParse(bidController?.text.replaceAll(',', '') ?? "0") ?? 0;

                                        // Get the increment value
                                        num incrementValue = HomeCubit.of(context).increment;

                                        // Add the increment
                                        double newValue = currentValue + incrementValue;

                                        // Format the new value
                                        String formattedValue = formatter.format(newValue);

                                        // Update the text field
                                        bidController?.value = TextEditingValue(
                                          text: formattedValue,
                                          selection: TextSelection.collapsed(offset: formattedValue.length),
                                        );
                                      });
                                    },
                                    child: const Icon(Icons.add, color: ColorManager.activeColor),
                                  ),
                                  const SizedBox(width: 50),
                                  Expanded(
                                    child: StreamBuilder<BidModel>(
                                      stream: HomeCubit.of(context).getWaitingListCountStream(productId: (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString()),
                                      builder: (context, AsyncSnapshot<BidModel> snapshot) {
                                        if (!snapshot.hasData) {
                                          return Shimmer.fromColors(
                                            baseColor: Colors.grey.shade300,
                                            highlightColor: Colors.grey.shade100,
                                            child: Container(
                                              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                                              width: double.infinity,
                                              height: 50,
                                            ),
                                          );
                                        }
                                        var mazad = snapshot.data!;
                                        List<BidderModel> allBids = mazad.bidders ?? [];
                                        //BidderModel? heighestBidder = HomeCubit.of(context).findHighestBidder(allBids);

                                        return Form(
                                          key: _formKey,
                                          child: TextFormField(
                                            autovalidateMode: AutovalidateMode.always,
                                            controller: bidController,
                                            focusNode: bidFocusNode,

                                            keyboardType: TextInputType.number,
                                            inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Ensure only digits
                                            onChanged: (value) {
                                              if (value.isEmpty) {
                                                bidController?.text = '';
                                                return;
                                              }

                                              // Remove commas for parsing
                                              double parsedValue = double.tryParse(value.replaceAll(',', '')) ?? 0;

                                              // Format the value with commas
                                              String formattedValue = formatter.format(parsedValue);

                                              // Prevent cursor jumping
                                              bidController?.value = TextEditingValue(
                                                text: formattedValue,
                                                selection: TextSelection.collapsed(offset: formattedValue.length),
                                              );
                                            },
                                            validator: (value) {
                                              if (value == null || value.isEmpty) {
                                                return 'bid_validation'.tr();
                                              }

                                              // Remove commas before parsing
                                              double? enteredValue = double.tryParse(bidController!.text.replaceAll(',', ''));
                                              // double? maxAuctionPriceFromBidders = double.tryParse(
                                              //     HomeCubit.of(context).auctionDetailsModel?.data?[0].maxAuctionPriceFromBidders?.replaceAll(',', '') ?? "0");
                                              // double? highestBid = double.tryParse(heighestBidder?.bidAmount?.replaceAll(',', '') ?? "0");
                                              double? minAuctionPriceFromBidders = double.tryParse(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionMinIncrement?.replaceAll(',', '') ?? "0");
                                              if (enteredValue == null) {
                                                return 'Invalid number';
                                              }

                                              var sortedBids = [...allBids];
                                              sortedBids.sort((a, b) {
                                                int aTime = int.tryParse(a.createdAt ?? '0') ?? 0;
                                                int bTime = int.tryParse(b.createdAt ?? '0') ?? 0;
                                                return bTime.compareTo(aTime); // الأحدث أولاً
                                              });
                                              if (sortedBids.isNotEmpty) {
                                                if (enteredValue < double.parse(sortedBids[0].bidAmount.toString().replaceAll(',', '')) + minAuctionPriceFromBidders!
                                                // maxAuctionPriceFromBidders! + minAuctionPriceFromBidders!
                                                ) {
                                                  // showModalBottomSheet(
                                                  //   backgroundColor: Colors.white,
                                                  //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                                  //   context: context,
                                                  //   builder: (context) {
                                                  //     return Wrap(
                                                  //       children: [
                                                  //         Padding(
                                                  //           padding: const EdgeInsets.all(16),
                                                  //           child: Column(
                                                  //             children: [
                                                  //               Row(
                                                  //                 mainAxisAlignment: MainAxisAlignment.end,
                                                  //                 children: [
                                                  //                   InkWell(
                                                  //                     onTap: () {
                                                  //                       Navigator.pop(context);
                                                  //                     },
                                                  //                     child: Image.asset(
                                                  //                       ImageManager.cross,
                                                  //                       width: 30,
                                                  //                       height: 30,
                                                  //                     ),
                                                  //                   ),
                                                  //                 ],
                                                  //               ),
                                                  //               const SizedBox(
                                                  //                 height: 20,
                                                  //               ),
                                                  //               ListTile(
                                                  //                 shape: RoundedRectangleBorder(
                                                  //                     borderRadius: BorderRadius.circular(12), side: const BorderSide(color: ColorManager.primaryColor)),
                                                  //                 leading: Image.asset(
                                                  //                   ImageManager.googleMap,
                                                  //                   width: 50,
                                                  //                   height: 50,
                                                  //                 ),
                                                  //                 title: Text("google_maps".tr()),
                                                  //                 onTap: () {
                                                  //                   launchGoogleMaps(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctioLat ?? "0",
                                                  //                       HomeCubit.of(context).auctionDetailsModel?.data?[0].auctioLongt ?? "0");
                                                  //                   Navigator.pop(context);
                                                  //                 },
                                                  //               ),
                                                  //               const SizedBox(
                                                  //                 height: 10,
                                                  //               ),
                                                  //               ListTile(
                                                  //                 shape: RoundedRectangleBorder(
                                                  //                     borderRadius: BorderRadius.circular(12), side: const BorderSide(color: ColorManager.primaryColor)),
                                                  //                 leading: Image.asset(
                                                  //                   ImageManager.waze,
                                                  //                   width: 50,
                                                  //                   height: 50,
                                                  //                 ),
                                                  //                 title: Text("waze_maps".tr()),
                                                  //                 onTap: () {
                                                  //                   launchWaze(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctioLat ?? "0",
                                                  //                       HomeCubit.of(context).auctionDetailsModel?.data?[0].auctioLongt ?? "0");
                                                  //                   Navigator.pop(context);
                                                  //                 },
                                                  //               ),
                                                  //               const SizedBox(
                                                  //                 height: 16,
                                                  //               ),
                                                  //             ],
                                                  //           ),
                                                  //         ),
                                                  //       ],
                                                  //     );
                                                  //   },
                                                  // );
                                                  if (MediaQuery.of(context).viewInsets.bottom != 0) {
                                                    Fluttertoast.showToast(
                                                      msg: 'bid_warning'.tr(),
                                                      toastLength: Toast.LENGTH_SHORT,
                                                      gravity: ToastGravity.TOP,
                                                      timeInSecForIosWeb: 2,
                                                      backgroundColor: ColorManager.red,
                                                      textColor: Colors.white,
                                                      fontSize: 16.0,
                                                    );
                                                    // showToast(message: 'bid_warning'.tr(),color: ColorManager.red,);
                                                  }
                                                  return '';
                                                  // return 'bid_warning'.tr();
                                                }
                                              }

                                              return null;
                                            },

                                            decoration: InputDecoration(
                                              hintText: "bid".tr(),

                                              // errorStyle: const TextStyle(fontSize: 6),
                                              hintStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 13)),
                                              labelStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 13)),
                                              enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                                              errorStyle: const TextStyle(
                                                color: Colors.red,
                                                fontSize: 8,
                                                fontWeight: FontWeight.w500, // السماكة
                                              ),
                                              focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                                              contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        "dirhams".tr(),
                                        style: GoogleFonts.alexandria(
                                          textStyle: const TextStyle(color: ColorManager.blueBlackColor, fontWeight: FontWeight.w600, fontSize: 18),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      InkWell(
                                        onTap: () {
                                          setState(() {
                                            // Parse the current value from the text field (removing commas)
                                            double currentValue = double.tryParse(bidController?.text.replaceAll(',', '') ?? "0") ?? 0;

                                            // Get the decrement value
                                            num decrementValue = HomeCubit.of(context).increment;

                                            // Ensure it doesn't go below the auction price
                                            double auctionPrice = double.tryParse(HomeCubit.of(context).auctionDetailsModel?.data?[0].maxAuctionPriceFromBidders?.replaceAll(',', '') ?? "0") ?? 0;

                                            // Calculate new value
                                            double newValue = (currentValue - decrementValue).clamp(auctionPrice, double.infinity);

                                            // Format the new value with commas
                                            String formattedValue = formatter.format(newValue);

                                            // Update the text field
                                            bidController?.value = TextEditingValue(
                                              text: formattedValue,
                                              selection: TextSelection.collapsed(offset: formattedValue.length),
                                            );
                                          });
                                        },
                                        child: const Icon(Icons.remove, color: ColorManager.primaryColor),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 20),
                                ],
                              ),
                            ),
                          if (SharedPreferenceHelper.loadUserData().token != null && (remainingTimes != Duration.zero && remainingTimes.inSeconds > 0)) const SizedBox(height: 20),
                          if (SharedPreferenceHelper.loadUserData().token != null && (remainingTimes != Duration.zero && remainingTimes.inSeconds > 0))
                            BlocBuilder<HomeCubit, HomeStates>(
                              builder: (context1, state) {
                                return state is IncreaseBidLoadingState
                                    ? const Center(child: SpinKitWidget())
                                    : StreamBuilder<BidModel>(
                                        stream: HomeCubit.of(context).getWaitingListCountStream(productId: (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString()),
                                        builder: (context, AsyncSnapshot<BidModel> snapshot) {
                                          if (!snapshot.hasData) {
                                            return Shimmer.fromColors(
                                              baseColor: Colors.grey.shade300,
                                              highlightColor: Colors.grey.shade100,
                                              child: Container(
                                                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                                                width: double.infinity,
                                                height: 50,
                                              ),
                                            );
                                          }
                                          var mazad = snapshot.data!;
                                          List<BidderModel> allBids = mazad.bidders ?? [];
                                          //BidderModel? heighestBidder = HomeCubit.of(context).findHighestBidder(allBids);
                                          return PrimaryBtn(
                                            onTap: () async {
                                              double? enteredValue = double.tryParse(bidController!.text.replaceAll(',', ''));
                                              // double? maxAuctionPriceFromBidders = double.tryParse(
                                              //     HomeCubit.of(context).auctionDetailsModel?.data?[0].maxAuctionPriceFromBidders?.replaceAll(',', '') ?? "0");
                                              // double? highestBid = double.tryParse(heighestBidder?.bidAmount?.replaceAll(',', '') ?? "0");
                                              // double? minAuctionPriceFromBidders = double.tryParse(
                                              //     HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionMinIncrement?.replaceAll(',', '') ?? "0");

                                              var sortedBids = [...allBids];
                                              sortedBids.sort((a, b) {
                                                int aTime = int.tryParse(a.createdAt ?? '0') ?? 0;
                                                int bTime = int.tryParse(b.createdAt ?? '0') ?? 0;
                                                return bTime.compareTo(aTime); // الأحدث أولاً
                                              });
                                              if (sortedBids.isNotEmpty && enteredValue! < double.parse(sortedBids[0].bidAmount.toString().replaceAll(',', '')) + 1
                                              // maxAuctionPriceFromBidders! + minAuctionPriceFromBidders!
                                              ) {
                                                showModalBottomSheet(
                                                  backgroundColor: Colors.white,
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                                  context: context,
                                                  builder: (context) {
                                                    return Wrap(
                                                      children: [
                                                        Padding(
                                                          padding: const EdgeInsets.all(16),
                                                          child: Column(
                                                            children: [
                                                              Row(
                                                                mainAxisAlignment: MainAxisAlignment.end,
                                                                children: [
                                                                  InkWell(
                                                                    onTap: () {
                                                                      Navigator.pop(context);
                                                                    },
                                                                    child: Image.asset(ImageManager.cross, width: 30, height: 30),
                                                                  ),
                                                                ],
                                                              ),
                                                              const SizedBox(height: 20),
                                                              Text("bid_warning".tr()),
                                                              const SizedBox(height: 50),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    );
                                                  },
                                                );
                                                // return 'bid_warning'.tr();
                                              }

                                              if (_formKey.currentState?.validate() ?? false) {
                                                // if (HomeCubit.of(context).bid != num.parse(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionPrice ?? "0") &&
                                                //     HomeCubit.of(context).bid > num.parse(heighestBidder?.bidAmount ?? "0")) {
                                                if (HomeCubit.of(context).auctionDetailsModel?.data?[0].canBid == "NO") {
                                                  showModalBottomSheet(
                                                    backgroundColor: ColorManager.white,
                                                    context: context,
                                                    builder: (context) {
                                                      return StreamBuilder(
                                                        stream: HomeCubit.of(
                                                          context,
                                                        ).getWaitingListCountStream(productId: (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString()),
                                                        builder: (context, snapshot) {
                                                          if (!snapshot.hasData) {
                                                            return Shimmer.fromColors(
                                                              baseColor: Colors.grey.shade300,
                                                              highlightColor: Colors.grey.shade100,
                                                              child: Container(
                                                                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                                                                width: double.infinity,
                                                                height: 50,
                                                              ),
                                                            );
                                                          }
                                                          //var mazad = snapshot.data!;
                                                          // List<BidderModel> allBids = mazad.bidders ?? [];
                                                          // BidderModel? heighestBidder = HomeCubit.of(context).findHighestBidder(allBids);
                                                          return Column(
                                                            mainAxisSize: MainAxisSize.min,
                                                            crossAxisAlignment: CrossAxisAlignment.center,
                                                            children: [
                                                              const SizedBox(height: 20),
                                                              Image.asset(ImageManager.logo, width: double.infinity, height: 100),
                                                              const SizedBox(height: 20),
                                                              Padding(
                                                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                                                child: Text(
                                                                  getBidInsuranceWarning(phoneNumber: HomeCubit.of(context).whatsNumInfoModel?.numberss ?? ""),
                                                                  //"bid_insurance_warning".tr()
                                                                ),
                                                              ),
                                                              const SizedBox(height: 20),
                                                              Padding(
                                                                padding: const EdgeInsets.all(16),
                                                                child: Row(
                                                                  children: [
                                                                    Expanded(
                                                                      child: PrimaryBtn(
                                                                        onTap: () async {
                                                                          Navigator.pop(context);
                                                                          await HomeCubit.of(context)
                                                                              .generateCodeForAuction(
                                                                                whatsAppNum: HomeCubit.of(context).whatsNumInfoModel?.numberss ?? "",
                                                                                (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString(),
                                                                                context1,
                                                                              )
                                                                              .then((value) {
                                                                                ScaffoldMessenger.of(context1).showSnackBar(
                                                                                  SnackBar(
                                                                                    behavior: SnackBarBehavior.floating,
                                                                                    elevation: 4,
                                                                                    content: Text(HomeCubit.of(context1).codeModel?.message ?? ""),
                                                                                    backgroundColor: Colors.green,
                                                                                  ),
                                                                                );
                                                                              });
                                                                        },
                                                                        borderRadius: 12,
                                                                        color: ColorManager.btnColor,
                                                                        fontSize: 16,
                                                                        title: "go_to_whatsapp".tr(),
                                                                      ),
                                                                    ),
                                                                    const SizedBox(width: 10),
                                                                    Expanded(
                                                                      child: PrimaryBtn(
                                                                        onTap: () {
                                                                          Navigator.pop(context);
                                                                          showDialog(
                                                                            context: context,
                                                                            builder: (context) {
                                                                              return AcceptedPinDialog(
                                                                                productModel: HomeCubit.of(context).auctionDetailsModel!.data![0]!,
                                                                                auctionID: (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString(),
                                                                                bidAmount: bidController?.text ?? "0",
                                                                                canBid: HomeCubit.of(context).auctionDetailsModel?.data?[0].canBid ?? "NO",
                                                                              );
                                                                            },
                                                                          );
                                                                        },
                                                                        borderRadius: 12,
                                                                        fontSize: 16,
                                                                        color: Colors.transparent,
                                                                        textColor: ColorManager.blueBlackColor,
                                                                        title: "got_the_code".tr(),
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ],
                                                          );
                                                        },
                                                      );
                                                    },
                                                  );
                                                } else {
                                                  print("osaaaaa");
                                                  await HomeCubit.of(context).placeBid(
                                                    productModel: HomeCubit.of(context).auctionDetailsModel!.data![0]!,
                                                    productId: (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString(),
                                                    bidderModel: BidderModel(
                                                      userID: (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString(),
                                                      userEmail: SharedPreferenceHelper.loadUserData().email ?? "",
                                                      userName: SharedPreferenceHelper.loadUserData().fName ?? "",
                                                      bidAmount: bidController?.text ?? "0",
                                                      createdAt: DateTime.now().millisecondsSinceEpoch.toString(),
                                                    ),
                                                  );
                                                  await HomeCubit.of(
                                                    context,
                                                  ).increaseBid((HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString(), bidController?.text ?? "0", context1);
                                                }
                                                // } else {
                                                //   ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                                //     padding: const EdgeInsets.all(16),
                                                //     margin: const EdgeInsets.all(16),
                                                //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                                //     behavior: SnackBarBehavior.floating,
                                                //     content: Text(
                                                //       "bid_warning".tr(),
                                                //       style: GoogleFonts.alexandria(textStyle: TextStyle(color: ColorManager.black)),
                                                //     ),
                                                //     backgroundColor: ColorManager.auctionBid,
                                                //   ));
                                                // }
                                              }
                                            },
                                            color: ColorManager.btnColor,
                                            fontSize: 15,
                                            borderRadius: 12,
                                            title: "bid".tr(),
                                          );
                                        },
                                      );
                              },
                            ),

                          if (SharedPreferenceHelper.loadUserData().token != null && (remainingTimes != Duration.zero && remainingTimes.inSeconds > 0)) const SizedBox(height: 10),
                          // PrimaryBtn(
                          //     onTap: () async {
                          //       if (HomeCubit.of(context).bid != num.parse(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionPrice ?? "0")) {
                          //         await HomeCubit.of(context).placeBid(
                          //             productId: (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString(),
                          //             bidderModel: BidderModel(
                          //               userID: (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString(),
                          //               userEmail: SharedPreferenceHelper.loadUserData().email ?? "",
                          //               userName: SharedPreferenceHelper.loadUserData().fName ?? "",
                          //               bidAmount: HomeCubit.of(context).bid.toString(),
                          //               createdAt: DateTime.now().millisecondsSinceEpoch.toString(),
                          //             ));
                          //       }
                          //       Navigator.pop(context);
                          //     },
                          //     fontSize: 15,
                          //     borderRadius: 12,
                          //     title: "auto_bidder".tr()),

                          // osama comment
                          // if (SharedPreferenceHelper.loadUserData().token != null && (remainingTimes != Duration.zero && remainingTimes.inSeconds > 0))
                          //   BlocBuilder<HomeCubit, HomeStates>(
                          //     builder: (context1, state) {
                          //       return state is IncreaseBidFastLoadingState
                          //           ? const Center(
                          //               child: SpinKitWidget(),
                          //             )
                          //           : StreamBuilder(
                          //               stream: HomeCubit.of(context).getWaitingListCountStream(
                          //                   productId: (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString()),
                          //               builder: (context, snapshot) {
                          //                 if (!snapshot.hasData) {
                          //                   return Shimmer.fromColors(
                          //                       baseColor: Colors.grey.shade300,
                          //                       highlightColor: Colors.grey.shade100,
                          //                       child: Container(
                          //                         decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                          //                         width: double.infinity,
                          //                         height: 50,
                          //                       ));
                          //                 }
                          //                 var mazad = snapshot.data!;
                          //                 List<BidderModel> allBids = mazad.bidders ?? [];
                          //                 BidderModel? heighestBidder = HomeCubit.of(context).findHighestBidder(allBids);
                          //                 return PrimaryBtn(
                          //                     onTap: () async {
                          //                       if (SharedPreferenceHelper.getData(key: AppConstants.isFirstTimeRapidBidding) == null) {
                          //                         showModalBottomSheet(
                          //                           backgroundColor: ColorManager.white,
                          //                           context: context,
                          //                           builder: (context) {
                          //                             return StreamBuilder(
                          //                               stream: HomeCubit.of(context).getWaitingListCountStream(
                          //                                   productId: (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString()),
                          //                               builder: (context, snapshot) {
                          //                                 if (!snapshot.hasData) {
                          //                                   return Shimmer.fromColors(
                          //                                       baseColor: Colors.grey.shade300,
                          //                                       highlightColor: Colors.grey.shade100,
                          //                                       child: Container(
                          //                                         decoration:
                          //                                             BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                          //                                         width: double.infinity,
                          //                                         height: 50,
                          //                                       ));
                          //                                 }
                          //                                 var mazad = snapshot.data!;
                          //                                 List<BidderModel> allBids = mazad.bidders ?? [];
                          //                                 BidderModel? heighestBidder = HomeCubit.of(context).findHighestBidder(allBids);
                          //                                 return Column(
                          //                                   mainAxisSize: MainAxisSize.min,
                          //                                   crossAxisAlignment: CrossAxisAlignment.center,
                          //                                   children: [
                          //                                     const SizedBox(
                          //                                       height: 20,
                          //                                     ),
                          //                                     Image.asset(
                          //                                       ImageManager.logo,
                          //                                       width: double.infinity,
                          //                                       height: 100,
                          //                                     ),
                          //                                     const SizedBox(
                          //                                       height: 20,
                          //                                     ),
                          //                                     Padding(
                          //                                       padding: const EdgeInsets.symmetric(horizontal: 16),
                          //                                       child: Text("rapid_increase_warning".tr()),
                          //                                     ),
                          //                                     const SizedBox(
                          //                                       height: 20,
                          //                                     ),
                          //                                     Padding(
                          //                                       padding: const EdgeInsets.all(16),
                          //                                       child: Row(
                          //                                         children: [
                          //                                           Expanded(
                          //                                               child: PrimaryBtn(
                          //                                                   onTap: () async {
                          //                                                     SharedPreferenceHelper.setData(
                          //                                                         key: AppConstants.isFirstTimeRapidBidding, value: false);
                          //                                                     await HomeCubit.of(context).placeBid(
                          //                                                         productId:
                          //                                                             (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0)
                          //                                                                 .toString(),
                          //                                                         bidderModel: BidderModel(
                          //                                                           userID: (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString(),
                          //                                                           userEmail: SharedPreferenceHelper.loadUserData().email ?? "",
                          //                                                           userName: SharedPreferenceHelper.loadUserData().fName ?? "",
                          //                                                           bidAmount: (heighestBidder?.bidAmount != "0" &&
                          //                                                                       heighestBidder?.bidAmount != null
                          //                                                                   ? heighestBidder?.bidAmount ?? "0"
                          //                                                                   : num.parse(HomeCubit.of(context)
                          //                                                                               .auctionDetailsModel
                          //                                                                               ?.data?[0]
                          //                                                                               .auctionPrice ??
                          //                                                                           "0") +
                          //                                                                       HomeCubit.of(context).increment)
                          //                                                               .toString(),
                          //                                                           createdAt: DateTime.now().millisecondsSinceEpoch.toString(),
                          //                                                         ));
                          //                                                     HomeCubit.of(context)
                          //                                                         .increaseBidFast(
                          //                                                             (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0)
                          //                                                                 .toString(),
                          //                                                             (num.parse(heighestBidder?.bidAmount != "0" &&
                          //                                                                             heighestBidder?.bidAmount != null
                          //                                                                         ? heighestBidder?.bidAmount ?? "0"
                          //                                                                         : HomeCubit.of(context)
                          //                                                                                 .auctionDetailsModel
                          //                                                                                 ?.data?[0]
                          //                                                                                 .auctionPrice ??
                          //                                                                             "0") +
                          //                                                                     HomeCubit.of(context).increment)
                          //                                                                 .toString(),
                          //                                                             context)
                          //                                                         .then(
                          //                                                       (value) {
                          //                                                         Navigator.pop(context);
                          //                                                       },
                          //                                                     );
                          //                                                   },
                          //                                                   color: ColorManager.btnColor,
                          //                                                   title: "bid".tr())),
                          //                                           const SizedBox(
                          //                                             width: 10,
                          //                                           ),
                          //                                           Expanded(
                          //                                               child: PrimaryBtn(
                          //                                                   onTap: () {
                          //                                                     Navigator.pop(context);
                          //                                                   },
                          //                                                   borderRadius: 12,
                          //                                                   color: Colors.transparent,
                          //                                                   textColor: ColorManager.blueBlackColor,
                          //                                                   title: "cancel".tr())),
                          //                                         ],
                          //                                       ),
                          //                                     )
                          //                                   ],
                          //                                 );
                          //                               },
                          //                             );
                          //                           },
                          //                         );
                          //                       } else {
                          //                         await HomeCubit.of(context).placeBid(
                          //                           productId: (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString(),
                          //                           bidderModel: BidderModel(
                          //                             userID: (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString(),
                          //                             userEmail: SharedPreferenceHelper.loadUserData().email ?? "",
                          //                             userName: SharedPreferenceHelper.loadUserData().fName ?? "",
                          //                             bidAmount: (heighestBidder?.bidAmount != "0" && heighestBidder?.bidAmount != null
                          //                                 ? (heighestBidder?.bidAmount ?? "0").replaceAll(',', '') // Remove commas
                          //                                 : (num.parse((HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionPrice ?? "0")
                          //                                             .replaceAll(',', '')) +
                          //                                         HomeCubit.of(context).increment)
                          //                                     .toString()),
                          //                             createdAt: DateTime.now().millisecondsSinceEpoch.toString(),
                          //                           ),
                          //                         );
                          //
                          //                         HomeCubit.of(context).increaseBidFast(
                          //                             (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString(),
                          //                             (heighestBidder?.bidAmount != "0" && heighestBidder?.bidAmount != null
                          //                                 ? (heighestBidder?.bidAmount ?? "0").replaceAll(',', '') // Remove commas
                          //                                 : (num.parse((HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionPrice ?? "0")
                          //                                             .replaceAll(',', '')) +
                          //                                         HomeCubit.of(context).increment)
                          //                                     .toString()),
                          //                             context1);
                          //                       }
                          //                     },
                          //                     borderRadius: 12,
                          //                     fontSize: 15,
                          //                     color: ColorManager.btnColor,
                          //                     title: "rapid_increase".tr());
                          //               },
                          //             );
                          //     },
                          //   ),
                          // PrimaryBtn(
                          //     onTap: () async {
                          //       if (HomeCubit.of(context).bid != num.parse(HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionPrice ?? "0") && HomeCubit.of(context).bid > 0) {
                          //         await HomeCubit.of(context).placeBid(
                          //             productId: (HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString(),
                          //             bidderModel: BidderModel(
                          //               userID: (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString(),
                          //               userEmail: SharedPreferenceHelper.loadUserData().email ?? "",
                          //               userName: SharedPreferenceHelper.loadUserData().fName ?? "",
                          //               bidAmount: HomeCubit.of(context).bid.toString(),
                          //               createdAt: DateTime.now().millisecondsSinceEpoch.toString(),
                          //             ));
                          //         HomeCubit.of(context)
                          //             .increaseBid((HomeCubit.of(context).auctionDetailsModel?.data?[0].auctionID ?? 0).toString(), HomeCubit.of(context).bid.toString(), context);
                          //       }
                          //     },
                          //     fontSize: 15,
                          //     borderRadius: 12,
                          //     title: "bid".tr()),
                          const SizedBox(height: 10),
                          // Row(
                          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          //   children: [
                          //     const Text('احدث المزايدات',
                          //         style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: ColorManager.header, fontFamily: "NotoKufiArabic")),
                          //     InkWell(
                          //         onTap: () {
                          //           Navigator.push(
                          //             context,
                          //             MaterialPageRoute(
                          //               builder: (context) => BidsHistory(
                          //                 productId: widget.productId,
                          //               ),
                          //             ),
                          //           );
                          //         },
                          //         child: Container(
                          //           decoration: BoxDecoration(
                          //             color: ColorManager.thirdColor,
                          //             borderRadius: BorderRadius.circular(12),
                          //           ),
                          //           padding: const EdgeInsets.all(10),
                          //           child: Text('اظهار كل المزايدات',
                          //               style:
                          //                   TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: ColorManager.white, fontFamily: "NotoKufiArabic")),
                          //         )),
                          //   ],
                          // ),
                          // const SizedBox(height: 20),
                          // StreamBuilder(
                          //   builder: (context, snapshot) {
                          //     if (snapshot.connectionState == ConnectionState.waiting) {
                          //       return const CircularProgressIndicator();
                          //     } else {
                          //       final data = snapshot.data ?? BidModel(bidderNumber: 0, bidders: []);
                          //       List<BidderModel> bids = data.bidders?.take(4).toList() ?? [];
                          //       List<BidderModel> allBids = data.bidders ?? [];
                          //       BidderModel? heighestBidder = findHighestBidder(allBids);
                          //       bids.sort((a, b) {
                          //         double bidA = double.tryParse(a.bidAmount ?? '0') ?? 0;
                          //         double bidB = double.tryParse(b.bidAmount ?? '0') ?? 0;
                          //         return bidB.compareTo(bidA); // Ascending order
                          //       });
                          //       return allBids.isNotEmpty
                          //           ? SizedBox(
                          //               width: double.infinity,
                          //               child: Container(
                          //                 decoration: BoxDecoration(color: ColorManager.white, borderRadius: BorderRadius.circular(12)),
                          //                 child: ListView.separated(
                          //                   separatorBuilder: (context, index) => const Divider(),
                          //                   physics: const NeverScrollableScrollPhysics(),
                          //                   shrinkWrap: true,
                          //                   itemCount: bids.length,
                          //                   itemBuilder: (context, index) {
                          //                     var bid = bids[index];
                          //                     return Directionality(
                          //                       textDirection: ui.TextDirection.rtl,
                          //                       child: Padding(
                          //                         padding: const EdgeInsets.all(8.0),
                          //                         child: Container(
                          //                           padding: const EdgeInsets.all(20),
                          //                           decoration: BoxDecoration(
                          //                               borderRadius: BorderRadius.circular(12),
                          //                               color: heighestBidder?.userEmail == bid.userEmail ? ColorManager.lightBlue2 : ColorManager.white),
                          //                           child: Row(
                          //                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          //                             children: [
                          //                               Expanded(
                          //                                 child: Column(
                          //                                   crossAxisAlignment: CrossAxisAlignment.start,
                          //                                   children: [
                          //                                     Row(
                          //                                       children: [
                          //                                         Text(
                          //                                           '${formatter.format(num.parse(bid.bidAmount ?? "0"))} ',
                          //                                           style: const TextStyle(fontFamily: "NotoKufiArabic"),
                          //                                         ),
                          //                                         const Text(
                          //                                           '${"dirhams".tr()} ',
                          //                                           style: TextStyle(fontFamily: "NotoKufiArabic"),
                          //                                         ),
                          //                                       ],
                          //                                     ),
                          //                                     // const SizedBox(
                          //                                     //   height: 10,
                          //                                     // ),
                          //                                     // Text(
                          //                                     //   bid.userName ?? "",
                          //                                     //   style: const TextStyle(fontFamily: "NotoKufiArabic"),
                          //                                     // ),
                          //                                   ],
                          //                                 ),
                          //                               ),
                          //                               Text(
                          //                                 formatDateTime(DateTime.fromMillisecondsSinceEpoch(int.parse(bid.createdAt ?? "0"))),
                          //                                 style: const TextStyle(fontFamily: "NotoKufiArabic"),
                          //                               ),
                          //                             ],
                          //                           ),
                          //                         ),
                          //                       ),
                          //                     );
                          //                   },
                          //                 ),
                          //               ),
                          //             )
                          //           : Container(
                          //               decoration: BoxDecoration(color: ColorManager.white, borderRadius: BorderRadius.circular(12)),
                          //               padding: const EdgeInsets.symmetric(vertical: 10),
                          //               child: const Center(
                          //                 child: Text(
                          //                   "لا يوجد مزايدين",
                          //                   style: TextStyle(
                          //                       fontSize: 18, fontWeight: FontWeight.w600, color: ColorManager.header, fontFamily: "NotoKufiArabic"),
                          //                 ),
                          //               ),
                          //             );
                          //     }
                          //   },
                          //   stream: getWaitingListCountStream(productId: widget.productId),
                          // ),
                          // const SizedBox(
                          //   height: 20,
                          // ),
                          // const Row(
                          //   mainAxisAlignment: MainAxisAlignment.start,
                          //   children: [
                          //     Text(
                          //       'نظرة شاملة على المواصفات',
                          //       style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: ColorManager.header, fontFamily: "NotoKufiArabic"),
                          //     ),
                          //   ],
                          // ),
                          // const SizedBox(
                          //   height: 20,
                          // ),
                          // Container(
                          //   decoration: BoxDecoration(color: ColorManager.white, borderRadius: BorderRadius.circular(12)),
                          //   padding: const EdgeInsets.all(10),
                          //   child: Column(
                          //     crossAxisAlignment: CrossAxisAlignment.center,
                          //     children: [
                          //       Row(
                          //         mainAxisAlignment: MainAxisAlignment.start,
                          //         children: [
                          //           Expanded(
                          //             child: Container(
                          //               padding: const EdgeInsets.all(10),
                          //               decoration: BoxDecoration(
                          //                   borderRadius: BorderRadius.circular(12),
                          //                   border: Border.all(color: ColorManager.lightGrey2),
                          //                   color: ColorManager.white1),
                          //               child: Column(
                          //                 crossAxisAlignment: CrossAxisAlignment.center,
                          //                 children: [
                          //                   Image.asset(
                          //                     ImageManager.area,
                          //                     width: 50,
                          //                     height: 50,
                          //                   ),
                          //                   const SizedBox(
                          //                     height: 10,
                          //                   ),
                          //                   const Text('المساحة',
                          //                       textAlign: TextAlign.center,
                          //                       style: TextStyle(
                          //                           fontSize: 16, fontWeight: FontWeight.w600, color: ColorManager.header, fontFamily: "NotoKufiArabic")),
                          //                   Directionality(
                          //                     textDirection: ui.TextDirection.rtl,
                          //                     child: Text(mazadDetailsModel.data2?[0].landArea ?? "",
                          //                         textAlign: TextAlign.center,
                          //                         style: const TextStyle(
                          //                             fontSize: 14, fontWeight: FontWeight.w600, color: ColorManager.sub, fontFamily: "NotoKufiArabic")),
                          //                   ),
                          //                 ],
                          //               ),
                          //             ),
                          //           ),
                          //           const SizedBox(
                          //             width: 10,
                          //           ),
                          //           Expanded(
                          //             child: Container(
                          //               padding: const EdgeInsets.all(10),
                          //               decoration: BoxDecoration(
                          //                   borderRadius: BorderRadius.circular(12),
                          //                   border: Border.all(color: ColorManager.lightGrey2),
                          //                   color: ColorManager.white1),
                          //               child: Column(
                          //                 crossAxisAlignment: CrossAxisAlignment.center,
                          //                 children: [
                          //                   Image.asset(
                          //                     ImageManager.home,
                          //                     width: 50,
                          //                     height: 50,
                          //                   ),
                          //                   const SizedBox(
                          //                     height: 10,
                          //                   ),
                          //                   const Text('نوع التمَلُّك',
                          //                       textAlign: TextAlign.center,
                          //                       style: TextStyle(
                          //                           fontSize: 16, fontWeight: FontWeight.w600, color: ColorManager.header, fontFamily: "NotoKufiArabic")),
                          //                   Text(mazadDetailsModel.data2?[0].typeOfOwnership ?? "",
                          //                       textAlign: TextAlign.center,
                          //                       style: const TextStyle(
                          //                           fontSize: 14, fontWeight: FontWeight.w600, color: ColorManager.sub, fontFamily: "NotoKufiArabic")),
                          //                 ],
                          //               ),
                          //             ),
                          //           ),
                          //         ],
                          //       ),
                          //       const SizedBox(
                          //         height: 10,
                          //       ),
                          //       Row(
                          //         mainAxisAlignment: MainAxisAlignment.start,
                          //         children: [
                          //           Expanded(
                          //             child: Container(
                          //               padding: const EdgeInsets.all(10),
                          //               decoration: BoxDecoration(
                          //                   borderRadius: BorderRadius.circular(12),
                          //                   border: Border.all(color: ColorManager.lightGrey2),
                          //                   color: ColorManager.white1),
                          //               child: Column(
                          //                 crossAxisAlignment: CrossAxisAlignment.center,
                          //                 children: [
                          //                   Image.asset(
                          //                     ImageManager.landUse,
                          //                     width: 50,
                          //                     height: 50,
                          //                   ),
                          //                   const SizedBox(
                          //                     height: 10,
                          //                   ),
                          //                   const Text('استخدام الأراضي',
                          //                       textAlign: TextAlign.center,
                          //                       maxLines: 2,
                          //                       style: TextStyle(
                          //                           fontSize: 16, fontWeight: FontWeight.w600, color: ColorManager.header, fontFamily: "NotoKufiArabic")),
                          //                   Text(mazadDetailsModel.data2?[0].landUse ?? "",
                          //                       textAlign: TextAlign.center,
                          //                       style: const TextStyle(
                          //                           fontSize: 14, fontWeight: FontWeight.w600, color: ColorManager.sub, fontFamily: "NotoKufiArabic")),
                          //                 ],
                          //               ),
                          //             ),
                          //           ),
                          //           const SizedBox(
                          //             width: 10,
                          //           ),
                          //           Expanded(
                          //             child: Container(
                          //               padding: const EdgeInsets.all(10),
                          //               decoration: BoxDecoration(
                          //                   borderRadius: BorderRadius.circular(12),
                          //                   border: Border.all(color: ColorManager.lightGrey2),
                          //                   color: ColorManager.white1),
                          //               child: Column(
                          //                 crossAxisAlignment: CrossAxisAlignment.center,
                          //                 children: [
                          //                   Image.asset(
                          //                     ImageManager.location,
                          //                     width: 50,
                          //                     height: 50,
                          //                   ),
                          //                   const SizedBox(
                          //                     height: 10,
                          //                   ),
                          //                   const Text('الموقع',
                          //                       textAlign: TextAlign.center,
                          //                       style: TextStyle(
                          //                           fontSize: 16, fontWeight: FontWeight.w600, color: ColorManager.header, fontFamily: "NotoKufiArabic")),
                          //                   Text(mazadDetailsModel.data2?[0].location ?? "",
                          //                       textAlign: TextAlign.center,
                          //                       style: const TextStyle(
                          //                           fontSize: 14, fontWeight: FontWeight.w600, color: ColorManager.sub, fontFamily: "NotoKufiArabic")),
                          //                 ],
                          //               ),
                          //             ),
                          //           ),
                          //         ],
                          //       ),
                          //       const SizedBox(
                          //         height: 10,
                          //       ),
                          //       Row(
                          //         mainAxisAlignment: MainAxisAlignment.start,
                          //         children: [
                          //           Expanded(
                          //             child: Container(
                          //               padding: const EdgeInsets.all(10),
                          //               decoration: BoxDecoration(
                          //                   borderRadius: BorderRadius.circular(12),
                          //                   border: Border.all(color: ColorManager.lightGrey2),
                          //                   color: ColorManager.white1),
                          //               child: Column(
                          //                 crossAxisAlignment: CrossAxisAlignment.center,
                          //                 children: [
                          //                   Image.asset(
                          //                     ImageManager.state,
                          //                     width: 50,
                          //                     height: 50,
                          //                   ),
                          //                   const SizedBox(
                          //                     height: 10,
                          //                   ),
                          //                   const Text('الإمارة',
                          //                       textAlign: TextAlign.center,
                          //                       style: TextStyle(
                          //                           fontSize: 16, fontWeight: FontWeight.w600, color: ColorManager.header, fontFamily: "NotoKufiArabic")),
                          //                   Text(mazadDetailsModel.data2?[0].theCityName ?? "",
                          //                       textAlign: TextAlign.center,
                          //                       style: const TextStyle(
                          //                           fontSize: 14, fontWeight: FontWeight.w600, color: ColorManager.sub, fontFamily: "NotoKufiArabic")),
                          //                 ],
                          //               ),
                          //             ),
                          //           ),
                          //           // const SizedBox(
                          //           //   width: 10,
                          //           // ),
                          //           // Expanded(
                          //           //   child: Container(
                          //           //     padding: const EdgeInsets.all(10),
                          //           //     decoration: BoxDecoration(border: Border.all(color: ColorManager.primaryColor), color: Colors.white),
                          //           //     child: Column(
                          //           //       children: [
                          //           //         Image.asset(
                          //           //           ImageManager.home,
                          //           //           width: 50,
                          //           //           height: 50,
                          //           //         ),
                          //           //         const SizedBox(
                          //           //           height: 10,
                          //           //         ),
                          //           //         const Text('نوع التمَلُّك',
                          //           //             style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400, color: Colors.grey, fontFamily: "NotoKufiArabic")),
                          //           //         Text(mazadDetailsModel.data2?[0].typeOfOwnership ?? "",
                          //           //             style: const TextStyle(
                          //           //                 fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black, fontFamily: "NotoKufiArabic")),
                          //           //       ],
                          //           //     ),
                          //           //   ),
                          //           // ),
                          //         ],
                          //       ),
                          //     ],
                          //   ),
                          // ),
                          // const SizedBox(
                          //   height: 20,
                          // ),
                          // const Row(
                          //   mainAxisAlignment: MainAxisAlignment.start,
                          //   children: [
                          //     Text('المستندات',
                          //         style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: ColorManager.header, fontFamily: "NotoKufiArabic")),
                          //   ],
                          // ),
                          // const SizedBox(
                          //   height: 20,
                          // ),
                          // Container(
                          //   // width: double.infinity,
                          //   height: 60,
                          //   decoration: BoxDecoration(
                          //       border: Border.all(color: ColorManager.primaryColor), color: Colors.white, borderRadius: BorderRadius.circular(12)),
                          //   child: Row(
                          //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          //     children: [
                          //       Expanded(
                          //         child: Row(
                          //           mainAxisAlignment: MainAxisAlignment.start,
                          //           children: [
                          //             Container(
                          //                 height: 60,
                          //                 width: 60,
                          //                 decoration: const BoxDecoration(
                          //                     color: ColorManager.white3,
                          //                     borderRadius: BorderRadius.only(topRight: Radius.circular(12), bottomRight: Radius.circular(12))),
                          //                 padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          //                 child: AppSVGAssets.getWidget(AppSVGAssets.pdfIcon)),
                          //             const SizedBox(
                          //               width: 20,
                          //             ),
                          //             Text(
                          //               mazadDetailsModel.data2?[0].theDocumentName ?? "",
                          //               style: const TextStyle(fontSize: 18, fontFamily: "NotoKufiArabic"),
                          //               maxLines: 3,
                          //               overflow: TextOverflow.ellipsis,
                          //             ),
                          //           ],
                          //         ),
                          //       ),
                          //       InkWell(
                          //         onTap: () async {
                          //           // await downloadAndOpenFile(
                          //           //     mazadDetailsModel.data2?[0].theDocument ?? "", mazadDetailsModel.data2?[0].theDocumentName ?? "");
                          //           launchUrl(Uri.parse(mazadDetailsModel.data2?[0].theDocument ?? ""));
                          //           // if (mazadDetailsModel.data2?[0].theDocument?.toLowerCase().endsWith('.pdf') ?? false) {
                          //           //   Navigator.push(
                          //           //       // context, MaterialPageRoute(builder: (_) => PDFViewer(url: mazadDetailsModel.data2?[0].theDocument ?? "")));
                          //           //       context,
                          //           //       MaterialPageRoute(builder: (_) => PDFViewer(url: mazadDetailsModel.data2?[0].theDocument ?? "")));
                          //           // } else {
                          //           //   launchUrl(Uri.parse(mazadDetailsModel.data2?[0].theDocument ?? ""));
                          //           // }
                          //         },
                          //         child: Container(
                          //           height: 30,
                          //           padding: const EdgeInsets.symmetric(horizontal: 10),
                          //           decoration: BoxDecoration(
                          //             borderRadius: BorderRadius.circular(8),
                          //             color: ColorManager.primaryColor,
                          //           ),
                          //           child: Row(
                          //             children: [
                          //               const Text('عرض',
                          //                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: "NotoKufiArabic")),
                          //               const SizedBox(
                          //                 width: 5,
                          //               ),
                          //               AppSVGAssets.getWidget(AppSVGAssets.eye),
                          //             ],
                          //           ),
                          //         ),
                          //       ),
                          //       SizedBox(
                          //         width: 10,
                          //       )
                          //     ],
                          //   ),
                          // ),
                          // const SizedBox(
                          //   height: 20,
                          // ),
                          // Container(
                          //   // width: double.infinity,
                          //   height: 60,
                          //   decoration: BoxDecoration(
                          //       border: Border.all(color: ColorManager.primaryColor), color: Colors.white, borderRadius: BorderRadius.circular(12)),
                          //   child: Row(
                          //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          //     children: [
                          //       SizedBox(
                          //         width: 20,
                          //       ),
                          //       const Expanded(
                          //         child: Row(
                          //           mainAxisAlignment: MainAxisAlignment.start,
                          //           children: [
                          //             Text(
                          //               "الشروط والاحكام",
                          //               style: TextStyle(fontSize: 18, fontFamily: "NotoKufiArabic"),
                          //               maxLines: 3,
                          //               overflow: TextOverflow.ellipsis,
                          //             ),
                          //             SizedBox(
                          //               width: 20,
                          //             ),
                          //           ],
                          //         ),
                          //       ),
                          //       InkWell(
                          //         onTap: () async {
                          //           // await downloadAndOpenFile(
                          //           //     mazadDetailsModel.data2?[0].theDocument ?? "", mazadDetailsModel.data2?[0].theDocumentName ?? "");
                          //           // launchUrl(Uri.parse(mazadDetailsModel.data2?[0].theDocument ?? ""), mode: LaunchMode.inAppWebView);
                          //           showModalBottomSheet(
                          //             elevation: 5,
                          //             backgroundColor: Colors.white,
                          //             isScrollControlled: true,
                          //             context: context,
                          //             shape: const RoundedRectangleBorder(
                          //               borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                          //             ),
                          //             builder: (context) {
                          //               return Padding(
                          //                 padding: EdgeInsets.only(
                          //                   left: 16,
                          //                   right: 16,
                          //                   bottom: MediaQuery.of(context).viewInsets.bottom + 16, // Prevent overlap
                          //                 ),
                          //                 child: SizedBox(
                          //                   // height: MediaQuery.of(context).size.height * 0.6,
                          //                   child: SingleChildScrollView(
                          //                     child: Column(
                          //                       mainAxisSize: MainAxisSize.min,
                          //                       crossAxisAlignment: CrossAxisAlignment.start,
                          //                       children: [
                          //                         Center(
                          //                           child: Image.asset(
                          //                             ImageManager.logo,
                          //                             width: 200,
                          //                             height: 100,
                          //                           ),
                          //                         ),
                          //                         const SizedBox(height: 20),
                          //                         Text(
                          //                           termsModel.data2?[0].auctionTermsArab ?? "",
                          //                           textDirection: ui.TextDirection.rtl,
                          //                           style: const TextStyle(
                          //                             fontSize: 18,
                          //                             fontWeight: FontWeight.w600,
                          //                             color: ColorManager.header,
                          //                             fontFamily: "NotoKufiArabic",
                          //                           ),
                          //                         ),
                          //                         const SizedBox(height: 20),
                          //                         SizedBox(
                          //                           width: double.infinity,
                          //                           child: ElevatedButton(
                          //                             style: ElevatedButton.styleFrom(
                          //                               padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                          //                               backgroundColor: ColorManager.thirdColor,
                          //                             ),
                          //                             onPressed: () {
                          //                               Navigator.pop(context);
                          //                             },
                          //                             child: const Padding(
                          //                               padding: EdgeInsets.all(8.0),
                          //                               child: Text(
                          //                                 'اغلاق',
                          //                                 style: TextStyle(
                          //                                   fontSize: 18,
                          //                                   color: Colors.white,
                          //                                   fontFamily: "NotoKufiArabic",
                          //                                 ),
                          //                               ),
                          //                             ),
                          //                           ),
                          //                         ),
                          //                         const SizedBox(height: 10), // Added space for better UI
                          //                       ],
                          //                     ),
                          //                   ),
                          //                 ),
                          //               );
                          //             },
                          //           );
                          //         },
                          //         child: Container(
                          //           height: 30,
                          //           padding: const EdgeInsets.symmetric(horizontal: 10),
                          //           decoration: BoxDecoration(
                          //             borderRadius: BorderRadius.circular(8),
                          //             color: ColorManager.primaryColor,
                          //           ),
                          //           child: Row(
                          //             children: [
                          //               const Text('عرض',
                          //                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: "NotoKufiArabic")),
                          //               const SizedBox(
                          //                 width: 5,
                          //               ),
                          //               AppSVGAssets.getWidget(AppSVGAssets.eye),
                          //             ],
                          //           ),
                          //         ),
                          //       ),
                          //       const SizedBox(
                          //         width: 10,
                          //       ),
                          //     ],
                          //   ),
                          // ),
                          // const SizedBox(
                          //   height: 20,
                          // ),
                          // const Row(
                          //   mainAxisAlignment: MainAxisAlignment.start,
                          //   children: [
                          //     Text('موقع العقار',
                          //         style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: ColorManager.header, fontFamily: "NotoKufiArabic")),
                          //   ],
                          // ),
                          // const SizedBox(
                          //   height: 20,
                          // ),
                          // GestureDetector(
                          //   onTap: () => _openGoogleMaps(latitude ?? 0, longitude ?? 0),
                          //   child: ClipRRect(
                          //     borderRadius: BorderRadius.circular(10),
                          //     child: SizedBox(
                          //       height: 200,
                          //       child: GoogleMap(
                          //         trafficEnabled: true,
                          //         mapType: MapType.normal,
                          //         initialCameraPosition: CameraPosition(
                          //           target: LatLng(latitude ?? 0, longitude ?? 0),
                          //           zoom: 12,
                          //         ),
                          //         markers: {
                          //           Marker(
                          //             markerId: const MarkerId("selected_location"),
                          //             position: LatLng(latitude ?? 0, longitude ?? 0),
                          //           ),
                          //         },
                          //         onMapCreated: (GoogleMapController controller) {
                          //           setState(() {
                          //             mapController = controller;
                          //             mapController.animateCamera(
                          //               CameraUpdate.newLatLngZoom(LatLng(latitude ?? 0, longitude ?? 0), 12),
                          //             );
                          //           });
                          //         },
                          //       ),
                          //     ),
                          //   ),
                          // )
                        ],
                      ),
                    ),
                  );
                }
              },
            ),
          ),
        );
      },
    );
  }

  String getBidInsuranceWarning({required String phoneNumber}) {
    return context.locale == const Locale("en")
        ? "Please ensure that the security deposit of 1,000 dirhams is deposited into the court treasury account and contact or communicate via WhatsApp on ($phoneNumber) to follow up and start the bidding."
        : "الرجاء التأكد من إيداع المبلغ التأمينى 1,000 درهم على حساب خزينة المحكمة والاتصال او التواصل عن طريق الواتساب على رقم ($phoneNumber) للمتابعة والبدء فى المزايده.";
  }
}

class AuctionVideoCarousel extends StatefulWidget {
  const AuctionVideoCarousel({super.key});

  @override
  State<AuctionVideoCarousel> createState() => _AuctionVideoCarouselState();
}

class _AuctionVideoCarouselState extends State<AuctionVideoCarousel> {
  final List<VideoPlayerController> _videoControllers = [];

  @override
  void initState() {
    super.initState();
    final videos = HomeCubit.of(context).listOfAuctionVideosInfoModel;
    for (var video in videos) {
      final controller = VideoPlayerController.networkUrl(Uri.parse(video.videoURL ?? ""))
        ..initialize().then((_) {
          setState(() {}); // rebuild when ready
        });
      _videoControllers.add(controller);
    }
  }

  @override
  void dispose() {
    for (var controller in _videoControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void openFullScreenVideo(String videoURL) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPreview(videoURL: videoURL)));
  }

  @override
  Widget build(BuildContext context) {
    if (_videoControllers.isEmpty) {
      return const Center(child: Text("لا توجد فيديوهات."));
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: CarouselSlider(
        options: CarouselOptions(
          height: 200,
          viewportFraction: 1,
          autoPlay: false,
          onPageChanged: (index, reason) {
            setState(() {
              HomeCubit.of(context).auctionDetailsModel?.data?[0].currentIndex = index;
            });
          },
        ),
        items: List.generate(_videoControllers.length, (index) {
          final controller = _videoControllers[index];
          return Stack(
            alignment: Alignment.bottomCenter,
            children: [
              GestureDetector(
                onTap: () => openFullScreenVideo(HomeCubit.of(context).listOfAuctionVideosInfoModel[index].videoURL!),
                child: AspectRatio(aspectRatio: controller.value.aspectRatio, child: VideoPlayer(controller)),
              ),
              Positioned(
                bottom: 20,
                child: AnimatedSmoothIndicator(
                  activeIndex: HomeCubit.of(context).auctionDetailsModel?.data?[0].currentIndex ?? 0,
                  count: _videoControllers.length,
                  effect: const WormEffect(activeDotColor: ColorManager.blueBlackColor, dotHeight: 10, dotWidth: 10),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
