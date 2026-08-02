# The Flutter tooling requires that developers have CMake 3.10 or later
# installed. You should not increase this version, as doing so will cause
# the plugin to fail to compile for some customers of the plugin.
cmake_minimum_required(VERSION 3.10)

# Project-level configuration.
set(PROJECT_NAME "xcamera")
project(${PROJECT_NAME} LANGUAGES C CXX)

# This value is used when generating builds using this plugin, so it must
# not be changed.
set(PLUGIN_NAME "xcamera_plugin")

# =============================================================================
# Plugin Sources
# =============================================================================
# List of all source files required to build the plugin.
list(APPEND PLUGIN_SOURCES
  # Presentation Layer
  "src/presentation/plugin/xcamera_plugin.cc"
  "src/presentation/texture/camera_texture.cc"

  # Data Layer - Drivers
  "src/data/drivers/udev/udev_driver.cc"
  "src/data/drivers/udev/udev_listener.cc"
  "src/data/drivers/v4l2/dma_buf_manager.cc"
  "src/data/drivers/v4l2/v4l2_driver.cc"
  "src/data/drivers/v4l2/virtual_camera_sink.cc"
  "src/data/drivers/pipewire/pipewire_driver.cc"

  # Data Layer - Encoders
  "src/data/encoders/hw_video_encoder.cc"
  "src/data/encoders/software_video_encoder.cc"
  "src/data/encoders/v4l2_m2m_video_encoder.cc"
  "src/data/encoders/vaapi_video_encoder.cc"

  # Data Layer - Processors
  "src/data/processors/assist/camera_assist_overlays.cc"
  "src/data/processors/assist/motion_detector.cc"
  "src/data/processors/compositor/multi_cam_compositor.cc"
  "src/data/processors/compositor/osd_compositor.cc"
  "src/data/processors/effects/chroma_key_engine.cc"
  "src/data/processors/effects/clahe_enhancer.cc"
  "src/data/processors/geometry/digital_zoom_engine.cc"
  "src/data/processors/geometry/fisheye_corrector.cc"

  # Data Layer - Models & Repositories
  "src/data/models/circular_mp4_buffer.cc"
  "src/data/repositories/camera_repository_impl.cc"
  "src/data/repositories/stream_repository_impl.cc"
)

# =============================================================================
# Plugin Library Definition
# =============================================================================
# Define the plugin library target. Its name must not be changed (see comment
# on PLUGIN_NAME above).
add_library(${PLUGIN_NAME} SHARED
  ${PLUGIN_SOURCES}
)

# Apply a standard set of build settings that are configured in the
# application-level CMakeLists.txt. This can be removed for plugins that want
# full control over build settings.
apply_standard_settings(${PLUGIN_NAME})

# =============================================================================
# Compiler and Linker Settings
# =============================================================================
# Symbols are hidden by default to reduce the chance of accidental conflicts
# between plugins. This should not be removed; any symbols that should be
# exported should be explicitly exported with the FLUTTER_PLUGIN_EXPORT macro.
set_target_properties(${PLUGIN_NAME} PROPERTIES
  CXX_VISIBILITY_PRESET hidden)

# Define the FLUTTER_PLUGIN_IMPL macro for the plugin implementation.
target_compile_definitions(${PLUGIN_NAME} PRIVATE FLUTTER_PLUGIN_IMPL)

# Disable unused function and variable warnings to keep build output clean.
target_compile_options(${PLUGIN_NAME} PRIVATE -Wno-unused-function -Wno-unused-variable)

# =============================================================================
# Dependencies - System Libraries
# =============================================================================
# Find and link required system libraries using pkg-config.
find_package(PkgConfig REQUIRED)
pkg_check_modules(UDEV REQUIRED libudev)        # Udev device discovery
pkg_check_modules(OPENH264 REQUIRED openh264)   # OpenH264 software encoding
pkg_check_modules(PIPEWIRE REQUIRED libpipewire-0.3)  # Pipewire multimedia framework
pkg_check_modules(EGL REQUIRED egl)             # EGL for GPU texture support
pkg_check_modules(GLES REQUIRED glesv2)         # OpenGL ES for rendering
pkg_check_modules(VA REQUIRED libva libva-drm)  # VA-API hardware encoding

