import 'dart:async';
import 'package:AUC.RAK/features/home/cubit/home_cubit.dart';
import 'package:AUC.RAK/features/home/cubit/home_states.dart';
import 'package:AUC.RAK/features/home/screens/product_details_screen.dart';
import 'package:AUC.RAK/helper/app_endpoints.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../const/colors.dart';
import '../../../services/shared_preference.dart';
import '../models/bid_model.dart';
import '../models/bidder_model.dart';

class AllMyBidsScreen extends StatefulWidget {
  const AllMyBidsScreen({super.key});

  @override
  State<AllMyBidsScreen> createState() => _AllMyBidsScreenState();
}

class _AllMyBidsScreenState extends State<AllMyBidsScreen> {
  late Timer _timer;
  List<Duration> remainingTimes = [];

  final NumberFormat formatter = NumberFormat('#,##0', 'ar');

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
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return; // Prevent state updates when the widget is disposed

      var homeCubit = HomeCubit.of(context);
      var auctionList = homeCubit.auctionInCatModel?.data ?? [];

      // Ensure remainingTimes list is initialized correctly
      if (remainingTimes.length != auctionList.length) {
        remainingTimes = List.filled(auctionList.length, Duration.zero);
      }

      for (int i = 0; i < auctionList.length; i++) {
        DateTime auctionEndTime =
        DateFormat("yyyy-MM-dd").parse(auctionList[i].auctionEndDate!);
        Duration timeLeft = auctionEndTime.difference(DateTime.now());

        remainingTimes[i] = timeLeft; // Update instead of adding
      }

