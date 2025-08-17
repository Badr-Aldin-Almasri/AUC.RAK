import 'package:AUC.RAK/const/colors.dart';
import 'package:AUC.RAK/widgets/spin_kit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../widgets/close_widget.dart';
import '../../../widgets/primary_btn_widget.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_states.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String phoneNumber;
  final String phoneKey;

  const ResetPasswordScreen(
      {super.key, required this.phoneNumber, required this.phoneKey});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  bool show = true;
  bool showConfirm = true;

  TextEditingController passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: ColorManager.white,
        body: SafeArea(
            child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          padding: const EdgeInsets.all(16),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(
                  height: 16,
                ),
                const Row(
                  children: [
                    CloseWidget(),
                    SizedBox(
                      width: 5,
                    ),
                  ],
                ),
                const SizedBox(
                  height: 30,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      "reset_password".tr(),
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 30,
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                            autovalidateMode: AutovalidateMode.always,
                            validator: (value) {
                              if (value!.isEmpty) {
                                return "field_is_required".tr();
                              }
                              if (value.length < 6) {
                                return "password_validation".tr();
                              }
                              return null;
                            },
                            controller: passwordController,
                            obscureText: show,
                            inputFormatters: [
                              // FilteringTextInputFormatter.allow(
                              //     RegExp(r'^[a-zA-Z0-9\s]+$')),
                              FilteringTextInputFormatter.deny(
                                  RegExp(r'[٠-٩]')),
                            ],
                            decoration: InputDecoration(
                              suffixIcon: TextButton(
                                  onPressed: () {
                                    setState(() {
                                      show = !show;
                                    });
                                  },
                                  child: FaIcon(
                                    show
                                        ? FontAwesomeIcons.eye
                                        : FontAwesomeIcons.eyeLowVision,
                                    size: 18,
                                    color: ColorManager.eyeColor,
                                  )),
                              labelText: "password".tr(),
                              hintText: "enter_password".tr(),
                              hintStyle: GoogleFonts.alexandria(
                                  textStyle: const TextStyle(fontSize: 13)),
                              //hint text style
                              labelStyle: GoogleFonts.alexandria(
                                  textStyle: const TextStyle(fontSize: 13)),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                    12.0), // Rounded corners
                                borderSide:
                                    const BorderSide(color: Colors.grey),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.0),
                                borderSide:
                                    const BorderSide(color: Colors.grey),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.0),
                                borderSide:
                                    const BorderSide(color: Colors.blue),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                                vertical: 12.0,
                              ),
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                            )),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 30,
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0),
                  child: TextFormField(
                      autovalidateMode: AutovalidateMode.always,
                      validator: (value) {
                        if (value != passwordController.text) {
                          return "password_not_identical".tr();
                        }
                        return null;
                      },
                      // controller: passwordController,
                      obscureText: showConfirm,
                      inputFormatters: [
                        // FilteringTextInputFormatter.allow(
                        //     RegExp(r'^[a-zA-Z0-9\s]+$')),
                        FilteringTextInputFormatter.deny(RegExp(r'[٠-٩]')),
                      ],
                      decoration: InputDecoration(
                        suffixIcon: TextButton(
                            onPressed: () {
                              setState(() {
                                showConfirm = !showConfirm;
                              });
                            },
                            child: FaIcon(
                              showConfirm
                                  ? FontAwesomeIcons.eye
                                  : FontAwesomeIcons.eyeLowVision,
                              size: 18,
                              color: ColorManager.eyeColor,
                            )),
                        labelText: "password".tr(),
                        hintText: "enter_password".tr(),
                        hintStyle: GoogleFonts.alexandria(
                            textStyle: const TextStyle(fontSize: 13)),
                        //hint text style
                        labelStyle: GoogleFonts.alexandria(
                            textStyle: const TextStyle(fontSize: 13)),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12.0), // Rounded corners
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide: const BorderSide(color: Colors.blue),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 12.0,
                        ),
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                      )),
                ),
                const SizedBox(height: 50),
                BlocConsumer<AuthCubit, AuthStates>(
                  builder: (context, state) {
                    if (state is ResetPasswordLoadingState) {
                      return const SpinKitWidget();
                    } else {
                      return PrimaryBtn(
                          color: ColorManager.btnColor,
                          onTap: () {
                            if (formKey.currentState!.validate()) {
                              AuthCubit.of(context).resetPassword(
                                  context: context,
                                  phoneKey: widget.phoneKey,
                                  phone: widget.phoneNumber,
                                  password: passwordController.text);
                            }
                          },
                          title: 'save'.tr());
                    }
                  },
                  listener: (context, state) {
                    // if (state is ResetPasswordErrorState) {
                    //   showToast(message: state.error);
                    // }
                    //
                    // if (state is ResetPasswordLoadedState) {
                    //   showToast(message: "updated successfully".tr(), color: ColorManager.switchColor);
                    //   Navigator.pop(context);
                    //   Navigator.pushAndRemoveUntil(
                    //       context,
                    //       MaterialPageRoute(
                    //         builder: (context) => const LoginScreen(),
                    //       ),
                    //       (route) => false);
                    // }
                  },
                )
              ],
            ),
          ),
        )));
  }
}
