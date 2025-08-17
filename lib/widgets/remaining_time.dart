import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../const/colors.dart';

class RemainingTime extends StatefulWidget {
  final DateTime endTime;

  const RemainingTime({super.key, required this.endTime});

  @override
  State<RemainingTime> createState() => _RemainingTimeState();
}

class _RemainingTimeState extends State<RemainingTime> {
  late Duration _remaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remaining = widget.endTime.difference(DateTime.now());
    _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final remaining = widget.endTime.difference(DateTime.now());
      if (!mounted) return;
      setState(() {
        _remaining = remaining;
      });
      if (remaining.isNegative || remaining.inSeconds <= 0) {
        _timer?.cancel();
      }
    });
  }

  String _format(Duration d) {
    final days = d.inDays;
    final hours = d.inHours % 24;
    final minutes = d.inMinutes % 60;
    final seconds = d.inSeconds % 60;
    return "$days ${"d".tr()} $hours ${"h".tr()} $minutes ${"m".tr()} $seconds ${"s".tr()}";
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
            _remaining.inSeconds > 0 ? _format(_remaining) : "auction_is_over".tr(),
            style: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 16, color: Colors.black)),
          ),
        ],
      ),
    );
  }
}


