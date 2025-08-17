import 'package:AUC.RAK/widgets/close_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../const/colors.dart';
import '../../../widgets/primary_btn_widget.dart';

import 'bank_transfer_screen.dart';
import 'cash_screen.dart';
import 'check_screen.dart';
import 'credit_card_screen.dart';

class AddInsuranceScreen extends StatefulWidget {
  const AddInsuranceScreen({super.key});

  @override
  AddInsuranceScreenState createState() => AddInsuranceScreenState();
}

class AddInsuranceScreenState extends State<AddInsuranceScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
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
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    'payment_method'.tr(),
                    style: GoogleFonts.alexandria(
                        textStyle: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                  ),
                ],
              ),
              const SizedBox(
                height: 50,
              ),
              PrimaryBtn(
                onTap: () async {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CreditCardScreen(),
                      ));
                },
                color: ColorManager.activeColor,
                borderRadius: 12,
                fontSize: 15,
                title: "credit_card".tr(),
              ),
              const SizedBox(height: 10),
              PrimaryBtn(
                onTap: () async {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CheckScreen(),
                      ));
                },
                color: ColorManager.activeColor,
                borderRadius: 12,
                fontSize: 15,
                title: "check".tr(),
              ),
              const SizedBox(height: 10),
              PrimaryBtn(
                onTap: () async {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const BankTransferScreen(),
                      ));
                },
                color: ColorManager.activeColor,
                borderRadius: 12,
                fontSize: 15,
                title: "bank_transfer".tr(),
              ),
              const SizedBox(height: 10),
              PrimaryBtn(
                onTap: () async {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CashScreen(),
                      ));
                },
                color: ColorManager.activeColor,
                borderRadius: 12,
                fontSize: 15,
                title: "cash".tr(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
