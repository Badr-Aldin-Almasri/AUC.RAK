import 'package:AUC.RAK/const/app_contants.dart';
import 'package:AUC.RAK/features/auth/cubit/auth_states.dart';
import 'package:AUC.RAK/services/shared_preference.dart';
import 'package:country_picker/country_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui' as ui;
import '../../../const/colors.dart';
import '../../../const/image_manager.dart';
import '../../../widgets/spin_kit.dart';
import '../../home/screens/template_screen.dart';
import '../cubit/auth_cubit.dart';
import 'check_number_screen.dart';
import 'forget_password_screen.dart';
import 'package:translator/translator.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController usernameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  bool show = true;
  // String phoneKey = "+971";
  final formKey = GlobalKey<FormState>();
  bool isLoading = false;
  final translator = GoogleTranslator();

  @override
  void dispose() {
    super.dispose();
  }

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
                      onChanged: (query) async {
                        if (query.isEmpty) {
                          setState(() {
                            filteredCountries.value = allCountries;
                          });
                          return;
                        }

                        String translatedQuery = query;

                        // Check if query is in Arabic and translate to English
                        if (RegExp(r'[\u0600-\u06FF]').hasMatch(query)) {
                          try {
                            var translation = await translator.translate(query,
                                from: 'ar', to: 'en');
                            translatedQuery = translation.text.toLowerCase();
                          } catch (e) {
                            print("Translation Error: $e");
                          }
                        }

                        setState(() {
                          filteredCountries.value =
                              allCountries.where((country) {
                            final englishName = country.name.toLowerCase();
                            final arabicName = CountryLocalizations.of(context)
                                    ?.countryName(
                                        countryCode: country.countryCode)
                                    ?.toLowerCase() ??
                                country.name.toLowerCase();
                            final phoneCode = country.phoneCode;

                            bool startsWithQuery = englishName
                                    .startsWith(query.toLowerCase()) ||
                                arabicName.startsWith(query.toLowerCase()) ||
                                englishName.startsWith(translatedQuery) ||
                                arabicName.startsWith(translatedQuery);

                            bool containsQuery =
                                englishName.contains(query.toLowerCase()) ||
                                    arabicName.contains(query.toLowerCase()) ||
                                    englishName.contains(translatedQuery) ||
                                    arabicName.contains(translatedQuery) ||
                                    phoneCode.contains(query);

                            return startsWithQuery || containsQuery;
                          }).toList();
                        });
                      }),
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
                                Navigator.pop(context);
                              }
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
    // phoneController.text = "1121362555";
    // passwordController.text = "123456";

    changeLang(String lang, BuildContext context) {
      context.setLocale(Locale(lang));
      SharedPreferenceHelper.setData(key: AppConstants.userLang, value: lang);
      // Navigator.pushAndRemoveUntil(
      //   context,
      //   MaterialPageRoute(
      //     builder: (context) => const SplashScreen(),
      //   ),
      //   (route) => false,
      // );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).padding.top,
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Center(
                        child: Directionality(
                          textDirection: ui.TextDirection.rtl,
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            height: 50,
                            width: 200,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(50),
                                color: ColorManager.white1),
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      changeLang("en", context);
                                      setState(() {});
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10, horizontal: 10),
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(50),
                                          border: Border.all(
                                              color:
                                                  context.locale.languageCode ==
                                                          "en"
                                                      ? ColorManager.sub
                                                      : ColorManager.white1),
                                          color: context.locale.languageCode ==
                                                  "en"
                                              ? ColorManager.activeColor
                                              : ColorManager.white1),
                                      child: Center(
                                          child: Text(
                                        "EN",
                                        style: GoogleFonts.alexandria(
                                          textStyle: TextStyle(
                                              color:
                                                  context.locale.languageCode ==
                                                          "en"
                                                      ? ColorManager.white
                                                      : ColorManager.grey),
                                        ),
                                      )),
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 20,
                                ),
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      changeLang("ar", context);
                                      setState(() {});
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10, horizontal: 10),
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(50),
                                          border: Border.all(
                                              color:
                                                  context.locale.languageCode ==
                                                          "ar"
                                                      ? ColorManager.sub
                                                      : ColorManager.white1),
                                          color: context.locale.languageCode ==
                                                  "ar"
                                              ? ColorManager.activeColor
                                              : ColorManager.white1),
                                      child: Center(
                                          child: Text(
                                        "AR",
                                        style: GoogleFonts.alexandria(
                                          textStyle: TextStyle(
                                              color:
                                                  context.locale.languageCode ==
                                                          "ar"
                                                      ? ColorManager.white
                                                      : ColorManager.grey),
                                        ),
                                      )),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 40,
                      ),
                      Center(
                        child: SizedBox(
                            height: MediaQuery.sizeOf(context).height * 0.2,
                            width: MediaQuery.sizeOf(context).width * 0.5,
                            child: Image.asset(ImageManager.logo,
                                fit: BoxFit.fill)),
                      ),
                      const SizedBox(
                        height: 40,
                      ),
                      Column(
                        children: [
                          Directionality(
                            textDirection: ui.TextDirection.rtl,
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
                                            FilteringTextInputFormatter.allow(
                                                RegExp(
                                                    r'^[0-9]+$')), // Allows only English digits (0-9)
                                          ],
                                          keyboardType: TextInputType.number,
                                          style: const TextStyle(
                                              color: Colors.black,
                                              fontSize: 18),
                                          decoration: InputDecoration(
                                              hintStyle: GoogleFonts.alexandria(
                                                  textStyle: const TextStyle(
                                                      fontSize: 13)),
                                              labelStyle: GoogleFonts.alexandria(
                                                  textStyle: const TextStyle(
                                                      fontSize: 13)),
                                              border: InputBorder.none,
                                              floatingLabelBehavior:
                                                  FloatingLabelBehavior.always,
                                              hintText: 'phone_number'.tr(),
                                              enabledBorder: OutlineInputBorder(
                                                  borderRadius: const BorderRadius.all(
                                                      Radius.circular(5)),
                                                  borderSide: BorderSide(
                                                      width: 1,
                                                      color:
                                                          ColorManager.white)),
                                              focusedBorder: OutlineInputBorder(
                                                  borderRadius:
                                                      const BorderRadius.all(
                                                          Radius.circular(5)),
                                                  borderSide: BorderSide(width: 1, color: ColorManager.white))),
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
                                            showCountryPickerBottomSheet(
                                                context, (Country country) {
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
                                    // CountryCodePicker(
                                    //   onChanged: (value) {
                                    //     phoneKey = value.dialCode!;
                                    //   },
                                    //   initialSelection: phoneKey,
                                    //   // favorite: ['+1', '+92', '+44'],
                                    //   showCountryOnly: false,
                                    //   showOnlyCountryWhenClosed: false,
                                    //   alignLeft: false,
                                    //
                                    //   dialogTextStyle: GoogleFonts.alexandria(
                                    //     textStyle: const TextStyle(fontSize: 14),
                                    //   ),
                                    //   pickerStyle: PickerStyle.bottomSheet,
                                    //   builder: (countryCode) {
                                    //     return Padding(
                                    //       padding: const EdgeInsets.only(top: 5),
                                    //       child: Row(
                                    //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    //         children: [
                                    //           Row(
                                    //             children: [
                                    //               Image.asset(
                                    //                 countryCode!.flagUri!,
                                    //                 package: 'country_code_picker',
                                    //                 width: 20,
                                    //               ),
                                    //               const SizedBox(width: 8),
                                    //               Text(countryCode.dialCode!,
                                    //                   style: GoogleFonts.alexandria(
                                    //                     textStyle: const TextStyle(fontSize: 14),
                                    //                   )),
                                    //               const SizedBox(width: 16),
                                    //             ],
                                    //           ),
                                    //           const Icon(
                                    //             Icons.check,
                                    //             color: ColorManager.activeColor,
                                    //           ),
                                    //         ],
                                    //       ),
                                    //     );
                                    //   },
                                    //   dialogBackgroundColor: Colors.white,
                                    //   barrierColor: Colors.black26,
                                    //   // padding: const EdgeInsets.all(16),
                                    //   searchDecoration: const InputDecoration(
                                    //     labelText: "Search country",
                                    //     border: UnderlineInputBorder(),
                                    //   ),
                                    //   // dialogSize: Size(MediaQuery.of(context).size.width * .9, MediaQuery.of(context).size.height * .9),
                                    //   flagWidth: 20,
                                    //   // flagDecoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
                                    // ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Directionality(
                            textDirection: ui.TextDirection.ltr,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16.0, vertical: 0),
                              child: TextFormField(
                                  controller: passwordController,
                                  obscureText: show,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.deny(
                                        RegExp(r'[٠-٩]')),
                                    // FilteringTextInputFormatter.allow(
                                    //     RegExp(r'^[a-zA-Z0-9\s]+$')),
                                  ],
                                  validator: (value) {
                                    if (value!.isEmpty) {
                                      return "field_is_required".tr();
                                    }
                                    return null;
                                  },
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
                                        textStyle:
                                            const TextStyle(fontSize: 13)),
                                    //hint text style
                                    labelStyle: GoogleFonts.alexandria(
                                        textStyle:
                                            const TextStyle(fontSize: 13)),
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
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 30,
                      ),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: InkWell(
                            onTap: () async {
                              passwordController.clear();
                              phoneController.clear();
                              selectedCountry = Country(
                                phoneCode: "971",
                                countryCode: "AE",
                                e164Sc: 0, // Required parameter
                                geographic: true, // Required parameter
                                level: 1, // Required parameter
                                name: "الإمارات العربية المتحدة",
                                displayName: "United Arab Emirates (UAE)",
                                displayNameNoCountryCode:
                                    "United Arab Emirates",
                                e164Key: "971", // Required parameter
                                example: "501234567", // Example number format
                              );
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ForgetPasswordScreen(),
                                ),
                              );
                            },
                            child: Text(
                              'forget_password'.tr(),
                              style: GoogleFonts.alexandria(
                                  textStyle: const TextStyle(
                                      color: ColorManager.blueBlackColor,
                                      fontSize: 16)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 30,
                      ),
                      BlocBuilder<AuthCubit, AuthStates>(
                        builder: (context, state) {
                          return state is CheckPhoneLoadingState
                              ? const SpinKitWidget()
                              : Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10.0),
                                  child: SizedBox(
                                    width: MediaQuery.of(context).size.width,
                                    height: 70,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: ElevatedButton(
                                        onPressed: () async {
                                          // await Login();
                                          if (formKey.currentState
                                                  ?.validate() ??
                                              false) {
                                            AuthCubit.of(context).login(
                                                context: context,
                                                phoneKey:
                                                    "+${selectedCountry.phoneCode}",
                                                phone: phoneController.text
                                                        .startsWith("0")
                                                    ? phoneController.text
                                                        .substring(1)
                                                    : phoneController.text,
                                                otp: passwordController.text);
                                            // await AuthCubit.of(context)
                                            //     .checkPhoneAndPassword(
                                            //         phoneKey: "+${selectedCountry.phoneCode}",
                                            //         phone: phoneController.text.startsWith("0")
                                            //             ? phoneController.text.substring(1)
                                            //             : phoneController.text,
                                            //         password: passwordController.text,
                                            //         context: context)
                                            //     .then(
                                            //   (value) {
                                            //     if (AuthCubit.of(context).isFound == true) {
                                            //       Navigator.push(
                                            //         context,
                                            //         MaterialPageRoute(
                                            //           builder: (context) => VerifyAccountScreen(
                                            //             password: passwordController.text,
                                            //             phoneNumber: phoneController.text.startsWith("0")
                                            //                 ? phoneController.text.substring(1)
                                            //                 : phoneController.text,
                                            //             phoneKey: "+${selectedCountry.phoneCode}",
                                            //           ),
                                            //         ),
                                            //       );
                                            //     } else {
                                            //       // ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                            //       //   padding: const EdgeInsets.all(16),
                                            //       //   margin: const EdgeInsets.all(16),
                                            //       //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            //       //   behavior: SnackBarBehavior.floating,
                                            //       //   content: Text('user_not_found'.tr()),
                                            //       //   backgroundColor: Colors.red,
                                            //       // ));
                                            //     }
                                            //   },
                                            // );
                                          }
                                        },
                                        style: ButtonStyle(
                                          backgroundColor:
                                              WidgetStateProperty.all<Color>(
                                            ColorManager.btnColor,
                                          ),
                                          shape: WidgetStateProperty.all<
                                              RoundedRectangleBorder>(
                                            RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              side: const BorderSide(
                                                color: ColorManager.btnColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'login'.tr(),
                                          style: GoogleFonts.alexandria(
                                              textStyle: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16)),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width,
                          height: 70,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: ElevatedButton(
                              onPressed: () async {
                                passwordController.clear();
                                phoneController.clear();
                                selectedCountry = Country(
                                  phoneCode: "971",
                                  countryCode: "AE",
                                  e164Sc: 0, // Required parameter
                                  geographic: true, // Required parameter
                                  level: 1, // Required parameter
                                  name: "الإمارات العربية المتحدة",
                                  displayName: "United Arab Emirates (UAE)",
                                  displayNameNoCountryCode:
                                      "United Arab Emirates",
                                  e164Key: "971", // Required parameter
                                  example: "501234567", // Example number format
                                );
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const TemplateScreen(),
                                  ),
                                );
                              },
                              style: ButtonStyle(
                                backgroundColor: WidgetStateProperty.all<Color>(
                                    ColorManager.white),
                                shape: WidgetStateProperty.all<
                                    RoundedRectangleBorder>(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(0),
                                    side: const BorderSide(
                                        color: ColorManager.activeColor),
                                  ),
                                ),
                              ),
                              child: Text(
                                'login_as_guest'.tr(),
                                style: GoogleFonts.alexandria(
                                    textStyle: const TextStyle(
                                        color: ColorManager.blueBlackColor,
                                        fontSize: 16)),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: InkWell(
                          onTap: () async {
                            passwordController.clear();
                            phoneController.clear();
                            selectedCountry = Country(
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
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CheckNumberScreen(),
                              ),
                            );
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "${'dont_have_account'.tr()}  ",
                                style: GoogleFonts.alexandria(
                                    textStyle: TextStyle(
                                        color: ColorManager.black,
                                        fontSize: 14)),
                              ),
                              Text(
                                'create_new_account'.tr(),
                                style: GoogleFonts.alexandria(
                                    textStyle: const TextStyle(
                                        color: ColorManager.blueBlackColor,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future Login() async {
    setState(() {
      isLoading = true;
    });
    String username = usernameController.text.trim();
    String password = passwordController.text.trim();
    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enter both username and password')),
      );
      setState(() {
        isLoading = false;
      });
      return;
    }
    try {
      // UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      //   email: username, // Use email as username
      //   password: password,
      // );
      Navigator.of(context, rootNavigator: true)
          .pushReplacement(MaterialPageRoute(
        builder: (context) => const TemplateScreen(),
      ));
      SharedPreferenceHelper.setData(
          key: AppConstants.userEmail, value: username);
      setState(() {
        isLoading = false;
      });
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Login failed. Please try again.';
      if (e.code == 'user-not-found') {
        errorMessage = 'No user found with this email.';
        setState(() {
          isLoading = false;
        });
      } else if (e.code == 'wrong-password') {
        errorMessage = 'Incorrect password.';
        setState(() {
          isLoading = false;
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }
}
