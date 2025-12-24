// File Path: xcamera/lib/src/implementation/settings/stream/controller/controller.dart

part of '../stream.dart';

/// A controller for managing camera operations, including initialization,
/// streaming, and image capture for a single camera device.
///
/// The [CameraController] provides a high-level interface for interacting
/// with a camera device, simplifying tasks such as:
///
/// - Configuring stream settings (resolution, format, FPS).
/// - Initializing the camera and managing native resources.
/// - Starting, pausing, and resuming the video stream.
/// - Capturing high-resolution still images.
/// - Accessing the live image stream for real-time processing.
///
/// This controller abstracts low-level details such as memory allocation, device
/// access, and native stream management. It offers a clean and reactive API
/// for Flutter applications, using [ValueNotifier]s to broadcast state changes
/// (e.g., initialization, streaming status) and [Future]-based methods for
/// asynchronous operations.
///
/// Notes:
///   - Create an instance using the [CameraController.create] factory method.
///   - Always call [initialize] after creation and before starting any streams
///     or capturing images.
///   - Call [dispose] when the controller is no longer needed to release all
///     native resources and prevent memory leaks.
class CameraController {
  /// A description of the camera device this controller manages.
  ///
  /// This object holds essential information about the camera, such as its
  /// device node, name, and supported capabilities, which are used to
  /// initialize and configure the camera stream.
  final CameraDescription description;

  /// A bitmask defining the set of pixel formats supported
  /// by the active camera device.
  ///
  /// Each bit corresponds to a specific pixel format (e.g.,
  /// YUYV, MJPEG, GREY). The controller uses this to select
  /// a suitable format for streaming or image capture.
  final int pixelFormatBitmask;

  /// The active frame resolution used by the controller.
  ///
  /// This defines the output width and height (in pixels)
  /// for captured frames. Changing this value may require
  /// restarting the stream to apply new settings.
  final Size _resolution;

  /// The interval between consecutive frames, expressed
  /// in microseconds.
  ///
  /// This determines the effective frame rate (FPS).
  /// For example, a value of 33ms corresponds to roughly
  /// 30 frames per second. The controller adjusts streaming
  /// timing and buffer scheduling based on this interval.
  final int frameInterval;

  /// The effective frame size (width and height) of the active stream.
  ///
  /// Stores discrete frame dimensions derived from the selected [FrameSize].
  /// This tuple is used for image decoding, buffer allocation, and UI preview sizing.
  late final ({int width, int height}) _size;

  /// Reference to the dynamically loaded native camera library.
  ///
  /// This library provides low-level FFI access to native camera functions
  /// implemented in `libcamera.so`.
  /// The controller loads this library once during initialization and releases it on dispose.
  DynamicLibrary? _library;

  /// Manages low-level camera device operations through native bindings.
  ///
  /// Responsible for opening, closing, and validating access to the hardware
  /// camera device node.
  /// Created when the controller initializes and destroyed during cleanup.
  CameraDeviceController? _deviceController;

  /// Handles control and communication with the camera stream layer.
  ///
  /// This controller manages native stream operations such as initialization,
  /// starting, stopping, and frame capture.
  /// It acts as the bridge between Dart and the C++ stream logic.
  CameraStreamController? _streamController;

  /// File descriptor referencing the opened camera device.
  ///
  /// Returned by the native library when the device is successfully opened.
  /// A value of `-1` indicates that the device is currently closed or unavailable.
  int _fileDescriptor = -1;

  /// Pointer to the native [XCameraFrame] structure that holds image buffers.
  ///
  /// Each time a frame is captured, this pointer is populated with pixel data
  /// representing the current camera image in native memory.
  late Pointer<XCameraFrame> _xCameraFramePointer;

  /// Pointer to the native [StreamState] structure that manages stream context.
  ///
  /// Contains information such as buffer count, stream status, and current
  /// frame format. Used by the native layer to control active streaming.
  late Pointer<StreamState> _streamStatePointer;

  /// Broadcast controller emitting decoded [Image] frames to listeners.
  ///
  /// Frames captured and decoded from the native stream are added here.
  /// This allows multiple subscribers (e.g., preview widgets or image processors)
  /// to listen to live camera frames concurrently.
  StreamController<Image>? _imageStreamController;

  /// Subscription to the active broadcast stream of decoded images.
  ///
  /// Handles frame delivery and error propagation from [_imageStreamController].
  /// This is used to invoke [OnLatestImageAvailable] callbacks safely.
  StreamSubscription<Image>? _imageStreamSubscription;

  /// Indicates whether the camera’s image streaming feature is active.
  ///
  /// Set to `true` once image streaming begins and the controller starts
  /// invoking frame callbacks.
  /// Used internally to prevent overlapping stream sessions.
  final ValueNotifier<bool> _isImageStreaming = ValueNotifier<bool>(false);

  /// Indicates whether the camera controller has completed initialization.
  ///
  /// This flag is set to `true` after the controller successfully loads the
  /// native library, opens the device, and configures stream memory.
  /// Other operations such as start, capture, or preview require this to be true.
  final ValueNotifier<bool> _isInitialized = ValueNotifier<bool>(false);

