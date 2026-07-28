// example/lib/face_detection/widgets/face_overlay_painter.dart

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/face_detection_state.dart';

class FaceOverlayPainter extends CustomPainter {
  final List<DetectedFace> faces;
  final double previewWidth;
  final double previewHeight;

  const FaceOverlayPainter({
    required this.faces,
    required this.previewWidth,
    required this.previewHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (faces.isEmpty || previewWidth <= 0.0 || previewHeight <= 0.0) return;

    final double scaleX = size.width / previewWidth;
    final double scaleY = size.height / previewHeight;

    final Paint boxPaint = Paint();

    boxPaint.color = const Color(0xFF7C9E8A);
    boxPaint.style = PaintingStyle.stroke;
    boxPaint.strokeWidth = 3.0;

    for (final DetectedFace face in faces) {
      final rect = Rect.fromLTRB(
        face.boundingBox.left * scaleX,
        face.boundingBox.top * scaleY,
        face.boundingBox.right * scaleX,
        face.boundingBox.bottom * scaleY,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8.0)),
        boxPaint,
      );

      final TextSpan textSpan = TextSpan(
        text: ' Face ${(face.confidence * 100.0).toStringAsFixed(0)}% ',
        style: const TextStyle(
          color: Colors.black,
          fontSize: 11.0,
          fontWeight: FontWeight.bold,
          backgroundColor: Color(0xFF7C9E8A),
        ),
      );

      final TextPainter textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(rect.left, math.max(0.0, rect.top - textPainter.height - 2.0)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant FaceOverlayPainter oldDelegate) {
    return oldDelegate.faces != faces;
  }
}
