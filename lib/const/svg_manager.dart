import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class AppSVGAssets {
  static const gradient = "assets/svg/gradient.svg";
  static const area = "assets/svg/area.svg";
  static const eye = "assets/svg/eye.svg";
  static const pdfIcon = "assets/svg/pdf_icon.svg";
  static const bidIconDetails = "assets/svg/bid_icon_details.svg";

  static SvgPicture getWidget(String assetName, {BoxFit fit = BoxFit.none, Color? color, double? width, double? height}) {
    if (width != null && height != null) {
      return SvgPicture.asset(
        assetName,
        fit: fit,
        color: color,
        width: width,
        height: height,
      );
    }
    return SvgPicture.asset(assetName, fit: fit, color: color);
  }
}
// static const locationmap = "assets/svg_icons/locationmap.jpg";