# =============================================================================
# Dependencies - libyuv
# =============================================================================
# Find and link libyuv for color space conversion and image processing.
find_library(YUV_LIBRARY NAMES yuv REQUIRED)
find_path(YUV_INCLUDE_DIR NAMES libyuv.h REQUIRED)

# =============================================================================
# Include Directories
# =============================================================================
# Add plugin-specific include directories.
target_include_directories(${PLUGIN_NAME} INTERFACE
  "${CMAKE_CURRENT_SOURCE_DIR}/include"
)

# =============================================================================
# Third-Party: vo-aacenc
# =============================================================================
# Build vo-aacenc statically from local third_party source for AAC audio encoding.
file(GLOB VOAAC_SOURCES
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/aacenc/src/*.c"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/aacenc/basic_op/*.c"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/common/*.c"
)
add_library(vo-aacenc STATIC ${VOAAC_SOURCES})
set_target_properties(vo-aacenc PROPERTIES POSITION_INDEPENDENT_CODE ON)
target_link_libraries(vo-aacenc PRIVATE m)  # Link math library
target_include_directories(vo-aacenc PUBLIC
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/aacenc/inc"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/aacenc/basic_op"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/common/include"
)

# =============================================================================
# Plugin Include Directories
# =============================================================================
target_include_directories(${PLUGIN_NAME} PRIVATE
  "${CMAKE_CURRENT_SOURCE_DIR}"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party"
  ${UDEV_INCLUDE_DIRS}
  ${YUV_INCLUDE_DIR}
  ${OPENH264_INCLUDE_DIRS}
  ${PIPEWIRE_INCLUDE_DIRS}
  ${EGL_INCLUDE_DIRS}
  ${GLES_INCLUDE_DIRS}
  ${VA_INCLUDE_DIRS}
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/aacenc/inc"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/aacenc/basic_op"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/common/include"
)

# =============================================================================
# Link Libraries
# =============================================================================
target_link_libraries(${PLUGIN_NAME} PRIVATE flutter)
target_link_libraries(${PLUGIN_NAME} PRIVATE PkgConfig::GTK)
target_link_libraries(${PLUGIN_NAME} PRIVATE ${UDEV_LIBRARIES})
target_link_libraries(${PLUGIN_NAME} PRIVATE ${YUV_LIBRARY})
target_link_libraries(${PLUGIN_NAME} PRIVATE ${OPENH264_LIBRARIES})
target_link_libraries(${PLUGIN_NAME} PRIVATE ${PIPEWIRE_LIBRARIES})
target_link_libraries(${PLUGIN_NAME} PRIVATE ${EGL_LIBRARIES})
target_link_libraries(${PLUGIN_NAME} PRIVATE ${GLES_LIBRARIES})
target_link_libraries(${PLUGIN_NAME} PRIVATE ${VA_LIBRARIES})
target_link_libraries(${PLUGIN_NAME} PRIVATE vo-aacenc)

# =============================================================================
# Bundled Libraries
# =============================================================================
# List of absolute paths to libraries that should be bundled with the plugin.
# This list could contain prebuilt libraries, or libraries created by an
# external build triggered from this build file.
set(xcamera_bundled_libraries
  ""
  PARENT_SCOPE
)

# =============================================================================
# Unit Tests
# =============================================================================
# These unit tests can be run from a terminal after building the example.

# Only enable test builds when building the example (which sets this variable)
# so that plugin clients aren't building the tests.
if (${include_${PROJECT_NAME}_tests})
if(${CMAKE_VERSION} VERSION_LESS "3.11.0")
message("Unit tests require CMake 3.11.0 or later")
else()
set(TEST_RUNNER "${PROJECT_NAME}_test")
enable_testing()

# Add the Google Test dependency.
include(FetchContent)
FetchContent_Declare(
  googletest
  URL https://github.com/google/googletest/archive/release-1.11.0.zip
)
# Prevent overriding the parent project's compiler/linker settings
set(gtest_force_shared_crt ON CACHE BOOL "" FORCE)
# Disable install commands for gtest so it doesn't end up in the bundle.
set(INSTALL_GTEST OFF CACHE BOOL "Disable installation of googletest" FORCE)

FetchContent_MakeAvailable(googletest)

# The plugin's exported API is not very useful for unit testing, so build the
# sources directly into the test binary rather than using the shared library.
add_executable(${TEST_RUNNER}
  test/presentation/xcamera_plugin_test.cc
  test/presentation/camera_texture_test.cc
  test/application/get_available_cameras_use_case_test.cc
  test/application/get_supported_formats_use_case_test.cc
  test/application/enumerate_frame_sizes_use_case_test.cc
  test/application/enumerate_frame_intervals_use_case_test.cc
  test/application/start_streaming_use_case_test.cc
  test/application/stop_streaming_use_case_test.cc
  test/application/take_picture_use_case_test.cc
  test/application/start_recording_use_case_test.cc
  test/application/stop_recording_use_case_test.cc
  test/application/pause_recording_use_case_test.cc
  test/application/resume_recording_use_case_test.cc
  test/application/pause_preview_use_case_test.cc
  test/application/resume_preview_use_case_test.cc
  test/application/set_rotation_and_mirror_use_case_test.cc
  test/application/get_performance_metrics_use_case_test.cc
  test/application/save_pre_roll_video_use_case_test.cc
  test/application/start_motion_detection_use_case_test.cc
  test/application/stop_motion_detection_use_case_test.cc
  test/application/start_virtual_camera_use_case_test.cc
  test/application/stop_virtual_camera_use_case_test.cc
  test/application/set_watermark_config_use_case_test.cc
  test/application/set_digital_zoom_use_case_test.cc
  test/application/set_camera_assist_overlays_use_case_test.cc
  test/application/set_night_vision_use_case_test.cc
  test/application/set_chroma_key_use_case_test.cc
  test/application/set_fisheye_correction_use_case_test.cc
  test/application/export_dma_buf_use_case_test.cc
  test/application/start_rtsp_server_use_case_test.cc
  test/application/stop_rtsp_server_use_case_test.cc
  test/application/start_http_mjpeg_server_use_case_test.cc
  test/application/stop_http_mjpeg_server_use_case_test.cc
  test/data/drivers/udev_driver_test.cc
  test/data/drivers/v4l2_driver_test.cc
  test/data/repositories/camera_repository_impl_test.cc
  test/data/repositories/stream_repository_impl_test.cc
  ${PLUGIN_SOURCES}
)
apply_standard_settings(${TEST_RUNNER})
target_compile_options(${TEST_RUNNER} PRIVATE -Wno-unused-function -Wno-unused-variable)

# Test include directories
target_include_directories(${TEST_RUNNER} PRIVATE 
  "${CMAKE_CURRENT_SOURCE_DIR}"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party"
  ${UDEV_INCLUDE_DIRS}
  ${YUV_INCLUDE_DIR}
  ${OPENH264_INCLUDE_DIRS}
  ${PIPEWIRE_INCLUDE_DIRS}
  ${EGL_INCLUDE_DIRS}
  ${GLES_INCLUDE_DIRS}
  ${VA_INCLUDE_DIRS}
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/aacenc/inc"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/aacenc/basic_op"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/common/include"
)

# Test link libraries
target_link_libraries(${TEST_RUNNER} PRIVATE flutter)
target_link_libraries(${TEST_RUNNER} PRIVATE PkgConfig::GTK)
target_link_libraries(${TEST_RUNNER} PRIVATE ${UDEV_LIBRARIES})
target_link_libraries(${TEST_RUNNER} PRIVATE ${YUV_LIBRARY})
target_link_libraries(${TEST_RUNNER} PRIVATE ${OPENH264_LIBRARIES})
target_link_libraries(${TEST_RUNNER} PRIVATE ${PIPEWIRE_LIBRARIES})
target_link_libraries(${TEST_RUNNER} PRIVATE ${EGL_LIBRARIES})
target_link_libraries(${TEST_RUNNER} PRIVATE ${GLES_LIBRARIES})
target_link_libraries(${TEST_RUNNER} PRIVATE ${VA_LIBRARIES})
target_link_libraries(${TEST_RUNNER} PRIVATE vo-aacenc)
target_link_libraries(${TEST_RUNNER} PRIVATE gtest_main gmock)

# Enable automatic test discovery.
include(GoogleTest)
gtest_discover_tests(${TEST_RUNNER})

endif()  # CMake version check
endif()  # include_${PROJECT_NAME}_tests