  /// Indicates whether the video stream is currently active.
  ///
  /// When `true`, frames are continuously being captured and processed
  /// through the native stream loop.
  /// Used to synchronize state between Dart and the native stream controller.
  final ValueNotifier<bool> _isStreaming = ValueNotifier<bool>(false);

  /// Holds the callback function that synchronizes streaming and paused states.
  ///
  /// This listener updates the [_isStreamingPaused] value whenever the
  /// [_isStreaming] state changes, ensuring both states remain inverted.
  /// Storing the reference enables proper cleanup during disposal to prevent
  /// memory leaks and stale callbacks.
  VoidCallback? _streamingStateListener;

  /// Indicates whether the video stream is currently paused or inactive.
  ///
  /// This notifier tracks the inverse state of [_isStreaming]. When the stream
  /// is actively running, this value is `false`; when the stream is stopped
  /// or paused, this value becomes `true`.
  /// Used to synchronize UI components that need to reflect the paused state
  /// rather than the active streaming state.
  final ValueNotifier<bool> _isStreamingPaused = ValueNotifier<bool>(true);

  /// Indicates whether the controller is currently taking a still image.
  ///
  /// Used to lock camera input during a picture capture request and prevent
  /// simultaneous frame access or stream operations.
  final ValueNotifier<bool> _isTakingPicture = ValueNotifier<bool>(false);

  /// Tracks the number of consecutive frame capture errors encountered.
  ///
  /// This counter helps identify unstable stream behavior.
  /// If too many consecutive failures occur, the controller throws an exception
  /// to stop the stream and allow recovery.
  int _consecutiveCaptureErrors = 0;

  /// The threshold of consecutive frame capture errors allowed before failure.
  ///
  /// Once the number of capture errors exceeds this limit, a
  /// [StreamCaptureException] is raised to indicate persistent streaming issues.
  /// This mechanism prevents indefinite retries on faulty hardware.
  final int _consecutiveErrorThreshold = 5;

  /// Creates a new instance of [CameraController] responsible for
  /// managing camera initialization, streaming, and image capture.
  ///
  /// This constructor configures the camera using the provided parameters,
  /// including the selected device description, pixel format, resolution, and
  /// frame timing. Once created, the controller must be initialized via
  /// [initialize] before use.
  ///
  /// Parameters:
  ///   - [description]: A [CameraDescription] object containing details about the
  ///     camera device, such as its node and capabilities.
  ///   - [pixelFormatBitmask]: Bitmask of the desired pixel format (e.g., YUYV, MJPEG).
  ///   - [resolution]: The desired frame resolution for the camera stream.
  ///   - [frameInterval]: The interval between frames in microseconds; a lower value
  ///     results in a higher frame rate (FPS).
  CameraController._(
    this.description, {
    required this.pixelFormatBitmask,
    required Size resolution,
    required this.frameInterval,
  }) : _resolution = resolution,
       _size = (
         width: resolution.width.toInt(),
         height: resolution.height.toInt(),
       );

  /// Creates and initializes a [CameraController] instance with optional or
  /// auto-detected stream settings.
  ///
  /// This factory method simplifies controller creation by allowing developers to
  /// either specify exact stream parameters or let the system auto-detect the
  /// best available configuration for the given camera.
  ///
  /// If [pixelFormatBitmask], [resolution], and [fps] are all provided, the
  /// controller is created with these exact settings. If any of these parameters
  /// are omitted, the method performs a deep scan of the camera's capabilities.
  /// It defaults to the first available pixel format, the **highest available
  /// resolution**, and the first supported frame rate for that resolution.
  ///
  /// Parameters:
  ///   - [description]: The [CameraDescription] of the camera to be controlled.
  ///   - [pixelFormatBitmask]: The desired pixel format for the video stream (optional).
  ///   - [resolution]: The desired resolution (width x height) for the video frames (optional).
  ///   - [fps]: The desired frames per second (FPS) for the video stream (optional).
  ///
  /// Returns a `Future` that completes with a configured [CameraController].
  ///
  /// Throws:
  ///   - [ArgumentError] if any of the provided optional parameters are invalid.
  ///   - [CameraException] if auto-detection fails to find any supported formats
  ///     or configurations.
  static Future<CameraController> create(
    CameraDescription description, {
    int? pixelFormatBitmask,
    Size? resolution,
    int? fps,
  }) async {
    // Step 1: Validate the provided pixel format bitmask.
    if (pixelFormatBitmask != null && pixelFormatBitmask <= 0) {
      throw ArgumentError('Pixel format bitmask must be greater than 0. Provided pixel format bitmask: $pixelFormatBitmask');
    }

    // Step 2: Validate the provided resolution.
    if (resolution != null && (resolution.width <= 0 || resolution.height <= 0)) {
      throw ArgumentError('Resolution width and height must be greater than 0. Provided resolution: $resolution');
    }

    // Step 3: Validate the provided frame rate.
    if (fps != null && fps <= 0) {
      throw ArgumentError('Frame rate must be greater than 0. Provided frame rate: $fps');
    }

    // Step 4: Check if all parameters are provided for direct controller creation.
    if (pixelFormatBitmask != null && resolution != null && fps != null) {
      // All settings are specified, so create the controller with the exact parameters.
      return CameraController._(
        description,
        pixelFormatBitmask: pixelFormatBitmask,
        resolution: resolution,
        frameInterval: ((1 / fps) * 1000).toInt(),
      );
    } else {
      // Step 5: Auto-detect missing parameters by enumerating camera capabilities.

      // Enumerate available pixel formats for the camera.
      return await enumeratePixelFormats(camera: description).then((pixelFormatsEnumerationResult) async {
        // Enumerate frame sizes for the detected or specified pixel format.
        return await enumerateFrameSizes(
          deviceNode: description.node,
          pixelFormatBitmask: pixelFormatBitmask ?? pixelFormatsEnumerationResult.first.pixelFormatBitmask,
        ).then((frameSizesEnumerationResult) async {
          // Enumerate frame intervals for the detected or specified resolution.
          return await enumerateFrameIntervals(
            deviceNode: description.node,
            pixelFormatBitmask: pixelFormatBitmask ?? frameSizesEnumerationResult.first.pixelFormatBitmask,
            frameSize: resolution ?? frameSizesEnumerationResult.map((frameSize) => frameSize.discrete!).reduce((a, b) => a.width > b.width ? a : b),
          ).then((frameIntervalsEnumerationResult) {
            // Create the controller using a combination of provided and auto-detected settings.
            return CameraController._(
              description,
              pixelFormatBitmask: pixelFormatBitmask ?? frameIntervalsEnumerationResult.first.pixelFormatBitmask,
              resolution: resolution ?? frameIntervalsEnumerationResult.first.frameSize,
              frameInterval: ((1 / (fps ?? frameIntervalsEnumerationResult.first.fps!)) * 1000).toInt(),
            );
          });
        });
      });
    }
  }

