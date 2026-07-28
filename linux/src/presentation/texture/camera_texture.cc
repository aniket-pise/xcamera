// linux/src/presentation/texture/camera_texture.cc

#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <fcntl.h>
#include <unistd.h>

#include <EGL/egl.h>
#include <EGL/eglext.h>
#include <GLES2/gl2.h>
#include <GLES2/gl2ext.h>

#include "camera_texture.h"

// Define V4L2 and DRM format constants locally to ensure compilation safety
#ifndef V4L2_PIX_FMT_YUYV
#define V4L2_PIX_FMT_YUYV 0x56595559 // 'YUYV'
#endif

#ifndef V4L2_PIX_FMT_NV12
#define V4L2_PIX_FMT_NV12 0x3231564E // 'NV12'
#endif

#ifndef EGL_LINUX_DMA_BUF_EXT
#define EGL_LINUX_DMA_BUF_EXT 0x3270
#endif

#ifndef EGL_LINUX_DRM_FOURCC_EXT
#define EGL_LINUX_DRM_FOURCC_EXT 0x3271
#endif

#ifndef EGL_DMA_BUF_PLANE0_FD_EXT
#define EGL_DMA_BUF_PLANE0_FD_EXT 0x3272
#endif

#ifndef EGL_DMA_BUF_PLANE0_OFFSET_EXT
#define EGL_DMA_BUF_PLANE0_OFFSET_EXT 0x3273
#endif

#ifndef EGL_DMA_BUF_PLANE0_STRIDE_EXT
#define EGL_DMA_BUF_PLANE0_STRIDE_EXT 0x3274
#endif

// Dynamically resolved extension pointers
static PFNEGLCREATEIMAGEKHRPROC eglCreateImageKHR_fn = nullptr;
static PFNEGLDESTROYIMAGEKHRPROC eglDestroyImageKHR_fn = nullptr;
static PFNGLEGLIMAGETARGETTEXTURE2DOESPROC glEGLImageTargetTexture2DOES_fn = nullptr;

/**
 * @brief Resolves EGL extension function pointers for DMA-BUF support.
 *
 * This function dynamically loads the required EGL extension functions
 * for creating and managing EGLImages from DMA-BUF file descriptors.
 *
 * The functions are resolved once and cached for future use.
 */
static void resolve_egl_symbols() {
  if (eglCreateImageKHR_fn) return;
  eglCreateImageKHR_fn = (PFNEGLCREATEIMAGEKHRPROC)eglGetProcAddress("eglCreateImageKHR");
  eglDestroyImageKHR_fn = (PFNEGLDESTROYIMAGEKHRPROC)eglGetProcAddress("eglDestroyImageKHR");
  glEGLImageTargetTexture2DOES_fn = (PFNGLEGLIMAGETARGETTEXTURE2DOESPROC)eglGetProcAddress("glEGLImageTargetTexture2DOES");
}

/**
 * @brief XCameraTexture structure definition.
 *
 * Inherits from FlTextureGL to support zero-copy OpenGL ES rendering.
 * Supports both CPU-uploaded RGBA data and zero-copy DMA-BUF import
 * for efficient hardware-accelerated rendering.
 */
struct _XCameraTexture {
  FlTextureGL parent_instance;           ///< Parent texture instance.
  uint8_t* buffer;                       ///< Active buffer for fallback rendering.
  uint8_t* back_buffer;                  ///< Back buffer for fallback updates.
  uint32_t width;                        ///< Current frame width in pixels.
  uint32_t height;                       ///< Current frame height in pixels.
  GMutex mutex;                          ///< Mutex for thread-safe access.

  // DMA-BUF states
  int dma_buf_fd;                        ///< File descriptor for DMA-BUF.
  uint32_t stride;                       ///< Frame byte stride.
  uint32_t pixel_format;                 ///< V4L2 pixel format.
  uint32_t last_width;                   ///< Last width used for EGLImage.
  uint32_t last_height;                  ///< Last height used for EGLImage.
  void* egl_image;                       ///< EGLImageKHR handle.
  uint32_t gl_texture_id;                ///< OpenGL texture ID bound to EGLImage.
};

G_DEFINE_TYPE(
  XCameraTexture,
  x_camera_texture,
  fl_texture_gl_get_type()
)

/**
 * @brief Populates the OpenGL texture with frame data for Flutter rendering.
 *
 * This callback is invoked by the Flutter engine when the texture needs
 * to be rendered. It attempts DMA-BUF zero-copy rendering first, and
 * falls back to CPU upload if DMA-BUF is not available or fails.
 *
 * @param texture The FlTextureGL instance.
 * @param target Output pointer for the OpenGL texture target.
 * @param name Output pointer for the OpenGL texture name.
 * @param width Output pointer for the texture width.
 * @param height Output pointer for the texture height.
 * @param error Output parameter for GError on failure.
 *
 * @return TRUE on success, FALSE on failure.
 */
