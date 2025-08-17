import 'dart:async';

import 'package:AUC.RAK/const/colors.dart';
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
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../models/bid_model.dart';
import '../models/bidder_model.dart';

class MyBidsScreen extends StatefulWidget {
  const MyBidsScreen({super.key});

  @override
  State<MyBidsScreen> createState() => _MyBidsScreenState();
}

class _MyBidsScreenState extends State<MyBidsScreen> {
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
      var auctionList = homeCubit.selectedAuctions == "current_bids" ? homeCubit.currentAuctions?.data : homeCubit.pastAuctions?.data;

      // Ensure remainingTimes list is initialized correctly
      if (remainingTimes.length != (auctionList?.length ?? 0)) {
        remainingTimes = List.filled((auctionList?.length ?? 0), Duration.zero);
      }

      for (int i = 0; i < (auctionList?.length ?? 0); i++) {
        DateTime auctionEndTime = DateFormat("yyyy-MM-dd").parse(auctionList?[i].auctionEndDate! ?? DateTime.now().toString());
        Duration timeLeft = auctionEndTime.difference(DateTime.now());

        remainingTimes[i] = timeLeft; // Update instead of adding
      }

      setState(() {}); // Update UI
    });
  }

  @override
  void initState() {
    HomeCubit.of(context).selectedAuctions == "current_bids" ? HomeCubit.of(context).getMyCurrentAuctions() : HomeCubit.of(context).getMyPastAuctions();
    _startTimer();
    super.initState();
  }

  // Future<void> onRefresh() async {
  //   await HomeCubit.of(context).getAuctionOfMainCat("1");
  //   _startTimer();
  // }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  bool status = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.white,
      appBar: AppBar(backgroundColor: ColorManager.white, title: Text("my_bids".tr()), centerTitle: true, leading: Container()),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            height: 50,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(50), color: ColorManager.white1),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        HomeCubit.of(context).selectedAuctions = "current_bids";
                      });
                      HomeCubit.of(context).getMyCurrentAuctions();
                      _startTimer();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(color: HomeCubit.of(context).selectedAuctions == "current_bids" ? ColorManager.sub : ColorManager.white1),
                        color: HomeCubit.of(context).selectedAuctions == "current_bids" ? ColorManager.activeColor : ColorManager.white1,
                      ),
                      child: Center(
                        child: Text(
                          "current_bids".tr(),
                          style: GoogleFonts.alexandria(textStyle: TextStyle(color: HomeCubit.of(context).selectedAuctions == "current_bids" ? ColorManager.white : ColorManager.grey)),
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
                        HomeCubit.of(context).selectedAuctions = "completed_bids";
                      });
                      HomeCubit.of(context).getMyPastAuctions();
                      _startTimer();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(color: HomeCubit.of(context).selectedAuctions == "completed_bids" ? ColorManager.sub : ColorManager.white1),
                        color: HomeCubit.of(context).selectedAuctions == "completed_bids" ? ColorManager.activeColor : ColorManager.white1,
                      ),
                      child: Center(
                        child: Text(
                          "completed_bids".tr(),
                          style: GoogleFonts.alexandria(textStyle: TextStyle(color: HomeCubit.of(context).selectedAuctions == "completed_bids" ? ColorManager.white : ColorManager.grey)),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          BlocConsumer<HomeCubit, HomeStates>(
            buildWhen: (previous, current) {
              return current is GetCurrentAuctionsLoadingState ||
                  current is GetCurrentAuctionsLoadedState ||
                  current is GetCurrentAuctionsErrorState ||
                  current is GetPastAuctionsLoadingState ||
                  current is GetPastAuctionsLoadedState ||
                  current is GetPastAuctionsErrorState;
            },
            builder: (context, state) {
              if (state is GetCurrentAuctionsLoadingState || state is GetPastAuctionsLoadingState) {
                return Expanded(
                  child: ListView.builder(
                    itemCount: 8,
                    itemBuilder: (c, i) => Card(
                      color: ColorManager.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(5),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Shimmer.fromColors(
                              baseColor: Colors.grey.shade300,
                              highlightColor: Colors.grey.shade100,
                              child: Container(
                                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                                width: double.infinity,
                                height: 120,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Shimmer.fromColors(
                              baseColor: Colors.grey.shade300,
                              highlightColor: Colors.grey.shade100,
                              child: Container(
                                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                                width: 100,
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
                            const SizedBox(height: 15),
                            Center(
                              child: Shimmer.fromColors(
                                baseColor: Colors.grey.shade300,
                                highlightColor: Colors.grey.shade100,
                                child: Container(
                                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                                  width: 100,
                                  height: 20,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: ColorManager.sub),
                              ),
                              child: Shimmer.fromColors(
                                baseColor: Colors.grey.shade300,
                                highlightColor: Colors.grey.shade100,
                                child: Container(
                                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                                  width: double.infinity,
                                  height: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              } else if (state is GetPastAuctionsLoadedState) {
                if (HomeCubit.of(context).pastAuctions?.data?.isNotEmpty ?? false) {
                  return Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          ...List.generate(HomeCubit.of(context).pastAuctions?.data?.length ?? 0, (index) {
                            final item = HomeCubit.of(context).pastAuctions?.data?[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: InkWell(
                                onTap: () {
                                  // if (_formatDuration(
                                  //         DateTime.parse(HomeCubit.of(context).pastAuctions?.data?[index].auctionEndDate ?? "${DateTime.now()}")) !=
                                  //     "auction_is_over".tr()) {
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetailsScreen(auctionData: item!)));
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
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  child: Padding(
                                    padding: const EdgeInsets.all(5),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Stack(
                                          children: [
                                            CarouselSlider(
                                              options: CarouselOptions(
                                                height: 120,
                                                viewportFraction: 1,
                                                onPageChanged: (index, reason) {
                                                  setState(() {
                                                    item?.currentIndex = index;
                                                  });
                                                },
                                                autoPlay: true,
                                              ),
                                              items: item?.images?.map((i) {
                                                return Stack(
                                                  // Wrap image inside Stack
                                                  alignment: Alignment.bottomCenter,
                                                  children: [
                                                    ClipRRect(
                                                      borderRadius: BorderRadius.circular(10),
                                                      child: CachedNetworkImage(
                                                        width: double.infinity,
                                                        height: 120,
                                                        imageUrl: "${AppEndpoints.baseImageUrl}${i.imageURL ?? ""}",
                                                        fit: BoxFit.fill,
                                                        placeholder: (context, url) => Shimmer.fromColors(
                                                          baseColor: Colors.grey.shade300,
                                                          highlightColor: Colors.grey.shade100,
                                                          child: Container(height: 120, color: Colors.grey.shade100),
                                                        ),
                                                        errorWidget: (context, url, error) => const Icon(Icons.image_not_supported, size: 50),
                                                      ),
                                                    ),
                                                    Positioned(
                                                      bottom: 20, // Keep dots inside the image
                                                      child: AnimatedSmoothIndicator(
                                                        activeIndex: item.currentIndex,
                                                        count: item.images?.length ?? 0,
                                                        effect: const WormEffect(activeDotColor: ColorManager.blueBlackColor, dotHeight: 10, dotWidth: 10),
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              }).toList(),
                                            ),
                                            PositionedDirectional(
                                              top: 7,
                                              end: 5,
                                              child: InkWell(
                                                onTap: () {
                                                  setState(() {
                                                    if (item?.auctionFav == "NO") {
                                                      item?.auctionFav = "YES";
                                                      HomeCubit.of(context).addAuctionToFav((item?.auctionID ?? 0).toString());
                                                    } else {
                                                      item?.auctionFav = "NO";
                                                      HomeCubit.of(context).removeAuctionFromFav((item?.auctionID ?? 0).toString());
                                                    }
                                                  });
                                                },
                                                child: Container(
                                                  padding: const EdgeInsets.all(5),
                                                  decoration: BoxDecoration(shape: BoxShape.circle, color: ColorManager.sub.withOpacity(.05)),
                                                  child: Center(
                                                    child: Icon(
                                                      item?.auctionFav == "YES" ? Icons.favorite_outlined : Icons.favorite_border_outlined,
                                                      size: 24,
                                                      color: item?.auctionFav == "YES" ? ColorManager.redColor : Colors.black,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 20),
                                        Text(
                                          item?.auctionName ?? "",
                                          style: GoogleFonts.alexandria(
                                            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: ColorManager.header),
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        StreamBuilder<BidModel>(
                                          stream: HomeCubit.of(context).getWaitingListCountStream(productId: (item?.auctionID ?? 0).toString()),
                                          builder: (context, AsyncSnapshot<BidModel> snapshot) {
                                            if (!snapshot.hasData) {
                                              return const Center(child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator()));
                                            }
                                            var mazad = snapshot.data!;
                                            List<BidderModel> allBids = mazad.bidders ?? [];
                                            BidderModel? heighestBidder = HomeCubit.of(context).findHighestBidder(allBids);
                                            return Column(
                                              children: [
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "participants".tr(),
                                                      style: GoogleFonts.alexandria(
                                                        textStyle: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 115),
                                                    Text(
                                                      "${(mazad.bidderNumber ?? 0) >= (item?.countOfBidders ?? 0) ? mazad.bidderNumber ?? 0 : (item?.countOfBidders ?? 0)}",
                                                      style: const TextStyle(color: ColorManager.activeColor, fontWeight: FontWeight.bold, fontSize: 12),
                                                    ),
                                                  ],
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
                                                    const SizedBox(width: 63),
                                                    Text(
                                                      "${formatter.format(num.parse(item?.auctionPrice ?? "0"))} ${"dirhams".tr()}",
                                                      style: const TextStyle(color: ColorManager.activeColor, fontWeight: FontWeight.bold, fontSize: 12),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 5),
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "current_price".tr(),
                                                      style: GoogleFonts.alexandria(
                                                        textStyle: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 100),
                                                    Text(
                                                      mazad.bidderNumber == 0
                                                          ? "${formatter.format(num.parse(item?.auctionPrice ?? "0"))} ${"dirhams".tr()}"
                                                          : "${heighestBidder?.bidAmount ?? ""} ${"dirhams".tr()}",
                                                      style: TextStyle(color: ColorManager.black, fontWeight: FontWeight.bold, fontSize: 12),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                        const SizedBox(height: 15),
                                        Center(
                                          child: Text(
                                            "time_left_to_end".tr(),
                                            style: GoogleFonts.alexandria(
                                              textStyle: const TextStyle(fontSize: 12, color: ColorManager.primaryColor, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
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
                                                (remainingTimes.isNotEmpty && remainingTimes[index].inSeconds > 0)
                                                    ? _formatDuration(remainingTimes[index]) // ✅ Use the countdown timer
                                                    : "auction_is_over".tr(),
                                                style: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 16, color: Colors.black)),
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
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  );
                } else {
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "no_bids_found".tr(),
                          style: const TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  );
                }
              } else if (state is GetCurrentAuctionsLoadedState) {
                if (HomeCubit.of(context).currentAuctions?.data?.isNotEmpty ?? false) {
                  return Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          ...List.generate(HomeCubit.of(context).currentAuctions?.data?.length ?? 0, (index) {
                            final item = HomeCubit.of(context).currentAuctions?.data?[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: InkWell(
                                onTap: () {
                                  // if (_formatDuration(DateTime.parse(
                                  //         HomeCubit.of(context).currentAuctions?.data?[index].auctionEndDate ?? "${DateTime.now()}")) !=
                                  //     "auction_is_over".tr()) {
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetailsScreen(auctionData: item!)));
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
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  child: Padding(
                                    padding: const EdgeInsets.all(5),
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
                                                  // setState(() {
                                                  //   item?.currentIndex = index;
                                                  // });
                                                },
                                                autoPlay: true,
                                              ),
                                              items: item?.images?.map((i) {
                                                return Stack(
                                                  // Wrap image inside Stack
                                                  alignment: Alignment.bottomCenter,
                                                  children: [
                                                    ClipRRect(
                                                      borderRadius: BorderRadius.circular(10),
                                                      child: CachedNetworkImage(
                                                        width: double.infinity,
                                                        height: 300,
                                                        imageUrl: "${AppEndpoints.baseImageUrl}${i.imageURL ?? ""}",
                                                        fit: BoxFit.fill,
                                                        placeholder: (context, url) => Shimmer.fromColors(
                                                          baseColor: Colors.grey.shade300,
                                                          highlightColor: Colors.grey.shade100,
                                                          child: Container(height: 120, color: Colors.grey.shade100),
                                                        ),
                                                        errorWidget: (context, url, error) => const Icon(Icons.image_not_supported, size: 50),
                                                      ),
                                                    ),
                                                    Positioned(
                                                      bottom: 20, // Keep dots inside the image
                                                      child: AnimatedSmoothIndicator(
                                                        activeIndex: item.currentIndex,
                                                        count: item.images?.length ?? 0,
                                                        effect: const WormEffect(activeDotColor: ColorManager.blueBlackColor, dotHeight: 10, dotWidth: 10),
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              }).toList(),
                                            ),
                                            PositionedDirectional(
                                              top: 7,
                                              end: 5,
                                              child: InkWell(
                                                onTap: () {
                                                  setState(() {
                                                    if (item?.auctionFav == "NO") {
                                                      item?.auctionFav = "YES";
                                                      HomeCubit.of(context).addAuctionToFav((item?.auctionID ?? 0).toString());
                                                    } else {
                                                      item?.auctionFav = "NO";
                                                      HomeCubit.of(context).removeAuctionFromFav((item?.auctionID ?? 0).toString());
                                                    }
                                                  });
                                                },
                                                child: Container(
                                                  padding: const EdgeInsets.all(5),
                                                  decoration: BoxDecoration(shape: BoxShape.circle, color: ColorManager.sub.withOpacity(.05)),
                                                  child: Center(
                                                    child: Icon(
                                                      item?.auctionFav == "YES" ? Icons.favorite_outlined : Icons.favorite_border_outlined,
                                                      size: 24,
                                                      color: item?.auctionFav == "YES" ? ColorManager.redColor : Colors.black,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            PositionedDirectional(
                                              top: 7,
                                              start: 5,
                                              child: Container(
                                                decoration: BoxDecoration(color: ColorManager.homeHeaderColor, borderRadius: BorderRadius.circular(12)),
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'auction_start_date'.tr(),
                                                      style: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 12, color: Colors.white)),
                                                    ),
                                                    const SizedBox(width: 5),
                                                    Text(
                                                      item?.auctionStartDate ?? "",
                                                      style: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 12, color: Colors.white)),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 20),
                                        Text(
                                          item?.auctionName ?? "",
                                          style: GoogleFonts.alexandria(
                                            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: ColorManager.header),
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        StreamBuilder<BidModel>(
                                          stream: HomeCubit.of(context).getWaitingListCountStream(productId: (item?.auctionID ?? 0).toString()),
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
                                            BidderModel? heighestBidder = HomeCubit.of(context).findHighestBidder(allBids);
                                            return Column(
                                              children: [
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "participants".tr(),
                                                      style: GoogleFonts.alexandria(
                                                        textStyle: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 115),
                                                    Text(
                                                      "${(mazad.bidderNumber ?? 0) >= (item?.countOfBidders ?? 0) ? mazad.bidderNumber ?? 0 : (item?.countOfBidders ?? 0)}",
                                                      style: const TextStyle(color: ColorManager.activeColor, fontWeight: FontWeight.bold, fontSize: 12),
                                                    ),
                                                  ],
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
                                                    const SizedBox(width: 63),
                                                    Text(
                                                      "${formatter.format(num.parse(item?.auctionPrice ?? "0"))} ${"dirhams".tr()}",
                                                      style: const TextStyle(color: ColorManager.activeColor, fontWeight: FontWeight.bold, fontSize: 12),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 5),
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "current_price".tr(),
                                                      style: GoogleFonts.alexandria(
                                                        textStyle: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 100),
                                                    Text(
                                                      mazad.bidderNumber == 0
                                                          ? "${formatter.format(num.parse(item?.auctionPrice ?? "0"))} ${"dirhams".tr()}"
                                                          : "${heighestBidder?.bidAmount ?? ""} ${"dirhams".tr()}",
                                                      style: TextStyle(color: ColorManager.black, fontWeight: FontWeight.bold, fontSize: 12),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                        const SizedBox(height: 15),
                                        Center(
                                          child: Text(
                                            "time_left_to_end".tr(),
                                            style: GoogleFonts.alexandria(
                                              textStyle: const TextStyle(fontSize: 12, color: ColorManager.primaryColor, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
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
                                                (remainingTimes.isNotEmpty && remainingTimes[index].inSeconds > 0)
                                                    ? _formatDuration(remainingTimes[index]) // ✅ Use the countdown timer
                                                    : "auction_is_over".tr(),
                                                style: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 16, color: Colors.black)),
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
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  );
                } else {
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "no_bids_found".tr(),
                          style: const TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  );
                }
              } else {
                return const SizedBox();
              }
            },
            listener: (context, state) {
              // if (state is GetCurrentOrdersErrorState) {
              //   showToast(message: state.error);
              // }
            },
          ),
        ],
      ),
    );
  }
}
