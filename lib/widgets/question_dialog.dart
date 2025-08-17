import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';

Future<dynamic> showQuestionDialog({required BuildContext context, required String title, String? message, required void Function()? onTap}) {
  return AwesomeDialog(
    context: context,
    dialogType: DialogType.question,
    animType: AnimType.bottomSlide,
    dialogBorderRadius: BorderRadius.circular(20),
    title: title,
    desc: message,
    btnCancelText: "الغاء",
    btnOkText: "نعم",
    btnCancelOnPress: () {},
    btnOkOnPress: onTap,
  ).show();
}