  /// Indicates whether the current camera device supports image streaming.
  ///
  /// Returns `true` if the device capability bitmask includes streaming support,
  /// otherwise `false`. Used to guard streaming operations.
  bool get _supportsImageStreaming {
    return (description.deviceCapabilityBitmask & DeviceCapability.streaming.value) != 0;
  }

  /// Initializes the camera controller and prepares the native camera device for use.
  ///
  /// This method loads the camera library, initializes device bindings, and verifies
  /// the availability of streaming and capture capabilities. It sets up necessary
  /// internal controllers to manage future operations like preview, capture, and
  /// image streaming.
  ///
  /// Should be called once before starting any stream or capture operation.
  ///
  /// Throws:
  /// - [ArgumentError] if the provided [bufferCount] is 0 or less, as it is invalid for
  ///   initialization.
  /// - [CameraException] if initialization fails due to unsupported capabilities or
  ///   library loading errors.
  Future<void> _initialize(int bufferCount) async {
    // Check if bufferCount is less than or equal to 0
    if (bufferCount <= 0) {
      throw ArgumentError(
        'Buffer count must be greater than 0. Provided buffer count: $bufferCount',
      );
    }

    // Check if the camera stream has already been initialized
    if (_isInitialized.value) {
      throw StreamInitializationException(
        message: 'Camera stream already initialized. Try doing dispose first.',
      );
    }

    // Check if image streaming is supported on the current device
    if (!_supportsImageStreaming) {
      throw StreamInitializationException(
        message: 'Image streaming is not supported on this device.',
      );
    }

    // Check if the device supports multi-plane video capture, but we only support single-plane
    if ((description.deviceCapabilityBitmask & DeviceCapability.videoCaptureMPlane.value) != 0) {
      throw StreamInitializationException(
        message: 'This device supports multi-plane video capture, but only single-plane streams are supported at the moment.',
      );
    }

    try {
      // Open the dynamic library for camera interaction
      _library = await openNativeLibrary();

      try {
        // Initialize the camera device and stream controllers from the library
        _deviceController = CameraDeviceController.fromLibrary(_library!);
        _streamController = CameraStreamController.fromLibrary(_library!);

        try {
          // Convert the device node to a UTF-8 pointer
          final Pointer<Utf8> deviceNodePointer = description.node.toNativeUtf8();

          try {
            // Open the camera device using the device controller
            _fileDescriptor = _deviceController?.openDevice(deviceNodePointer) ?? -1;

            // Check if the device was successfully opened
            if (_fileDescriptor < 0) {
              throw DeviceOpenException(
                message: 'Failed to open device at ${description.node}',
              );
            }

            try {
              // Allocate memory for the camera frame pointer
              _xCameraFramePointer = calloc<XCameraFrame>();

              // Check if memory allocation for the camera frame was successful
              if (_xCameraFramePointer == nullptr) {
                throw MemoryAllocationException(
                  message: 'Failed to allocate native memory for camera frame pointer.',
                );
              }

              // Allocate memory for the stream state pointer
              _streamStatePointer = calloc<StreamState>();

              // Check if memory allocation for stream state was successful
              if (_streamStatePointer == nullptr) {
                // Free the camera frame pointer if stream state allocation fails
                calloc.free(_xCameraFramePointer);
                _xCameraFramePointer = nullptr;

                // Throw an exception indicating memory allocation failure
                throw MemoryAllocationException(
                  message: 'Failed to allocate native memory for stream state pointer.',
                );
              }

              try {
                // Set the buffer count for the stream state
                _streamStatePointer.ref.bufferCount = bufferCount;

                // Set streaming state to false (not yet started)
                _streamStatePointer.ref.streaming = false;

                // Set the camera stream format (width, height, and pixel format)
                _streamStatePointer.ref.format.width = _size.width;
                _streamStatePointer.ref.format.height = _size.height;
                _streamStatePointer.ref.format.pixelformat = pixelFormatBitmask;

                // Initialize the camera stream and get the controller status
                final CameraStreamControllerStatus? controllerStatus = CameraStreamControllerStatusExtension.fromValue(
                  _streamController?.initStream(
                    _fileDescriptor,
                    _xCameraFramePointer,
                    _streamStatePointer,
                  ),
                );

                // Check if the stream initialization was successful
                if (controllerStatus == null || controllerStatus != CameraStreamControllerStatus.success) {
                  throw StreamInitializationException(
                    message: '${controllerStatus?.message ?? 'Failed to initialize camera stream'} (${controllerStatus?.name ?? 'unknown'})',
                  );
                }

                // Mark the camera stream as initialized
                _isInitialized.value = true;

                // Initialize a broadcast stream for the camera images
                _imageStreamController = StreamController<Image>.broadcast();
              } catch (exception) {
                // Free allocated memory for camera frame pointer if it is not null
                if (_xCameraFramePointer != nullptr) {
                  calloc.free(_xCameraFramePointer);
                  _xCameraFramePointer = nullptr;
                }

                // Free allocated memory for stream state pointer if it is not null
                if (_streamStatePointer != nullptr) {
                  calloc.free(_streamStatePointer);
                  _streamStatePointer = nullptr;
                }

                // Rethrow any exception that occurs during stream state setup
                rethrow;
              }
            } catch (exception) {
              // Clean up and free resources if opening the device fails
              if (_fileDescriptor >= 0) {
                // Close the device to release any resources associated with the open file descriptor
                _deviceController?.closeDevice(_fileDescriptor);

                // Reset the file descriptor to an invalid state (-1) after closing the device
                _fileDescriptor = -1;
              }

              // Rethrow the exception
              rethrow;
            }
          } catch (exception) {
            // Rethrow any exception that occurs while processing the device node, after cleaning up
            rethrow;
          } finally {
            // Free the device node pointer once it's no longer needed
            calloc.free(deviceNodePointer);
          }
        } catch (exception) {
          // Nullify the device and stream controllers to release any resources
          _deviceController = null;
          _streamController = null;

          // Rethrow the exception
          rethrow;
        }
      } catch (exception) {
        // Close the library and set it to null if any error occurs during library loading
        _library?.close();
        _library = null;

        // Clean up the temporary native library file to free up resources.
        await nativeLibraryCleanup();

        // Rethrow the exception
        rethrow;
      }
    } catch (exception) {
      // Rethrow any exception that occurs during the initialization process
      rethrow;
    }
  }

