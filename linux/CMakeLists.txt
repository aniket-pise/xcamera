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

list(APPEND PLUGIN_SOURCES
  "src/presentation/plugin/xcamera_plugin.cc"
  "src/presentation/texture/camera_texture.cc"
  "src/data/drivers/udev/udev_driver.cc"
  "src/data/drivers/v4l2/v4l2_driver.cc"
  "src/data/repositories/camera_repository_impl.cc"
  "src/data/repositories/stream_repository_impl.cc"
)

# Define the plugin library target. Its name must not be changed (see comment
# on PLUGIN_NAME above).
add_library(${PLUGIN_NAME} SHARED
  ${PLUGIN_SOURCES}
)

# Apply a standard set of build settings that are configured in the
# application-level CMakeLists.txt. This can be removed for plugins that want
# full control over build settings.
apply_standard_settings(${PLUGIN_NAME})

# Symbols are hidden by default to reduce the chance of accidental conflicts
# between plugins. This should not be removed; any symbols that should be
# exported should be explicitly exported with the FLUTTER_PLUGIN_EXPORT macro.
set_target_properties(${PLUGIN_NAME} PROPERTIES
  CXX_VISIBILITY_PRESET hidden)
target_compile_definitions(${PLUGIN_NAME} PRIVATE FLUTTER_PLUGIN_IMPL)
target_compile_options(${PLUGIN_NAME} PRIVATE -Wno-unused-function -Wno-unused-variable)

# Find and link libudev
find_package(PkgConfig REQUIRED)
pkg_check_modules(UDEV REQUIRED libudev)
pkg_check_modules(OPENH264 REQUIRED openh264)

# Find and link libyuv
find_library(YUV_LIBRARY NAMES yuv REQUIRED)
find_path(YUV_INCLUDE_DIR NAMES libyuv.h REQUIRED)

# Source include directories and library dependencies. Add any plugin-specific
# dependencies here.
target_include_directories(${PLUGIN_NAME} INTERFACE
  "${CMAKE_CURRENT_SOURCE_DIR}/include")

# Build vo-aacenc statically from local third_party source
file(GLOB VOAAC_SOURCES
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/aacenc/src/*.c"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/aacenc/basic_op/*.c"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/common/*.c"
)
add_library(vo-aacenc STATIC ${VOAAC_SOURCES})
set_target_properties(vo-aacenc PROPERTIES POSITION_INDEPENDENT_CODE ON)
target_link_libraries(vo-aacenc PRIVATE m)
target_include_directories(vo-aacenc PUBLIC
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/aacenc/inc"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/aacenc/basic_op"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/common/include"
)

target_include_directories(${PLUGIN_NAME} PRIVATE
  "${CMAKE_CURRENT_SOURCE_DIR}"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party"
  ${UDEV_INCLUDE_DIRS}
  ${YUV_INCLUDE_DIR}
  ${OPENH264_INCLUDE_DIRS}
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/aacenc/inc"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/aacenc/basic_op"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/common/include"
)

target_link_libraries(${PLUGIN_NAME} PRIVATE flutter)
target_link_libraries(${PLUGIN_NAME} PRIVATE PkgConfig::GTK)
target_link_libraries(${PLUGIN_NAME} PRIVATE ${UDEV_LIBRARIES})
target_link_libraries(${PLUGIN_NAME} PRIVATE ${YUV_LIBRARY})
target_link_libraries(${PLUGIN_NAME} PRIVATE ${OPENH264_LIBRARIES})
target_link_libraries(${PLUGIN_NAME} PRIVATE vo-aacenc)

# List of absolute paths to libraries that should be bundled with the plugin.
# This list could contain prebuilt libraries, or libraries created by an
# external build triggered from this build file.
set(xcamera_bundled_libraries
  ""
  PARENT_SCOPE
)

# === Tests ===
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
  test/application/use_cases_test.cc
  test/data/drivers/udev_driver_test.cc
  test/data/drivers/v4l2_driver_test.cc
  test/data/repositories/camera_repository_impl_test.cc
  test/data/repositories/stream_repository_impl_test.cc
  ${PLUGIN_SOURCES}
)
apply_standard_settings(${TEST_RUNNER})
target_compile_options(${TEST_RUNNER} PRIVATE -Wno-unused-function -Wno-unused-variable)
target_include_directories(${TEST_RUNNER} PRIVATE 
  "${CMAKE_CURRENT_SOURCE_DIR}"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party"
  ${UDEV_INCLUDE_DIRS}
  ${YUV_INCLUDE_DIR}
  ${OPENH264_INCLUDE_DIRS}
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/aacenc/inc"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/aacenc/basic_op"
  "${CMAKE_CURRENT_SOURCE_DIR}/third_party/vo-aacenc/common/include"
)
target_link_libraries(${TEST_RUNNER} PRIVATE flutter)
target_link_libraries(${TEST_RUNNER} PRIVATE PkgConfig::GTK)
target_link_libraries(${TEST_RUNNER} PRIVATE ${UDEV_LIBRARIES})
target_link_libraries(${TEST_RUNNER} PRIVATE ${YUV_LIBRARY})
target_link_libraries(${TEST_RUNNER} PRIVATE ${OPENH264_LIBRARIES})
target_link_libraries(${TEST_RUNNER} PRIVATE vo-aacenc)
target_link_libraries(${TEST_RUNNER} PRIVATE gtest_main gmock)

# Enable automatic test discovery.
include(GoogleTest)
gtest_discover_tests(${TEST_RUNNER})

endif()  # CMake version check
endif()  # include_${PROJECT_NAME}_tests