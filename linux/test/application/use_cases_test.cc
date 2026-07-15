// linux/test/application/use_cases_test.cc

#include <gmock/gmock.h>
#include <gtest/gtest.h>
#include <linux/videodev2.h>
#include <memory>
#include <string>
#include <vector>

#include "../../include/xcamera/xcamera_plugin.h"
#include "../../src/presentation/plugin/xcamera_plugin_private.h"

#include "../../src/application/use_cases/enumerate_frame_intervals_use_case.h"
#include "../../src/application/use_cases/enumerate_frame_sizes_use_case.h"
#include "../../src/application/use_cases/get_available_cameras_use_case.h"
#include "../../src/application/use_cases/get_supported_formats_use_case.h"
#include "../../src/application/use_cases/pause_preview_use_case.h"
#include "../../src/application/use_cases/pause_recording_use_case.h"
#include "../../src/application/use_cases/resume_preview_use_case.h"
#include "../../src/application/use_cases/resume_recording_use_case.h"
#include "../../src/application/use_cases/start_recording_use_case.h"
#include "../../src/application/use_cases/start_streaming_use_case.h"
#include "../../src/application/use_cases/stop_recording_use_case.h"
#include "../../src/application/use_cases/stop_streaming_use_case.h"
#include "../../src/application/use_cases/take_picture_use_case.h"
#include "../../src/domain/repositories/camera_repository.h"
#include "../../src/domain/repositories/stream_repository.h"

namespace xcamera {
namespace test {

using namespace XCamera::Domain::Entities;
using namespace XCamera::Domain::Repositories;
using namespace XCamera::Application::UseCases;
using ::testing::_;
using ::testing::Return;

class MockCameraRepository : public CameraRepository {
public:
  MOCK_METHOD(std::vector<CameraDescription>, GetAvailableCameras, (),
              (override));
  MOCK_METHOD(std::vector<VideoFormat>, GetSupportedFormats,
              (const std::string &deviceNode), (override));
  MOCK_METHOD(std::vector<v4l2_frmsizeenum>, EnumerateFrameSizes,
              (const std::string &deviceNode, uint32_t pixelFormat),
              (override));
  MOCK_METHOD(std::vector<v4l2_frmivalenum>, EnumerateFrameIntervals,
              (const std::string &deviceNode, uint32_t pixelFormat,
               uint32_t width, uint32_t height),
              (override));
};

class MockStreamRepository : public StreamRepository {
public:
  MOCK_METHOD(bool, StartStreaming,
              (const std::string &deviceNode, uint32_t width, uint32_t height,
               uint32_t pixelFormat, XCameraTexture *texture,
               FlTextureRegistrar *textureRegistrar),
              (override));
  MOCK_METHOD(void, StopStreaming, (int64_t textureId), (override));
  MOCK_METHOD(bool, TakePicture,
              (int64_t textureId, uint8_t **outBuffer, uint32_t *outWidth,
               uint32_t *outHeight),
              (override));
  MOCK_METHOD(bool, StartRecording,
              (int64_t textureId, bool enableAudio), (override));
  MOCK_METHOD(std::string, StopRecording, (int64_t textureId), (override));
  MOCK_METHOD(void, PauseRecording, (int64_t textureId), (override));
  MOCK_METHOD(void, ResumeRecording, (int64_t textureId), (override));
  MOCK_METHOD(void, PausePreview, (int64_t textureId), (override));
  MOCK_METHOD(void, ResumePreview, (int64_t textureId), (override));
  MOCK_METHOD(void, StartImageStream,
              (int64_t textureId,
               std::function<void(const uint8_t* bytes, uint32_t width, uint32_t height)> callback),
              (override));
  MOCK_METHOD(void, StopImageStream, (int64_t textureId), (override));
};

TEST(GetAvailableCamerasUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockCameraRepository>();
  std::vector<CameraDescription> mock_cameras = {
      {0, "/dev/video0", "Integrated Camera", "uvcvideo", "6.1.0", 0x84200001,
       0x04200001, "usb-0000:00:14.0-6"}};

  EXPECT_CALL(*mock_repo, GetAvailableCameras()).WillOnce(Return(mock_cameras));

  GetAvailableCamerasUseCase use_case(mock_repo);
  auto result = use_case.Execute();

  ASSERT_EQ(result.size(), 1);
  EXPECT_EQ(result[0].index, 0);
  EXPECT_EQ(result[0].node, "/dev/video0");
  EXPECT_EQ(result[0].name, "Integrated Camera");
  EXPECT_EQ(result[0].driver, "uvcvideo");
  EXPECT_EQ(result[0].driver_version, "6.1.0");
  EXPECT_EQ(result[0].driver_capabilities, 0x84200001);
  EXPECT_EQ(result[0].device_capabilities, 0x04200001);
  EXPECT_EQ(result[0].bus_info, "usb-0000:00:14.0-6");
}

TEST(GetSupportedFormatsUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockCameraRepository>();
  std::vector<VideoFormat> mock_formats = {
      {V4L2_PIX_FMT_YUYV, "YUYV 4:2:2", 640, 480, {30.0, 15.0}}};

  EXPECT_CALL(*mock_repo, GetSupportedFormats("/dev/video0"))
      .WillOnce(Return(mock_formats));

  GetSupportedFormatsUseCase use_case(mock_repo);
  auto result = use_case.Execute("/dev/video0");

  ASSERT_EQ(result.size(), 1);
  EXPECT_EQ(result[0].pixel_format, V4L2_PIX_FMT_YUYV);
  EXPECT_EQ(result[0].pixel_format_name, "YUYV 4:2:2");
  EXPECT_EQ(result[0].width, 640);
  EXPECT_EQ(result[0].height, 480);
  ASSERT_EQ(result[0].fps_list.size(), 2);
  EXPECT_DOUBLE_EQ(result[0].fps_list[0], 30.0);
  EXPECT_DOUBLE_EQ(result[0].fps_list[1], 15.0);
}

TEST(EnumerateFrameSizesUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockCameraRepository>();
  v4l2_frmsizeenum sz1{};
  sz1.index = 0;
  sz1.pixel_format = V4L2_PIX_FMT_YUYV;
  sz1.type = V4L2_FRMSIZE_TYPE_DISCRETE;
  sz1.discrete.width = 640;
  sz1.discrete.height = 480;

  std::vector<v4l2_frmsizeenum> mock_sizes = {sz1};

  EXPECT_CALL(*mock_repo, EnumerateFrameSizes("/dev/video0", V4L2_PIX_FMT_YUYV))
      .WillOnce(Return(mock_sizes));

  EnumerateFrameSizesUseCase use_case(mock_repo);
  auto result = use_case.Execute("/dev/video0", V4L2_PIX_FMT_YUYV);

  ASSERT_EQ(result.size(), 1);
  EXPECT_EQ(result[0].discrete.width, 640);
  EXPECT_EQ(result[0].discrete.height, 480);
}

TEST(EnumerateFrameIntervalsUseCaseTest, ExecutesSuccessfully) {
  auto mock_repo = std::make_shared<MockCameraRepository>();
  v4l2_frmivalenum ival1{};
  ival1.index = 0;
  ival1.pixel_format = V4L2_PIX_FMT_YUYV;
  ival1.width = 640;
  ival1.height = 480;
  ival1.type = V4L2_FRMIVAL_TYPE_DISCRETE;
  ival1.discrete.numerator = 1;
  ival1.discrete.denominator = 30;

  std::vector<v4l2_frmivalenum> mock_intervals = {ival1};

  EXPECT_CALL(*mock_repo, EnumerateFrameIntervals("/dev/video0",
                                                  V4L2_PIX_FMT_YUYV, 640, 480))
      .WillOnce(Return(mock_intervals));

  EnumerateFrameIntervalsUseCase use_case(mock_repo);
  auto result = use_case.Execute("/dev/video0", V4L2_PIX_FMT_YUYV, 640, 480);

  ASSERT_EQ(result.size(), 1);
  EXPECT_EQ(result[0].discrete.numerator, 1);
  EXPECT_EQ(result[0].discrete.denominator, 30);
}

TEST(StreamUseCasesTest, StartAndStopAndTakePicture) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo,
              StartStreaming("/dev/video0", 640, 480, V4L2_PIX_FMT_YUYV, _, _))
      .WillOnce(Return(true));
  EXPECT_CALL(*mock_repo, StopStreaming(12345)).Times(1);
  EXPECT_CALL(*mock_repo, TakePicture(12345, _, _, _)).WillOnce(Return(true));