      setState(() {}); // Update UI
    });
  }

  @override
  void initState() {
    HomeCubit.of(context).getAllAuctions();
    _startTimer();
    super.initState();
  }

  Future<void> onRefresh() async {
    await HomeCubit.of(context).getAllAuctions();
    _startTimer();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.white1,
      body: BlocBuilder<HomeCubit, HomeStates>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: onRefresh,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(
                    height: 50,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(
                        width: 100,
                      ),
                      Text(
                        "all_my_bids".tr(),
                        style: GoogleFonts.alexandria(
                            textStyle: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18)),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: state is GetMazadsInHomeLoadingState
                        ? GridView.builder(
                      itemCount: 4,
                      gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 400,
                          mainAxisExtent: 340,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12),
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemBuilder: (context, index) => Card(
                        color: ColorManager.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Shimmer.fromColors(
                                  baseColor: Colors.grey.shade300,
                                  highlightColor: Colors.grey.shade100,
                                  child: Container(
                                    decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius:
                                        BorderRadius.circular(12)),
                                    width: double.infinity,
                                    height: 120,
                                  )),
                              const SizedBox(
                                height: 20,
                              ),
                              Shimmer.fromColors(
                                  baseColor: Colors.grey.shade300,
                                  highlightColor: Colors.grey.shade100,
                                  child: Container(
                                    decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius:
                                        BorderRadius.circular(12)),
                                    width: 100,
                                    height: 20,
                                  )),
                              const SizedBox(
                                height: 5,
                              ),
                              Shimmer.fromColors(
                                  baseColor: Colors.grey.shade300,
                                  highlightColor: Colors.grey.shade100,
                                  child: Container(
                                    decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius:
                                        BorderRadius.circular(12)),
                                    width: double.infinity,
                                    height: 20,
                                  )),
                              const SizedBox(
                                height: 5,
                              ),
                              Shimmer.fromColors(
                                  baseColor: Colors.grey.shade300,
                                  highlightColor: Colors.grey.shade100,
                                  child: Container(
                                    decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius:
                                        BorderRadius.circular(12)),
                                    width: double.infinity,
                                    height: 20,
                                  )),
                              const SizedBox(
                                height: 5,
                              ),
                              Shimmer.fromColors(
                                  baseColor: Colors.grey.shade300,
                                  highlightColor: Colors.grey.shade100,
                                  child: Container(
                                    decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius:
                                        BorderRadius.circular(12)),
                                    width: double.infinity,
                                    height: 20,
                                  )),
                              const SizedBox(
                                height: 15,
                              ),
                              Center(
                                child: Shimmer.fromColors(
                                    baseColor: Colors.grey.shade300,
                                    highlightColor: Colors.grey.shade100,
                                    child: Container(
                                      decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          borderRadius:
                                          BorderRadius.circular(12)),
                                      width: 100,
                                      height: 20,
                                    )),
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 10, horizontal: 10),
                                decoration: BoxDecoration(
                                    borderRadius:
                                    BorderRadius.circular(8),
                                    border: Border.all(
                                        color: ColorManager.sub)),
                                child: Shimmer.fromColors(
                                    baseColor: Colors.grey.shade300,
                                    highlightColor: Colors.grey.shade100,
                                    child: Container(
                                      decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          borderRadius:
                                          BorderRadius.circular(12)),
                                      width: double.infinity,
                                      height: 20,
                                    )),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                        : (HomeCubit.of(context)
                        .auctionInCatModel
                        ?.data
                        ?.isEmpty ??
                        false) ||
                        HomeCubit.of(context).auctionInCatModel?.data ==
                            null
                        ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            height:
                            MediaQuery.of(context).size.height *
                                .43,
                          ),
                          Text(
                            "no_bids_found".tr(),
                            style: const TextStyle(
                                color: Colors.black,
                                fontSize: 20,
                                fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    )
                        : GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: HomeCubit.of(context)
                          .auctionInCatModel
                          ?.data
                          ?.length ??
                          0,
                      gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 400,
                          mainAxisExtent: 390,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12),
                      itemBuilder: (context, index) {
                        final item = HomeCubit.of(context)
                            .auctionInCatModel
                            ?.data?[index];
                        return InkWell(
                          onTap: () {
                            // if (_formatDuration(DateTime.parse(
                            //         HomeCubit.of(context).auctionInCatModel?.data?[index].auctionEndDate ?? "${DateTime.now()}")) !=
                            //     "auction_is_over".tr()) {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        ProductDetailsScreen(
                                            auctionData: item!)));
                            // }
                          },
                          child: Card(
                            color: ColorManager.white,
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(12)),
                            child: Padding(
                              padding: const EdgeInsets.all(5),
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Stack(
                                    children: [
                                      CarouselSlider(
                                        options: CarouselOptions(
                                          height: 150,
                                          viewportFraction: 1,
                                          onPageChanged:
                                              (index, reason) {
                                            setState(() {
                                              item?.currentIndex =
                                                  index;
                                            });
                                          },
                                          autoPlay: true,
                                        ),
                                        items: item?.images?.map((i) {
                                          return Stack(
                                            // Wrap image inside Stack
                                            alignment: Alignment
                                                .bottomCenter,
                                            children: [
                                              ClipRRect(
                                                borderRadius:
                                                BorderRadius
                                                    .circular(10),
                                                child:
                                                CachedNetworkImage(
                                                  width: MediaQuery.of(
                                                      context)
                                                      .size
                                                      .width *
                                                      .80,
                                                  height: 150,
                                                  imageUrl:
                                                  "${AppEndpoints.baseImageUrl}${i.imageURL ?? ""}",
                                                  fit: BoxFit.cover,
                                                  placeholder: (context,
                                                      url) =>
                                                      Shimmer
                                                          .fromColors(
                                                        baseColor: Colors
                                                            .grey
                                                            .shade300,
                                                        highlightColor:
                                                        Colors.grey
                                                            .shade100,
                                                        child: Container(
                                                          height: 120,
                                                          color: Colors
                                                              .grey
                                                              .shade100,
                                                        ),
                                                      ),
                                                  errorWidget: (context,
                                                      url,
                                                      error) =>
                                                  const Icon(
                                                      Icons
                                                          .image_not_supported,
                                                      size: 50),
                                                ),
                                              ),
                                              Positioned(
                                                bottom:
                                                20, // Keep dots within image
                                                child:
                                                AnimatedSmoothIndicator(
                                                  activeIndex: item
                                                      .currentIndex,
                                                  count: item.images
                                                      ?.length ??
                                                      0,
                                                  effect:
                                                  const WormEffect(
                                                    activeDotColor:
                                                    ColorManager
                                                        .blueBlackColor,
                                                    dotHeight: 10,
                                                    dotWidth: 10,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          );
                                        }).toList(),
                                      ),
                                      if (SharedPreferenceHelper
                                          .loadUserData()
                                          .token !=
                                          null)
                                        PositionedDirectional(
                                          top: 7,
                                          end: 5,
                                          child: Column(
                                            children: [
                                              InkWell(
                                                onTap: () {
                                                  setState(() {
                                                    if (item?.auctionFav ==
                                                        "NO") {
                                                      setState(() {
                                                        item?.auctionFav =
                                                        "YES";
                                                      });
                                                      HomeCubit.of(
                                                          context)
                                                          .addAuctionToFav(
                                                          (item?.auctionID ??
                                                              0)
                                                              .toString());
                                                    } else {
                                                      setState(() {
                                                        item?.auctionFav =
                                                        "NO";
                                                      });
                                                      HomeCubit.of(
                                                          context)
                                                          .removeAuctionFromFav(
                                                          (item?.auctionID ??
                                                              0)
                                                              .toString());
                                                    }
                                                  });
                                                },
                                                child: Container(
                                                  padding:
                                                  const EdgeInsets
                                                      .all(5),
                                                  decoration: BoxDecoration(
                                                      shape: BoxShape
                                                          .circle,
                                                      color: ColorManager
                                                          .sub
                                                          .withOpacity(
                                                          .05)),
                                                  child: Center(
                                                    child: Icon(
                                                      item?.auctionFav ==
                                                          "YES"
                                                          ? Icons
                                                          .favorite_outlined
                                                          : Icons
                                                          .favorite_border_outlined,
                                                      size: 24,
                                                      color: item?.auctionFav ==
                                                          "YES"
                                                          ? ColorManager
                                                          .redColor
                                                          : Colors
                                                          .black,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(
                                                height: 10,
                                              ),
                                              InkWell(
                                                onTap: () {
                                                  HomeCubit.of(
                                                      context)
                                                      .shareAuction(
                                                      auction:
                                                      item!);
                                                  // Share.share("https://codevance.org/AUCRAC/Users/Auction/${(item?.auctionID ?? 0).toString()}");
                                                },
                                                child: Container(
                                                  padding:
                                                  const EdgeInsets
                                                      .all(5),
                                                  decoration: BoxDecoration(
                                                      shape: BoxShape
                                                          .circle,
                                                      color: ColorManager
                                                          .sub
                                                          .withOpacity(
                                                          .05)),
                                                  child: const Center(
                                                    child: Icon(
                                                      Icons
                                                          .share_outlined,
                                                      size: 24,
                                                      color: ColorManager
                                                          .blueBlackColor,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 20,
                                  ),
                                  Text(item?.auctionName ?? "",
                                      style: GoogleFonts.alexandria(
                                        textStyle: const TextStyle(
                                            fontSize: 16,
                                            fontWeight:
                                            FontWeight.bold,
                                            color:
                                            ColorManager.header),
                                      )),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  StreamBuilder<BidModel>(
                                    stream: HomeCubit.of(context)
                                        .getWaitingListCountStream(
                                        productId:
                                        (item?.auctionID ?? 0)
                                            .toString()),
                                    builder: (context,
                                        AsyncSnapshot<BidModel>
                                        snapshot) {
                                      if (!snapshot.hasData) {
                                        return Column(
                                          children: [
                                            Shimmer.fromColors(
                                                baseColor: Colors
                                                    .grey.shade300,
                                                highlightColor: Colors
                                                    .grey.shade100,
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                      color: Colors
                                                          .grey
                                                          .shade100,
                                                      borderRadius:
                                                      BorderRadius
                                                          .circular(
                                                          12)),
                                                  width:
                                                  double.infinity,
                                                  height: 20,
                                                )),
                                            const SizedBox(
                                              height: 5,
                                            ),
                                            Shimmer.fromColors(
                                                baseColor: Colors
                                                    .grey.shade300,
                                                highlightColor: Colors
                                                    .grey.shade100,
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                      color: Colors
                                                          .grey
                                                          .shade100,
                                                      borderRadius:
                                                      BorderRadius
                                                          .circular(
                                                          12)),
                                                  width:
                                                  double.infinity,
                                                  height: 20,
                                                )),
                                            const SizedBox(
                                              height: 5,
                                            ),
                                            Shimmer.fromColors(
                                                baseColor: Colors
                                                    .grey.shade300,
                                                highlightColor: Colors
                                                    .grey.shade100,
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                      color: Colors
                                                          .grey
                                                          .shade100,
                                                      borderRadius:
                                                      BorderRadius
                                                          .circular(
                                                          12)),
                                                  width:
                                                  double.infinity,
                                                  height: 20,
                                                )),
                                          ],
                                        );
                                      }
                                      var mazad = snapshot.data!;
                                      List<BidderModel> allBids =
                                          mazad.bidders ?? [];
                                      BidderModel? heighestBidder =
                                      HomeCubit.of(context)
                                          .findHighestBidder(
                                          allBids);
                                      return Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                  "participants".tr(),
                                                  style: GoogleFonts
                                                      .alexandria(
                                                    textStyle: TextStyle(
                                                        color:
                                                        ColorManager
                                                            .black,
                                                        fontWeight:
                                                        FontWeight
                                                            .w400,
                                                        fontSize: 12),
                                                  )),
                                              const SizedBox(
                                                width: 115,
                                              ),
                                              Text(
                                                "${(mazad.bidderNumber ?? 0) >= (item?.countOfBidders ?? 0) ? mazad.bidderNumber ?? 0 : (item?.countOfBidders ?? 0)}",
                                                style: const TextStyle(
                                                    color: ColorManager
                                                        .blueBlackColor,
                                                    fontWeight:
                                                    FontWeight
                                                        .bold,
                                                    fontSize: 12),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(
                                            height: 5,
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                  "original_offer_price"
                                                      .tr(),
                                                  style: GoogleFonts
                                                      .alexandria(
                                                    textStyle: TextStyle(
                                                        color:
                                                        ColorManager
                                                            .black,
                                                        fontWeight:
                                                        FontWeight
                                                            .w400,
                                                        fontSize: 12),
                                                  )),
                                              const SizedBox(
                                                width: 63,
                                              ),
                                              Text(
                                                "${formatter.format(num.parse(item?.auctionPrice ?? "0"))} ${"dirhams".tr()}",
                                                style: const TextStyle(
                                                    color: ColorManager
                                                        .blueBlackColor,
                                                    fontWeight:
                                                    FontWeight
                                                        .bold,
                                                    fontSize: 12),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(
                                            height: 5,
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                  "current_price"
                                                      .tr(),
                                                  style: GoogleFonts
                                                      .alexandria(
                                                    textStyle: TextStyle(
                                                        color:
                                                        ColorManager
                                                            .black,
                                                        fontWeight:
                                                        FontWeight
                                                            .w400,
                                                        fontSize: 12),
                                                  )),
                                              const SizedBox(
                                                width: 100,
                                              ),
                                              Text(
                                                mazad.bidderNumber ==
                                                    0
                                                    ? "${formatter.format(num.parse(item?.auctionPrice ?? "0"))} ${"dirhams".tr()}"
                                                    : "${heighestBidder?.bidAmount ?? "0"} ${"dirhams".tr()}",
                                                style: TextStyle(
                                                    color:
                                                    ColorManager
                                                        .black,
                                                    fontWeight:
                                                    FontWeight
                                                        .bold,
                                                    fontSize: 12),
                                              ),
                                            ],
                                          ),
                                        ],
                                      );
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
                                  //           "${item?.countOfBidders ?? 0}",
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
                                  //           "${formatter.format(num.parse(item?.auctionPrice ?? "0"))} ${"dirhams".tr()}",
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
                                  //           "${formatter.format(num.parse((item?.maxAuctionPriceFromBidders?.isEmpty ?? false) ? item?.auctionPrice ?? "0" : item?.maxAuctionPriceFromBidders ?? "0"))} ${"dirhams".tr()}",
                                  //           style: TextStyle(color: ColorManager.black, fontWeight: FontWeight.bold, fontSize: 12),
                                  //         ),
                                  //       ],
                                  //     ),
                                  //   ],
                                  // ),
                                  const SizedBox(
                                    height: 15,
                                  ),
                                  Center(
                                    child: Text(
                                      "time_left_to_end".tr(),
                                      style: GoogleFonts.alexandria(
                                          textStyle: const TextStyle(
                                              fontSize: 12,
                                              color: ColorManager
                                                  .primaryColor,
                                              fontWeight:
                                              FontWeight.bold)),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Container(
                                    padding:
                                    const EdgeInsets.symmetric(
                                        vertical: 10,
                                        horizontal: 10),
                                    decoration: BoxDecoration(
                                      borderRadius:
                                      BorderRadius.circular(8),
                                      border: Border.all(
                                          color: ColorManager.sub),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.start,
                                      children: [
                                        const Icon(
                                            Icons
                                                .hourglass_empty_outlined,
                                            color: ColorManager
                                                .primaryColor),
                                        const SizedBox(width: 15),
                                        Text(
                                          (remainingTimes
                                              .isNotEmpty &&
                                              remainingTimes[
                                              index]
                                                  .inSeconds >
                                                  0)
                                              ? _formatDuration(
                                              remainingTimes[
                                              index]) // ✅ Use the countdown timer
                                              : "auction_is_over"
                                              .tr(),
                                          style:
                                          GoogleFonts.alexandria(
                                            textStyle:
                                            const TextStyle(
                                                fontSize: 16,
                                                color:
                                                Colors.black),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

