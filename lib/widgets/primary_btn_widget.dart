import 'package:flutter/material.dart';

import '../const/colors.dart';

class PrimaryBtn extends StatelessWidget {
  final void Function() onTap;
  final String title;
  final Color color;
  final Color textColor;
  final double fontSize;
  final double height;
  final double width;
  final double borderRadius;

  const PrimaryBtn(
      {super.key,
      required this.onTap,
      required this.title,
      this.fontSize = 20,
      this.height = 55,
      this.width = double.infinity,
      this.borderRadius = 5,
      this.color = ColorManager.primaryColor,
      this.textColor = Colors.white});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            border: color == Colors.transparent
                ? Border.all(color: ColorManager.activeColor)
                : null,
            color: color),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w700,
                fontSize: fontSize),
          ),
        ),
      ),
    );
  }
}
