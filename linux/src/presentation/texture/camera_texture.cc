// linux/src/presentation/texture/camera_texture.cc

#include <cstdint>
#include <cstdlib>
#include <cstring>

#include "camera_texture.h"

/**
 * @brief XCameraTexture structure definition.
 *
 * This struct extends FlPixelBufferTexture with a double-buffered
 * RGBA pixel buffer, allowing thread-safe updates and reads of
 * camera frame data.
 */
struct _XCameraTexture {
  FlPixelBufferTexture parent_instance;  ///< Parent texture instance.
  uint8_t* buffer;                       ///< Active buffer for rendering.
  uint8_t* back_buffer;                  ///< Back buffer for updates.
  uint32_t width;                        ///< Current frame width in pixels.
  uint32_t height;                       ///< Current frame height in pixels.
  GMutex mutex;                          ///< Mutex for thread-safe access.
};

G_DEFINE_TYPE(
  XCameraTexture,
  x_camera_texture,
  fl_pixel_buffer_texture_get_type()
)

/**
 * @brief Copies pixel data from the texture for Flutter rendering.
 *
 * This callback is invoked by the Flutter engine to obtain the
 * pixel data for texture rendering.
 *
 * @param texture The FlPixelBufferTexture instance.
 * @param buffer Output pointer to the pixel buffer.
 * @param width Output pointer to the frame width.
 * @param height Output pointer to the frame height.
 * @param error Output parameter for GError on failure.
 *
 * @return TRUE on success, FALSE on failure.
 */
static gboolean x_camera_texture_copy_pixels(
  FlPixelBufferTexture* texture,
  const uint8_t** buffer,
  uint32_t* width,
  uint32_t* height,
  GError** error
) {
  XCameraTexture* self = X_CAMERA_TEXTURE(texture);

  // Lock mutex and copy buffer pointers atomically.
  g_mutex_lock(&self->mutex);
  *buffer = self->buffer;
  *width = self->width;
  *height = self->height;
  g_mutex_unlock(&self->mutex);

  return TRUE;
}

/**
 * @brief Disposes of the XCameraTexture object.
 *
 * This method cleans up allocated resources including both
 * the active and back buffers.
 *
 * @param object The GObject instance being disposed.
 */
static void x_camera_texture_dispose(GObject* object) {
  XCameraTexture* self = X_CAMERA_TEXTURE(object);

  // Lock mutex while freeing buffers.
  g_mutex_lock(&self->mutex);
  if (self->buffer) {
    free(self->buffer);
    self->buffer = nullptr;
  }
  if (self->back_buffer) {
    free(self->back_buffer);
    self->back_buffer = nullptr;
  }
  g_mutex_unlock(&self->mutex);

  // Clear the mutex and chain up to parent.
  g_mutex_clear(&self->mutex);
  G_OBJECT_CLASS(x_camera_texture_parent_class)->dispose(object);
}

/**
 * @brief Initializes the XCameraTexture class.
 *
 * Sets up the virtual function table for the texture class.
 *
 * @param klass The XCameraTextureClass to initialize.
 */
static void x_camera_texture_class_init(XCameraTextureClass* klass) {
  // Set the copy_pixels callback for Flutter texture rendering.
  FL_PIXEL_BUFFER_TEXTURE_CLASS(klass)->copy_pixels = x_camera_texture_copy_pixels;

  // Set the dispose handler for resource cleanup.
  G_OBJECT_CLASS(klass)->dispose = x_camera_texture_dispose;
}

/**
 * @brief Initializes a new XCameraTexture instance.
 *
 * Sets up the default state for the texture including
 * null buffers and initialized mutex.
 *
 * @param self The XCameraTexture instance to initialize.
 */
static void x_camera_texture_init(XCameraTexture* self) {
  self->buffer = nullptr;
  self->back_buffer = nullptr;
  self->width = 0;
  self->height = 0;
  g_mutex_init(&self->mutex);
}

/**
 * @brief Creates a new XCameraTexture instance.
 *
 * @return A newly created XCameraTexture instance.
 */
XCameraTexture* x_camera_texture_new() {
  return X_CAMERA_TEXTURE(g_object_new(x_camera_texture_get_type(), nullptr));
}

/**
 * @brief Thread-safely updates the texture buffer with new frame data.
 *
 * This method updates the texture with new RGBA frame data using
 * double-buffering to ensure thread-safe updates. The back buffer
 * is updated first, then buffers are swapped atomically.
 *
 * @param self The XCameraTexture instance to update.
 * @param rgba_data Pointer to RGBA pixel data.
 * @param width Width of the frame in pixels.
 * @param height Height of the frame in pixels.
 */
