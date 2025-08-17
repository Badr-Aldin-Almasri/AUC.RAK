import 'dart:io';

import 'package:AUC.RAK/widgets/close_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../const/colors.dart';
import '../../../widgets/primary_btn_widget.dart';
import 'package:path/path.dart' as path;

class BankTransferScreen extends StatefulWidget {
  const BankTransferScreen({super.key});

  @override
  BankTransferScreenState createState() => BankTransferScreenState();
}

class BankTransferScreenState extends State<BankTransferScreen> {
  @override
  void initState() {
    super.initState();
  }

  final TextEditingController amountController = TextEditingController();
  final TextEditingController transferNumberController =
      TextEditingController();
  File? checkImage;

  String? checkImageName;

  final ImagePicker _picker = ImagePicker();

  Future<void> pickImageCheck() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        checkImage = File(pickedFile.path);
        checkImageName = path.basename(pickedFile.path);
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
                    'deposit'.tr(),
                    style: GoogleFonts.alexandria(
                        textStyle: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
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
                      controller: amountController,
                      keyboardType: TextInputType.text,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'amount_validation'.tr();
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
                    height: 10,
                  ),
                  TextFormField(
                      // autovalidateMode: AutovalidateMode.always,
                      controller: transferNumberController,
                      keyboardType: TextInputType.text,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'field_is_required'.tr();
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        labelText: "transfer_number".tr(),
                        hintText: "transfer_number".tr(),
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
                ],
              ),
              const SizedBox(height: 100),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const Text(
                    "* ",
                    style: TextStyle(color: ColorManager.primaryColor),
                  ),
                  Text("transfer_note1".tr()),
                ],
              ),
              const SizedBox(height: 50),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const Text(
                    "* ",
                    style: TextStyle(color: ColorManager.primaryColor),
                  ),
                  Expanded(child: Text("check_note2".tr())),
                ],
              ),
              const SizedBox(height: 40),
              if (checkImageName != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "$checkImageName",
                      style: GoogleFonts.alexandria(
                          textStyle: const TextStyle(color: Colors.blue)),
                    ),
                    IconButton(
                        onPressed: () {
                          setState(() {
                            checkImageName = null;
                          });
                        },
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ))
                  ],
                ),
              if (checkImageName != null) const SizedBox(height: 10),
              PrimaryBtn(
                onTap: () async {
                  if (checkImageName == null) {
                    await pickImageCheck();
                  }
                },
                color: ColorManager.activeColor,
                borderRadius: 12,
                fontSize: 15,
                title: "Attach a picture of the transfer".tr(),
              ),
              const SizedBox(height: 10),
              PrimaryBtn(
                color: ColorManager.activeColor.withOpacity(.3),
                onTap: () async {
                  if (checkImageName == null) {
                    await pickImageCheck();
                  }
                },
                borderRadius: 12,
                fontSize: 15,
                title: "continue".tr(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
