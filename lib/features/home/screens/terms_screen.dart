import 'package:AUC.RAK/const/colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../const/image_manager.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_states.dart';

class TermsScreen extends StatefulWidget {
  const TermsScreen({super.key});

  @override
  State<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen> {
  @override
  void initState() {
    HomeCubit.of(context).getAboutAndTerms();

    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return


      Scaffold(
        backgroundColor: ColorManager.white1,
        appBar: AppBar(
          backgroundColor: ColorManager.white1,
          centerTitle: true,
          title: Text(
            "terms_conditions".tr(),
            style: GoogleFonts.alexandria(textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ),
        ),
        body: BlocBuilder<HomeCubit, HomeStates>(
          builder: (context, state) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(
                    height: 30,
                  ),
                  Center(
                    child: SizedBox(
                        height: MediaQuery.sizeOf(context).height * 0.2,
                        width: MediaQuery.sizeOf(context).width * 0.5,
                        child: Image.asset(ImageManager.logo, fit: BoxFit.fill)),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Html(data: "${HomeCubit.of(context).aboutAndTermsModel != null ?HomeCubit.of(context).aboutAndTermsModel?.data.termsName:""}".tr()),
                  ),

                ],
              ),
            );
          },
        ),
      );
  }
}
