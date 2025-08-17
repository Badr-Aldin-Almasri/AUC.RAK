import 'package:flutter/material.dart';

import '../../../const/colors.dart';

class CloseWidget extends StatelessWidget {
  const CloseWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
      },
      child: Container(
        width: 20,
        height: 20,
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
            color: ColorManager.white,
            // borderRadius: BorderRadius.circular(14),
            shape: BoxShape.circle,
            border: Border.all(color: ColorManager.black, width: 2)),
        child: Center(
          child: Icon(
            Icons.close,
            size: 15,
            color: ColorManager.black,
            // color: ColorManager.primaryColor.withOpacity(.5),
          ),
        ),
      ),
    );
  }
}
