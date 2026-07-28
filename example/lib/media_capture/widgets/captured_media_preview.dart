// example/lib/media_capture/widgets/captured_media_preview.dart

import 'dart:io';

import 'package:flutter/material.dart';

import '../models/media_capture_state.dart';

class CapturedMediaPreview extends StatelessWidget {
  final MediaCaptureState state;

  const CapturedMediaPreview(
    this.state, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (state.capturedPicture == null && state.recordedVideo == null) {
      return const SizedBox.shrink();
    } else {
      return Container(
        padding: const EdgeInsets.all(12.0),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          border: Border(
            top: BorderSide(
              color: Colors.black54,
              width: 1.0,
            ),
          ),
        ),
        child: Row(
          spacing: 12.0,
          children: [
            if (state.capturedPicture != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(6.0),
                child: Image.file(
                  File(state.capturedPicture!.path),
                  width: 48.0,
                  height: 48.0,
                  fit: BoxFit.cover,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 2.0,
                  children: [
                    const Text(
                      'Last Photo Captured',
                      style: TextStyle(
                        color: Color(0xFF7C9E8A),
                        fontSize: 12.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      state.capturedPicture!.path,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF9E9E9E),
                        fontSize: 10.0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (state.recordedVideo != null) ...[
              Container(
                width: 48.0,
                height: 48.0,
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(6.0),
                ),
                child: const Icon(
                  Icons.videocam,
                  color: Color(0xFF7C9E8A),
                  size: 24.0,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 2.0,
                  children: [
                    const Text(
                      'Last Video Recorded',
                      style: TextStyle(
                        color: Color(0xFFA8C4B8),
                        fontSize: 12.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      state.recordedVideo!.path,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF9E9E9E),
                        fontSize: 10.0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    }
  }
}
