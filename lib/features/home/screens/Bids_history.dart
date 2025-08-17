import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:ui' as ui;
//import 'package:timeago/timeago.dart' as timeago;

import '../../../const/colors.dart';
import '../models/bid_model.dart';
import '../models/bidder_model.dart';

class BidsHistory extends StatefulWidget {
  final String productId;

  const BidsHistory({super.key, required this.productId});

  @override
  BidsHistoryState createState() => BidsHistoryState();
}

class BidsHistoryState extends State<BidsHistory> {
  Stream<BidModel> getBidsStream() {
    return FirebaseDatabase.instance
        .ref('bids/${widget.productId}')
        .onValue
        .map((event) {
      if (!event.snapshot.exists) return BidModel(bidderNumber: 0, bidders: []);

      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return BidModel(bidderNumber: 0, bidders: []);

      return BidModel.fromJson(Map<String, dynamic>.from(data));
    });
  }

  // String formatDateTime(DateTime dateTime) {
  //   String formated = DateFormat('EEE d MMMM yyyy HH:mm').format(dateTime);
  //   DateFormat inputFormat = DateFormat("EEE d MMMM yyyy HH:mm");
  //   DateTime dateTime1 = inputFormat.parse(formated);
  //   DateFormat outputFormat = DateFormat("yyyy-MM-dd HH:mm:ss");
  //   String formattedDate = outputFormat.format(dateTime1);
  //   String formattedTimeAgo = timeago.format(DateTime.parse(formattedDate), locale: 'ar');
  //   return formattedTimeAgo;
  // }

  String formatDateTime(DateTime dateTime) {
    final DateFormat formatter = DateFormat('EEE d MMMM yyyy HH:mm');
    return formatter.format(dateTime);
  }

  final NumberFormat formatter = NumberFormat('#,##0', 'ar');

  BidderModel? findHighestBidder(List<BidderModel> bidders) {
    if (bidders.isEmpty) return null;

    return bidders.reduce((highest, current) {
      double highestBid = double.tryParse(highest.bidAmount ?? '0') ?? 0;
      double currentBid = double.tryParse(current.bidAmount ?? '0') ?? 0;

      return (currentBid > highestBid) ? current : highest;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.white1,
      // appBar: AppBar(
      //   title: const Text('جميع المزايدات'),
      //   leading: IconButton(
      //     icon: const Icon(Icons.arrow_back),
      //     onPressed: () => Navigator.pop(context),
      //   ),
      // ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(
              height: 50,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text(
                  'جميع المزايدات',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      fontFamily: "NotoKufiArabic"),
                ),
                const SizedBox(
                  width: 100,
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(
              height: 20,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: StreamBuilder(
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  } else {
                    final data =
                        snapshot.data ?? BidModel(bidderNumber: 0, bidders: []);
                    List<BidderModel> bids =
                        data.bidders?.take(4).toList() ?? [];
                    List<BidderModel> allBids = data.bidders ?? [];
                    BidderModel? heighestBidder = findHighestBidder(allBids);
                    bids.sort((a, b) {
                      double bidA = double.tryParse(a.bidAmount ?? '0') ?? 0;
                      double bidB = double.tryParse(b.bidAmount ?? '0') ?? 0;
                      return bidB.compareTo(bidA); // Ascending order
                    });
                    return allBids.isNotEmpty
                        ? SizedBox(
                            width: double.infinity,
                            child: Container(
                              decoration: BoxDecoration(
                                  color: ColorManager.white,
                                  borderRadius: BorderRadius.circular(12)),
                              child: ListView.separated(
                                separatorBuilder: (context, index) =>
                                    const Divider(),
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: bids.length,
                                itemBuilder: (context, index) {
                                  var bid = bids[index];
                                  return Directionality(
                                    textDirection: ui.TextDirection.rtl,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Container(
                                        padding: const EdgeInsets.all(20),
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            color: heighestBidder?.userEmail ==
                                                    bid.userEmail
                                                ? ColorManager.lightBlue2
                                                : ColorManager.white),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Text(
                                                        '${formatter.format(num.parse(bid.bidAmount ?? "0"))} ',
                                                        style: const TextStyle(
                                                            fontFamily:
                                                                "NotoKufiArabic",
                                                            fontSize: 13),
                                                      ),
                                                      const Text(
                                                        'درهم ',
                                                        style: TextStyle(
                                                            fontFamily:
                                                                "NotoKufiArabic",
                                                            fontSize: 13),
                                                      ),
                                                    ],
                                                  ),
                                                  // const SizedBox(
                                                  //   height: 10,
                                                  // ),
                                                  // Text(
                                                  //   bid.userName ?? "",
                                                  //   style: const TextStyle(fontFamily: "NotoKufiArabic"),
                                                  // ),
                                                ],
                                              ),
                                            ),
                                            Text(
                                              formatDateTime(DateTime
                                                  .fromMillisecondsSinceEpoch(
                                                      int.parse(bid.createdAt ??
                                                          "0"))),
                                              style: const TextStyle(
                                                  fontFamily: "NotoKufiArabic",
                                                  fontSize: 13),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          )
                        : Container(
                            decoration: BoxDecoration(
                                color: ColorManager.white,
                                borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: const Center(
                              child: Text(
                                "لا يوجد مزايدين",
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: ColorManager.header,
                                    fontFamily: "NotoKufiArabic"),
                              ),
                            ),
                          );
                  }
                },
                stream: getBidsStream(),
              ),
            ),
            // Padding(
            //   padding: const EdgeInsets.all(16),
            //   child: StreamBuilder<BidModel>(
            //     stream: getBidsStream(),
            //     builder: (context, snapshot) {
            //       if (snapshot.connectionState == ConnectionState.waiting) {
            //         return const Center(child: CircularProgressIndicator());
            //       }
            //
            //       final data = snapshot.data ?? BidModel(bidderNumber: 0, bidders: []);
            //       final bids = (data.bidders ?? []).take(4).toList();
            //
            //       if (bids.isEmpty) {
            //         return const Center(
            //           child: Text("لا يوجد مزايدين", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            //         );
            //       }
            //
            //       return ListView.builder(
            //         itemCount: bids.length,
            //         itemBuilder: (context, index) {
            //           final bid = bids[index];
            //           return Container(
            //             padding: const EdgeInsets.all(12),
            //             margin: const EdgeInsets.symmetric(vertical: 4),
            //             decoration: BoxDecoration(
            //               color: ColorManager.white,
            //               borderRadius: BorderRadius.circular(12),
            //               boxShadow: [
            //                 BoxShadow(
            //                   color: Colors.grey.withOpacity(0.2),
            //                   blurRadius: 5,
            //                   spreadRadius: 2,
            //                 ),
            //               ],
            //             ),
            //             child: Row(
            //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //               children: [
            //                 Text("${formatter.format(num.tryParse(bid.bidAmount ?? '0') ?? 0)} درهم"),
            //                 // Text(formatDateTime(int.tryParse(bid.createdAt ?? '0') ?? 0)),
            //               ],
            //             ),
            //           );
            //         },
            //       );
            //     },
            //   ),
            // )
          ],
        ),
      ),
    );
  }
}
