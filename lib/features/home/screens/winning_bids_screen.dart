import 'dart:async';

import 'package:AUC.RAK/const/colors.dart';
import 'package:AUC.RAK/features/home/cubit/home_cubit.dart';
import 'package:AUC.RAK/features/home/cubit/home_states.dart';
import 'package:AUC.RAK/features/home/screens/product_details_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'dart:math' as math;
import '../../../const/image_manager.dart';
import '../../../helper/app_endpoints.dart';
import '../models/bid_model.dart';
import '../models/bidder_model.dart';

class WinningBidsScreen extends StatefulWidget {
  const WinningBidsScreen({super.key});

  @override
  State<WinningBidsScreen> createState() => _WinningBidsScreenState();
}

class _WinningBidsScreenState extends State<WinningBidsScreen> {
  late Timer timer;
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
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return; // Prevent state updates when the widget is disposed

      var homeCubit = HomeCubit.of(context);
      var auctionList = homeCubit.winAuctions?.data;

      // Ensure remainingTimes list is initialized correctly
      if (remainingTimes.length != (auctionList?.length ?? 0)) {
        remainingTimes = List.filled((auctionList?.length ?? 0), Duration.zero);
      }

      for (int i = 0; i < (auctionList?.length ?? 0); i++) {
        DateTime auctionEndTime = DateFormat("yyyy-MM-dd").parse(
            auctionList?[i].auctionEndDate! ?? DateTime.now().toString());
        Duration timeLeft = auctionEndTime.difference(DateTime.now());

        remainingTimes[i] = timeLeft; // Update instead of adding
      }

