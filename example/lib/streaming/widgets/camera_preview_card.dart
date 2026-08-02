// example/lib/streaming/widgets/camera_preview_card.dart

import 'package:flutter/material.dart';
import 'package:xcamera/xcamera.dart';

import '../models/streaming_state.dart';

class CameraPreviewCard extends StatelessWidget {
  final StreamingState state;

  const CameraPreviewCard(
    this.state, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(12.0),
        ),
        clipBehavior: Clip.antiAlias,
        child: (() {
          if (state.isLocalInitialized && state.localController != null) {
            return CameraPreview(state.localController!);
          } else {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7C9E8A)),
              ),
            );
          }
        })(),
      ),
    );
  }
}
