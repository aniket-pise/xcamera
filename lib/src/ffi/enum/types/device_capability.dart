// File Path: xcamera/lib/src/ffi/enum/types/device_capability.dart

/// Enumerates individual V4L2 capability flags as defined by the C API.
///
/// These values exactly match the native `V4L2_CAP_*` constants from the
/// Linux V4L2 subsystem and are used for FFI communication with native code.
/// Each value represents a specific feature or interface supported by a device.
enum DeviceCapability {
  /// Is a video capture device
  videoCapture,

  /// Is a video output device
  videoOutput,

  /// Can do video overlay
  videoOverlay,

  /// Is a raw VBI capture device
  vbiCapture,

  /// Is a raw VBI output device
  vbiOutput,

  /// Is a sliced VBI capture device
  slicedVbiCapture,

  /// Is a sliced VBI output device
  slicedVbiOutput,

  /// RDS data capture supported
  rdsCapture,

  /// Can do video output overlay
  videoOutputOverlay,

  /// Can perform hardware frequency seek
  hwFreqSeek,

  /// Is an RDS encoder
  rdsOutput,

  /// Capture device supporting multiplanar formats
  videoCaptureMPlane,

  /// Output device supporting multiplanar formats
  videoOutputMPlane,

  /// Memory-to-memory device supporting multiplanar formats
  videoM2MMPlane,

  /// Memory-to-memory device
  videoM2M,

  /// Device has a tuner
  tuner,

  /// Device supports audio
  audio,

  /// Is a radio device
  radio,

  /// Device has a modulator
  modulator,

  /// Is a software-defined radio capture device
  sdrCapture,

  /// Supports extended pixel formats
  extPixFormat,

  /// Is a software-defined radio output device
  sdrOutput,

  /// Is a metadata capture device
  metaCapture,

  /// Supports read/write system calls
  readWrite,

  /// Is an EDID-only device
  edid,

  /// Supports streaming I/O via ioctls
  streaming,

  /// Is a metadata output device
  metaOutput,

  /// Is a touch interface device
  touch,

  /// Device is controlled by the Media Controller API
  ioMc,

  /// Supports per-frame timing configuration (`timeperframe`)
  timePerFrame,

  /// Supports asynchronous I/O operations
  asyncio,

  /// Enables reading the device capabilities field
  deviceCaps,
}

/// Extension methods for [DeviceCapability] to support native FFI bitmask conversions.
extension DeviceCapabilityExtension on DeviceCapability {
  /// Converts the [DeviceCapability] enum to its corresponding native `int` flag.
  ///
  /// These values are defined to match the `V4L2_CAP_*` constants exactly and are used
  /// when interpreting or composing capability bitmasks from native code.
  int get value {
    switch (this) {
      case DeviceCapability.videoCapture:
        return 0x00000001;
      case DeviceCapability.videoOutput:
        return 0x00000002;
      case DeviceCapability.videoOverlay:
        return 0x00000004;
      case DeviceCapability.vbiCapture:
        return 0x00000010;
      case DeviceCapability.vbiOutput:
        return 0x00000020;
      case DeviceCapability.slicedVbiCapture:
        return 0x00000040;
      case DeviceCapability.slicedVbiOutput:
        return 0x00000080;
      case DeviceCapability.rdsCapture:
        return 0x00000100;
      case DeviceCapability.videoOutputOverlay:
        return 0x00000200;
      case DeviceCapability.hwFreqSeek:
        return 0x00000400;
      case DeviceCapability.rdsOutput:
        return 0x00000800;
      case DeviceCapability.videoCaptureMPlane:
        return 0x00001000;
      case DeviceCapability.videoOutputMPlane:
        return 0x00002000;
      case DeviceCapability.videoM2MMPlane:
        return 0x00004000;
      case DeviceCapability.videoM2M:
        return 0x00008000;
      case DeviceCapability.tuner:
        return 0x00010000;
      case DeviceCapability.audio:
        return 0x00020000;
      case DeviceCapability.radio:
        return 0x00040000;
      case DeviceCapability.modulator:
        return 0x00080000;
      case DeviceCapability.sdrCapture:
        return 0x00100000;
      case DeviceCapability.extPixFormat:
        return 0x00200000;
      case DeviceCapability.sdrOutput:
        return 0x00400000;
      case DeviceCapability.metaCapture:
        return 0x00800000;
      case DeviceCapability.readWrite:
        return 0x01000000;
      case DeviceCapability.edid:
        return 0x02000000;
      case DeviceCapability.streaming:
        return 0x04000000;
      case DeviceCapability.metaOutput:
        return 0x08000000;
      case DeviceCapability.touch:
        return 0x10000000;
      case DeviceCapability.ioMc:
        return 0x20000000;
      case DeviceCapability.deviceCaps:
        return 0x80000000;
      case DeviceCapability.timePerFrame:
        return 0x00001000;
      case DeviceCapability.asyncio:
        return 0x02000000;
    }
  }