  /// Starts the camera image stream and begins delivering frames to listeners.
  ///
  /// This method activates continuous frame capture from the camera and
  /// dispatches each frame through the registered callback, allowing real-time
  /// image processing or preview display.
  ///
  /// Must be called after successful initialization via [_initialize].
  /// Calling this while a stream is already active will have no effect.
  ///
  /// Throws a [CameraException] if the stream cannot be started due to
  /// device configuration or permission issues.
  Future<void> _startStream() async {
    // Check if the camera stream has been initialized before attempting to start the stream
    if (!_isInitialized.value) {
      throw StreamInitializationException(
        message: 'Camera stream must be initialized before starting.',
      );
    }

    // Return early if the stream is already in progress
    if (_isStreaming.value) return;

    try {
      // Attempt to start the camera stream using the stream controller
      final CameraStreamControllerStatus? controllerStatus = CameraStreamControllerStatusExtension.fromValue(
        _streamController?.startStream(
          _fileDescriptor,
          _streamStatePointer,
        ),
      );

      // Check if starting the stream was successful
      if (controllerStatus == null || controllerStatus != CameraStreamControllerStatus.success) {
        throw StreamControlException(
          message: '${controllerStatus?.message ?? 'Failed to start camera stream'} (${controllerStatus?.name ?? 'unknown'})',
        );
      }

      // Mark the stream as active
      _isStreaming.value = true;

      // Initialize paused state based on initial streaming state
      _isStreamingPaused.value = !_isStreaming.value;

      // Store the listener reference so we can remove it later
      _streamingStateListener = () {
        _isStreamingPaused.value = !_isStreaming.value;
      };

      // Add the listener to track streaming state changes
      if (_streamingStateListener != null) {
        _isStreaming.addListener(_streamingStateListener!);
      }

      // Reset consecutive capture errors, indicating the stream has started successfully
      _consecutiveCaptureErrors = 0;
    } catch (exception) {
      // Rethrow any exception that occurs during the stream start process
      rethrow;
    }
  }

