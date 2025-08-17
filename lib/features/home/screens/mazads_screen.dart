import 'dart:async';
import 'dart:math' as math;
import 'package:AUC.RAK/const/image_manager.dart';
import 'package:AUC.RAK/features/home/cubit/home_cubit.dart';
import 'package:AUC.RAK/features/home/cubit/home_states.dart';
import 'package:AUC.RAK/features/home/screens/product_details_screen.dart';
import 'package:AUC.RAK/helper/app_endpoints.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_database/firebase_database.dart';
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
import 'package:AUC.RAK/widgets/remaining_time.dart';

class MazadsScreen extends StatefulWidget {
  final String catName;
  final String catID;

  const MazadsScreen({super.key, required this.catName, required this.catID});

  @override
  State<MazadsScreen> createState() => _MazadsScreenState();
}

class _MazadsScreenState extends State<MazadsScreen> {
  final NumberFormat formatter = NumberFormat('#,##0', 'ar');

  @override
  void initState() {
    HomeCubit.of(context).getAuctionOfMainCat(widget.catID);
    super.initState();
  }

  Future<void> onRefresh() async {
    await HomeCubit.of(context).getAuctionOfMainCat(widget.catID);
  }

  @override
  void dispose() {
    super.dispose();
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
          HomeCubit.of(context).getAuctionOfMainCat(widget.catID);
        }
        return BlocBuilder<HomeCubit, HomeStates>(
          builder: (contex, state) {
            return Scaffold(
              backgroundColor: ColorManager.white1,
              appBar: AppBar(
                surfaceTintColor: ColorManager.white,
                shadowColor: ColorManager.white,
                elevation: 0,
                backgroundColor: ColorManager.white1,
                centerTitle: true,
                title: Text("${widget.catName} ( ${HomeCubit.of(context).auctionInCatModel?.data?.length ?? 0} )"),
                leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => Navigator.pop(context)),
              ),
              body: RefreshIndicator(
                onRefresh: onRefresh,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: state is GetMazadsInHomeLoadingState
                            ? GridView.builder(
                                itemCount: 4,
                                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 400, mainAxisExtent: 340, crossAxisSpacing: 12, mainAxisSpacing: 12),
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemBuilder: (context, index) => Card(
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
                              )
                            : (HomeCubit.of(context).auctionInCatModel?.data?.isEmpty ?? false) || HomeCubit.of(context).auctionInCatModel?.data == null
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SizedBox(height: MediaQuery.of(context).size.height * .43),
                                    Text(
                                      "no_bids_found".tr(),
                                      style: const TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                              )
                            : GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                itemCount: HomeCubit.of(context).auctionInCatModel?.data?.length ?? 0,
                                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 400, mainAxisExtent: 520, crossAxisSpacing: 12, mainAxisSpacing: 12),
                                itemBuilder: (context, index) {
                                  final item = HomeCubit.of(context).auctionInCatModel?.data?[index];
                                  return InkWell(
                                    onTap: () {
                                      // if (_formatDuration(DateTime.parse(
                                      //         HomeCubit.of(context).auctionInCatModel?.data?[index].auctionEndDate ?? "${DateTime.now()}")) !=
                                      //     "auction_is_over".tr()) {
                                      Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetailsScreen(auctionData: item!)));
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
                                                if ((item?.images?.isNotEmpty ?? false))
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
                                                    items: (item?.images ?? []).where((i) => (i.imageURL ?? '').isNotEmpty).map((i) {
                                                      return Stack(
                                                        alignment: Alignment.bottomCenter,
                                                        children: [
                                                          ClipRRect(
                                                            borderRadius: BorderRadius.circular(10),
                                                            child: CachedNetworkImage(
                                                              width: MediaQuery.of(context).size.width * .90,
                                                              height: 300,
                                                              imageUrl: "${AppEndpoints.baseImageUrl}${i.imageURL}",
                                                              fit: BoxFit.cover,
                                                              placeholder: (context, url) => Shimmer.fromColors(
                                                                baseColor: Colors.grey.shade300,
                                                                highlightColor: Colors.grey.shade100,
                                                                child: Container(height: 300, color: Colors.grey.shade100),
                                                              ),
                                                              errorWidget: (context, url, error) => const Icon(Icons.image_not_supported, size: 50),
                                                            ),
                                                          ),
                                                          Positioned(
                                                            bottom: 20,
                                                            child: AnimatedSmoothIndicator(
                                                              activeIndex: (item?.currentIndex ?? 0).clamp(0, (item?.images?.length ?? 1) - 1),
                                                              count: item?.images?.length ?? 0,
                                                              effect: const WormEffect(activeDotColor: ColorManager.blueBlackColor, dotHeight: 10, dotWidth: 10),
                                                            ),
                                                          ),
                                                        ],
                                                      );
                                                    }).toList(),
                                                  )
                                                else
                                                  ClipRRect(
                                                    borderRadius: BorderRadius.circular(10),
                                                    child: Container(
                                                      height: 300,
                                                      color: Colors.grey.shade200,
                                                      child: const Center(child: Icon(Icons.image, size: 40, color: Colors.grey)),
                                                    ),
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
                                                              if (item?.auctionFav == "NO") {
                                                                setState(() {
                                                                  item?.auctionFav = "YES";
                                                                });
                                                                HomeCubit.of(context).addAuctionToFav((item?.auctionID ?? 0).toString());
                                                              } else {
                                                                setState(() {
                                                                  item?.auctionFav = "NO";
                                                                });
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
                                                        const SizedBox(height: 10),
                                                        InkWell(
                                                          onTap: () {
                                                            HomeCubit.of(context).shareAuction(auction: item!);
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
                                            const SizedBox(height: 20),
                                            Text(
                                              item?.auctionName ?? "",
                                              style: GoogleFonts.alexandria(
                                                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: ColorManager.header),
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            StreamBuilder<BidModel>(
                                              key: ValueKey('bids-${item?.auctionID ?? 0}'),
                                              stream: HomeCubit.of(context).getWaitingListCountStream(productId: (item?.auctionID ?? 0).toString()),
                                              builder: (context, AsyncSnapshot<BidModel> snapshot) {
                                                print("GET NEW DATA");

                                                if (!snapshot.hasData) {
                                                  return Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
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
                                                // Debug: reflect incoming updates
                                                // ignore: avoid_print
                                                print('[bids-ui] id=${item?.auctionID} bidders=${mazad.bidderNumber} len=${mazad.bidders?.length ?? 0}');
                                                print("==-=-=-=-=-=");
                                                print("mazad id ${mazad.bidderNumber}");
                                                print("==-=-=-=-=-=");
                                                print("==-=-=-=-=-=");
                                                List<BidderModel> allBids = mazad.bidders ?? [];
                                                return Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                                          style: const TextStyle(color: ColorManager.blueBlackColor, fontWeight: FontWeight.bold, fontSize: 12),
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
                                                      padding: const EdgeInsets.all(0),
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
                                                              SizedBox(width: 95),
                                                              Builder(
                                                                builder: (BuildContext innerContext) {
                                                                  if (allBids.isEmpty) {
                                                                    return Text(
                                                                      "",
                                                                      style: TextStyle(color: ColorManager.black, fontWeight: FontWeight.bold, fontSize: 12),
                                                                    );
                                                                  }
                                                                  final latest = allBids.reduce((a, b) {
                                                                    final timeA = int.tryParse(a.createdAt ?? '0') ?? 0;
                                                                    final timeB = int.tryParse(b.createdAt ?? '0') ?? 0;
                                                                    return timeA >= timeB ? a : b;
                                                                  });
                                                                  final amountText = (latest.bidAmount ?? '').toString();
                                                                  return Text(
                                                                    amountText.isNotEmpty ? "$amountText ${"dirhams".tr()}" : "",
                                                                    style: TextStyle(color: ColorManager.black, fontWeight: FontWeight.bold, fontSize: 12),
                                                                  );
                                                                },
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
                                                                  ? Transform.rotate(
                                                                      angle: 45 * (math.pi / 180),
                                                                      alignment: AlignmentDirectional.center,
                                                                      child: Image.asset(ImageManager.win, width: 30, height: 30),
                                                                    )
                                                                  : Transform.rotate(
                                                                      angle: -45 * (math.pi / 180),
                                                                      alignment: AlignmentDirectional.center,
                                                                      child: Image.asset(ImageManager.win, width: 30, height: 30),
                                                                    ),
                                                            ),
                                                        ],
                                                      ),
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
                                            Builder(
                                              builder: (context) {
                                                final endDateStr = item?.auctionEndDate;
                                                DateTime? endDate;
                                                if (endDateStr != null) {
                                                  try {
                                                    // endDate = DateFormat("yyyy-MM-dd").parse(endDateStr);
                                                  } catch (_) {}
                                                }
                                                if (endDateStr == null) {
                                                  return Container(
                                                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                                    decoration: BoxDecoration(
                                                      borderRadius: BorderRadius.circular(8),
                                                      border: Border.all(color: ColorManager.sub),
                                                    ),
                                                    child: Text(
                                                      "auction_is_over".tr(),
                                                      style: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 16, color: Colors.black)),
                                                    ),
                                                  );
                                                }
                                                return RemainingTime(endTime: endDateStr!);
                                              },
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
              ),
            );
          },
        );
      },
    );
  }
}
