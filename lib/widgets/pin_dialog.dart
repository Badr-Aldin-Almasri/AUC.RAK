import 'package:AUC.RAK/const/colors.dart';
import 'package:AUC.RAK/const/image_manager.dart';
import 'package:AUC.RAK/features/home/cubit/home_cubit.dart';
import 'package:AUC.RAK/features/home/models/auction_in_home_model.dart';
import 'package:AUC.RAK/widgets/spin_kit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui' as ui;
import 'package:pinput/pinput.dart';

class AcceptedPinDialog extends StatefulWidget {
  final String auctionID;
  final AuctionData productModel;
  final String bidAmount;
  final String canBid;
  const AcceptedPinDialog({
    super.key,
    required this.auctionID,
    required this.productModel,
    required this.bidAmount,
    required this.canBid,
  });

  @override
  State<AcceptedPinDialog> createState() => _AcceptedPinDialogState();
}

class _AcceptedPinDialogState extends State<AcceptedPinDialog> {
  TextEditingController reasonController = TextEditingController();

  final formKey = GlobalKey<FormState>();

  bool isLoading = false;

  PinTheme focusedPinTheme = PinTheme(
      textStyle: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w400,
          fontSize: 34.0,
          fontFamily: "NotoKufiArabic"),
      width: 73,
      height: 72,
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          border: Border.all(color: ColorManager.white3, width: 1),
          color: ColorManager.white3));

  PinTheme defaultPinTheme = const PinTheme(
      textStyle: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w400,
          fontSize: 34.0,
          fontFamily: "NotoKufiArabic"),
      width: 73,
      height: 72,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(5)),
          color: ColorManager.white3));

  TextEditingController codeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Dialog(
        insetPadding: const EdgeInsets.only(right: 9, left: 9, top: 80),
        alignment: Alignment.topCenter,
        backgroundColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: SingleChildScrollView(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7.0),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 10),
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 28),
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10)),
                          width: double.infinity,
                          child: ClipRRect(
                            borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(10),
                                topRight: Radius.circular(10)),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 17),
                                  Image.asset(
                                    ImageManager.logo,
                                    width: 200,
                                    height: 200,
                                  ),
                                  const SizedBox(height: 17),
                                  Text("please_enter_the_code".tr(),
                                      textAlign: TextAlign.start,
                                      style: GoogleFonts.alexandria(
                                          textStyle: const TextStyle(
                                        color: ColorManager.header,
                                        fontWeight: FontWeight.bold,
                                        fontStyle: FontStyle.normal,
                                        fontSize: 20.0,
                                      ))),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Directionality(
                                    textDirection: ui.TextDirection.ltr,
                                    child: Form(
                                      key: formKey,
                                      child: Pinput(
                                        showCursor: false,
                                        validator: (value) {
                                          if (value!.isEmpty) {
                                            return "field is required";
                                          }
                                          return null;
                                        },
                                        focusedPinTheme: focusedPinTheme,
                                        defaultPinTheme: defaultPinTheme,
                                        length: 4,
                                        controller: codeController,
                                        keyboardType: TextInputType.number,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 25),
                                  isLoading
                                      ? const SpinKitWidget()
                                      : SizedBox(
                                          width: double.infinity,
                                          height: 50,
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 12,
                                                        horizontal: 12),
                                                backgroundColor: ColorManager
                                                    .secondaryColor),
                                            onPressed: () async {
                                              if (formKey.currentState!
                                                  .validate()) {
                                                await HomeCubit.of(context)
                                                    .checkAuctionCode(
                                                      widget.auctionID,
                                                      codeController.text,
                                                      widget.bidAmount,
                                                      context,
                                                      widget.productModel)
                                                    .then(
                                                  (value) async {
                                                    // Navigator.pop(context);
                                                    // await HomeCubit.of(context).placeBid(
                                                    //   productId: widget.auctionID,
                                                    //   bidderModel: BidderModel(
                                                    //     userID: (SharedPreferenceHelper.loadUserData().usersID ?? 0).toString(),
                                                    //     userEmail: SharedPreferenceHelper.loadUserData().email ?? "",
                                                    //     userName: SharedPreferenceHelper.loadUserData().fName ?? "",
                                                    //     bidAmount: widget.bidAmount,
                                                    //     createdAt: DateTime.now().millisecondsSinceEpoch.toString(),
                                                    //   ),
                                                    // );
                                                    // await HomeCubit.of(context).increaseBid(widget.auctionID, widget.bidAmount, context);
                                                  },
                                                );
                                                // ScaffoldMessenger.of(context).showSnackBar(
                                                //   SnackBar(
                                                //     behavior: SnackBarBehavior.floating,
                                                //     elevation: 4,
                                                //     content: Text("code_isnot_correct".tr()),
                                                //     backgroundColor: Colors.red,
                                                //   ),
                                                // );
                                                // showToast(message: "الرقم غير صحيح");
                                              }
                                            },
                                            child: Text(
                                              'send'.tr(),
                                              style: GoogleFonts.alexandria(
                                                  textStyle: TextStyle(
                                                      fontSize: 18,
                                                      color:
                                                          ColorManager.white)),
                                            ),
                                          ),
                                        ),
                                ]),
                          ))
                    ]),
              ),
              Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    height: 36,
                    width: 36,
                    decoration: const BoxDecoration(
                        color: Colors.red, shape: BoxShape.circle),
                    child: const Icon(
                      Icons.close,
                      size: 21,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ));
  }
}