  /// Starts the image stream and forwards the latest captured frames to the
  /// provided callback [OnLatestImageAvailable].
  ///
  /// This method continuously delivers frames from the camera to the supplied
  /// callback, enabling real-time image analysis or preview rendering. The stream
  /// runs asynchronously and automatically handles frame updates.
  ///
  /// Must be called after the camera is initialized and before any capture
  /// operations begin.
  ///
  /// Throws a [StreamInitializationException] if the camera is not initialized
  /// or if image streaming cannot be started due to other issues.
  ///
  /// [onAvailable] The callback function to be invoked with the latest image.
  Future<void> _startImageStream(OnLatestImageAvailable onAvailable) async {
    // Check if the camera has been initialized before starting the image stream
    if (!_isInitialized.value) {
      throw StreamInitializationException(
        message: 'Camera must be initialized before starting image stream.',
      );
    }

    // If an image stream is already active, stop it before starting a new one
    // to avoid conflicts.
    if (_isImageStreaming.value) {
      await _stopImageStream();
    }

    try {
      // If the camera stream is not already active, start it
      if (!_isStreaming.value) {
        // Start the main camera stream
        await _startStream();

        // Start the loop for continuous image capture
        _startStreamLoop();
      }

      // Mark the image stream as active
      _isImageStreaming.value = true;

      // Subscribe to the image stream and provide the callback for when an image is available
      _imageStreamSubscription = _imageStreamController?.stream.listen(
        (Image image) async {
          if (_isImageStreaming.value) {
            try {
              // Call the provided callback with the latest image
              onAvailable(image);
            } catch (error) {
              if (kDebugMode) {
                // Log any errors that occur in the image stream callback
                print('Error in image stream callback: $error');
              }
            }
          }
        },

        // Handle when the stream is done
        onDone: () {
          if (_isImageStreaming.value) {
            // Mark the image stream as inactive when done
            _isImageStreaming.value = false;

            // Clean up the image stream subscription
            _imageStreamSubscription = null;
          }
        },

        // Handle errors in the image stream
        onError: (dynamic error) {
          if (kDebugMode) {
            // Log any errors that occur in the image stream
            print('Image stream error: $error');
          }
        },
      );
    } catch (exception) {
      // Rethrow any exception that occurs during the image stream setup
      rethrow;
    }
  }

  /// Captures a single frame from the active camera stream.
  ///
  /// This method retrieves the most recent frame from the ongoing camera stream
  /// and returns it as an [Image] object. It is typically used for snapshot-style
  /// captures without interrupting the continuous stream.
  ///
  /// The capture is performed asynchronously and may throw a [CameraException]
  /// if the operation fails or the camera is not currently streaming.
  Future<bool> _captureFrame() async {
    // Check if the video stream is active before attempting to capture a frame
    if (!_isStreaming.value) {
      throw StreamCaptureException(
        message: 'You must start the video stream before capturing any frames.',
      );
    }

    try {
      // Attempt to capture a frame from the camera stream
      final CameraStreamControllerStatus? controllerStatus = CameraStreamControllerStatusExtension.fromValue(
        _streamController?.captureFrame(
          _fileDescriptor,
          _xCameraFramePointer,
          _streamStatePointer,
          frameInterval,
        ),
      );

      // Check if capturing the frame was unsuccessful or no frame is available
      if (controllerStatus != CameraStreamControllerStatus.success && controllerStatus != CameraStreamControllerStatus.noFrameAvailable) {
        // Increment the consecutive capture error counter
        _consecutiveCaptureErrors++;

        // If the consecutive errors exceed the threshold, throw an exception
        if (_consecutiveCaptureErrors >= _consecutiveErrorThreshold) {
          throw StreamCaptureException(
            message: '${controllerStatus?.message ?? 'Failed to capture frame from camera stream'} (${controllerStatus?.name ?? 'unknown'})',
          );
        } else {
          // Wait for the specified timeout before attempting to capture again
          await Future.delayed(Duration(milliseconds: frameInterval));

          // Return false if the capture failed but the error threshold hasn't been reached
          return false;
        }
      } else {
        // Reset consecutive capture errors if the frame was successfully captured
        _consecutiveCaptureErrors = 0;

        // Return true if the frame capture was successful
        return controllerStatus == CameraStreamControllerStatus.success;
      }
    } catch (exception) {
      // Rethrow any exception that occurs during the frame capture process
      rethrow;
    }
  }

