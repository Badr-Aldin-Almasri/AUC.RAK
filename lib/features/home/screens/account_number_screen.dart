import 'dart:io';
import 'package:AUC.RAK/widgets/close_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../const/colors.dart';
import '../../../widgets/primary_btn_widget.dart';
import 'package:path/path.dart' as path;

class AccountNumberScreen extends StatefulWidget {
  const AccountNumberScreen({super.key});

  @override
  AccountNumberScreenState createState() => AccountNumberScreenState();
}

class AccountNumberScreenState extends State<AccountNumberScreen> {
  @override
  void initState() {
    super.initState();
  }

  final TextEditingController accountNumberController = TextEditingController();
  final TextEditingController bankController = TextEditingController();

  File? certificateImage;

  String? certificateImageName;

  final ImagePicker _picker = ImagePicker();

  Future<void> pickImageCertificate() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        certificateImage = File(pickedFile.path);
        certificateImageName = path.basename(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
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
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    'account_details'.tr(),
                    style: GoogleFonts.alexandria(textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  ),
                ],
              ),
              const SizedBox(
                height: 50,
              ),
              Column(
                children: [
                  TextFormField(
                      autovalidateMode: AutovalidateMode.always,
                      controller: accountNumberController,
                      keyboardType: TextInputType.text,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'field_is_required'.tr();
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        labelText: "international_account_number".tr(),
                        hintText: "international_account_number".tr(),
                        hintStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 13)),
                        //hint text style
                        labelStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 13)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0), // Rounded corners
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
                    height: 10,
                  ),
                  TextFormField(
                      autovalidateMode: AutovalidateMode.always,
                      controller: bankController,
                      keyboardType: TextInputType.text,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'field_is_required'.tr();
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        labelText: "the_bank".tr(),
                        hintText: "the_bank".tr(),
                        hintStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 13)),
                        //hint text style
                        labelStyle: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 13)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0), // Rounded corners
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
                ],
              ),
              const SizedBox(height: 40),
              if (certificateImageName != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "$certificateImageName",
                      style: GoogleFonts.alexandria(textStyle: const TextStyle(color: Colors.blue)),
                    ),
                    IconButton(
                        onPressed: () {
                          setState(() {
                            certificateImageName = null;
                          });
                        },
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ))
                  ],
                ),
              if (certificateImageName != null) const SizedBox(height: 20),
              PrimaryBtn(
                onTap: () async {
                  if (certificateImageName == null) {
                    await pickImageCertificate();
                  }
                },
                borderRadius: 12,
                fontSize: 15,
                title: "international_bank_account_number_certificate".tr(),
                color: Colors.transparent,
                textColor: ColorManager.primaryColor,
              ),
              SizedBox(
                height: 10,
              ),
              PrimaryBtn(
                color: ColorManager.activeColor.withOpacity(.3),
                onTap: () async {},
                borderRadius: 12,
                fontSize: 15,
                title: "edit".tr(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