      setState(() {}); // Update UI
    });
  }

  @override
  void initState() {
    HomeCubit.of(context).getMyWinAuction();
    _startTimer();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.white,
      appBar: AppBar(
        backgroundColor: ColorManager.white,
        centerTitle: true,
        title: Text(
          "winning_bids".tr(),
          style: GoogleFonts.alexandria(
              textStyle:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              BlocBuilder<HomeCubit, HomeStates>(
                builder: (context, state) {
                  if (state is GetWinAuctionsLoadingState) {
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 8,
                      itemBuilder: (c, i) => Card(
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
                                    borderRadius: BorderRadius.circular(8),
                                    border:
                                        Border.all(color: ColorManager.sub)),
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
                    );
                  } else {
                    if (HomeCubit.of(context).winAuctions?.data?.isNotEmpty ??
                        false) {
                      return SingleChildScrollView(
                        child: Column(
                          children: [
                            ...List.generate(
                                HomeCubit.of(context)
                                        .winAuctions
                                        ?.data
                                        ?.length ??
                                    0, (index) {
                              final item = HomeCubit.of(context)
                                  .winAuctions
                                  ?.data?[index];
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8.0),
                                child: InkWell(
                                  onTap: () {
                                    // if (_formatDuration(
                                    //         DateTime.parse(HomeCubit.of(context).pastAuctions?.data?[index].auctionEndDate ?? "${DateTime.now()}")) !=
                                    //     "auction_is_over".tr()) {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) =>
                                                ProductDetailsScreen(
                                                    auctionData: item!)));
                                    // if (SharedPreferenceHelper.getData(
                                    //       key: AppConstants.isConfirmCode,
                                    //     ) ==
                                    //     null) {
                                    //   showDialog(
                                    //     context: context,
                                    //     builder: (context) => AcceptedPinDialog(
                                    //       bidId: item?.mAZADID ?? "",
                                    //     ),
                                    //   );
                                    // } else if (SharedPreferenceHelper.getData(key: AppConstants.isConfirmCode)) {
                                    //   Navigator.push(
                                    //       context,
                                    //       MaterialPageRoute(
                                    //           builder: (context) => ProductDetailsScreen(
                                    //                 productId: item?.mAZADID ?? "",
                                    //               )));
                                    // }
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
                                            fit: StackFit.passthrough,
                                            clipBehavior: Clip.none,
                                            children: [
                                              CarouselSlider(
                                                options: CarouselOptions(
                                                  height: 120,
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
                                                  return ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                    child: CachedNetworkImage(
                                                      width: double.infinity,
                                                      height: 120,
                                                      imageUrl:
                                                          "${AppEndpoints.baseImageUrl}${i.imageURL ?? ""}",
                                                      fit: BoxFit.fill,
                                                      placeholder: (context,
                                                              url) =>
                                                          Shimmer.fromColors(
                                                        baseColor: Colors
                                                            .grey.shade300,
                                                        highlightColor: Colors
                                                            .grey.shade100,
                                                        child: Container(
                                                          // width: 200,
                                                          height: 120,
                                                          color: Colors
                                                              .grey.shade100,
                                                        ),
                                                      ),
                                                      errorWidget: (context,
                                                              url, error) =>
                                                          const Icon(
                                                              Icons
                                                                  .image_not_supported,
                                                              size: 50),
                                                    ),
                                                  );
                                                }).toList(),
                                              ),
                                              PositionedDirectional(
                                                bottom: 20,
                                                start: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    .21,
                                                child: AnimatedSmoothIndicator(
                                                  activeIndex:
                                                      item?.currentIndex ?? 0,
                                                  count:
                                                      item?.images?.length ?? 0,
                                                  effect: const WormEffect(
                                                      activeDotColor:
                                                          ColorManager
                                                              .blueBlackColor,
                                                      dotHeight: 10,
                                                      dotWidth: 10),
                                                ),
                                              ),
                                              PositionedDirectional(
                                                top: -25,
                                                end: -25,
                                                child: Transform.rotate(
                                                    angle:
                                                        -45 * (math.pi / 180),
                                                    alignment:
                                                        AlignmentDirectional
                                                            .center,
                                                    child: Image.asset(
                                                      ImageManager.win,
                                                      width: 50,
                                                      height: 50,
                                                    )),
                                              ),
                                              // PositionedDirectional(
                                              //   top: 7,
                                              //   start: 5,
                                              //   child: Container(
                                              //       decoration:
                                              //           BoxDecoration(color: ColorManager.homeHeaderColor, borderRadius: BorderRadius.circular(12)),
                                              //       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                              //       child: Row(
                                              //         mainAxisAlignment: MainAxisAlignment.start,
                                              //         children: [
                                              //           Text('auction_start_date'.tr(),
                                              //               style: GoogleFonts.alexandria(
                                              //                   textStyle: const TextStyle(fontSize: 12, color: Colors.white))),
                                              //           const SizedBox(
                                              //             width: 5,
                                              //           ),
                                              //           Text(item?.auctionStartDate ?? "",
                                              //               style: GoogleFonts.alexandria(
                                              //                   textStyle: const TextStyle(fontSize: 12, color: Colors.white))),
                                              //         ],
                                              //       )),
                                              // ),
                                            ],
                                          ),
                                          const SizedBox(
                                            height: 20,
                                          ),
                                          Text(item?.auctionName ?? "",
                                              style: GoogleFonts.alexandria(
                                                textStyle: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color: ColorManager.header),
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
                                                return const Center(
                                                    child: SizedBox(
                                                        height: 20,
                                                        width: 20,
                                                        child:
                                                            CircularProgressIndicator()));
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
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      Text("participants".tr(),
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
                                                                .activeColor,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 12),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(
                                                    height: 5,
                                                  ),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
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
                                                                .activeColor,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 12),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(
                                                    height: 5,
                                                  ),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      Text("current_price".tr(),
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
                                                        mazad.bidderNumber == 0
                                                            ? "${formatter.format(num.parse(item?.auctionPrice ?? "0"))} ${"dirhams".tr()}"
                                                            : "${heighestBidder?.bidAmount} ${"dirhams".tr()}",
                                                        style: TextStyle(
                                                            color: ColorManager
                                                                .black,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 12),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              );
                                            },
                                          ),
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
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 10, horizontal: 10),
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
                                                  (remainingTimes.isNotEmpty &&
                                                          remainingTimes[index]
                                                                  .inSeconds >
                                                              0)
                                                      ? _formatDuration(
                                                          remainingTimes[
                                                              index]) // ✅ Use the countdown timer
                                                      : "auction_is_over".tr(),
                                                  style: GoogleFonts.alexandria(
                                                    textStyle: const TextStyle(
                                                        fontSize: 16,
                                                        color: Colors.black),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(
                              height: 100,
                            )
                          ],
                        ),
                      );
                    } else {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            height: 250,
                            width: double.infinity,
                          ),
                          Text(
                            "no_bids_found".tr(),
                            style: const TextStyle(
                                color: Colors.black,
                                fontSize: 20,
                                fontWeight: FontWeight.w500),
                          ),
                        ],
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