  /// Captures a still image from the camera and saves it to a file.
  ///
  /// This method triggers a single-frame capture using the current
  /// camera configuration and writes the resulting image to the provided
  /// file path. It ensures the capture completes before returning.
  ///
  /// The operation is asynchronous and may throw a [CameraException]
  /// if the camera is not initialized or the capture process fails.
  Future<XFile> _takePicture() async {
    // Mark the picture-taking process as active
    _isTakingPicture.value = true;

    // Check if the camera stream is initialized before taking a picture
    if (!_isInitialized.value) {
      throw StreamInitializationException(
        message: 'Camera stream must be initialized before starting.',
      );
    }

    // Ensure the video stream is active before attempting to take a picture
    if (!_isStreaming.value) {
      throw StreamCaptureException(
        message: 'You must start the video stream before taking picture.',
      );
    }

    try {
      // Capture the first available image from the image stream
      return await _imageStreamController!.stream.first.then((Image image) {
        // Convert the captured image to PNG byte data
        return image.toByteData(format: ImageByteFormat.png).then((ByteData? byteData) {
          // Return the byte data as an XFile
          return XFile.fromData(byteData!.buffer.asUint8List());
        });
      });
    } catch (exception) {
      // Rethrow any exception that occurs during the picture-taking process
      rethrow;
    } finally {
      // Mark the picture-taking process as complete
      _isTakingPicture.value = false;
    }
  }

  /// Captures a single frame from the active camera stream and decodes it into
  /// an [Image] object.
  ///
  /// This method performs a raw frame capture, processes the image data
  /// according to the current pixel format, and returns a fully decoded [Image]
  /// suitable for display or further processing.
  ///
  /// Returns a decoded [Image] instance on success, or throws a [CameraException]
  /// if the capture or decoding operation fails.
  Future<void> _captureAndDecodeImage() async {
    try {
      // Ensure the camera is initialized and the frame pointer is valid before attempting to capture and decode
      if (!_isInitialized.value || _xCameraFramePointer == nullptr) return;

      // Capture a frame from the video stream and check if the capture was successful
      final bool captured = await _captureFrame();

      // If capturing the frame failed, exit early
      if (!captured) return;

      // Get the raw camera frame data (ARGB format)
      final Pointer<Uint8> rawXCameraFrame = _xCameraFramePointer.ref.argb.data;

      // Get the size of the raw camera frame data
      final int rawXCameraFrameSize = _xCameraFramePointer.ref.argb.size;

      // If the raw frame data is invalid or empty, exit early
      if (rawXCameraFrame == nullptr || rawXCameraFrameSize <= 0) return;

      // Decode the raw camera frame data into an Image object
      decodeImageFromPixels(
        rawXCameraFrame.asTypedList(rawXCameraFrameSize),
        _size.width,
        _size.height,
        PixelFormat.bgra8888,
        (Image image) {
          // If the stream is still active, add the decoded image to the stream
          if (_isStreaming.value && !(_imageStreamController?.isClosed ?? true)) {
            _imageStreamController?.add(image);
          }
        },
      );
    } catch (exception) {
      // Rethrow any exception that occurs during the capture and decoding process
      rethrow;
    }
  }

  /// Continuously captures frames from the camera in a background loop.
  ///
  /// This method runs an asynchronous loop that retrieves and delivers
  /// the latest available frames from the active camera stream to the
  /// registered image callback.
  ///
  /// The loop continues until the streaming session is stopped or the
  /// camera is disposed. It ensures consistent frame delivery and
  /// maintains synchronization between capture and callback execution.
  Future<void> _startStreamLoop() async {
    try {
      // If the stream is not active, exit early
      if (!_isStreaming.value) return;

      // Start a loop to repeatedly capture and decode frames as long as the stream is active
      await Future.doWhile(() async {
        // Capture a frame from the stream and decode it
        await _captureAndDecodeImage();

        // Introduce a delay between frames based on the specified timeout
        await Future.delayed(Duration(milliseconds: frameInterval));

        // Continue looping as long as the stream is still active
        return _isStreaming.value;
      });
    } catch (exception) {
      // Rethrow any exception that occurs during the stream loop
      rethrow;
    }
  }

  /// Resumes the camera streaming session after it has been paused or interrupted.
  ///
  /// This method reinitializes the camera stream controller if necessary
  /// and continues frame capture from the last known configuration.
  ///
  /// It is typically invoked when the stream is temporarily suspended,
  /// such as during app lifecycle changes or background interruptions,
  /// ensuring a seamless continuation of the video feed.
  Future<void> _resumeStreaming() async {
    // If the camera is not initialized or streaming is already active, exit early
    if (!_isInitialized.value || _isStreaming.value) return;

    try {
      // Clean up any previous resources or state before resuming streaming
      await _dispose();

      // Reinitialize the camera or related components
      await initialize();

      // Start the video stream
      await _startStream();

      // Start the loop to continuously capture and decode frames
      _startStreamLoop();
    } catch (exception) {
      // If an error occurs, mark the stream as inactive
      _isStreaming.value = false;

      // Rethrow the exception for further handling
      rethrow;
    }
  }

  Future<void> _stopImageStream() async {
    // If no image stream is active or there is no subscription, exit early
    if (!_isImageStreaming.value && _imageStreamSubscription == null) return;

    try {
      // Cancel the current image stream subscription to stop receiving images
      await _imageStreamSubscription?.cancel();

      // Set the subscription to null after cancellation
      _imageStreamSubscription = null;
    } catch (exception) {
      // If an error occurs during the cancellation process, rethrow the exception
      rethrow;
    } finally {
      // Mark the image stream as inactive, regardless of whether cancellation was successful or not
      _isImageStreaming.value = false;
    }
  }

