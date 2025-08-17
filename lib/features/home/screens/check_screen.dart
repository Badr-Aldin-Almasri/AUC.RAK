import 'dart:io';

import 'package:AUC.RAK/widgets/close_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../const/colors.dart';
import '../../../widgets/primary_btn_widget.dart';
import 'package:path/path.dart' as path;

class CheckScreen extends StatefulWidget {
  const CheckScreen({super.key});

  @override
  CheckScreenState createState() => CheckScreenState();
}

class CheckScreenState extends State<CheckScreen> {
  @override
  void initState() {
    super.initState();
  }

  final TextEditingController amountController = TextEditingController();
  final TextEditingController checkNumberController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        _dateController.text =
            "${pickedDate.toLocal()}".split(' ')[0]; // Format Date
      });
    }
  }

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

  String selectedCat = "manager_check".tr();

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
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          selectedCat = "manager_check".tr();
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.check,
                                  size: 20,
                                  color: selectedCat == "manager_check".tr()
                                      ? ColorManager.primaryColor
                                      : ColorManager.white1,
                                ),
                                const SizedBox(
                                  width: 20,
                                ),
                                Center(
                                    child: Text(
                                  "manager_check".tr(),
                                  style: GoogleFonts.alexandria(
                                    textStyle: TextStyle(
                                        color:
                                            selectedCat == "manager_check".tr()
                                                ? ColorManager.primaryColor
                                                : ColorManager.black),
                                  ),
                                )),
                              ],
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            const Divider()
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 20,
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          selectedCat = "check".tr();
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.check,
                                  size: 20,
                                  color: selectedCat == "check".tr()
                                      ? ColorManager.primaryColor
                                      : ColorManager.white1,
                                ),
                                const SizedBox(
                                  width: 20,
                                ),
                                Center(
                                    child: Text(
                                  "check".tr(),
                                  style: GoogleFonts.alexandria(
                                    textStyle: TextStyle(
                                        color: selectedCat == "check".tr()
                                            ? ColorManager.primaryColor
                                            : ColorManager.black),
                                  ),
                                )),
                              ],
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            const Divider()
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              selectedCat == "manager_check".tr()
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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
                        const SizedBox(
                          height: 10,
                        ),
                        TextFormField(
                            // autovalidateMode: AutovalidateMode.always,
                            controller: checkNumberController,
                            keyboardType: TextInputType.text,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'field_is_required'.tr();
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              labelText: "check_number".tr(),
                              hintText: "check_number".tr(),
                              hintStyle: GoogleFonts.alexandria(
                                  textStyle: const TextStyle(fontSize: 13)),
                              //hint text style
                              labelStyle: GoogleFonts.alexandria(
                                  textStyle: const TextStyle(fontSize: 13)),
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
                        const SizedBox(
                          height: 20,
                        ),
                        Text("select_the_date_to_deliver_the_check".tr()),
                        const SizedBox(
                          height: 20,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(0),
                          child: Container(
                            width: MediaQuery.of(context).size.width * .5,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.2),
                                  spreadRadius: 1,
                                  blurRadius: 10,
                                  offset: const Offset(
                                      0, 0), // changes position of shadow
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _dateController,
                              readOnly: true,
                              decoration: InputDecoration(
                                hintText: "",
                                suffixIcon: const Icon(Icons.calendar_today,
                                    color: Colors.grey),
                                // prefixIcon: const Icon(Icons.calendar_today, color: Colors.grey),
                                border: const UnderlineInputBorder(),
                                filled: true,
                                fillColor: Colors.grey.shade100,
                              ),
                              onTap: () => _selectDate(context),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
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
                        const SizedBox(
                          height: 10,
                        ),
                        TextFormField(
                            // autovalidateMode: AutovalidateMode.always,
                            controller: checkNumberController,
                            keyboardType: TextInputType.text,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'field_is_required'.tr();
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              labelText: "check_number".tr(),
                              hintText: "check_number".tr(),
                              hintStyle: GoogleFonts.alexandria(
                                  textStyle: const TextStyle(fontSize: 13)),
                              //hint text style
                              labelStyle: GoogleFonts.alexandria(
                                  textStyle: const TextStyle(fontSize: 13)),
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
                  Expanded(child: Text("check_note1".tr())),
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
                borderRadius: 12,
                fontSize: 15,
                color: ColorManager.activeColor,
                title: "Attach a picture of the check".tr(),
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
