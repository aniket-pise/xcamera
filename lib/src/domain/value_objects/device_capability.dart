// lib/src/domain/value_objects/device_capability.dart

/// Enumeration mapping to official Linux V4L2 device capability constants
/// (`V4L2_CAP_*`).
///
/// These values correspond to the capability flags defined in the Linux Video4Linux2
/// kernel interface. Each enum value represents a specific hardware or driver
/// feature that a camera device may support.
///
/// Use [DeviceCapabilityExtension] to convert between enum values and their
/// corresponding kernel bitmask values, and to parse bitmasks into sets of
/// capabilities.
enum DeviceCapability {
  /// Indicates the device supports video capture (input) operations.
  ///
  /// This is the most common capability for webcams and video input devices.
  videoCapture,

  /// Indicates the device supports video output (output) operations.
  ///
  /// Video output devices can transmit video signals, such as for display
  /// or streaming purposes.
  videoOutput,

  /// Indicates the device supports overlay windows.
  ///
  /// Overlay capabilities allow the device to display video directly on the
  /// framebuffer without CPU involvement.
  videoOverlay,

  /// Indicates support for Vertical Blanking Interval (VBI) capture.
  ///
  /// VBI capture is used to capture data transmitted during the vertical
  /// blanking interval, such as closed captions or teletext.
  vbiCapture,

  /// Indicates support for Vertical Blanking Interval (VBI) output.
  ///
  /// VBI output allows transmitting data during the vertical blanking interval.
  vbiOutput,

  /// Indicates support for sliced VBI capture.
  ///
  /// Sliced VBI capture provides more structured access to VBI data by
  /// parsing it into individual data services.
  slicedVbiCapture,

  /// Indicates support for sliced VBI output.
  ///
  /// Sliced VBI output allows transmitting structured VBI data services.
  slicedVbiOutput,

  /// Indicates support for RDS (Radio Data System) capture.
  ///
  /// RDS capture is used with radio tuners to receive FM radio data services.
  rdsCapture,

  /// Indicates support for video output overlay.
  ///
  /// This capability enables overlay functionality for video output devices.
  videoOutputOverlay,

  /// Indicates support for hardware frequency seeking.
  ///
  /// Hardware frequency seek allows the device to automatically scan for
  /// radio stations or frequency ranges.
  hwFreqSeek,

  /// Indicates support for RDS (Radio Data System) output.
  ///
  /// RDS output allows transmitting FM radio data services.
  rdsOutput,

  /// Indicates support for multi-planar video capture.
  ///
  /// Multi-planar capture separates pixel data into multiple memory planes
  /// (e.g., Y, U, V components in separate buffers).
  videoCaptureMPlane,

  /// Indicates support for multi-planar video output.
  ///
  /// Multi-planar output allows sending pixel data from multiple memory planes.
  videoOutputMPlane,

  /// Indicates support for multi-planar memory-to-memory operations.
  ///
  /// Memory-to-memory devices can process video data between buffers without
  /// involving CPU or GPU, using multiple memory planes.
  videoM2MMPlane,

  /// Indicates support for single-planar memory-to-memory operations.
  ///
  /// Memory-to-memory devices can process video data between buffers using
  /// a single memory plane.
  videoM2M,

  /// Indicates the device has a tuner.
  ///
  /// Tuner capabilities are present on radio and TV capture devices for
  /// frequency selection.
  tuner,

  /// Indicates the device supports audio inputs or outputs.
  ///
  /// Audio capabilities allow the device to capture or output audio streams
  /// alongside video.
  audio,

  /// Indicates the device has radio capabilities.
  ///
  /// Radio capabilities are present on devices that can receive FM/AM radio
  /// signals.
  radio,

  /// Indicates the device has a radio modulator.
  ///
  /// A radio modulator allows the device to transmit radio frequency signals.
  modulator,

  /// Indicates support for SDR (Software Defined Radio) capture.
  ///
  /// SDR capture allows receiving raw I/Q samples from radio frequency signals.
  sdrCapture,

  /// Indicates support for extended pixel format definitions.
  ///
  /// Extended pixel format support allows the device to use custom or
  /// non-standard pixel formats beyond the V4L2 standard set.
  extPixFormat,

  /// Indicates support for SDR (Software Defined Radio) output.
  ///
  /// SDR output allows transmitting raw I/Q samples as radio frequency signals.
  sdrOutput,

