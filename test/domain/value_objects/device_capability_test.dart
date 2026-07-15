// test/domain/value_objects/device_capability_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:xcamera/xcamera.dart';

void main() {
  group('DeviceCapabilityExtension', () {
    test('value getter returns correct kernel hex flags', () {
      expect(DeviceCapability.videoCapture.value, 0x00000001);
      expect(DeviceCapability.videoOutput.value, 0x00000002);
      expect(DeviceCapability.streaming.value, 0x04000000);
      expect(DeviceCapability.deviceCaps.value, 0x80000000);
    });

    test('displayName getter returns human readable string', () {
      expect(DeviceCapability.videoCapture.displayName, 'Video Capture');
      expect(DeviceCapability.videoOutput.displayName, 'Video Output');
      expect(DeviceCapability.streaming.displayName, 'Streaming');
      expect(DeviceCapability.deviceCaps.displayName, 'Device Capabilities');
    });

    test('fromBitmask parses single flags correctly', () {
      final caps = DeviceCapabilityExtension.fromBitmask(0x00000001);
      expect(caps, {DeviceCapability.videoCapture});
    });

    test('fromBitmask parses multiple combined flags correctly', () {
      final caps = DeviceCapabilityExtension.fromBitmask(0x04000003);
      expect(caps, {
        DeviceCapability.videoCapture,
        DeviceCapability.videoOutput,
        DeviceCapability.streaming,
      });
    });

    test('fromBitmask returns empty set for zero bitmask', () {
      final caps = DeviceCapabilityExtension.fromBitmask(0);
      expect(caps, isEmpty);
    });
  });
}
