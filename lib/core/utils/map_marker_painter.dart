import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../theme/app_colors.dart';

class MapMarkerPainter {
  MapMarkerPainter._();

  static Future<BitmapDescriptor> createMarkerBitmap(
    String vehicleId,
    String status,
    int batteryPct, {
    bool isSelected = false,
  }) async {
    if (!isSelected) {
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(recorder);

      // Width and Height of compact marker
      const double width = 60.0;
      const double height = 60.0;

      final Color statusColor = AppColors.statusColor(status);

      // Draw drop shadow
      final Path shadowPath = Path()
        ..moveTo(22.0, 38.0)
        ..lineTo(30.0, 52.0)
        ..lineTo(38.0, 38.0)
        ..close();
      
      final Paint shadowPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
      
      canvas.drawCircle(const Offset(30.0, 26.0), 18.0, shadowPaint);
      canvas.drawPath(shadowPath, shadowPaint);

      // Draw pin pointer triangle
      final Path pointerPath = Path()
        ..moveTo(22.0, 38.0)
        ..lineTo(30.0, 52.0)
        ..lineTo(38.0, 38.0)
        ..close();

      final Paint pinPaint = Paint()
        ..color = statusColor
        ..style = PaintingStyle.fill;

      canvas.drawPath(pointerPath, pinPaint);

      // Draw main status circle
      canvas.drawCircle(const Offset(30.0, 26.0), 18.0, pinPaint);

      // Draw white outline border
      final Paint borderPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke;
      
      canvas.drawCircle(const Offset(30.0, 26.0), 18.0, borderPaint);

      // Parse short ID (e.g. EV-017 -> 17)
      String shortId = vehicleId;
      if (shortId.startsWith('EV-')) {
        shortId = shortId.substring(3);
      }

      // Draw short vehicle ID text
      final ui.ParagraphBuilder pb = ui.ParagraphBuilder(
        ui.ParagraphStyle(
          textAlign: TextAlign.center,
          fontSize: 13.0,
          fontWeight: FontWeight.bold,
          maxLines: 1,
        ),
      )
        ..pushStyle(ui.TextStyle(color: Colors.white, fontFamily: 'SpaceGrotesk'))
        ..addText(shortId);

      final ui.Paragraph paragraph = pb.build();
      paragraph.layout(const ui.ParagraphConstraints(width: 36.0));
      canvas.drawParagraph(paragraph, const Offset(12.0, 17.5));

      // Finalize
      final ui.Picture picture = recorder.endRecording();
      final ui.Image img = await picture.toImage(width.toInt(), height.toInt());
      final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
      final buffer = byteData!.buffer.asUint8List();

      return BitmapDescriptor.bytes(buffer);
    }

    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);

    // Width and Height of custom marker
    const double width = 160.0;
    const double height = 80.0;

    final Color statusColor = AppColors.statusColor(status);
    final Color batteryColor = AppColors.batteryColor(batteryPct);

    // 1. Draw bubble/marker shape
    final RRect rrect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0.0, 0.0, width, height - 20.0),
      const Radius.circular(12.0),
    );

    // Draw background bubble
    final Paint bgPaint = Paint()
      ..color = AppColors.surface
      ..style = PaintingStyle.fill;

    // Draw status colored border
    final Paint borderPaint = Paint()
      ..color = statusColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    // Draw drop shadow
    canvas.drawRRect(
        rrect.shift(const Offset(0, 3)),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0));

    canvas.drawRRect(rrect, bgPaint);
    canvas.drawRRect(rrect, borderPaint);

    // 2. Draw down-pointer (triangle)
    final Path pointerPath = Path()
      ..moveTo(width / 2 - 12.0, height - 21.0)
      ..lineTo(width / 2, height - 6.0)
      ..lineTo(width / 2 + 12.0, height - 21.0)
      ..close();

    canvas.drawPath(
        pointerPath,
        Paint()
          ..color = statusColor
          ..style = PaintingStyle.fill);

    // 3. Draw Vehicle ID text
    final ui.ParagraphBuilder pb = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textAlign: TextAlign.center,
        fontSize: 18.0,
        fontWeight: FontWeight.bold,
        maxLines: 1,
      ),
    )
      ..pushStyle(ui.TextStyle(color: Colors.white, fontFamily: 'SpaceGrotesk'))
      ..addText(vehicleId);

    final ui.Paragraph paragraph = pb.build();
    paragraph.layout(const ui.ParagraphConstraints(width: width - 36.0));
    canvas.drawParagraph(paragraph, const Offset(18.0, 10.0));

    // 4. Draw Battery Dot & Battery Percent Text
    final Paint batteryDotPaint = Paint()
      ..color = batteryColor
      ..style = PaintingStyle.fill;

    // Draw battery indicator dot
    canvas.drawCircle(const Offset(24.0, 44.0), 6.0, batteryDotPaint);

    // Draw battery text
    final ui.ParagraphBuilder bp = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textAlign: TextAlign.left,
        fontSize: 14.0,
        fontWeight: FontWeight.w600,
        maxLines: 1,
      ),
    )
      ..pushStyle(
          ui.TextStyle(color: AppColors.textSecondary, fontFamily: 'Inter'))
      ..addText('$batteryPct%');

    final ui.Paragraph batteryParagraph = bp.build();
    batteryParagraph.layout(const ui.ParagraphConstraints(width: 80.0));
    canvas.drawParagraph(batteryParagraph, const Offset(36.0, 36.0));

    // 5. Draw status dot (top right)
    final Paint statusPaint = Paint()
      ..color = statusColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(width - 20.0, 16.0), 5.0, statusPaint);

    // Finalize
    final ui.Picture picture = recorder.endRecording();
    final ui.Image img = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    final buffer = byteData!.buffer.asUint8List();

    return BitmapDescriptor.bytes(buffer);
  }
}