static gboolean x_camera_texture_populate(
  FlTextureGL* texture,
  uint32_t* target,
  uint32_t* name,
  uint32_t* width,
  uint32_t* height,
  GError** error
) {
  XCameraTexture* self = X_CAMERA_TEXTURE(texture);
  g_mutex_lock(&self->mutex);

  // Resolve EGL extension functions.
  resolve_egl_symbols();

  // Try DMA-BUF rendering if a valid file descriptor is available.
  if (self->dma_buf_fd >= 0 && eglCreateImageKHR_fn && glEGLImageTargetTexture2DOES_fn) {
    // Get the current EGL display.
    EGLDisplay display = eglGetCurrentDisplay();
    if (display == EGL_NO_DISPLAY) {
      display = eglGetDisplay(EGL_DEFAULT_DISPLAY);
    }

    // Recreate EGLImage if dimensions have changed.
    if (self->egl_image && (self->width != self->last_width || self->height != self->last_height)) {
      if (eglDestroyImageKHR_fn) {
        eglDestroyImageKHR_fn(display, (EGLImageKHR)self->egl_image);
      }
      self->egl_image = nullptr;
      if (self->gl_texture_id != 0) {
        glDeleteTextures(1, &self->gl_texture_id);
        self->gl_texture_id = 0;
      }
    }

    // Create a new EGLImage if needed.
    if (!self->egl_image) {
      self->last_width = self->width;
      self->last_height = self->height;

      // Map V4L2 pixel format to DRM fourcc format.
      uint32_t drm_format = 0x34325241; // DRM_FORMAT_ABGR8888 ('AR24')
      if (self->pixel_format == V4L2_PIX_FMT_YUYV) {
        drm_format = 0x36315559; // DRM_FORMAT_YUYV
      } else if (self->pixel_format == V4L2_PIX_FMT_NV12) {
        drm_format = 0x3231564E; // DRM_FORMAT_NV12
      }

      // Build EGLImage attributes for DMA-BUF import.
      EGLint attribs[] = {
        EGL_WIDTH, (EGLint)self->width,
        EGL_HEIGHT, (EGLint)self->height,
        EGL_LINUX_DRM_FOURCC_EXT, (EGLint)drm_format,
        EGL_DMA_BUF_PLANE0_FD_EXT, self->dma_buf_fd,
        EGL_DMA_BUF_PLANE0_OFFSET_EXT, 0,
        EGL_DMA_BUF_PLANE0_STRIDE_EXT, (EGLint)self->stride,
        EGL_NONE
      };

      // Create the EGLImage from the DMA-BUF.
      self->egl_image = eglCreateImageKHR_fn(
        display,
        EGL_NO_CONTEXT,
        EGL_LINUX_DMA_BUF_EXT,
        (EGLClientBuffer)nullptr,
        attribs
      );

      if (!self->egl_image) {
        EGLint err = eglGetError();
        g_warning("[XCamera] eglCreateImageKHR failed: display=%p, fd=%d, error=0x%x",
                  display, self->dma_buf_fd, err);
      } else {
        g_message("[XCamera] eglCreateImageKHR succeeded! image=%p", self->egl_image);
      }

      // If EGLImage creation succeeded, bind it to an OpenGL texture.
      if (self->egl_image) {
        glGenTextures(1, &self->gl_texture_id);
        glBindTexture(GL_TEXTURE_2D, self->gl_texture_id);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);

        glEGLImageTargetTexture2DOES_fn(GL_TEXTURE_2D, (EGLImageKHR)self->egl_image);
      }
    }

    // If DMA-BUF rendering is successful, return the texture.
    if (self->egl_image) {
      *target = GL_TEXTURE_2D;
      *name = self->gl_texture_id;
      *width = self->width;
      *height = self->height;
      g_mutex_unlock(&self->mutex);
      return TRUE;
    }
  }

  // Fallback: CPU upload path.
  if (self->gl_texture_id == 0) {
    glGenTextures(1, &self->gl_texture_id);
  }
  glBindTexture(GL_TEXTURE_2D, self->gl_texture_id);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);

  // Upload the buffer data to the OpenGL texture.
  if (self->buffer) {
    glTexImage2D(
      GL_TEXTURE_2D,
      0,
      GL_RGBA,
      self->width,
      self->height,
      0,
      GL_RGBA,
      GL_UNSIGNED_BYTE,
      self->buffer
    );
  }

  *target = GL_TEXTURE_2D;
  *name = self->gl_texture_id;
  *width = self->width;
  *height = self->height;

  g_mutex_unlock(&self->mutex);
  return TRUE;
}