  /// Stops the active image stream and cleans up associated resources.
  ///
  /// This method cancels the image stream subscription, closes the
  /// stream controller, and updates the streaming state to indicate
  /// that image streaming is no longer active.
  ///
  /// It should be called when image streaming is no longer needed
  /// to free system resources and prevent unnecessary camera activity.
  Future<void> _stopStream() async {
    // If the stream is not active, exit early
    if (!_isStreaming.value) return;

    try {
      // Attempt to stop the camera stream using the stream controller
      final controllerStatus = CameraStreamControllerStatusExtension.fromValue(
        _streamController?.stopStream(
          _fileDescriptor,
          _streamStatePointer,
        ),
      );

      // If stopping the stream fails, throw an exception with an appropriate error message
      if (controllerStatus == null || controllerStatus != CameraStreamControllerStatus.success) {
        throw StreamControlException(
          message: '${controllerStatus?.message ?? 'Failed to stop camera stream'} (${controllerStatus?.name ?? 'unknown'})',
        );
      }
    } catch (exception) {
      // Rethrow any exception that occurs during the stream stop process
      rethrow;
    } finally {
      // Mark the stream as inactive after attempting to stop it
      _isStreaming.value = false;
    }
  }

  /// Disposes the camera controller and releases all associated resources.
  ///
  /// This method stops any active image streams and video streams, closes
  /// the camera device, frees allocated native memory for frame and stream
  /// state pointers, disposes stream controllers, and unloads the dynamic
  /// camera library.
  ///
  /// After calling this method, the controller is no longer usable and must
  /// be reinitialized to resume camera operations.
  Future<void> _dispose() async {
    try {
      // Stop the image stream if it's active
      await _stopImageStream();

      // If streaming is active, stop the stream before cleaning up resources
      if (_isStreaming.value) await _stopStream();

      // If the camera is initialized, clean up and dispose resources
      if (_isInitialized.value) {
        try {
          // Dispose the stream controller and clean up camera frame and stream state pointers
          _streamController?.dispose(_xCameraFramePointer, _streamStatePointer);

          // Free the allocated memory for the camera frame pointer if it's not null
          if (_xCameraFramePointer != nullptr) {
            calloc.free(_xCameraFramePointer);
            _xCameraFramePointer = nullptr;
          }

          // Free the allocated memory for the stream state pointer if it's not null
          if (_streamStatePointer != nullptr) {
            calloc.free(_streamStatePointer);
            _streamStatePointer = nullptr;
          }
        } catch (exception) {
          // If an error occurs during cleanup, rethrow the exception
          rethrow;
        }

        // Mark the camera as uninitialized
        _isInitialized.value = false;
      }

      // If a valid file descriptor exists
      if (_fileDescriptor >= 0) {
        // Close the device associated with the file descriptor using the device
        // controller
        _deviceController?.closeDevice(_fileDescriptor);

        // Reset the file descriptor to -1 to indicate that no device is
        // currently open
        _fileDescriptor = -1;
      }

      // If the image stream controller is open and not already closed, close it
      // and nullify it
      if (!(_imageStreamController?.isClosed ?? true)) {
        // Close the image stream controller to stop further image stream events
        await _imageStreamController?.close();

        // Set the image stream controller to null to release the reference
        _imageStreamController = null;
      }

      // Set the flags to false to indicate that no image stream, video stream,
      // or picture capture is currently active.
      _isImageStreaming.value = false;
      _isStreaming.value = false;
      _isTakingPicture.value = false;

      // Remove the streaming state listener to prevent memory leaks
      if (_streamingStateListener != null) {
        _isStreaming.removeListener(_streamingStateListener!);
        _streamingStateListener = null;
      }

      // Nullify device and stream controllers after disposing
      _deviceController = null;
      _streamController = null;

      // Close the dynamic library and nullify it
      _library?.close();
      _library = null;

      // Clean up the temporary native library file to free up resources.
      await nativeLibraryCleanup();
    } catch (exception) {
      // If an error occurs during disposal, rethrow the exception
      rethrow;
    }
  }

  /// A [ValueNotifier] that indicates whether the image stream is currently
  /// active.
  ///
  /// Listeners can subscribe to this notifier to react when the streaming state
  /// changes. This is useful for updating the UI or triggering logic based on
  /// stream activity.
  ValueNotifier<bool> get isImageStreaming => _isImageStreaming;

  /// A [ValueNotifier] that indicates whether the camera controller has been
  /// fully initialized.
  ///
  /// This becomes `true` after the native library is loaded, the device is opened,
  /// and the stream is successfully configured. It is useful for enabling UI
  /// controls that depend on the initialization state.
  ValueNotifier<bool> get isInitialized => _isInitialized;

