// test/data/models/camera_models_test.dart

import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/src/data/models/camera_description_model.dart';
import 'package:xcamera/src/data/models/frame_interval_model.dart';
import 'package:xcamera/src/data/models/frame_size_model.dart';
import 'package:xcamera/src/data/models/video_format_model.dart';
import 'package:xcamera/src/domain/value_objects/frame_interval.dart';
import 'package:xcamera/src/domain/value_objects/frame_size.dart';

void main() {
  group('CameraDescriptionModel', () {
    final rawJson = {
      'index': 0,
      'node': '/dev/video0',
      'name': 'Test Camera',
      'driver': 'uvcvideo',
      'driverVersion': '1.0.0',
      'driverCapabilityBitmask': 0x84200001,
      'deviceCapabilityBitmask': 0x04200001,
      'busInfo': 'usb-1',
    };

    test('fromJson decodes properties correctly', () {
      final model = CameraDescriptionModel.fromJson(rawJson);
      expect(model.index, 0);
      expect(model.node, '/dev/video0');
      expect(model.name, 'Test Camera');
      expect(model.driver, 'uvcvideo');
      expect(model.driverVersion, '1.0.0');
      expect(model.driverCapabilityBitmask, 0x84200001);
      expect(model.deviceCapabilityBitmask, 0x04200001);
      expect(model.busInfo, 'usb-1');
    });

    test('toJson serializes properties correctly', () {
      final model = CameraDescriptionModel.fromJson(rawJson);
      final json = model.toJson();
      expect(json['index'], 0);
      expect(json['node'], '/dev/video0');
      expect(json['name'], 'Test Camera');
      expect(json['driver'], 'uvcvideo');
      expect(json['driverVersion'], '1.0.0');
      expect(json['driverCapabilityBitmask'], 0x84200001);
      expect(json['deviceCapabilityBitmask'], 0x04200001);
      expect(json['busInfo'], 'usb-1');
    });
  });

  group('VideoFormatModel', () {
    final rawJson = {
      'pixelFormat': 1196444237,
      'pixelFormatName': 'Motion-JPEG',
      'width': 640,
      'height': 480,
      'fps': [30.0, 15.0],
    };

    test('fromJson decodes correctly', () {
      final model = VideoFormatModel.fromJson(rawJson);
      expect(model.pixelFormat, 1196444237);
      expect(model.pixelFormatName, 'Motion-JPEG');
      expect(model.width, 640);
      expect(model.height, 480);
      expect(model.fps, [30.0, 15.0]);
    });

    test('toJson serializes correctly', () {
      final model = VideoFormatModel.fromJson(rawJson);
      final json = model.toJson();
      expect(json['pixelFormat'], 1196444237);
      expect(json['pixelFormatName'], 'Motion-JPEG');
      expect(json['width'], 640);
      expect(json['height'], 480);
      expect(json['fps'], [30.0, 15.0]);
    });
  });

  group('FrameSizeModel', () {
    test('fromJson decodes discrete type', () {
      final json = {
        'index': 0,
        'pixelFormat': 1196444237,
        'type': 1,
        'value': {
          'discrete': {'width': 640.0, 'height': 480.0},
        },
      };
      final model = FrameSizeModel.fromJson(json);
      expect(model.index, 0);
      expect(model.pixelFormatBitmask, 1196444237);
      expect(model.type, FrameSizeType.discrete);
      expect(model.discrete, const Size(640, 480));
    });

    test('fromJson decodes continuous type', () {
      final json = {
        'index': 1,
        'pixelFormat': 1196444237,
        'type': 2,
        'value': {
          'continuous': {
            'min': {'width': 320.0, 'height': 240.0},
            'max': {'width': 1920.0, 'height': 1080.0},
          },
        },
      };
      final model = FrameSizeModel.fromJson(json);
      expect(model.type, FrameSizeType.continuous);
      expect(model.continuous?.min, const Size(320, 240));
      expect(model.continuous?.max, const Size(1920, 1080));
    });

    test('fromJson decodes stepwise type', () {
      final json = {
        'index': 2,
        'pixelFormat': 1196444237,
        'type': 3,
        'value': {
          'stepwise': {
            'min': {'width': 320.0, 'height': 240.0},
            'max': {'width': 1920.0, 'height': 1080.0},
            'step': {'width': 8.0, 'height': 8.0},
          },
        },
      };
      final model = FrameSizeModel.fromJson(json);
      expect(model.type, FrameSizeType.stepwise);
      expect(model.stepwise?.min, const Size(320, 240));
      expect(model.stepwise?.max, const Size(1920, 1080));
      expect(model.stepwise?.step, const Size(8, 8));
    });
  });

  group('FrameIntervalModel', () {
    test('fromJson decodes discrete type', () {
      final json = {
        'index': 0,
        'width': 640,
        'height': 480,
        'pixelFormat': 1196444237,
        'type': 1,
        'value': {
          'discrete': {'numerator': 1, 'denominator': 30},
        },
      };
      final model = FrameIntervalModel.fromJson(json);
      expect(model.index, 0);
      expect(model.frameSize, const Size(640, 480));
      expect(model.pixelFormatBitmask, 1196444237);
      expect(model.type, FrameIntervalType.discrete);
      expect(model.discrete?.numerator, 1);
      expect(model.discrete?.denominator, 30);
      expect(model.fps, 30.0);
    });

    test('fromJson decodes continuous type', () {
      final json = {
        'index': 1,
        'width': 640,
        'height': 480,
        'pixelFormat': 1196444237,
        'type': 2,
        'value': {
          'continuous': {
            'min': {'numerator': 1, 'denominator': 60},
            'max': {'numerator': 1, 'denominator': 15},
          },
        },
      };
      final model = FrameIntervalModel.fromJson(json);
      expect(model.type, FrameIntervalType.continuous);
      expect(model.continuous?.min.denominator, 60);
      expect(model.continuous?.max.denominator, 15);
    });

    test('fromJson decodes stepwise type', () {
      final json = {
        'index': 2,
        'width': 640,
        'height': 480,
        'pixelFormat': 1196444237,
        'type': 3,
        'value': {
          'stepwise': {
            'min': {'numerator': 1, 'denominator': 60},
            'max': {'numerator': 1, 'denominator': 15},
            'step': {'numerator': 1, 'denominator': 1},
          },
        },
      };
      final model = FrameIntervalModel.fromJson(json);
      expect(model.type, FrameIntervalType.stepwise);
      expect(model.stepwise?.min.denominator, 60);
      expect(model.stepwise?.max.denominator, 15);
      expect(model.stepwise?.step.denominator, 1);
    });
  });
}