void x_camera_texture_update_buffer(
  XCameraTexture* self,
  const uint8_t* rgba_data,
  uint32_t width,
  uint32_t height
) {
  g_mutex_lock(&self->mutex);

  // Reallocate buffers if resolution has changed.
  if (self->width != width || self->height != height) {
    self->width = width;
    self->height = height;
    self->buffer = static_cast<uint8_t*>(realloc(self->buffer, width * height * 4));
    self->back_buffer = static_cast<uint8_t*>(realloc(self->back_buffer, width * height * 4));
  }

  // Copy new data to back buffer and swap buffers.
  if (self->back_buffer && rgba_data) {
    memcpy(self->back_buffer, rgba_data, width * height * 4);

    // Atomically swap buffers.
    uint8_t* temp = self->buffer;
    self->buffer = self->back_buffer;
    self->back_buffer = temp;
  }

  g_mutex_unlock(&self->mutex);
}

/**
 * @brief Thread-safely copies the active frame buffer.
 *
 * This method creates a copy of the current frame buffer, allowing
 * the caller to read pixel data without racing with concurrent updates.
 *
 * @param self The XCameraTexture instance to copy from.
 * @param out_buffer Output pointer to the copied RGBA data.
 *                   Must be freed with free() by the caller.
 * @param out_width Output pointer to the frame width.
 * @param out_height Output pointer to the frame height.
 *
 * @return TRUE if the buffer was successfully copied, FALSE otherwise.
 */
gboolean x_camera_texture_copy_buffer(
  XCameraTexture* self,
  uint8_t** out_buffer,
  uint32_t* out_width,
  uint32_t* out_height
) {
  g_mutex_lock(&self->mutex);

  // Validate that a valid buffer exists.
  if (!self->buffer || self->width == 0 || self->height == 0) {
    g_mutex_unlock(&self->mutex);
    return FALSE;
  }

  // Set output dimensions.
  *out_width = self->width;
  *out_height = self->height;

  // Allocate and copy buffer data.
  size_t size = self->width * self->height * 4;
  *out_buffer = static_cast<uint8_t*>(malloc(size));
  if (*out_buffer) {
    memcpy(*out_buffer, self->buffer, size);
  }

  g_mutex_unlock(&self->mutex);
  return *out_buffer != nullptr;
}

/**
 * @brief Gets a pointer to the back buffer for direct writing.
 *
 * This method returns a pointer to the back buffer, allowing the caller
 * to write frame data directly without an extra copy. The caller should
 * call x_camera_texture_swap_buffers after writing to make the data
 * visible for rendering.
 *
 * @param self The XCameraTexture instance.
 * @param width Width of the frame in pixels.
 * @param height Height of the frame in pixels.
 *
 * @return A pointer to the back buffer, or NULL if allocation fails.
 *
 * @note The caller must not hold the lock between calls to this function
 *       and x_camera_texture_swap_buffers to avoid deadlocks.
 */
uint8_t* x_camera_texture_get_back_buffer(
  XCameraTexture* self,
  uint32_t width,
  uint32_t height
) {
  g_mutex_lock(&self->mutex);

  // Reallocate buffers if resolution has changed.
  if (self->width != width || self->height != height) {
    self->width = width;
    self->height = height;
    self->buffer = static_cast<uint8_t*>(realloc(self->buffer, width * height * 4));
    self->back_buffer = static_cast<uint8_t*>(realloc(self->back_buffer, width * height * 4));
  }

  uint8_t* ptr = self->back_buffer;
  g_mutex_unlock(&self->mutex);
  return ptr;
}

/**
 * @brief Swaps the active and back buffers.
 *
 * This method atomically swaps the active and back buffers, making the
 * data written to the back buffer visible for rendering. This should be
 * called after writing frame data to the back buffer.
 *
 * @param self The XCameraTexture instance.
 *
 * @note This function should be used in conjunction with
 *       x_camera_texture_get_back_buffer for efficient zero-copy updates.
 */
void x_camera_texture_swap_buffers(
  XCameraTexture* self
) {
  g_mutex_lock(&self->mutex);
  if (self->buffer && self->back_buffer) {
    uint8_t* temp = self->buffer;
    self->buffer = self->back_buffer;
    self->back_buffer = temp;
  }
  g_mutex_unlock(&self->mutex);
}