  /// A [ValueNotifier] that indicates whether the video stream is currently paused.
  ///
  /// This notifier provides the inverse state of the active streaming status.
  /// When `true`, the video stream is paused or inactive; when `false`, the stream
  /// is actively running and delivering frames. This allows UI components to react
  /// to pause state changes without manually inverting the streaming logic.
  ///
  /// Listeners can subscribe to this notifier to update interface elements that
  /// reflect the paused state, such as play/pause buttons or streaming indicators.
  ValueNotifier<bool> get isStreamingPaused => _isStreamingPaused;

  /// A [ValueNotifier] that indicates whether the controller is currently in
  /// the process of taking a picture.
  ///
  /// Becomes `true` during the capture process to prevent overlapping
  /// operations or conflicting actions.
  ValueNotifier<bool> get isTakingPicture => _isTakingPicture;

  /// The dimensions (width and height) of the current image frames.
  ///
  /// The values are derived from the selected discrete frame size.
  Size get imageResolution => _resolution;

  /// A boolean indicating whether the camera supports image streaming.
  ///
  /// Can be used to verify whether the device is capable of streaming images
  /// before attempting to start or resume a stream.
  bool get supportsImageStreaming => _supportsImageStreaming;

  /// Initializes the camera controller and prepares it for streaming.
  ///
  /// This method loads the necessary native camera library, opens the selected
  /// camera device, allocates memory for frame buffers, and configures the
  /// streaming setup. It must be called before initiating any streaming or
  /// capturing operations.
  ///
  /// Parameters:
  ///   - [bufferCount]: Specifies the number of frame buffers to allocate.
  ///     The default value is 4. Increasing this number may improve performance
  ///     but also increases memory usage. The buffer count must be greater than 0;
  ///     a value of 0 or less will throw an [ArgumentError].
  ///
  /// Throws:
  ///   - [ArgumentError]: If the provided [bufferCount] is 0 or less, as it is
  ///     invalid for initialization.
  ///   - [StreamInitializationException]: If the initialization fails, such as
  ///     if the device cannot be opened or if the required resources cannot be
  ///     allocated.
  Future<void> initialize({int bufferCount = 4}) async {
    await _initialize(bufferCount);
  }

  /// Pauses the active video stream without releasing all associated resources.
  ///
  /// This method temporarily halts the streaming process, allowing it to be
  /// resumed later using [resumeStreaming]. The underlying resources are
  /// preserved, so the stream can be quickly resumed without re-initialization.
  ///
  /// Throws:
  ///   - [StreamControlException]: If the stream cannot be paused, such as if it
  ///                               is not currently active or an error occurs
  ///                               during the pause process.
  Future<void> pauseStreaming() async => await _stopStream();

  /// Resumes a previously paused video stream.
  ///
  /// This method reinitializes any necessary components and restarts the
  /// streaming loop. It allows the video stream to continue from where it
  /// was paused.
  ///
  /// Throws:
  ///   - [StreamInitializationException] : If the controller has not been
  ///                                       initialized and cannot resume the
  ///                                       stream.
  ///   - [StreamControlException]        : If the stream fails to resume, such
  ///                                       as if there is an error during the
  ///                                       resume process.
  Future<void> resumeStreaming() async => await _resumeStreaming();

  /// Captures a still image from the video stream.
  ///
  /// This method captures the current frame from the active video stream and
  /// returns it as an [XFile] in PNG format. The captured image can be saved
  /// or processed further as needed.
  ///
  /// Returns:
  ///   - An [XFile] containing the captured image in PNG format.
  ///
  /// Throws:
  ///   - [StreamCaptureException]: If the stream is not active or if an error
  ///                               occurs during the capture process.
  Future<XFile> takePicture() async => await _takePicture();

  /// Starts the image stream and invokes [onAvailable] for each decoded frame.
  ///
  /// The [onAvailable] callback is triggered whenever a new frame is captured
  /// and decoded. This allows the application to process the frames in real-time
  /// as they become available. The image stream continues until it is stopped.
  ///
  /// Throws:
  ///   - [StreamInitializationException] : If the controller has not been
  ///                                       initialized and the stream cannot be
  ///                                       started.
  ///   - [StreamControlException]        : If an image stream is already running
  ///                                       or if there is an error while
  ///                                       starting the stream.
  Future<void> startImageStream(OnLatestImageAvailable onAvailable) async {
    await _startImageStream(onAvailable);
  }

  /// Stops the currently active image stream.
  ///
  /// This method cancels the stream subscription and marks the stream as
  /// inactive, ensuring that no more frames are received. It effectively stops
  /// the image stream and cleans up related resources.
  ///
  /// Throws:
  ///   - [StreamControlException]: If stopping the stream fails, such as if the
  ///                               stream is already inactive or an error occurs
  ///                               during the process.
  Future<void> stopImageStream() async => await _stopImageStream();

  /// Disposes of the camera controller and releases all resources.
  ///
  /// This includes stopping any active streams, freeing memory, closing the
  /// device, and resetting the internal state. This method should be called
  /// when the controller is no longer needed to prevent memory leaks and
  /// release resources.
  Future<void> dispose() async => await _dispose();
}
