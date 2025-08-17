import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../const/colors.dart';

class SpinKitWidget extends StatelessWidget {
  const SpinKitWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SpinKitDoubleBounce(
      duration: Duration(seconds: 2),
      itemBuilder: (BuildContext context, int index) {
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            color: ColorManager.loadingColor, //.withOpacity(0.5),
            // color: index.isEven ? R.colors.primaryColor.withOpacity(0.8): R.colors.primaryColor.withOpacity(0.5),
          ),
        );
      },
    );
  }
}
