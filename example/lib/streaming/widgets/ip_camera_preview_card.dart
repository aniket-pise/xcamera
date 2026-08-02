// example/lib/streaming/widgets/ip_camera_preview_card.dart

import 'package:flutter/material.dart';
import 'package:xcamera/xcamera.dart';

import '../models/streaming_state.dart';

class IpCameraPreviewCard extends StatelessWidget {
  final StreamingState state;

  const IpCameraPreviewCard(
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
          if (state.isIpConnected && state.ipController != null) {
            return CameraPreview(state.ipController!);
          } else {
            return Center(
              child: (() {
                if (state.isIpConnecting) {
                  return const CircularProgressIndicator();
                } else if (state.isIpConnected) {
                  return const Icon(Icons.check_circle, size: 64.0, color: Colors.green);
                } else {
                  return const Icon(Icons.photo_camera_back, size: 64.0, color: Colors.grey);
                }
              })(),
            );
          }
        })(),
      ),
    );
  }
}
