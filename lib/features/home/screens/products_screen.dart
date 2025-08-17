import 'dart:async';
import 'package:AUC.RAK/const/colors.dart';
import 'package:AUC.RAK/features/home/cubit/home_cubit.dart';
import 'package:AUC.RAK/features/home/cubit/home_states.dart';
import 'package:AUC.RAK/helper/app_endpoints.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../../../const/image_manager.dart';
import '../../../services/shared_preference.dart';
import '../models/bid_model.dart';
import 'mazads_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final NumberFormat formatter = NumberFormat('#,##0', 'ar');
  late Timer _timer;
  List<Duration> remainingTimes = [];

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
      var auctionList = homeCubit.auctionInHomeModel?.data ?? [];

      // Ensure remainingTimes list is initialized correctly
      if (remainingTimes.length != auctionList.length) {
        remainingTimes = List.filled(auctionList.length, Duration.zero);
      }

      for (int i = 0; i < auctionList.length; i++) {
        DateTime auctionEndTime = DateFormat("yyyy-MM-dd").parse(auctionList[i].auctionEndDate!);
        Duration timeLeft = auctionEndTime.difference(DateTime.now());

        remainingTimes[i] = timeLeft; // Update instead of adding
      }

      setState(() {}); // Update UI
    });
  }

  bool isLoading = true;
  int currentIndex = 0;

  Stream<BidModel> getWaitingListCountStream({required String productId}) {
    return FirebaseDatabase.instance.ref('bids/$productId').onValue.map((event) {
      if (!event.snapshot.exists) return BidModel(bidderNumber: 0, bidders: []);

      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return BidModel(bidderNumber: 0, bidders: []);

      return BidModel.fromJson(Map<String, dynamic>.from(data));
    });
  }

  @override
  void initState() {
    HomeCubit.of(context).getWhatsAppNum();
    HomeCubit.of(context).getMainCategory();
    HomeCubit.of(context).getImageHome();
    _startTimer();
    print("object user token ${SharedPreferenceHelper.loadUserData().token}");
    print("object user id ${SharedPreferenceHelper.loadUserData().usersID}");
    super.initState();
  }

  Future<void> onRefresh() async {
    await HomeCubit.of(context).getMainCategory();
    await HomeCubit.of(context).getImageHome();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.white,
      body: BlocBuilder<HomeCubit, HomeStates>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: onRefresh,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 50,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const SizedBox(
                        width: 16,
                      ),
                      Image.asset(
                        ImageManager.logoright,
                        width: 40,
                        // height: 50,
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        width: double.infinity,
                        height: 200,
                        imageUrl: "${AppEndpoints.baseImageUrl}${HomeCubit.of(context).homeImageModel?.data?[0].imgeUrl ?? ""}",
                        fit: BoxFit.fill,
                        placeholder: (context, url) => Shimmer.fromColors(
                          baseColor: Colors.grey.shade300,
                          highlightColor: Colors.grey.shade100,
                          child: Container(
                            width: double.infinity,
                            height: 200,
                            color: Colors.grey.shade100,
                          ),
                        ),
                        errorWidget: (context, url, error) => const Icon(Icons.image_not_supported, size: 50),
                      ),
                    ),
                  ),
                  // HomeSlider(
                  //   items: HomeCubit.of(context).slidersInHomeModel?.data2 ?? [],
                  // ),
                  // const SizedBox(
                  //   height: 20,
                  // ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 8),
                    child: state is GetMainCategoriesLoadingState
                        ? GridView.builder(
                            itemCount: 4,
                            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 50, mainAxisExtent: 65, crossAxisSpacing: 12, mainAxisSpacing: 12),
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemBuilder: (context, index) => Column(
                              children: [
                                Shimmer.fromColors(
                                  baseColor: Colors.grey.shade300,
                                  highlightColor: Colors.grey.shade100,
                                  child: Container(
                                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                                    width: 50,
                                    height: 50,
                                  ),
                                ),
                                const SizedBox(
                                  height: 5,
                                ),
                                Shimmer.fromColors(
                                  baseColor: Colors.grey.shade300,
                                  highlightColor: Colors.grey.shade100,
                                  child: Container(
                                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                                    width: 50,
                                    height: 10,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : (HomeCubit.of(context).categoriesModel?.data?.isEmpty ?? false)
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const SizedBox(
                                      height: 50,
                                    ),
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
                                itemCount: HomeCubit.of(context).categoriesModel?.data?.length ?? 0,
                                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 200, mainAxisExtent: 200, crossAxisSpacing: 12, mainAxisSpacing: 12),
                                itemBuilder: (context, index) {
                                  final item = HomeCubit.of(context).categoriesModel?.data?[index];
                                  return InkWell(
                                    onTap: () {
                                      // if (SharedPreferenceHelper.getData(key: AppConstants.userEmail) != null) {
                                      // if (item?.mainCatStatus == "ACTIVE") {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => MazadsScreen(
                                            catID: item?.mainCategoryID ?? "",
                                            catName: item?.categoryName ?? "",
                                          ),
                                        ),
                                      );
                                      // }
                                      // else {
                                      //   showModalBottomSheet(
                                      //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      //     context: context,
                                      //     builder: (context) => SizedBox(
                                      //       height: MediaQuery.of(context).size.height * .2,
                                      //       child: Padding(
                                      //         padding: const EdgeInsets.all(16),
                                      //         child: Column(
                                      //           mainAxisAlignment: MainAxisAlignment.start,
                                      //           children: [
                                      //             Row(children: [
                                      //               InkWell(
                                      //                 onTap: () {
                                      //                   Navigator.pop(context);
                                      //                 },
                                      //                 child: Image.asset(width: 24, height: 24, ImageManager.cross),
                                      //               ),
                                      //             ]),
                                      //             const SizedBox(
                                      //               height: 20,
                                      //             ),
                                      //             Expanded(
                                      //               child: Lottie.asset(ImageManager.comingSoon),
                                      //             )
                                      //           ],
                                      //         ),
                                      //       ),
                                      //     ),
                                      //   );
                                      // }
                                      // } else {
                                      //   Navigator.push(
                                      //       context,
                                      //       MaterialPageRoute(
                                      //         builder: (context) => const LoginScreen(),
                                      //       ));
                                      // }
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(color: ColorManager.white1, borderRadius: BorderRadius.circular(12)),
                                      padding: const EdgeInsets.all(5),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                              decoration: BoxDecoration(color: ColorManager.white, borderRadius: BorderRadius.circular(10)),
                                              padding: const EdgeInsets.all(5),
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(10),
                                                child: CachedNetworkImage(
                                                  height: 150,
                                                  width: double.infinity,
                                                  imageUrl: "${AppEndpoints.baseImageUrl}${item?.mainCategoryImage ?? ""}",
                                                  fit: BoxFit.fill,
                                                  placeholder: (context, url) => Shimmer.fromColors(
                                                      baseColor: Colors.grey.shade300,
                                                      highlightColor: Colors.grey.shade100,
                                                      child: Container(
                                                        width: double.infinity,
                                                        height: 50,
                                                        color: Colors.grey.shade100,
                                                      )),
                                                ),
                                              )),
                                          const SizedBox(
                                            height: 5,
                                          ),
                                          Text(item?.categoryName ?? "",
                                              textAlign: TextAlign.center,
                                              style: GoogleFonts.alexandria(
                                                textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: ColorManager.header),
                                              )),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                  ),
                  // const SizedBox(
                  //   height: 20,
                  // ),
                  // Container(
                  //   color: ColorManager.blueBlackColor,
                  //   padding: const EdgeInsets.symmetric(vertical: 10),
                  //   margin: const EdgeInsets.symmetric(horizontal: 10),
                  //   child: Center(
                  //     child: Text(
                  //       "properties_subject_to_re_auction".tr(),
                  //       style: GoogleFonts.alexandria(textStyle: TextStyle(color: ColorManager.white)),
                  //     ),
                  //   ),
                  // ),
                  // const SizedBox(
                  //   height: 10,
                  // ),
                  // Padding(
                  //   padding: const EdgeInsets.symmetric(horizontal: 10),
                  //   child: Text(
                  //     "listing_auctions".tr(),
                  //     style: GoogleFonts.alexandria(textStyle: TextStyle(color: ColorManager.black)),
                  //   ),
                  // ),
                  // const SizedBox(
                  //   height: 20,
                  // ),
                  // Padding(
                  //   padding: const EdgeInsets.all(16),
                  //   child: state is GetAuctionInHomeLoadingState
                  //       ? SizedBox(
                  //           height: 290,
                  //           child: GridView.builder(
                  //             itemCount: 4,
                  //             scrollDirection: Axis.horizontal,
                  //             gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  //                 maxCrossAxisExtent: 410, mainAxisExtent: 370, crossAxisSpacing: 12, mainAxisSpacing: 12),
                  //             physics: const NeverScrollableScrollPhysics(),
                  //             shrinkWrap: true,
                  //             itemBuilder: (context, index) => Card(
                  //               color: ColorManager.white,
                  //               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  //               child: Padding(
                  //                 padding: const EdgeInsets.all(5),
                  //                 child: Column(
                  //                   crossAxisAlignment: CrossAxisAlignment.start,
                  //                   children: [
                  //                     Shimmer.fromColors(
                  //                         baseColor: Colors.grey.shade300,
                  //                         highlightColor: Colors.grey.shade100,
                  //                         child: Container(
                  //                           decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                  //                           width: double.infinity,
                  //                           height: 120,
                  //                         )),
                  //                     const SizedBox(
                  //                       height: 20,
                  //                     ),
                  //                     Center(
                  //                       child: Shimmer.fromColors(
                  //                           baseColor: Colors.grey.shade300,
                  //                           highlightColor: Colors.grey.shade100,
                  //                           child: Container(
                  //                             decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                  //                             width: 100,
                  //                             height: 20,
                  //                           )),
                  //                     ),
                  //                     const SizedBox(
                  //                       height: 5,
                  //                     ),
                  //                     // StreamBuilder<BidModel>(
                  //                     //   stream: HomeCubit.of(context).getWaitingListCountStream(productId: item?.mAZADID ?? ""),
                  //                     //   builder: (context, AsyncSnapshot<BidModel> snapshot) {
                  //                     //     if (!snapshot.hasData) {
                  //                     //       return const Center(child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator()));
                  //                     //     }
                  //                     //     var mazad = snapshot.data!;
                  //                     //     List<BidderModel> allBids = mazad.bidders ?? [];
                  //                     //     BidderModel? heighestBidder = HomeCubit.of(context).findHighestBidder(allBids);
                  //                     //     return Column(
                  //                     //       children: [
                  //                     //         Row(
                  //                     //           mainAxisAlignment: MainAxisAlignment.start,
                  //                     //           children: [
                  //                     //             Text("participants".tr(),
                  //                     //                 style: GoogleFonts.alexandria(
                  //                     //                   textStyle: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                  //                     //                 )),
                  //                     //             const SizedBox(
                  //                     //               width: 115,
                  //                     //             ),
                  //                     //             Text(
                  //                     //               "${mazad.bidderNumber ?? 0}",
                  //                     //               style: const TextStyle(
                  //                     //                   color: ColorManager.primaryColor, fontWeight: FontWeight.bold, fontSize: 12),
                  //                     //             ),
                  //                     //           ],
                  //                     //         ),
                  //                     //         const SizedBox(
                  //                     //           height: 5,
                  //                     //         ),
                  //                     //         Row(
                  //                     //           mainAxisAlignment: MainAxisAlignment.start,
                  //                     //           children: [
                  //                     //             Text("original_offer_price".tr(),
                  //                     //                 style: GoogleFonts.alexandria(
                  //                     //                   textStyle: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                  //                     //                 )),
                  //                     //             const SizedBox(
                  //                     //               width: 63,
                  //                     //             ),
                  //                     //             Text(
                  //                     //               "${formatter.format(num.parse(item?.mazadPrice ?? "0"))} درهم",
                  //                     //               style: const TextStyle(
                  //                     //                   color: ColorManager.primaryColor, fontWeight: FontWeight.bold, fontSize: 12),
                  //                     //             ),
                  //                     //           ],
                  //                     //         ),
                  //                     //         const SizedBox(
                  //                     //           height: 5,
                  //                     //         ),
                  //                     //         Row(
                  //                     //           mainAxisAlignment: MainAxisAlignment.start,
                  //                     //           children: [
                  //                     //             Text("current_price".tr(),
                  //                     //                 style: GoogleFonts.alexandria(
                  //                     //                   textStyle: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                  //                     //                 )),
                  //                     //             const SizedBox(
                  //                     //               width: 100,
                  //                     //             ),
                  //                     //             Text(
                  //                     //               "${formatter.format(num.parse(mazad.bidderNumber == 0 ? item?.mazadPrice ?? "0" : heighestBidder?.bidAmount ?? "0"))} درهم",
                  //                     //               style: TextStyle(color: ColorManager.black, fontWeight: FontWeight.bold, fontSize: 12),
                  //                     //             ),
                  //                     //           ],
                  //                     //         ),
                  //                     //       ],
                  //                     //     );
                  //                     //   },
                  //                     // ),
                  //                     const SizedBox(
                  //                       height: 15,
                  //                     ),
                  //                     Center(
                  //                       child: Shimmer.fromColors(
                  //                           baseColor: Colors.grey.shade300,
                  //                           highlightColor: Colors.grey.shade100,
                  //                           child: Container(
                  //                             decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                  //                             width: 100,
                  //                             height: 20,
                  //                           )),
                  //                     ),
                  //                     const SizedBox(
                  //                       height: 10,
                  //                     ),
                  //                     Container(
                  //                       padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                  //                       decoration: BoxDecoration(
                  //                         borderRadius: BorderRadius.circular(8),
                  //                         border: Border.all(color: ColorManager.sub),
                  //                       ),
                  //                       child: Shimmer.fromColors(
                  //                           baseColor: Colors.grey.shade300,
                  //                           highlightColor: Colors.grey.shade100,
                  //                           child: Container(
                  //                             decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                  //                             width: double.infinity,
                  //                             height: 20,
                  //                           )),
                  //                     ),
                  //                   ],
                  //                 ),
                  //               ),
                  //             ),
                  //           ),
                  //         )
                  //       : (HomeCubit.of(context).auctionInHomeModel?.data?.isEmpty ?? false)
                  //           ? Center(
                  //               child: Column(
                  //                 mainAxisAlignment: MainAxisAlignment.center,
                  //                 crossAxisAlignment: CrossAxisAlignment.center,
                  //                 children: [
                  //                   const SizedBox(
                  //                     height: 50,
                  //                   ),
                  //                   Text(
                  //                     "no_bids_found".tr(),
                  //                     style: const TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w500),
                  //                   ),
                  //                 ],
                  //               ),
                  //             )
                  //           : SizedBox(
                  //               height: 290,
                  //               child: GridView.builder(
                  //                 scrollDirection: Axis.horizontal,
                  //                 shrinkWrap: true,
                  //                 itemCount: HomeCubit.of(context).auctionInHomeModel?.data?.length ?? 0,
                  //                 gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  //                     maxCrossAxisExtent: 400, mainAxisExtent: 370, crossAxisSpacing: 12, mainAxisSpacing: 12),
                  //                 itemBuilder: (context, index) {
                  //                   final item = HomeCubit.of(context).auctionInHomeModel?.data?[index];
                  //                   return InkWell(
                  //                     onTap: () {
                  //                       // if (_formatDuration(DateTime.parse(
                  //                       //         HomeCubit.of(context).auctionInHomeModel?.data?[index].auctionEndDate ?? "${DateTime.now()}")) !=
                  //                       //     "auction_is_over".tr()) {
                  //                       Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetailsScreen(auctionData: item!)));
                  //                       // }
                  //                     },
                  //                     child: Card(
                  //                       color: ColorManager.white,
                  //                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  //                       child: Padding(
                  //                         padding: const EdgeInsets.all(5),
                  //                         child: Column(
                  //                           crossAxisAlignment: CrossAxisAlignment.start,
                  //                           children: [
                  //                             Stack(
                  //                               children: [
                  //                                 CarouselSlider(
                  //                                   options: CarouselOptions(
                  //                                     height: 120,
                  //                                     viewportFraction: 1,
                  //                                     onPageChanged: (index, reason) {
                  //                                       setState(() {
                  //                                         item?.currentIndex = index;
                  //                                       });
                  //                                     },
                  //                                     autoPlay: true,
                  //                                   ),
                  //                                   items: item?.images?.map((i) {
                  //                                     return ClipRRect(
                  //                                       borderRadius: BorderRadius.circular(10),
                  //                                       child: CachedNetworkImage(
                  //                                         width: double.infinity,
                  //                                         height: 120,
                  //                                         imageUrl: "${AppEndpoints.baseImageUrl}${i.imageURL ?? ""}",
                  //                                         fit: BoxFit.fill,
                  //                                         placeholder: (context, url) => Shimmer.fromColors(
                  //                                           baseColor: Colors.grey.shade300,
                  //                                           highlightColor: Colors.grey.shade100,
                  //                                           child: Container(
                  //                                             // width: 200,
                  //                                             height: 120,
                  //                                             color: Colors.grey.shade100,
                  //                                           ),
                  //                                         ),
                  //                                         errorWidget: (context, url, error) => const Icon(Icons.image_not_supported, size: 50),
                  //                                       ),
                  //                                     );
                  //                                   }).toList(),
                  //                                 ),
                  //                                 PositionedDirectional(
                  //                                   bottom: 20,
                  //                                   start: MediaQuery.of(context).size.width * .21,
                  //                                   child: AnimatedSmoothIndicator(
                  //                                     activeIndex: item?.currentIndex ?? 0,
                  //                                     count: item?.images?.length ?? 0,
                  //                                     effect:
                  //                                         const WormEffect(activeDotColor: ColorManager.blueBlackColor, dotHeight: 10, dotWidth: 10),
                  //                                   ),
                  //                                 ),
                  //                                 if (SharedPreferenceHelper.loadUserData().token != null)
                  //                                   PositionedDirectional(
                  //                                     top: 7,
                  //                                     end: 5,
                  //                                     child: InkWell(
                  //                                       onTap: () {
                  //                                         setState(() {
                  //                                           if (item?.auctionFav == "NO") {
                  //                                             setState(() {
                  //                                               item?.auctionFav = "YES";
                  //                                             });
                  //                                             HomeCubit.of(context).addAuctionToFav((item?.auctionID ?? 0).toString());
                  //                                           } else {
                  //                                             setState(() {
                  //                                               item?.auctionFav = "NO";
                  //                                             });
                  //                                             HomeCubit.of(context).removeAuctionFromFav((item?.auctionID ?? 0).toString());
                  //                                           }
                  //                                         });
                  //                                       },
                  //                                       child: Container(
                  //                                         padding: const EdgeInsets.all(5),
                  //                                         decoration: BoxDecoration(shape: BoxShape.circle, color: ColorManager.sub.withOpacity(.05)),
                  //                                         child: Center(
                  //                                           child: Icon(
                  //                                             item?.auctionFav == "YES" ? Icons.favorite_outlined : Icons.favorite_border_outlined,
                  //                                             size: 24,
                  //                                             color: item?.auctionFav == "YES" ? ColorManager.redColor : Colors.black,
                  //                                           ),
                  //                                         ),
                  //                                       ),
                  //                                     ),
                  //                                   ),
                  //                                 PositionedDirectional(
                  //                                   top: 7,
                  //                                   start: 5,
                  //                                   child: Container(
                  //                                       decoration: BoxDecoration(
                  //                                           color: ColorManager.homeHeaderColor, borderRadius: BorderRadius.circular(12)),
                  //                                       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  //                                       child: Row(
                  //                                         mainAxisAlignment: MainAxisAlignment.start,
                  //                                         children: [
                  //                                           Text('auction_start_date'.tr(),
                  //                                               style: GoogleFonts.alexandria(
                  //                                                   textStyle: const TextStyle(fontSize: 12, color: Colors.white))),
                  //                                           const SizedBox(
                  //                                             width: 5,
                  //                                           ),
                  //                                           Text(item?.auctionStartDate ?? "",
                  //                                               style: GoogleFonts.alexandria(
                  //                                                   textStyle: const TextStyle(fontSize: 12, color: Colors.white))),
                  //                                         ],
                  //                                       )),
                  //                                 ),
                  //                               ],
                  //                             ),
                  //                             const SizedBox(
                  //                               height: 20,
                  //                             ),
                  //                             Center(
                  //                               child: Text(item?.auctionName ?? "",
                  //                                   style: GoogleFonts.alexandria(
                  //                                     textStyle:
                  //                                         const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: ColorManager.header),
                  //                                   )),
                  //                             ),
                  //                             const SizedBox(
                  //                               height: 5,
                  //                             ),
                  //                             // StreamBuilder<BidModel>(
                  //                             //   stream: HomeCubit.of(context).getWaitingListCountStream(productId: item?.mAZADID ?? ""),
                  //                             //   builder: (context, AsyncSnapshot<BidModel> snapshot) {
                  //                             //     if (!snapshot.hasData) {
                  //                             //       return const Center(child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator()));
                  //                             //     }
                  //                             //     var mazad = snapshot.data!;
                  //                             //     List<BidderModel> allBids = mazad.bidders ?? [];
                  //                             //     BidderModel? heighestBidder = HomeCubit.of(context).findHighestBidder(allBids);
                  //                             //     return Column(
                  //                             //       children: [
                  //                             //         Row(
                  //                             //           mainAxisAlignment: MainAxisAlignment.start,
                  //                             //           children: [
                  //                             //             Text("participants".tr(),
                  //                             //                 style: GoogleFonts.alexandria(
                  //                             //                   textStyle: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                  //                             //                 )),
                  //                             //             const SizedBox(
                  //                             //               width: 115,
                  //                             //             ),
                  //                             //             Text(
                  //                             //               "${mazad.bidderNumber ?? 0}",
                  //                             //               style: const TextStyle(
                  //                             //                   color: ColorManager.primaryColor, fontWeight: FontWeight.bold, fontSize: 12),
                  //                             //             ),
                  //                             //           ],
                  //                             //         ),
                  //                             //         const SizedBox(
                  //                             //           height: 5,
                  //                             //         ),
                  //                             //         Row(
                  //                             //           mainAxisAlignment: MainAxisAlignment.start,
                  //                             //           children: [
                  //                             //             Text("original_offer_price".tr(),
                  //                             //                 style: GoogleFonts.alexandria(
                  //                             //                   textStyle: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                  //                             //                 )),
                  //                             //             const SizedBox(
                  //                             //               width: 63,
                  //                             //             ),
                  //                             //             Text(
                  //                             //               "${formatter.format(num.parse(item?.mazadPrice ?? "0"))} درهم",
                  //                             //               style: const TextStyle(
                  //                             //                   color: ColorManager.primaryColor, fontWeight: FontWeight.bold, fontSize: 12),
                  //                             //             ),
                  //                             //           ],
                  //                             //         ),
                  //                             //         const SizedBox(
                  //                             //           height: 5,
                  //                             //         ),
                  //                             //         Row(
                  //                             //           mainAxisAlignment: MainAxisAlignment.start,
                  //                             //           children: [
                  //                             //             Text("current_price".tr(),
                  //                             //                 style: GoogleFonts.alexandria(
                  //                             //                   textStyle: TextStyle(color: ColorManager.black, fontWeight: FontWeight.w400, fontSize: 12),
                  //                             //                 )),
                  //                             //             const SizedBox(
                  //                             //               width: 100,
                  //                             //             ),
                  //                             //             Text(
                  //                             //               "${formatter.format(num.parse(mazad.bidderNumber == 0 ? item?.mazadPrice ?? "0" : heighestBidder?.bidAmount ?? "0"))} درهم",
                  //                             //               style: TextStyle(color: ColorManager.black, fontWeight: FontWeight.bold, fontSize: 12),
                  //                             //             ),
                  //                             //           ],
                  //                             //         ),
                  //                             //       ],
                  //                             //     );
                  //                             //   },
                  //                             // ),
                  //                             const SizedBox(
                  //                               height: 15,
                  //                             ),
                  //                             Center(
                  //                               child: Text(
                  //                                 "time_left_to_end".tr(),
                  //                                 style: GoogleFonts.alexandria(
                  //                                     textStyle: const TextStyle(
                  //                                         fontSize: 12, color: ColorManager.primaryColor, fontWeight: FontWeight.bold)),
                  //                               ),
                  //                             ),
                  //                             const SizedBox(
                  //                               height: 10,
                  //                             ),
                  //                             Container(
                  //                               padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                  //                               decoration: BoxDecoration(
                  //                                 borderRadius: BorderRadius.circular(8),
                  //                                 border: Border.all(color: ColorManager.sub),
                  //                               ),
                  //                               child: Row(
                  //                                 mainAxisAlignment: MainAxisAlignment.start,
                  //                                 children: [
                  //                                   const Icon(Icons.hourglass_empty_outlined, color: ColorManager.primaryColor),
                  //                                   const SizedBox(width: 15),
                  //                                   Text(
                  //                                     (remainingTimes.isNotEmpty && remainingTimes[index].inSeconds > 0)
                  //                                         ? _formatDuration(remainingTimes[index]) // ✅ Use the countdown timer
                  //                                         : "auction_is_over".tr(),
                  //                                     style: GoogleFonts.alexandria(
                  //                                       textStyle: const TextStyle(fontSize: 16, color: Colors.black),
                  //                                     ),
                  //                                   ),
                  //                                 ],
                  //                               ),
                  //                             ),
                  //                           ],
                  //                         ),
                  //                       ),
                  //                     ),
                  //                   );
                  //                 },
                  //               ),
                  //             ),
                  // ),
                  // const SizedBox(
                  //   height: 20,
                  // ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
