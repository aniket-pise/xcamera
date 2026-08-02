// linux/test/application/mock_repositories.h

#ifndef XCAMERA_TEST_APPLICATION_MOCK_REPOSITORIES_H_
#define XCAMERA_TEST_APPLICATION_MOCK_REPOSITORIES_H_

#include <functional>
#include <gmock/gmock.h>
#include <linux/videodev2.h>
#include <string>
#include <vector>

#include "../../src/domain/entities/camera_description.h"
#include "../../src/domain/repositories/camera_repository.h"
#include "../../src/domain/repositories/stream_repository.h"

namespace xcamera {
namespace test {

using namespace XCamera::Domain::Entities;
using namespace XCamera::Domain::Repositories;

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
  MOCK_METHOD(bool, GetControl,
              (const std::string &deviceNode, uint32_t controlId, int32_t &value),
              (override));
  MOCK_METHOD(bool, SetControl,
              (const std::string &deviceNode, uint32_t controlId, int32_t value),
              (override));
  MOCK_METHOD(std::vector<V4L2Control>, QueryControls,
              (const std::string &deviceNode),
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
  MOCK_METHOD(void, SetRotationAndMirror, (int64_t textureId, int rotation, bool mirror), (override));
  MOCK_METHOD(bool, GetPerformanceMetrics, (int64_t textureId, double* outFps, double* outLatencyMs, uint32_t* outDropped), (override));
  MOCK_METHOD(std::string, SavePreRollVideo, (int64_t textureId, const std::string& outputPath, uint32_t durationSeconds), (override));
  MOCK_METHOD(void, StartMotionDetection, (int64_t textureId, uint8_t threshold, std::function<void(double motionScore)> callback), (override));
  MOCK_METHOD(void, StopMotionDetection, (int64_t textureId), (override));
  MOCK_METHOD(bool, StartVirtualCamera, (int64_t textureId, const std::string& deviceNode), (override));
  MOCK_METHOD(void, StopVirtualCamera, (int64_t textureId), (override));
  MOCK_METHOD(void, SetWatermarkConfig, (int64_t textureId, const std::string& text, bool enableTimestamp), (override));
  MOCK_METHOD(void, SetDigitalZoom, (int64_t textureId, double zoom, double panX, double panY), (override));
  MOCK_METHOD(void, SetCameraAssistOverlays, (int64_t textureId, bool focusPeaking, bool zebraStripes), (override));
  MOCK_METHOD(void, SetNightVision, (int64_t textureId, bool enable), (override));
  MOCK_METHOD(void, SetChromaKey, (int64_t textureId, bool enable), (override));
  MOCK_METHOD(void, SetFisheyeCorrection, (int64_t textureId, bool enable), (override));
  MOCK_METHOD(void, SetCompositorLayout, (int64_t textureId, int layoutMode), (override));
  MOCK_METHOD(bool, StartRtspServer, (int64_t textureId, int port, const std::string& path), (override));
  MOCK_METHOD(void, StopRtspServer, (int64_t textureId), (override));
  MOCK_METHOD(bool, StartHttpMjpegServer, (int64_t textureId, int port, const std::string& path), (override));
  MOCK_METHOD(void, StopHttpMjpegServer, (int64_t textureId), (override));
  MOCK_METHOD(int, ExportDmaBuf, (int64_t textureId, uint32_t bufferIndex), (override));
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
               std::function<void(const uint8_t* bytes, uint32_t width, uint32_t height, int64_t timestampUs, uintptr_t nativeBufferAddress)> callback),
              (override));
  MOCK_METHOD(void, StopImageStream, (int64_t textureId), (override));
};

} // namespace test
} // namespace xcamera

#endif // XCAMERA_TEST_APPLICATION_MOCK_REPOSITORIES_H_
