import 'package:AUC.RAK/features/home/screens/terms_screen.dart';
import 'package:AUC.RAK/widgets/close_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../const/colors.dart';
import '../../../const/image_manager.dart';
import '../../../widgets/primary_btn_widget.dart';

class CreditCardScreen extends StatefulWidget {
  const CreditCardScreen({super.key});

  @override
  CreditCardScreenState createState() => CreditCardScreenState();
}

class CreditCardScreenState extends State<CreditCardScreen> {
  @override
  void initState() {
    super.initState();
  }

  final TextEditingController amountController = TextEditingController();
  bool isSwitched = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                      height: 50,
                    ),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        CloseWidget(),
                      ],
                    ),
                    const SizedBox(
                      height: 50,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                            height: MediaQuery.sizeOf(context).height * 0.2,
                            width: MediaQuery.sizeOf(context).width * 0.5,
                            child: Image.asset(ImageManager.logo,
                                fit: BoxFit.fill))
                      ],
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Center(
                      child: Text("security_deposit".tr()),
                    ),
                    const SizedBox(
                      height: 50,
                    ),
                    TextFormField(
                        // autovalidateMode: AutovalidateMode.always,
                        controller: amountController,
                        keyboardType: TextInputType.text,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'last_name_validation'.tr();
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          labelText: "amount".tr(),
                          hintText: "amount".tr(),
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
                    const SizedBox(
                      height: 20,
                    ),
                    Text("card_note".tr()),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: RichText(
                        text: TextSpan(children: [
                      TextSpan(
                          text: "you_agree_to".tr(),
                          style: GoogleFonts.alexandria(
                              textStyle: TextStyle(color: ColorManager.black))),
                      TextSpan(
                        text: "terms_conditions".tr(),
                        style: GoogleFonts.alexandria(
                            textStyle: const TextStyle(
                                color: ColorManager.primaryColor)),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const TermsScreen(),
                                ));
                          },
                      ),
                    ])),
                  ),
                  FlutterSwitch(
                    value: isSwitched,
                    onToggle: (val) {
                      setState(() {
                        isSwitched = val;
                      });
                    },
                    activeColor:
                        ColorManager.primaryColor, // Background color when ON
                    inactiveColor: Colors.grey, // Background color when OFF
                    toggleColor: Colors.grey.shade300, // Toggle button color
                    width: 50.0,
                    height: 30.0,
                    toggleSize: 20.0,
                  ),
                ],
              ),
            ),
            PrimaryBtn(
              onTap: () async {
                if (isSwitched) {}
              },
              color: ColorManager.activeColor,
              borderRadius: 12,
              fontSize: 15,
              title: "deposit".tr(),
            ),
          ],
        ),
      ),
    );
  }
}
