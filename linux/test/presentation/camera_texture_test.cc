// linux/test/presentation/camera_texture_test.cc

#include <cstdint>
#include <cstdlib>
#include <gtest/gtest.h>

#include "../../src/presentation/texture/camera_texture.h"

namespace xcamera {
namespace test {

TEST(CameraTextureTest, LifeCycleAndBufferOperations) {
  // 1. Create texture
  XCameraTexture *texture = x_camera_texture_new();
  ASSERT_NE(texture, nullptr);

  // 2. Newly created texture has no frame data
  uint8_t *out_buf = nullptr;
  uint32_t out_w = 0;
  uint32_t out_h = 0;
  gboolean copied =
      x_camera_texture_copy_buffer(texture, &out_buf, &out_w, &out_h);
  EXPECT_FALSE(copied);
  EXPECT_EQ(out_buf, nullptr);

  // 3. Update buffer and verify retrieval
  const uint32_t width = 2;
  const uint32_t height = 2;
  const uint8_t rgba_data[16] = {255, 0, 0,   255, 0,   255, 0,   255,
                                 0,   0, 255, 255, 255, 255, 255, 255};

  x_camera_texture_update_buffer(texture, rgba_data, width, height);

  copied = x_camera_texture_copy_buffer(texture, &out_buf, &out_w, &out_h);
  ASSERT_TRUE(copied);
  ASSERT_NE(out_buf, nullptr);
  EXPECT_EQ(out_w, width);
  EXPECT_EQ(out_h, height);

  for (size_t i = 0; i < 16; ++i) {
    EXPECT_EQ(out_buf[i], rgba_data[i]);
  }

  free(out_buf);
  g_object_unref(texture);
}

} // namespace test
} // namespace xcamera
