// linux/src/presentation/texture/camera_texture.h

#ifndef XCAMERA_PRESENTATION_TEXTURE_CAMERA_TEXTURE_H_
#define XCAMERA_PRESENTATION_TEXTURE_CAMERA_TEXTURE_H_

#include <cstdint>
#include <flutter_linux/flutter_linux.h>
#include <glib-object.h>

G_BEGIN_DECLS

#define X_CAMERA_TEXTURE_TYPE (x_camera_texture_get_type())
G_DECLARE_FINAL_TYPE(
  XCameraTexture,
  x_camera_texture,
  X_CAMERA, TEXTURE,
  FlTextureGL
)

/**
 * x_camera_texture_new:
 *
 * Creates a new instance of XCameraTexture.
 *
 * An XCameraTexture is a Flutter OpenGL texture that renders
 * camera frames as a GPU texture in the Flutter engine. The texture
 * supports both CPU-uploaded RGBA data and zero-copy DMA-BUF
 * import for efficient hardware-accelerated rendering.
 *
 * Returns: A newly created XCameraTexture instance. The caller owns
 *          a reference to the returned object and should unref it
 *          when no longer needed.
 */
XCameraTexture* x_camera_texture_new();

/**
 * x_camera_texture_update_buffer:
 * @self: The XCameraTexture instance to update.
 * @rgba_data: Pointer to RGBA pixel data. Must contain width * height * 4 bytes.
 * @width: Width of the frame in pixels.
 * @height: Height of the frame in pixels.
 *
 * Updates the texture with new RGBA frame data using CPU upload.
 *
 * This method copies the provided RGBA data into the texture's internal
 * buffer, which is then rendered by the Flutter engine as an OpenGL texture.
 *
 * The data is expected to be in RGBA format with 8 bits per channel.
 * The caller retains ownership of the rgba_data buffer and can free
 * it after this function returns.
 */
void x_camera_texture_update_buffer(
  XCameraTexture* self,
  const uint8_t* rgba_data,
  uint32_t width,
  uint32_t height
);

/**
 * x_camera_texture_copy_buffer:
 * @self: The XCameraTexture instance to copy from.
 * @out_buffer: Pointer to a buffer pointer that will be set to the
 *              copied RGBA data. The caller must free this buffer
 *              using free() when done.
 * @out_width: Pointer to a uint32_t that will be set to the width
 *             of the copied frame in pixels.
 * @out_height: Pointer to a uint32_t that will be set to the height
 *              of the copied frame in pixels.
 *
 * Creates a copy of the current frame buffer for external access.
 *
 * This method creates a copy of the current frame buffer, allowing
 * the caller to read the pixel data without racing with concurrent
 * buffer updates. The copy is performed atomically to ensure data
 * consistency.
 *
 * Returns: TRUE if the buffer was successfully copied, FALSE if
 *          no buffer data is available.
 *
 * Note: The caller is responsible for freeing the returned buffer
 *       using the standard free() function when it is no longer needed.
 */
gboolean x_camera_texture_copy_buffer(
  XCameraTexture* self,
  uint8_t** out_buffer,
  uint32_t* out_width,
  uint32_t* out_height
);

/**
 * x_camera_texture_get_back_buffer:
 * @self: The XCameraTexture instance.
 * @width: Width of the frame in pixels.
 * @height: Height of the frame in pixels.
 *
 * Safely obtains a pointer to the texture's back buffer for writing.
 *
 * This method returns a pointer to the back buffer, allowing the caller
 * to write frame data directly without an extra copy. The buffer will
 * be automatically allocated or resized if the dimensions have changed.
 *
 * This is used for zero-copy or single-copy writing to the texture,
 * providing better performance than x_camera_texture_update_buffer when
 * the caller already has pixel data in the correct format.
 *
 * After writing data to the back buffer, the caller should call
 * x_camera_texture_swap_buffers to make the data visible for rendering.
 *
 * Returns: A pointer to the back buffer, or NULL if allocation fails.
 *
 * Note: The caller must not hold the lock between calls to this function
 *       and x_camera_texture_swap_buffers to avoid deadlocks.
 */
uint8_t* x_camera_texture_get_back_buffer(
  XCameraTexture* self,
  uint32_t width,
  uint32_t height
);

/**
 * x_camera_texture_swap_buffers:
 * @self: The XCameraTexture instance.
 *
 * Atomically swaps the back buffer with the front buffer.
 *
 * This method atomically swaps the active and back buffers, making the
 * data written to the back buffer visible for rendering. This should be
 * called after writing frame data to the back buffer obtained via
 * x_camera_texture_get_back_buffer.
 *
 * The swap is performed atomically to ensure consistent frame presentation
 * without tearing or partial frame rendering.
 */
void x_camera_texture_swap_buffers(
  XCameraTexture* self
);

/**
 * x_camera_texture_set_dma_buf:
 * @self: The XCameraTexture instance.
 * @fd: File descriptor of the DMA-BUF to import.
 * @width: Frame width in pixels.
 * @height: Frame height in pixels.
 * @stride: Byte stride of the frame (bytes per row).
 * @pixel_format: V4L2 pixel format code (e.g., V4L2_PIX_FMT_NV12).
 *
 * Sets a DMA-BUF as the texture source for zero-copy rendering.
 *
 * This method imports a DMA-BUF file descriptor as an OpenGL texture
 * for zero-copy rendering. DMA-BUF is a Linux kernel mechanism for
 * sharing buffer memory between devices and processes, enabling efficient
 * hardware-accelerated rendering without CPU copies.
 *
 * This is particularly useful for:
 * - Rendering camera frames captured via V4L2 with DMA-BUF support
 * - Sharing video frames with GPU for efficient processing
 * - Reducing CPU overhead and memory bandwidth usage
 *
 * The texture assumes ownership of the DMA-BUF resource and will
 * clean it up when the texture is destroyed or a new buffer is set.
 *
 * Note: This function is thread-safe and can be called from any thread.
 */
void x_camera_texture_set_dma_buf(
  XCameraTexture* self,
  int fd,
  uint32_t width,
  uint32_t height,
  uint32_t stride,
  uint32_t pixel_format
);

G_END_DECLS

#endif // XCAMERA_PRESENTATION_TEXTURE_CAMERA_TEXTURE_H_
