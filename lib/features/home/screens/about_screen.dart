import 'package:AUC.RAK/const/colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../const/image_manager.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_states.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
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
          "about_app".tr(),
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
              child: Text("${HomeCubit.of(context).aboutAndTermsModel != null ?HomeCubit.of(context).aboutAndTermsModel?.data.aboutName:""}".tr(), style: GoogleFonts.alexandria(fontSize: 14)),
            ),

          ],
        ),
      );
            },
      ),
    );
  }
}