  /// Indicates support for metadata capture.
  ///
  /// Metadata capture allows the device to provide additional information
  /// about captured frames, such as exposure settings or sensor data.
  metaCapture,

  /// Indicates support for direct read/write system calls.
  ///
  /// This capability allows the device to be accessed using standard POSIX
  /// read() and write() operations on the device node.
  readWrite,

  /// Indicates support for EDID (Extended Display Identification Data)
  /// block query.
  ///
  /// EDID support allows querying display identification data from connected
  /// display devices.
  edid,

  /// Indicates support for real-time kernel memory buffer streaming.
  ///
  /// Streaming capabilities enable efficient data transfer between the device
  /// and userspace using kernel-managed memory buffers, typically accessed
  /// via memory mapping or user pointer buffers.
  streaming,

  /// Indicates support for metadata output.
  ///
  /// Metadata output allows the device to transmit metadata to consumers,
  /// such as camera settings or timestamps.
  metaOutput,

  /// Indicates support for touch panel capabilities.
  ///
  /// Touch capabilities are present on devices with integrated touch sensors
  /// or touch screens.
  touch,

  /// Indicates media controller interaction capability.
  ///
  /// Media controller support enables complex pipeline configuration and
  /// device topology management.
  ioMc,

  /// Indicates support for frame interval timing.
  ///
  /// Time per frame support allows the device to report and control the
  /// timing between consecutive frames.
  timePerFrame,

  /// Indicates support for asynchronous I/O operations.
  ///
  /// Async I/O allows the device to perform read/write operations without
  /// blocking the calling thread.
  asyncio,

  /// Indicates custom device capabilities indicator.
  ///
  /// This flag is used to indicate that the device supports custom or
  /// vendor-specific capabilities not covered by the standard V4L2 flags.
  deviceCaps,
}

/// Extension helper mapping [DeviceCapability] enumerators to raw Linux kernel
/// bitmasks and providing utility methods for capability manipulation.
///
/// This extension provides the bridge between the type-safe [DeviceCapability]
/// enum and the raw integer bitmask values used by the Linux kernel V4L2 API.
extension DeviceCapabilityExtension on DeviceCapability {
  /// The hexadecimal flag value matching kernel capability definitions.
  ///
  /// This value corresponds to the V4L2_CAP_* constant definitions in the
  /// Linux kernel headers and is used for low-level device capability
  /// operations.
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
      case DeviceCapability.timePerFrame:
        return 0x00001000;
      case DeviceCapability.asyncio:
        return 0x02000000;
      case DeviceCapability.deviceCaps:
        return 0x80000000;
    }
  }

  /// Extracts the set of capabilities corresponding to the given bitmask.
  ///
  /// This utility method parses a raw capability bitmask from the kernel or
  /// device driver and returns a type-safe set of [DeviceCapability] values.
  static Set<DeviceCapability> fromBitmask(int bitmask) {
    return DeviceCapability.values.where((DeviceCapability deviceCapability) {
      return (bitmask & deviceCapability.value) != 0;
    }).toSet();
  }

  /// Returns a human-readable display name for this capability.
  ///
  /// This method provides a user-friendly string representation of the
  /// capability, suitable for display in user interfaces or logs.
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
        return 'Multi-Planar Video Memory-to-Memory';
      case DeviceCapability.videoM2M:
        return 'Video Memory-to-Memory';
      case DeviceCapability.tuner:
        return 'Tuner';
      case DeviceCapability.audio:
        return 'Audio';
      case DeviceCapability.radio:
        return 'Radio';
      case DeviceCapability.modulator:
        return 'Modulator';
      case DeviceCapability.sdrCapture:
        return 'SDR Capture';
      case DeviceCapability.extPixFormat:
        return 'Extended Pixel Format';
      case DeviceCapability.sdrOutput:
        return 'SDR Output';
      case DeviceCapability.metaCapture:
        return 'Metadata Capture';
      case DeviceCapability.readWrite:
        return 'Read/Write';
      case DeviceCapability.edid:
        return 'EDID';
      case DeviceCapability.streaming:
        return 'Streaming';
      case DeviceCapability.metaOutput:
        return 'Metadata Output';
      case DeviceCapability.touch:
        return 'Touch';
      case DeviceCapability.ioMc:
        return 'Media Controller';
      case DeviceCapability.timePerFrame:
        return 'Time Per Frame';
      case DeviceCapability.asyncio:
        return 'Async IO';
      case DeviceCapability.deviceCaps:
        return 'Device Capabilities';
    }
  }
}
