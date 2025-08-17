import 'dart:async';

import 'package:flutter/material.dart';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

class Fake360Painter extends CustomPainter {
  final String imagePath;
  ui.Image? image;

  Fake360Painter(this.imagePath) {
    loadImage();
  }

  void loadImage() async {
    final imageData = await loadAssetImage(imagePath);
    image = imageData;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (image == null) return;

    final paint = Paint();
    final src = Rect.fromLTWH(0, 0, image!.width.toDouble(), image!.height.toDouble());
    final dst = Rect.fromLTWH(0, 0, size.width, size.height);

    // Apply a simple arc distortion
    final path = Path()
      ..moveTo(0, size.height * 0.8)
      ..quadraticBezierTo(size.width / 2, size.height * 1.2, size.width, size.height * 0.8)
      ..lineTo(size.width, 0)
      ..lineTo(0, 0)
      ..close();

    canvas.clipPath(path);
    canvas.drawImageRect(image!, src, dst, paint);
  }

  @override
  bool shouldRepaint(Fake360Painter oldDelegate) => true;
}

Future<ui.Image> loadAssetImage(String assetPath) async {
  final ByteData data = await rootBundle.load(assetPath);
  final Uint8List bytes = data.buffer.asUint8List();
  final Completer<ui.Image> completer = Completer();

  ui.decodeImageFromList(bytes, (ui.Image img) {
    completer.complete(img);
  });

  return completer.future;
}