  /// Returns the human-readable display name for a [DeviceCapability] enum value.
  ///
  /// This display name corresponds to the V4L2 (Video4Linux) video capture capability
  /// flags, providing a descriptive label for each device capability as defined by
  /// the Linux V4L2 API.
  String get displayName {
    switch (this) {
      case DeviceCapability.videoCapture:
        return 'Video Capture';
      case DeviceCapability.videoOutput:
        return 'Video Output';
      case DeviceCapability.videoOverlay:
        return 'Video Overlay';
      case DeviceCapability.vbiCapture:
        return 'VBI Capture';
      case DeviceCapability.vbiOutput:
        return 'VBI Output';
      case DeviceCapability.slicedVbiCapture:
        return 'Sliced VBI Capture';
      case DeviceCapability.slicedVbiOutput:
        return 'Sliced VBI Output';
      case DeviceCapability.rdsCapture:
        return 'RDS Capture';
      case DeviceCapability.videoOutputOverlay:
        return 'Video Output Overlay';
      case DeviceCapability.hwFreqSeek:
        return 'Hardware Frequency Seek';
      case DeviceCapability.rdsOutput:
        return 'RDS Output';
      case DeviceCapability.videoCaptureMPlane:
        return 'Multi-Planar Video Capture';
      case DeviceCapability.videoOutputMPlane:
        return 'Multi-Planar Video Output';
      case DeviceCapability.videoM2MMPlane:
        return 'Multiplanar Memory-to-Memory Video';
      case DeviceCapability.videoM2M:
        return 'Memory-to-Memory Video';
      case DeviceCapability.tuner:
        return 'Tuner';
      case DeviceCapability.audio:
        return 'Audio';
      case DeviceCapability.radio:
        return 'Radio';
      case DeviceCapability.modulator:
        return 'Modulator';
      case DeviceCapability.sdrCapture:
        return 'Software-Defined Radio Capture';
      case DeviceCapability.extPixFormat:
        return 'Extended Pixel Formats';
      case DeviceCapability.sdrOutput:
        return 'Software-Defined Radio Output';
      case DeviceCapability.metaCapture:
        return 'Metadata Capture';
      case DeviceCapability.readWrite:
        return 'Read/Write';
      case DeviceCapability.edid:
        return 'EDID-only Device';
      case DeviceCapability.streaming:
        return 'Streaming';
      case DeviceCapability.metaOutput:
        return 'Metadata Output';
      case DeviceCapability.touch:
        return 'Touch Interface';
      case DeviceCapability.ioMc:
        return 'Media Controller API';
      case DeviceCapability.deviceCaps:
        return 'Device Capabilities';
      case DeviceCapability.timePerFrame:
        return 'Time Per-Frame';
      case DeviceCapability.asyncio:
        return 'Asynchronous I/O';
    }
  }

  /// Converts a single native [value] to its corresponding [DeviceCapability].
  ///
  /// Returns `null` if the value does not match any known capability flag.
  /// Useful when decoding individual flag values from native C++ code.
  static DeviceCapability? fromValue(int value) {
    for (final capability in DeviceCapability.values) {
      if (capability.value == value) {
        return capability;
      }
    }
    return null;
  }

  /// Returns a [Set] of [DeviceCapability] values present in a raw bitmask.
  ///
  /// This is used to interpret capability flags returned from native code.
  static Set<DeviceCapability> fromBitmask(int bitmask) {
    return DeviceCapability.values.where((capability) {
      return (bitmask & capability.value) != 0;
    }).toSet();
  }
}
