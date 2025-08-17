import 'dart:async';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import '../../../const/colors.dart';
import '../../../widgets/close_widget.dart';
import '../../../widgets/spin_kit.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_states.dart';

class VerifyAccountScreen extends StatefulWidget {
  final String phoneNumber;
  final String phoneKey;
  final String password;

  const VerifyAccountScreen(
      {super.key,
      required this.phoneNumber,
      required this.phoneKey,
      required this.password});

  @override
  State<VerifyAccountScreen> createState() => _VerifyAccountScreenState();
}

class _VerifyAccountScreenState extends State<VerifyAccountScreen> {
  PinTheme focusedPinTheme = PinTheme(
      textStyle: const TextStyle(
          color: Colors.black, fontWeight: FontWeight.w700, fontSize: 34.0),
      width: 73,
      height: 72,
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          border: Border.all(color: ColorManager.border8Color, width: 1),
          color: ColorManager.pinThemeBgColor));

  PinTheme defaultPinTheme = PinTheme(
      textStyle: const TextStyle(
          color: Colors.black, fontWeight: FontWeight.w700, fontSize: 34.0),
      width: 73,
      height: 72,
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          color: ColorManager.pinThemeBgColor));

  TextEditingController codeController = TextEditingController();

  final formKey = GlobalKey<FormState>();

  int secondsRemaining = 60;

  bool enableResend = false;

  Timer? timer;

  @override
  initState() {
    super.initState();
    AuthCubit.of(context).mobileOTP(
        countryCode: widget.phoneKey,
        phone: widget.phoneNumber,
        context: context);
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (secondsRemaining != 0) {
        setState(() {
          secondsRemaining--;
        });
      } else {
        setState(() {
          enableResend = true;
        });
      }
    });
  }

  String? otpCorrectNumber;
  @override
  dispose() {
    timer!.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: ColorManager.white,
        body: BlocListener<AuthCubit, AuthStates>(
          listener: (context, state) {
            if (state is GetMobileOTPLoadedState) {
              otpCorrectNumber = state.otp;
            }
          },
          child: SafeArea(
              child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 16),
                const Row(
                  children: [
                    CloseWidget(),
                    SizedBox(
                      width: 5,
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text("verify_mobile_number".tr(),
                        style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w700,
                            fontSize: 25.0)),
                  ],
                ),
                const SizedBox(height: 30),
                Text("verify_mobile_number_scene".tr(),
                    style: TextStyle(
                        color: Colors.black.withOpacity(0.80),
                        fontWeight: FontWeight.w400,
                        fontSize: 17.0)),
                const SizedBox(height: 30),
                Form(
                  key: formKey,
                  child: Directionality(
                    textDirection: ui.TextDirection.ltr,
                    child: Pinput(
                      showCursor: false,
                      focusedPinTheme: focusedPinTheme,
                      defaultPinTheme: defaultPinTheme,
                      length: 4,
                      controller: codeController,
                      keyboardType: TextInputType.number,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                BlocConsumer<AuthCubit, AuthStates>(
                  builder: (context, state) {
                    if (state is CheckOtpLoadingState) {
                      return const SpinKitWidget();
                    } else {
                      // return PrimaryBtn(
                      //     onTap: () {
                      //       if (AuthCubit.of(context).whatsappNumber == codeController.text) {
                      //         Navigator.push(
                      //             context,
                      //             MaterialPageRoute(
                      //               builder: (context) => ResetPasswordScreen(phoneKey: widget.phoneKey, phoneNumber: widget.phoneNumber),
                      //             ));
                      //       }
                      //     },
                      //     title: 'verify'.tr());
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width,
                          height: 70,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: ElevatedButton(
                              onPressed: () async {
                                // AuthCubit.of(context).checkOtp(
                                //     phone: widget.phoneNumber.startsWith("0") ? widget.phoneNumber.substring(1) : widget.phoneNumber,
                                //     phoneKey: widget.phoneKey,
                                //     otp: codeController.text,
                                //     context: context);
                                AuthCubit.of(context).login(
                                    context: context,
                                    phoneKey: widget.phoneKey,
                                    phone: widget.phoneNumber.startsWith("0")
                                        ? widget.phoneNumber.substring(1)
                                        : widget.phoneNumber,
                                    otp: codeController.text);
                                // if (codeController.text == otpCorrectNumber) {
                                //
                                // } else {
                                //   ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                //     padding: const EdgeInsets.all(16),
                                //     margin: const EdgeInsets.all(16),
                                //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                //     behavior: SnackBarBehavior.floating,
                                //     content: Text("code_validation".tr()),
                                //     backgroundColor: Colors.red,
                                //   ));
                                // }
                              },
                              style: ButtonStyle(
                                backgroundColor: WidgetStateProperty.all<Color>(
                                  ColorManager.btnColor,
                                ),
                                shape: WidgetStateProperty.all<
                                    RoundedRectangleBorder>(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: const BorderSide(
                                      color: ColorManager.btnColor,
                                    ),
                                  ),
                                ),
                              ),
                              child: Text(
                                'verify'.tr(),
                                style: GoogleFonts.alexandria(
                                    textStyle: const TextStyle(
                                        color: Colors.white, fontSize: 16)),
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                  },
                  listener: (context, state) {
                    // if (state is CheckOtpLoadedState) {
                    //   AuthCubit.of(context).login(
                    //       context: context,
                    //       phoneKey: widget.phoneKey,
                    //       phone: widget.phoneNumber.startsWith("0") ? widget.phoneNumber.substring(1) : widget.phoneNumber,
                    //       password: widget.password);
                    // }
                  },
                ),
                const SizedBox(height: 30),
                Center(
                  child: Text("didnot_receive_the_pin".tr(),
                      style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w400,
                          fontSize: 17.0),
                      textAlign: TextAlign.center),
                ),
                const SizedBox(height: 10),
                if (!enableResend)
                  Center(
                      child: Text("$secondsRemaining ${"sec".tr()}",
                          style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                              fontSize: 15.0))),
                if (enableResend)
                  Center(
                    child: TextButton(
                      onPressed: () {
                        AuthCubit.of(context).mobileOTP(
                            countryCode: widget.phoneKey,
                            phone: widget.phoneNumber,
                            context: context);
                        _resendCode();
                      },
                      child: Text(
                        "resend_pin".tr(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: ColorManager.primaryColor.withOpacity(.5),
                          fontWeight: FontWeight.w400,
                          fontSize: 17.0,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 29),
              ],
            ),
          )),
        ));
  }

  void _resendCode() {
    setState(() {
      secondsRemaining = 60;
      enableResend = false;
    });
  }
}
