import 'package:AUC.RAK/const/colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateRequiredScreen extends StatelessWidget {
  final String currentVersion;
  final String requiredVersion;
  final String? androidPackageId; // com.AUCRAK.userapp
  final String? iosAppId; // optional if available

  const UpdateRequiredScreen({super.key, required this.currentVersion, required this.requiredVersion, this.androidPackageId, this.iosAppId});

  Future<void> _openStore() async {
    final List<Uri> candidates = [
      if (androidPackageId != null) Uri.parse('market://details?id=$androidPackageId'),
      if (androidPackageId != null) Uri.parse('https://play.google.com/store/apps/details?id=$androidPackageId'),
      if (iosAppId != null) Uri.parse('https://apps.apple.com/app/id$iosAppId'),
    ];
    for (final uri in candidates) {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.white1,
      appBar: AppBar(
        backgroundColor: ColorManager.white1,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'AUC.RAK',
          style: GoogleFonts.alexandria(
            textStyle: const TextStyle(fontWeight: FontWeight.bold, color: ColorManager.header),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 24),
            Icon(Icons.system_update, size: 96, color: ColorManager.primaryColor),
            const SizedBox(height: 24),
            Text(
              'تحديث مطلوب',
              style: GoogleFonts.alexandria(
                textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: ColorManager.header),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'الرجاء تحديث التطبيق للمتابعة. الإصدار الحالي: $currentVersion — المطلوب: $requiredVersion',
              textAlign: TextAlign.center,
              style: GoogleFonts.alexandria(textStyle: const TextStyle(fontSize: 14, color: Colors.black87)),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _openStore,
                child: Text(
                  'تحديث الآن',
                  style: GoogleFonts.alexandria(
                    textStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
