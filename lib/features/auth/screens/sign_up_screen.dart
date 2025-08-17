import 'dart:io';
import 'package:AUC.RAK/features/auth/cubit/auth_states.dart';
import 'package:AUC.RAK/widgets/close_widget.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../const/colors.dart';
import '../../../models/user_model.dart';
import '../../../widgets/primary_btn_widget.dart';
import '../../../widgets/spin_kit.dart';
import '../cubit/auth_cubit.dart';
import '../models/countries_model.dart';
import 'login.dart';
import 'package:path/path.dart' as path;

class RegisterScreen extends StatefulWidget {
  final String phoneNumber;
  final String phoneKey;
  const RegisterScreen(
      {super.key, required this.phoneNumber, required this.phoneKey});

  @override
  RegisterScreenState createState() => RegisterScreenState();
}

class RegisterScreenState extends State<RegisterScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _databaseRef =
      FirebaseDatabase.instance.ref(); // Realtime Database reference
  final TextEditingController fNameController = TextEditingController();
  final TextEditingController lNameController = TextEditingController();
  final TextEditingController passportNumberController =
      TextEditingController();
  final TextEditingController internationalAccountNumberController =
      TextEditingController();
  final TextEditingController bankController = TextEditingController();
  final TextEditingController countryController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String phoneKey = "+971";
  bool isLoading = false;
  bool show = true;
  bool showConfirm = true;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    try {
      // Create user with Firebase Auth
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      User? user = userCredential.user;

      if (user != null) {
        // Store user data in Realtime Database
        await _databaseRef.child("users").child(user.uid).set({
          "name": fNameController.text.trim(),
          // "phone": _phoneController.text.trim(),
          "email": emailController.text.trim(),
          "uid": user.uid,
        });

        // Send email verification
        // await user.sendEmailVerification();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم التسجيل بنجاح')),
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const LoginScreen(),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${e.toString()}فشلت عملة التسجيل: ')),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  void _showCitySelectionBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar
            SizedBox(
              height: 30,
            ),
            IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: Icon(Icons.close)),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: TextField(
                onChanged: (value) {
                  AuthCubit.of(context).filterCities(value);
                },
                decoration: InputDecoration(
                  hintText: "بحث عن مدينة...",
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            // City List
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: AuthCubit.of(context).filteredCities.length,
                itemBuilder: (context, index) {
                  return RadioListTile<CountryData>(
                    title: Text(AuthCubit.of(context)
                            .filteredCities[index]
                            .countryName ??
                        ""),
                    value: AuthCubit.of(context).filteredCities[index],
                    groupValue: AuthCubit.of(context).selectedCity,
                    onChanged: (value) {
                      setState(() {
                        AuthCubit.of(context).selectedCity = value;
                        countryController.text =
                            AuthCubit.of(context).selectedCity?.countryName ??
                                "";
                      });
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  File? passportImage;

  File? certificateImage;

  XFile? profilePhoto;

  String? passportImageName;

  String? certificateImageName;

  final ImagePicker _picker = ImagePicker();

  Future<void> pickImagePassport() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        passportImage = File(pickedFile.path);
        passportImageName = path.basename(pickedFile.path);
      });
    }
  }

  Future<void> pickImageCertificate() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        certificateImage = File(pickedFile.path);
        certificateImageName = path.basename(pickedFile.path);
      });
    }
  }

  @override
  void initState() {
    AuthCubit.of(context).getCountries();
    phoneKey = widget.phoneKey;
    phoneController.text = widget.phoneNumber;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocBuilder<AuthCubit, AuthStates>(
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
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
                          'create_a_new_account'.tr(),
                          style: GoogleFonts.alexandria(
                              textStyle: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 18)),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 50,
                    ),
                    SizedBox(
                      width: 90.w,
                      height: 86.h,
                      child: Stack(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: DottedBorder(
                              padding: const EdgeInsets.all(5),
                              dashPattern: const [6, 3, 2, 3],
                              color: ColorManager.color1,
                              borderType: BorderType.Circle,
                              strokeWidth: 2,
                              child: Container(
                                decoration: profilePhoto != null
                                    ? null
                                    : const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: ColorManager.color27,
                                      ),
                                width: 86,
                                height: double.infinity,
                                child: ClipOval(
                                  child: profilePhoto != null
                                      ? Image.file(
                                          File(profilePhoto!.path),
                                          fit: BoxFit.cover,
                                        )
                                      : const Center(
                                          child: Icon(
                                            Icons.person,
                                            color: ColorManager.color58,
                                            size: 50,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: GestureDetector(
                              onTap: () async {
                                XFile? pickedImage = await _picker.pickImage(
                                    source: ImageSource.gallery);
                                if (pickedImage != null) {
                                  profilePhoto = pickedImage;
                                  // pickFile();
                                }
                                setState(() {});
                              },
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: ColorManager.color59),
                                child: const Center(
                                  child: Icon(
                                    Icons.camera_alt,
                                    color: Colors.white,
                                    size: 17,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                        autovalidateMode: AutovalidateMode.always,
                        controller: fNameController,
                        keyboardType: TextInputType.text,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'first_name_validation'.tr();
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          labelText: "first_name".tr(),
                          hintText: "first_name".tr(),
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
                    const SizedBox(height: 20),
                    TextFormField(
                        autovalidateMode: AutovalidateMode.always,
                        controller: lNameController,
                        keyboardType: TextInputType.text,
                        // validator: (value) {
                        //   if (value == null || value.isEmpty) {
                        //     return 'last_name_validation'.tr();
                        //   }
                        //   return null;
                        // },
                        decoration: InputDecoration(
                          labelText: "last_name".tr(),
                          hintText: "last_name".tr(),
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
                    const SizedBox(height: 20),
                    TextFormField(
                        autovalidateMode: AutovalidateMode.always,
                        controller: emailController,
                        keyboardType: TextInputType.text,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'field_is_required'.tr();
                          } else if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                              .hasMatch(value)) {
                            return 'email_validation'.tr();
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          labelText: "email".tr(),
                          hintText: "email".tr(),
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
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.all(0),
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
                            Expanded(
                              child: TextFormField(
                                readOnly: true,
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
                                      RegExp(r'^[0-9]+$')),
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
                            const SizedBox(width: 5),
                            AbsorbPointer(
                              absorbing: true,
                              child: CountryCodePicker(
                                enabled: false,
                                // onChanged: (value) {
                                //   phoneKey = value.dialCode!;
                                // },
                                initialSelection: phoneKey,
                                // favorite: ['+1', '+92', '+44'],
                                showCountryOnly: false,
                                showOnlyCountryWhenClosed: false,
                                alignLeft: false,
                                dialogTextStyle: GoogleFonts.alexandria(
                                  textStyle: const TextStyle(fontSize: 14),
                                ),
                                builder: (countryCode) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 5),
                                    child: Row(
                                      children: [
                                        Image.asset(
                                          countryCode!.flagUri!,
                                          package: 'country_code_picker',
                                          width: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(countryCode.dialCode!,
                                            style: GoogleFonts.alexandria(
                                              textStyle:
                                                  const TextStyle(fontSize: 14),
                                            )),
                                        const SizedBox(width: 16),
                                      ],
                                    ),
                                  );
                                },
                                dialogBackgroundColor: Colors.white,
                                barrierColor: Colors.black26,
                                padding: const EdgeInsets.all(16),
                                searchDecoration: const InputDecoration(
                                  labelText: "Search country",
                                  border: UnderlineInputBorder(),
                                ),
                                dialogSize: const Size(300, 400),
                                flagWidth: 20,
                                // flagDecoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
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
                          FilteringTextInputFormatter.deny(RegExp(r'[٠-٩]')),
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
                    // const SizedBox(
                    //   height: 20,
                    // ),
                    // TextFormField(
                    //     autovalidateMode: AutovalidateMode.always,
                    //     validator: (value) {
                    //       if (value != passwordController.text) {
                    //         return "password_not_identical".tr();
                    //       }
                    //       return null;
                    //     },
                    //     // controller: passwordController,
                    //     obscureText: showConfirm,
                    //     inputFormatters: [
                    //       FilteringTextInputFormatter.allow(RegExp(r'^[a-zA-Z0-9\s]+$')),
                    //     ],
                    //     decoration: InputDecoration(
                    //       suffixIcon: TextButton(
                    //           onPressed: () {
                    //             setState(() {
                    //               showConfirm = !showConfirm;
                    //             });
                    //           },
                    //           child: FaIcon(
                    //             showConfirm ? FontAwesomeIcons.eye : FontAwesomeIcons.eyeLowVision,
                    //             size: 18,
                    //             color: ColorManager.eyeColor,
                    //           )),
                    //       labelText: "password".tr(),
                    //       hintText: "enter_password".tr(),
                    //       hintStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 13)),
                    //       //hint text style
                    //       labelStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 13)),
                    //       border: OutlineInputBorder(
                    //         borderRadius: BorderRadius.circular(12.0), // Rounded corners
                    //         borderSide: const BorderSide(color: Colors.grey),
                    //       ),
                    //       enabledBorder: OutlineInputBorder(
                    //         borderRadius: BorderRadius.circular(12.0),
                    //         borderSide: const BorderSide(color: Colors.grey),
                    //       ),
                    //       focusedBorder: OutlineInputBorder(
                    //         borderRadius: BorderRadius.circular(12.0),
                    //         borderSide: const BorderSide(color: Colors.blue),
                    //       ),
                    //       contentPadding: const EdgeInsets.symmetric(
                    //         horizontal: 16.0,
                    //         vertical: 12.0,
                    //       ),
                    //       floatingLabelBehavior: FloatingLabelBehavior.always,
                    //     )),
                    const SizedBox(height: 20),
                    // TextFormField(
                    //     readOnly: true,
                    //     onTap: () => _showCitySelectionBottomSheet(context),
                    //     autovalidateMode: AutovalidateMode.always,
                    //     validator: (value) {
                    //       if (value == null || value.isEmpty) {
                    //         return "field_is_required".tr();
                    //       }
                    //       return null;
                    //     },
                    //     controller: countryController,
                    //     decoration: InputDecoration(
                    //         labelText: "the_country".tr(),
                    //         hintText: "the_country".tr(),
                    //         hintStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 13)),
                    //         //hint text style
                    //         labelStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 13)),
                    //         border: OutlineInputBorder(
                    //           borderRadius: BorderRadius.circular(12.0), // Rounded corners
                    //           borderSide: const BorderSide(color: Colors.grey),
                    //         ),
                    //         enabledBorder: OutlineInputBorder(
                    //           borderRadius: BorderRadius.circular(12.0),
                    //           borderSide: const BorderSide(color: Colors.grey),
                    //         ),
                    //         focusedBorder: OutlineInputBorder(
                    //           borderRadius: BorderRadius.circular(12.0),
                    //           borderSide: const BorderSide(color: Colors.blue),
                    //         ),
                    //         contentPadding: const EdgeInsets.symmetric(
                    //           horizontal: 16.0,
                    //           vertical: 12.0,
                    //         ),
                    //         floatingLabelBehavior: FloatingLabelBehavior.always,
                    //         suffix: const Icon(Icons.arrow_drop_down))),
                    // const SizedBox(height: 20),
                    // TextFormField(
                    //     controller: passportNumberController,
                    //     validator: (value) {
                    //       if (value == null || value.isEmpty) {
                    //         return 'field_is_required'.tr();
                    //       }
                    //       return null;
                    //     },
                    //     inputFormatters: [
                    //       FilteringTextInputFormatter.allow(RegExp(r'^[a-zA-Z0-9\s]+$')),
                    //     ],
                    //     decoration: InputDecoration(
                    //       labelText: "passport_number".tr(),
                    //       hintText: "passport_number".tr(),
                    //       hintStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 13)),
                    //       //hint text style
                    //       labelStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 13)),
                    //       border: OutlineInputBorder(
                    //         borderRadius: BorderRadius.circular(12.0), // Rounded corners
                    //         borderSide: const BorderSide(color: Colors.grey),
                    //       ),
                    //       enabledBorder: OutlineInputBorder(
                    //         borderRadius: BorderRadius.circular(12.0),
                    //         borderSide: const BorderSide(color: Colors.grey),
                    //       ),
                    //       focusedBorder: OutlineInputBorder(
                    //         borderRadius: BorderRadius.circular(12.0),
                    //         borderSide: const BorderSide(color: Colors.blue),
                    //       ),
                    //       contentPadding: const EdgeInsets.symmetric(
                    //         horizontal: 16.0,
                    //         vertical: 12.0,
                    //       ),
                    //       floatingLabelBehavior: FloatingLabelBehavior.always,
                    //     )),
                    // const SizedBox(height: 20),
                    // TextFormField(
                    //     controller: internationalAccountNumberController,
                    //     validator: (value) {
                    //       if (value == null || value.isEmpty) {
                    //         return 'field_is_required'.tr();
                    //       }
                    //       return null;
                    //     },
                    //     inputFormatters: [
                    //       FilteringTextInputFormatter.allow(RegExp(r'^[a-zA-Z0-9\s]+$')),
                    //     ],
                    //     decoration: InputDecoration(
                    //       labelText: "international_account_number".tr(),
                    //       hintText: "international_account_number".tr(),
                    //       hintStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 13)),
                    //       //hint text style
                    //       labelStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 13)),
                    //       border: OutlineInputBorder(
                    //         borderRadius: BorderRadius.circular(12.0), // Rounded corners
                    //         borderSide: const BorderSide(color: Colors.grey),
                    //       ),
                    //       enabledBorder: OutlineInputBorder(
                    //         borderRadius: BorderRadius.circular(12.0),
                    //         borderSide: const BorderSide(color: Colors.grey),
                    //       ),
                    //       focusedBorder: OutlineInputBorder(
                    //         borderRadius: BorderRadius.circular(12.0),
                    //         borderSide: const BorderSide(color: Colors.blue),
                    //       ),
                    //       contentPadding: const EdgeInsets.symmetric(
                    //         horizontal: 16.0,
                    //         vertical: 12.0,
                    //       ),
                    //       floatingLabelBehavior: FloatingLabelBehavior.always,
                    //     )),
                    // const SizedBox(height: 20),
                    // TextFormField(
                    //     controller: bankController,
                    //     keyboardType: TextInputType.text,
                    //     validator: (value) {
                    //       if (value == null || value.isEmpty) {
                    //         return 'field_is_required'.tr();
                    //       }
                    //       return null;
                    //     },
                    //     decoration: InputDecoration(
                    //       labelText: "the_bank".tr(),
                    //       hintText: "the_bank".tr(),
                    //       hintStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 13)),
                    //       //hint text style
                    //       labelStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 13)),
                    //       border: OutlineInputBorder(
                    //         borderRadius: BorderRadius.circular(12.0), // Rounded corners
                    //         borderSide: const BorderSide(color: Colors.grey),
                    //       ),
                    //       enabledBorder: OutlineInputBorder(
                    //         borderRadius: BorderRadius.circular(12.0),
                    //         borderSide: const BorderSide(color: Colors.grey),
                    //       ),
                    //       focusedBorder: OutlineInputBorder(
                    //         borderRadius: BorderRadius.circular(12.0),
                    //         borderSide: const BorderSide(color: Colors.blue),
                    //       ),
                    //       contentPadding: const EdgeInsets.symmetric(
                    //         horizontal: 16.0,
                    //         vertical: 12.0,
                    //       ),
                    //       floatingLabelBehavior: FloatingLabelBehavior.always,
                    //     )),
                    // const SizedBox(height: 20),
                    // if (passportImageName != null)
                    //   Row(
                    //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //     children: [
                    //       Text(
                    //         "$passportImageName",
                    //         style: GoogleFonts.alexandria(textStyle: const TextStyle(color: Colors.blue)),
                    //       ),
                    //       IconButton(
                    //           onPressed: () {
                    //             setState(() {
                    //               passportImageName = null;
                    //             });
                    //           },
                    //           icon: const Icon(
                    //             Icons.delete,
                    //             color: Colors.red,
                    //           ))
                    //     ],
                    //   ),
                    // if (passportImageName != null) const SizedBox(height: 10),
                    // if (certificateImageName != null)
                    //   Row(
                    //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //     children: [
                    //       Text(
                    //         "$certificateImageName",
                    //         style: GoogleFonts.alexandria(textStyle: const TextStyle(color: Colors.blue)),
                    //       ),
                    //       IconButton(
                    //           onPressed: () {
                    //             setState(() {
                    //               certificateImageName = null;
                    //             });
                    //           },
                    //           icon: const Icon(
                    //             Icons.delete,
                    //             color: Colors.red,
                    //           ))
                    //     ],
                    //   ),
                    // const SizedBox(height: 20),
                    // PrimaryBtn(
                    //   onTap: () async {
                    //     if (passportImageName == null) {
                    //       await pickImagePassport();
                    //     }
                    //   },
                    //   borderRadius: 12,
                    //   fontSize: 15,
                    //   title: "add_passport".tr(),
                    //   color: Colors.transparent,
                    //   textColor: ColorManager.blueBlackColor,
                    // ),
                    // const SizedBox(height: 10),
                    // PrimaryBtn(
                    //   onTap: () async {
                    //     if (certificateImageName == null) {
                    //       await pickImageCertificate();
                    //     }
                    //   },
                    //   borderRadius: 12,
                    //   fontSize: 15,
                    //   title: "international_bank_account_number_certificate".tr(),
                    //   color: Colors.transparent,
                    //   textColor: ColorManager.blueBlackColor,
                    // ),
                    // const SizedBox(height: 20),
                    state is RegisterLoadingState
                        ? const SpinKitWidget()
                        : PrimaryBtn(
                            color: ColorManager.btnColor,
                            onTap: () async {
                              // await _register();
                              if (_formKey.currentState?.validate() ?? false) {
                                await AuthCubit.of(context).register(
                                    UserModel(
                                        email: emailController.text,
                                        fName: fNameController.text,
                                        lName: lNameController.text,
                                        phone: phoneController.text,
                                        password: passwordController.text,
                                        phoneKey: phoneKey,
                                        bankName: bankController.text,
                                        internationalBankAccountNumber:
                                            internationalAccountNumberController
                                                .text,
                                        userPassportNumber:
                                            passportNumberController.text,
                                        countryID: AuthCubit.of(context)
                                                .selectedCity
                                                ?.countryID ??
                                            0),
                                    profilePhoto != null
                                        ? File(profilePhoto!.path)
                                        : null,
                                    certificateImage != null
                                        ? File(certificateImage!.path)
                                        : null,
                                    passportImage != null
                                        ? File(passportImage!.path)
                                        : null,
                                    context);
                              }
                            },
                            borderRadius: 12,
                            fontSize: 15,
                            title: "create_a_new_account".tr(),
                          ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
