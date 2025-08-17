import 'package:flutter/material.dart';
import 'package:flutter_cached_pdfview/flutter_cached_pdfview.dart';

// ignore: must_be_immutable
class ShowfilesWidget extends StatelessWidget {
  ShowfilesWidget(
      {super.key, required this.fullUrl, required this.appBarTitle});

  String fullUrl;
  String appBarTitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          // titleKey: appBarTitle,
          // fontSize: 14,
          ),
      body: Column(
        children: [
          Expanded(
              child: Container(
            color: Colors.grey[200],
            child: const PDF().fromUrl(
              fullUrl,
              placeholder: (progress) => Center(
                child: CircularProgressIndicator(
                  value: progress / 100,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              errorWidget: (error) => Center(
                child: Text("${fullUrl}"),
              ),
            ),
          )),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "يمكنك تصفح الملف PDF باستخدام التمرير.",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
