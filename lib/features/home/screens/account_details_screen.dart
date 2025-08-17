import 'package:AUC.RAK/features/home/screens/add_insurance_screen.dart';
import 'package:AUC.RAK/widgets/close_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../const/colors.dart';
import '../../../widgets/primary_btn_widget.dart';

import 'account_number_screen.dart';

class AccountDetailsScreen extends StatefulWidget {
  const AccountDetailsScreen({super.key});

  @override
  AccountDetailsScreenState createState() => AccountDetailsScreenState();
}

class AccountDetailsScreenState extends State<AccountDetailsScreen> {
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
                    'account_details'.tr(),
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
                        builder: (context) => const AddInsuranceScreen(),
                      ));
                },
                color: ColorManager.activeColor,
                borderRadius: 12,
                fontSize: 15,
                title: "add_insurance_amount".tr(),
              ),
              const SizedBox(height: 10),
              PrimaryBtn(
                onTap: () async {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AccountNumberScreen(),
                      ));
                },
                color: ColorManager.activeColor,
                borderRadius: 12,
                fontSize: 15,
                title: "modify_international_account_number".tr(),
              ),
              const SizedBox(height: 10),
              PrimaryBtn(
                onTap: () async {},
                borderRadius: 12,
                color: ColorManager.activeColor,
                fontSize: 15,
                title: "payment_movements".tr(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
