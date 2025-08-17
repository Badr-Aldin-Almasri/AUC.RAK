import 'package:AUC.RAK/const/colors.dart';
import 'package:AUC.RAK/const/image_manager.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;

class ProfileCardWidget extends StatelessWidget {
  final String imgPath;
  final Color? imgColor;
  final Color? iconColor;
  final String title;
  final void Function() onTap;
  final bool withBorder;

  const ProfileCardWidget(
      {super.key,
      required this.imgPath,
      required this.title,
      required this.onTap,
      required this.withBorder,
      this.imgColor,
      this.iconColor});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        height: 60,
        // decoration: BoxDecoration(border: withBorder ? Border(bottom: BorderSide(color: Colors.black.withOpacity(0.10))) : null),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                    width: 30,
                    height: 30,
                    child: Image.asset(imgPath,
                        color: ColorManager.iconsColor, fit: BoxFit.fill)),
                const SizedBox(width: 27.55),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.alexandria(
                        textStyle: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w500)),
                  ),
                ),
                context.locale.languageCode == "ar"
                    ? Image.asset(
                        ImageManager.leftArrow,
                        width: 20,
                        height: 20,
                      )
                    : Transform(
                        transform: Matrix4.rotationY(math.pi),
                        alignment: AlignmentDirectional.center,
                        child: Image.asset(
                          ImageManager.leftArrow,
                          width: 20,
                          height: 20,
                        )),
                // Icon(
                //   Icons.arrow_forward_ios,
                //   size: 18,
                //   color: iconColor ?? Colors.black,
                // )
              ],
            ),
            const SizedBox(
              height: 5,
            ),
            if (withBorder)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 45, end: 35),
                child: Divider(color: Colors.black.withOpacity(0.10)),
              ),
          ],
        ),
      ),
    );
  }
}