  StartStreamingUseCase start_use_case(mock_repo);
  EXPECT_TRUE(start_use_case.Execute("/dev/video0", 640, 480, V4L2_PIX_FMT_YUYV,
                                     nullptr, nullptr));

  StopStreamingUseCase stop_use_case(mock_repo);
  stop_use_case.Execute(12345);

  TakePictureUseCase take_pic_use_case(mock_repo);
  uint8_t *buf = nullptr;
  uint32_t w = 0, h = 0;
  EXPECT_TRUE(take_pic_use_case.Execute(12345, &buf, &w, &h));
}

TEST(StreamUseCasesTest, RecordingLifecycle) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, StartRecording(12345, true))
      .WillOnce(Return(true));
  EXPECT_CALL(*mock_repo, PauseRecording(12345)).Times(1);
  EXPECT_CALL(*mock_repo, ResumeRecording(12345)).Times(1);
  EXPECT_CALL(*mock_repo, StopRecording(12345))
      .WillOnce(Return("/tmp/test.mp4"));

  StartRecordingUseCase start_use_case(mock_repo);
  EXPECT_TRUE(start_use_case.Execute(12345, true));

  PauseRecordingUseCase pause_use_case(mock_repo);
  pause_use_case.Execute(12345);

  ResumeRecordingUseCase resume_use_case(mock_repo);
  resume_use_case.Execute(12345);

  StopRecordingUseCase stop_use_case(mock_repo);
  EXPECT_EQ(stop_use_case.Execute(12345), "/tmp/test.mp4");
}

TEST(StreamUseCasesTest, RecordingLifecycleWithAudioDisabled) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, StartRecording(12345, false))
      .WillOnce(Return(true));
  EXPECT_CALL(*mock_repo, StopRecording(12345))
      .WillOnce(Return("/tmp/test_no_audio.mp4"));

  StartRecordingUseCase start_use_case(mock_repo);
  EXPECT_TRUE(start_use_case.Execute(12345, false));

  StopRecordingUseCase stop_use_case(mock_repo);
  EXPECT_EQ(stop_use_case.Execute(12345), "/tmp/test_no_audio.mp4");
}

TEST(StreamUseCasesTest, PreviewLifecycle) {
  auto mock_repo = std::make_shared<MockStreamRepository>();

  EXPECT_CALL(*mock_repo, PausePreview(12345)).Times(1);
  EXPECT_CALL(*mock_repo, ResumePreview(12345)).Times(1);

  PausePreviewUseCase pause_use_case(mock_repo);
  pause_use_case.Execute(12345);

  ResumePreviewUseCase resume_use_case(mock_repo);
  resume_use_case.Execute(12345);
}

} // namespace test
} // namespace xcamera
