import 'dart:async';
import 'package:AUC.RAK/const/colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AuctionCard extends StatefulWidget {
  final int price;
  final int minIncrement;
  final int bidders;
  final DateTime endTime;
  final String description;

  const AuctionCard({
    Key? key,
    required this.price,
    required this.minIncrement,
    required this.bidders,
    required this.endTime,
    required this.description,
  }) : super(key: key);

  @override
  _AuctionCardState createState() => _AuctionCardState();
}

class _AuctionCardState extends State<AuctionCard> {
  late Timer _timer;
  late Duration _timeLeft;

  @override
  void initState() {
    super.initState();
    _calculateTimeLeft();
    _startTimer();
  }

  final NumberFormat formatter = NumberFormat('#,##0', 'ar');
  void _calculateTimeLeft() {
    _timeLeft = widget.endTime.difference(DateTime.now());
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft.inSeconds > 0) {
        setState(() {
          _timeLeft = widget.endTime.difference(DateTime.now());
        });
      } else {
        _timer.cancel();
      }
    });
  }

  String _formatDuration(Duration duration) {
    int days = duration.inDays;
    int hours = duration.inHours.remainder(24);
    int minutes = duration.inMinutes.remainder(60);
    int seconds = duration.inSeconds.remainder(60);

    return "$days ي $hours س $minutes د $seconds ث";
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: ColorManager.lightBlue1, // Background color
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Time Remaining Row
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Text(
                "الوقت المتبقي : ",
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontFamily: "NotoKufiArabic"),
              ),
              Text(
                _timeLeft.inSeconds > 0
                    ? _formatDuration(_timeLeft)
                    : "انتهى المزاد",
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontFamily: "NotoKufiArabic",
                    fontSize: 12),
              ),
              const SizedBox(width: 5),
              const Icon(Icons.timer, color: Colors.white, size: 16),
            ],
          ),
          const SizedBox(height: 10),

          // Price, Min Increment, Bidders
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _infoBoxPrice(
                  formatter.format(widget.price).toString(), "السعر الحالي"),
              _infoBoxPrice(formatter.format(widget.minIncrement).toString(),
                  "اقل زيادة"),
              _infoBox(widget.bidders.toString(), "المزايدين"),
            ],
          ),
          const SizedBox(height: 10),

          // Product Description
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                widget.description,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontFamily: "NotoKufiArabic"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoBox(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: "NotoKufiArabic")),
        Text(label,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontFamily: "NotoKufiArabic")),
      ],
    );
  }

  Widget _infoBoxPrice(String value, String label) {
    return Column(
      children: [
        Row(
          children: [
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: "NotoKufiArabic")),
            const SizedBox(
              width: 5,
            ),
            const Text("درهم",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    fontFamily: "NotoKufiArabic")),
          ],
        ),
        Text(label,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontFamily: "NotoKufiArabic")),
      ],
    );
  }
}
