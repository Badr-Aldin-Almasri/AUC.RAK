import 'package:AUC.RAK/const/colors.dart';
import 'package:AUC.RAK/features/auth/screens/verify_forget_password_screen.dart';
import 'package:AUC.RAK/widgets/spin_kit.dart';
// import 'package:country_code_picker/country_code_picker.dart';
import 'package:country_picker/country_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../widgets/close_widget.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/auth_states.dart';
import 'dart:ui' as ui;

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  TextEditingController phoneController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  Country selectedCountry = Country(
    phoneCode: "971",
    countryCode: "AE",
    e164Sc: 0, // Required parameter
    geographic: true, // Required parameter
    level: 1, // Required parameter
    name: "الإمارات العربية المتحدة",
    displayName: "United Arab Emirates (UAE)",
    displayNameNoCountryCode: "United Arab Emirates",
    e164Key: "971", // Required parameter
    example: "501234567", // Example number format
  );

  void showCountryPickerBottomSheet(
      BuildContext context, Function(Country) onCountrySelected) {
    List<Country> allCountries = CountryService().getAll();
    TextEditingController searchController = TextEditingController();
    ValueNotifier<List<Country>> filteredCountries =
        ValueNotifier(allCountries);
    ValueNotifier<Country?> tempSelectedCountry =
        ValueNotifier(selectedCountry);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.8,
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("choose_country".tr(),
                          style: GoogleFonts.alexandria(
                              textStyle: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold))),
                      // GestureDetector(
                      //   onTap: () {
                      //     if (tempSelectedCountry.value != null) {
                      //       setState(() {
                      //         onCountrySelected(tempSelectedCountry.value!);
                      //       });
                      //     }
                      //     Navigator.pop(context);
                      //   },
                      //   child: Text("done".tr(),
                      //       style: GoogleFonts.alexandria(
                      //           textStyle: const TextStyle(
                      //               fontSize: 14, color: Colors.blue))),
                      // ),
                    ],
                  ),
                ),
                // Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: "search".tr(), // "Search" in Arabic
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (query) {
                      setState(() {
                        filteredCountries.value = allCountries.where((country) {
                          final englishName = country.name
                              .toLowerCase(); // Default name (English)
                          final arabicName = CountryLocalizations.of(context)
                                  ?.countryName(
                                      countryCode: country.countryCode) ??
                              country.name; // Arabic name if available

                          return englishName.contains(query.toLowerCase()) ||
                              arabicName.contains(query.toLowerCase()) ||
                              country.phoneCode.contains(query);
                        }).toList();
                      });
                    },
                  ),
                ),
                const SizedBox(height: 10),
                // Country List
                Expanded(
                  child: ValueListenableBuilder<List<Country>>(
                    valueListenable: filteredCountries,
                    builder: (context, countries, _) {
                      return ListView.builder(
                        itemCount: countries.length,
                        itemBuilder: (context, index) {
                          final country = countries[index];
                          final localizedName = CountryLocalizations.of(context)
                                  ?.countryName(
                                      countryCode: country.countryCode) ??
                              country.name;
                          final isSelected =
                              country == tempSelectedCountry.value;

                          return ListTile(
                            leading: Text(country.flagEmoji,
                                style: GoogleFonts.alexandria(
                                    textStyle: const TextStyle(fontSize: 20))),
                            title: Text(localizedName,
                                style: GoogleFonts.alexandria(
                                    textStyle: const TextStyle(fontSize: 14))),
                            subtitle: Text("+${country.phoneCode}",
                                style: GoogleFonts.alexandria(
                                    textStyle: const TextStyle(
                                        fontSize: 14, color: Colors.grey))),
                            trailing: isSelected
                                ? const Icon(Icons.check,
                                    color: ColorManager.activeColor)
                                : null,
                            onTap: () {
                              setState(() {
                                tempSelectedCountry.value = country;
                              });
                              if (tempSelectedCountry.value != null) {
                                setState(() {
                                  onCountrySelected(tempSelectedCountry.value!);
                                });
                              }
                              Navigator.pop(context);
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: ColorManager.white,
        body: SafeArea(
            child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              const Row(
                children: [
                  CloseWidget(),
                  SizedBox(
                    width: 5,
                  ),
                  // Text("forget_password_header".tr(), style: const TextStyle(color: Colors.black, fontSize: 25, fontWeight: FontWeight.w700)),
                ],
              ),

              const SizedBox(height: 30),
              // SizedBox(height: 200, child: Image.asset(ImageManager.logo)),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text("enter_phone_number".tr(),
                      style: GoogleFonts.alexandria(
                          textStyle: const TextStyle(
                              color: Colors.black, fontSize: 16))),
                ],
              ),
              const SizedBox(
                height: 20,
              ),
              Directionality(
                textDirection: ui.TextDirection.rtl,
                child: Form(
                  key: formKey,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            spreadRadius: 1,
                            blurRadius: 10,
                            offset: const Offset(0, 0),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 5),
                          Directionality(
                            textDirection: ui.TextDirection.ltr,
                            child: Expanded(
                              child: TextFormField(
                                controller: phoneController,
                                // maxLength: 10,
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return "field_is_required".tr();
                                  }
                                  return null;
                                },
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(RegExp(
                                      r'^[0-9]+$')), // Allows only English digits (0-9)
                                ],
                                keyboardType: TextInputType.number,
                                style: const TextStyle(
                                    color: Colors.black, fontSize: 18),
                                decoration: InputDecoration(
                                    hintStyle: GoogleFonts.alexandria(
                                        textStyle:
                                            const TextStyle(fontSize: 13)),
                                    labelStyle: GoogleFonts.alexandria(
                                        textStyle:
                                            const TextStyle(fontSize: 13)),
                                    border: InputBorder.none,
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                    hintText: 'phone_number'.tr(),
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: const BorderRadius.all(
                                            Radius.circular(5)),
                                        borderSide: BorderSide(
                                            width: 1,
                                            color: ColorManager.white)),
                                    focusedBorder: OutlineInputBorder(
                                        borderRadius: const BorderRadius.all(
                                            Radius.circular(5)),
                                        borderSide: BorderSide(
                                            width: 1,
                                            color: ColorManager.white))),
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Directionality(
                            textDirection: ui.TextDirection.ltr,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: GestureDetector(
                                onTap: () {
                                  showCountryPickerBottomSheet(context,
                                      (Country country) {
                                    setState(() {
                                      selectedCountry = country;
                                    });
                                  });
                                },
                                child: Row(
                                  children: [
                                    Text(
                                        "+${selectedCountry.phoneCode} ${selectedCountry.flagEmoji}",
                                        style: GoogleFonts.alexandria(
                                            fontSize: 14)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
              BlocConsumer<AuthCubit, AuthStates>(
                builder: (context, state) {
                  if (state is CheckPhoneLoadingState) {
                    return const SpinKitWidget();
                  } else {
                    // return PrimaryBtn(
                    //     onTap: () {
                    //       AuthCubit.of(context).checkPhone(
                    //           phoneKey: phoneKey,
                    //           phone: phoneController.text.startsWith("0") ? phoneController.text.substring(1) : phoneController.text);
                    //     },
                    //     title: 'Reset your password'.tr());
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width,
                        height: 70,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: ElevatedButton(
                            onPressed: () async {
                              if (formKey.currentState!.validate()) {
                                await AuthCubit.of(context).checkPhone(
                                    phoneKey: "+${selectedCountry.phoneCode}",
                                    phone: phoneController.text.startsWith("0")
                                        ? phoneController.text.substring(1)
                                        : phoneController.text);
                              }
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
                              'reset_your_password'.tr(),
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
                  if (state is CheckPhoneLoadedState) {
                    if (AuthCubit.of(context).isFound == true) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VerifyForgetPasswordScreen(
                            phoneNumber: phoneController.text.startsWith("0")
                                ? phoneController.text.substring(1)
                                : phoneController.text,
                            phoneKey: "+${selectedCountry.phoneCode}",
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        behavior: SnackBarBehavior.floating,
                        content: Text('user_not_found'.tr()),
                        backgroundColor: Colors.red,
                      ));
                    }
                  }
                },
              )
            ],
          ),
        )));
  }
}
