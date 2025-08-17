import 'dart:async';
import 'package:AUC.RAK/const/colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../features/home/models/bid_model.dart';
import '../features/home/models/sliders_model.dart';

class HomeSlider extends StatefulWidget {
  final List<SlidersData> items;

  const HomeSlider({super.key, required this.items});

  @override
  State<HomeSlider> createState() => _HomeSliderState();
}

class _HomeSliderState extends State<HomeSlider> {
  @override
  void initState() {
    // _swiperController = AppinioSwiperController();
    // _startAutoSwipe();
    _startTimer();
    super.initState();
  }

  // void _startAutoSwipe() {
  //   _autoSwipeTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
  //     if (mounted) {
  //       _swiperController.swipeUp();
  //     }
  //   });
  // }

  Stream<BidModel> getWaitingListCountStream({required String productId}) {
    final DatabaseReference ref = FirebaseDatabase.instance.ref('bids/$productId');

    // Stream to listen to changes in the Realtime Database
    return ref.onValue.map((event) {
      if (event.snapshot.exists) {
        Map<String, dynamic> data = Map<String, dynamic>.from(event.snapshot.value as Map);
        print(" $data");
        return BidModel.fromJson(data);
      } else {
        return BidModel();
      }
    });
  }

  late Timer _timer;
  // late AppinioSwiperController _swiperController;
  // late Timer _autoSwipeTimer;

  List<Duration> remainingTimes = [];

  void _startTimer() {
    remainingTimes = widget.items.map((item) {
      String endTimeStr = item.mazad?[0].endTime ?? "";
      if (endTimeStr.isNotEmpty) {
        return DateTime.parse(endTimeStr).difference(DateTime.now());
      }
      return Duration.zero;
    }).toList();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      bool hasActiveAuction = false;

      for (int i = 0; i < remainingTimes.length; i++) {
        String endTimeStr = widget.items[i].mazad?[0].endTime ?? "";
        if (endTimeStr.isEmpty) continue;

        DateTime endTime = DateTime.parse(endTimeStr);
        Duration timeLeft = endTime.difference(DateTime.now());

        if (!timeLeft.isNegative) {
          remainingTimes[i] = timeLeft;
          hasActiveAuction = true;
        } else {
          remainingTimes[i] = Duration.zero;
        }
      }

      if (!hasActiveAuction) {
        _timer.cancel();
      }

      if (mounted) {
        setState(() {});
      }
    });
  }

  String _formatDuration(DateTime endTime) {
    Duration duration = endTime.difference(DateTime.now());

    if (duration.isNegative) {
      return "انتهى المزاد";
    }

    int day = duration.inDays;
    int hours = duration.inHours % 24;
    int minutes = duration.inMinutes % 60;
    int seconds = duration.inSeconds % 60;
    return "$day ي$hours س$minutes د$secondsث";
  }

  @override
  void dispose() {
    _timer.cancel();
    // _autoSwipeTimer.cancel();
    // _swiperController.dispose();
    super.dispose();
  }

  int currentIndex = 0;
  final NumberFormat formatter = NumberFormat('#,##0', 'ar');

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            width: double.infinity,
            height: 150,
            color: Colors.grey.shade100,
          ));
    }

    return SizedBox(
      height: 150,
      child: Stack(
        children: [
          CarouselSlider(
              items: widget.items
                  .map(
                    (e) => Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: CachedNetworkImage(
                          imageUrl: e.sliderImage ?? "",
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Shimmer.fromColors(
                              baseColor: Colors.grey.shade300,
                              highlightColor: Colors.grey.shade100,
                              child: Container(
                                width: double.infinity,
                                height: 100,
                                color: Colors.grey.shade100,
                              )),
                        ),
                      ),
                    ),
                  )
                  .toList(),
              options: CarouselOptions(
                height: 150,
                viewportFraction: 1,
                disableCenter: true,
                onPageChanged: (index, reason) {
                  setState(() {
                    currentIndex = index;
                  });
                },
              )),
          Positioned(
              bottom: 20,
              child: Container(
                width: MediaQuery.of(context).size.width,
                alignment: Alignment.center,
                child: AnimatedSmoothIndicator(
                  activeIndex: currentIndex,
                  count: widget.items.length,
                  effect: const WormEffect(activeDotColor: ColorManager.primaryColor, dotHeight: 10, dotWidth: 10),
                ),
              )),
        ],
      ),
    );
  }
}