/**
 * @brief Disposes of the XCameraTexture object.
 *
 * This method cleans up all allocated resources including the frame
 * buffers, EGLImage, OpenGL texture, and DMA-BUF file descriptor.
 *
 * @param object The GObject instance being disposed.
 */
static void x_camera_texture_dispose(GObject* object) {
  XCameraTexture* self = X_CAMERA_TEXTURE(object);

  g_mutex_lock(&self->mutex);

  // Free frame buffers.
  if (self->buffer) {
    free(self->buffer);
    self->buffer = nullptr;
  }
  if (self->back_buffer) {
    free(self->back_buffer);
    self->back_buffer = nullptr;
  }

  // Destroy EGLImage.
  if (self->egl_image) {
    resolve_egl_symbols();
    if (eglDestroyImageKHR_fn) {
      EGLDisplay display = eglGetCurrentDisplay();
      if (display == EGL_NO_DISPLAY) {
        display = eglGetDisplay(EGL_DEFAULT_DISPLAY);
      }
      eglDestroyImageKHR_fn(display, (EGLImageKHR)self->egl_image);
    }
    self->egl_image = nullptr;
  }

  // Delete OpenGL texture.
  if (self->gl_texture_id != 0) {
    glDeleteTextures(1, &self->gl_texture_id);
    self->gl_texture_id = 0;
  }

  // Close DMA-BUF file descriptor.
  if (self->dma_buf_fd >= 0) {
    close(self->dma_buf_fd);
    self->dma_buf_fd = -1;
  }

  g_mutex_unlock(&self->mutex);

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
  FL_TEXTURE_GL_CLASS(klass)->populate = x_camera_texture_populate;
  G_OBJECT_CLASS(klass)->dispose = x_camera_texture_dispose;
}

/**
 * @brief Initializes a new XCameraTexture instance.
 *
 * Sets up the default state for the texture including null buffers,
 * default dimensions, and initialized mutex.
 *
 * @param self The XCameraTexture instance to initialize.
 */
static void x_camera_texture_init(XCameraTexture* self) {
  self->buffer = nullptr;
  self->back_buffer = nullptr;
  self->width = 0;
  self->height = 0;
  self->dma_buf_fd = -1;
  self->stride = 0;
  self->pixel_format = 0;
  self->last_width = 0;
  self->last_height = 0;
  self->egl_image = nullptr;
  self->gl_texture_id = 0;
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
 * @brief Thread-safely updates the texture buffer with fallback frame data.
 *
 * This method updates the texture with new RGBA frame data using CPU
 * upload. Used as a fallback when DMA-BUF rendering is not available.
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
 * to write frame data directly without an extra copy.
 *
 * @param self The XCameraTexture instance.
 * @param width Width of the frame in pixels.
 * @param height Height of the frame in pixels.
 *
 * @return A pointer to the back buffer, or NULL if allocation fails.
 */
uint8_t* x_camera_texture_get_back_buffer(
  XCameraTexture* self,
  uint32_t width,
  uint32_t height
) {
  g_mutex_lock(&self->mutex);

  // Reallocate buffers if resolution has changed or buffers are null.
  if (self->width != width || self->height != height || !self->buffer || !self->back_buffer) {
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
 * data written to the back buffer visible for rendering.
 *
 * @param self The XCameraTexture instance.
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

/**
 * @brief Registers a DMA-BUF descriptor for zero-copy rendering.
 *
 * This method sets the DMA-BUF file descriptor and its metadata for
 * zero-copy OpenGL texture rendering. The texture will use the DMA-BUF
 * as the source for EGLImage creation.
 *
 * @param self The XCameraTexture instance.
 * @param fd File descriptor of the DMA-BUF to import.
 * @param width Frame width in pixels.
 * @param height Frame height in pixels.
 * @param stride Byte stride of the frame (bytes per row).
 * @param pixel_format V4L2 pixel format code.
 */
void x_camera_texture_set_dma_buf(
  XCameraTexture* self,
  int fd,
  uint32_t width,
  uint32_t height,
  uint32_t stride,
  uint32_t pixel_format
) {
  g_mutex_lock(&self->mutex);

  // Close any existing DMA-BUF file descriptor.
  if (self->dma_buf_fd >= 0) {
    close(self->dma_buf_fd);
  }

  // Duplicate the file descriptor with close-on-exec flag.
  self->dma_buf_fd = fd >= 0 ? fcntl(fd, F_DUPFD_CLOEXEC, 0) : -1;

  // Store the frame metadata if the FD is valid.
  if (fd >= 0) {
    self->width = width;
    self->height = height;
    self->stride = stride;
    self->pixel_format = pixel_format;
  }

  g_mutex_unlock(&self->mutex);
}
