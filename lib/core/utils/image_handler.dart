import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/logger.dart';
import 'package:path/path.dart' as path;

class ImageHandler {
  ImageHandler._();

  static Future<File> cropImage(
    String imagePath, {
    required Rect cropRect,
    required Size previewSize,
  }) async {
    final file = File(imagePath);
    late File result;
    try {
      final bytes = await file.readAsBytes();

      img.Image? image = await compute(img.decodeImage, bytes);
      if (image == null) return file;

      final scaleX = image.width / previewSize.width;
      final scaleY = image.height / previewSize.height;

      final cropX = (cropRect.left * scaleX).round();
      final cropY = (cropRect.top * scaleY).round();
      final cropW = (cropRect.width * scaleX).round();
      final cropH = (cropRect.height * scaleY).round();

      img.Image cropped = img.copyCrop(
        image,
        x: cropX,
        y: cropY,
        width: cropW,
        height: cropH,
      );

      final tempPath =
          '${Directory.systemTemp.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      result = File(tempPath);
      await result.writeAsBytes(img.encodeJpg(cropped, quality: 90));

      return result;
    } catch (err) {
      return file;
    }
  }

  static Future<Uint8List> createNumberMarker({
    required int number,
    double size = 512,
    Color backgroundColor = AppColors.green,
    Color textColor = Colors.white,
    double borderWidth = 8.0,
    Color borderColor = Colors.white,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final borderPaint =
        Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = borderWidth;
    canvas.drawCircle(
      Offset(size / 2, size / 2),
      size / 2 - borderWidth / 2,
      borderPaint,
    );

    final paint =
        Paint()
          ..color = backgroundColor
          ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size / 2, size / 2),
      size / 2 - borderWidth,
      paint,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: number.toString(),
        style: TextStyle(
          color: textColor,
          fontSize: size * 0.45,
          fontWeight: FontWeight.bold,
          fontFamily: AppTextStyles.fontFamily,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset((size - textPainter.width) / 2, (size - textPainter.height) / 2),
    );

    final image = await recorder.endRecording().toImage(
      size.toInt(),
      size.toInt(),
    );

    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    return byteData!.buffer.asUint8List();
  }

  static Future<File?> compressImage(File img) async {
    try {
      final tempPath = path.join(
        Directory.systemTemp.path,
        'img_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      return await _compressImage(img.readAsBytesSync(), targetPath: tempPath);
    } catch (e) {
      return null;
    }
  }

  static Future<ui.Image> _addInfo(
    ui.Image originalImage, {
    List<String> info = const [],
  }) async {
    double imageWidth = originalImage.width.toDouble();
    double imageHeight = originalImage.height.toDouble();
    double vPadding = 28;
    double hPadding = 28;

    double fontSize = (imageHeight * 0.025).clamp(20, 96);

    String infoText = info.join("\n");

    final ui.ParagraphBuilder builder =
        ui.ParagraphBuilder(
            ui.ParagraphStyle(
              textAlign: TextAlign.left,
              fontSize: fontSize,
              height: 1.4,
            ),
          )
          ..pushStyle(ui.TextStyle(color: const Color(0xffccffff)))
          ..addText(infoText);

    final ui.Paragraph paragraph =
        builder.build()
          ..layout(ui.ParagraphConstraints(width: imageWidth - 2 * hPadding));

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final paint = Paint();
    canvas.drawImage(originalImage, Offset.zero, paint);

    Rect rect = Rect.fromLTRB(
      0,
      imageHeight - paragraph.height - 2 * vPadding,
      imageWidth,
      imageHeight,
    );

    final rectPaint =
        Paint()
          ..color = Colors.black.valueOpacity(0.2)
          ..style = PaintingStyle.fill;

    canvas.drawRect(rect, rectPaint);

    canvas.drawParagraph(
      paragraph,
      Offset(hPadding, imageHeight - paragraph.height - vPadding),
    );

    final picture = recorder.endRecording();
    return await picture.toImage(originalImage.width, originalImage.height);
  }

  static Future<File?> _compressImage(
    Uint8List imageBytes, {
    required String targetPath,
    int maxSizeInBytes = 1024 * 1024,
  }) async {
    int inputSize = imageBytes.length;
    int estimatedQuality =
        ((maxSizeInBytes / inputSize) * 80).clamp(5, 80).toInt();

    final result = await FlutterImageCompress.compressWithList(
      imageBytes,
      quality: estimatedQuality,
      format: CompressFormat.jpeg,
    );

    final file = File(targetPath);
    await file.writeAsBytes(result);
    return file;
  }

  static Future<File?> addInfoToImage({
    required File imageFile,
    required List<String> info,
    int maxSizeInBytes = Constant.maxOrderImgSize * 1024,
  }) async {
    try {
      final imageData = await imageFile.readAsBytes();

      final codec = await ui.instantiateImageCodec(
        imageData,
        targetWidth: 1080,
      );
      final frame = await codec.getNextFrame();
      final uiImage = frame.image;

      final resultImage = await _addInfo(uiImage, info: info);

      final byteData = await resultImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      final bytes = byteData!.buffer.asUint8List();

      final tempPath = path.join(
        Directory.systemTemp.path,
        'img_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      final compressedFile = await _compressImage(
        bytes,
        targetPath: tempPath,
        maxSizeInBytes: maxSizeInBytes,
      );

      return compressedFile;
    } catch (e) {
      logger.e('Error addInfoToImage: $e');
      return null;
    }
  }
}
