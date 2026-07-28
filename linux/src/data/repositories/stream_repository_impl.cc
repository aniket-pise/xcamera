// linux/src/data/repositories/stream_repository_impl.cc

#include <fcntl.h>
#include <chrono>
#include <flutter_linux/flutter_linux.h>
#include <libyuv.h>
#include <linux/videodev2.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <sys/select.h>
#include <unistd.h>

#include "../../../src/data/drivers/v4l2/dma_buf_manager.h"
#include "../../../src/data/drivers/v4l2/v4l2_driver.h"
#include "../../../src/presentation/texture/camera_texture.h"
#include "../encoders/software_video_encoder.h"
#include "../encoders/v4l2_m2m_video_encoder.h"
#include "../encoders/vaapi_video_encoder.h"

#define MINIMP4_IMPLEMENTATION
#define MINIAUDIO_IMPLEMENTATION

#include "stream_repository_impl.h"

#include <chrono>

/**
 * @brief Gets the current time in milliseconds.
 *
 * @return The current timestamp in milliseconds since the epoch.
 */
static int64_t getCurrentTimeMs() {
	return std::chrono::duration_cast<std::chrono::milliseconds>(
		std::chrono::steady_clock::now().time_since_epoch()
	).count();
}

/**
 * @brief Callback function for minimp4 to write data to a file.
 *
 * @param offset The offset in the file to write to.
 * @param buffer The data buffer to write.
 * @param size The size of the data to write.
 * @param token The file handle token.
 *
 * @return 0 on success, 1 on failure.
 */
static int minimp4_write_callback(
	int64_t offset,
	const void *buffer,
	size_t size,
	void *token
) {
	FILE *f = static_cast<FILE *>(token);

	if (fseek(f, offset, SEEK_SET) != 0) {
		return 1;
	}

	size_t written = fwrite(buffer, 1, size, f);

	return (written == size) ? 0 : 1;
}

namespace XCamera::Data::Repositories {
	/**
	 * @brief Determines if the system is big endian.
	 *
	 * @return true if big endian, false if little endian.
	 */
	static bool isBigEndian() {
		#if defined(__BYTE_ORDER__) && __BYTE_ORDER__ == __ORDER_BIG_ENDIAN__
			return true;
		#elif defined(__BIG_ENDIAN__)
			return true;
		#else
			static const union {
				uint32_t i;
				uint8_t c[4];
			} test = {0x01020304};
			return test.c[0] == 0x01;
		#endif
	}

	/**
	 * @brief Helper function to convert raw frame data of various pixel formats to
	 * ARGB.
	 *
	 * @param raw_bytes Pointer to raw frame data.
	 * @param raw_length Length of raw frame data in bytes.
	 * @param pixel_format V4L2 pixel format.
	 * @param width Width of the frame.
	 * @param height Height of the frame.
	 * @param out_argb Pointer to output buffer for ARGB data.
	 * @return 0 on success, negative error code on failure.
	 */
	static int ConvertToARGB(
		const uint8_t *raw_bytes,
		size_t raw_length,
		uint32_t pixel_format,
		uint32_t width,
		uint32_t height,
		uint8_t *out_argb
	) {
		switch (pixel_format) {
			case V4L2_PIX_FMT_ARGB2101010:
				return libyuv::AR30ToARGB(
					raw_bytes,
					width * 4,
					out_argb,
					width * 4,
					width,
					height
				);
			case V4L2_PIX_FMT_ARGB32:
				return libyuv::ARGBCopy(
					raw_bytes,
					width * 4,
					out_argb,
					width * 4,
					width,
					height
				);
			case V4L2_PIX_FMT_AYUV32: {
				const int dimension = width * height;
				std::vector<uint8_t> intermediate(dimension * 3 / 2);
				if (libyuv::AYUVToNV12(
					  raw_bytes,
					  width * 4,
					  intermediate.data(),
					  width,
					  intermediate.data() + dimension,
					  width,
					  width,
					  height
				  ) == 0
				) {
					return libyuv::NV12ToARGB(
						intermediate.data(),
						width,
						intermediate.data() + dimension,
						width,
						out_argb,
						width * 4,
						width,
						height
					);
				}
				return -1;
			}
			case V4L2_PIX_FMT_BGR24: {
				const int src_stride = width * 3;
				const int dst_stride = width * 4;
				for (uint32_t y = 0; y < height; y++) {
					const uint8_t *src_row = raw_bytes + y * src_stride;
					uint8_t *dst_row = out_argb + y * dst_stride;
					for (uint32_t x = 0; x < width; x++) {
						const uint8_t B = src_row[0];
						const uint8_t G = src_row[1];
						const uint8_t R = src_row[2];
						dst_row[0] = 255;
						dst_row[1] = R;
						dst_row[2] = G;
						dst_row[3] = B;
						src_row += 3;
						dst_row += 4;
					}
				}
				return 0;
			}
			case V4L2_PIX_FMT_BGR32: {
				const int src_stride = width * 4;
				const int dst_stride = width * 4;
				for (uint32_t y = 0; y < height; y++) {
					const uint8_t *src_row = raw_bytes + y * src_stride;
					uint8_t *dst_row = out_argb + y * dst_stride;
					for (uint32_t x = 0; x < width; x++) {
						dst_row[0] = src_row[3]; // Alpha.
						dst_row[1] = src_row[2]; // Red.
						dst_row[2] = src_row[1]; // Green.
						dst_row[3] = src_row[0]; // Blue.
						src_row += 4;
						dst_row += 4;
					}
				}
				return 0;
			}
			case V4L2_PIX_FMT_BGRA32:
				return libyuv::BGRAToARGB(
					raw_bytes,
					width * 4,
					out_argb,
					width * 4,
					width,
					height
				);
			case V4L2_PIX_FMT_GREY:
				return libyuv::I400ToARGB(
					raw_bytes,
					width,
					out_argb,
					width * 4,
					width,
					height
				);
			case V4L2_PIX_FMT_MJPEG:
			case V4L2_PIX_FMT_JPEG:
				return libyuv::MJPGToARGB(
					raw_bytes,
					raw_length,
					out_argb,
					width * 4,
					width,
					height,
					width,
					height
				);
			case V4L2_PIX_FMT_MM21: {
				const int dimension = width * height;
				std::vector<uint8_t> intermediate(dimension * 3 / 2);
				if (libyuv::MM21ToNV12(
					  raw_bytes,
					  width,
					  raw_bytes + dimension,
					  width,
					  intermediate.data(),
					  width,
					  intermediate.data() + dimension,
					  width,
					  width,
					  height
				  ) == 0
				) {
					return libyuv::NV12ToARGB(
						intermediate.data(),
						width,
						intermediate.data() + dimension,
						width,
						out_argb,
						width * 4,
						width,
						height
					);
				}
				return -1;
			}
			case V4L2_PIX_FMT_NV12:
				return libyuv::NV12ToARGB(
					raw_bytes,
					width,
					raw_bytes + width * height,
					width,
					out_argb,
					width * 4,
					width,
					height
				);
			case V4L2_PIX_FMT_NV21:
				return libyuv::NV21ToARGB(
					raw_bytes,
					width,
					raw_bytes + width * height,
					width,
					out_argb,
					width * 4,
					width,
					height
				);
			case V4L2_PIX_FMT_RGB24:
				return libyuv::RGB24ToARGB(
					raw_bytes,
					width * 3,
					out_argb,
					width * 4,
					width,
					height
				);
			case V4L2_PIX_FMT_RGB32:
				return libyuv::RGBAToARGB(
					raw_bytes,
					width * 4,
					out_argb,
					width * 4,
					width,
					height
				);
			case V4L2_PIX_FMT_RGB565:
				return libyuv::RGB565ToARGB(
					raw_bytes,
					width * 2,
					out_argb,
					width * 4,
					width,
					height
				);
			case V4L2_PIX_FMT_UYVY:
				return libyuv::UYVYToARGB(
					raw_bytes,
					width * 2,
					out_argb,
					width * 4,
					width,
					height
				);
			case V4L2_PIX_FMT_YUV420: {
				const int stride = width / 2;
				const int dimension = width * height;
				return libyuv::I420ToARGB(
					raw_bytes,
					width,
					raw_bytes + dimension,
					stride,
					raw_bytes + dimension + stride * (height / 2),
					stride,
					out_argb,
					width * 4,
					width,
					height
				);
			}
			case V4L2_PIX_FMT_YUV422P: {
				const int stride = width / 2;
				const int dimension = width * height;
				return libyuv::I422ToARGB(
					raw_bytes,
					width,
					raw_bytes + dimension,
					stride,
					raw_bytes + dimension + stride * height,
					stride,
					out_argb,
					width * 4,
					width,
					height
				);
			}
			case V4L2_PIX_FMT_YUYV:
				return libyuv::YUY2ToARGB(
					raw_bytes,
					width * 2,
					out_argb,
					width * 4,
					width,
					height
				);
			default:
				return -1;
		}
	}

	/**
	 * @brief Helper function to convert raw frame data of various pixel formats to ABGR.
	 *
	 * @param raw_bytes Pointer to raw frame data.
	 * @param raw_length Length of raw frame data in bytes.
	 * @param pixel_format V4L2 pixel format.
	 * @param width Width of the frame.
	 * @param height Height of the frame.
	 * @param out_abgr Pointer to output buffer for ABGR data.
	 * @param temp_buffer Pre-allocated buffer for intermediate conversions.
	 * @return 0 on success, negative error code on failure.
	 */
	static int ConvertToABGR(
		const uint8_t *raw_bytes,
		size_t raw_length,
		uint32_t pixel_format,
		uint32_t width,
		uint32_t height,
		uint8_t *out_abgr,
		std::vector<uint8_t> &temp_buffer
	) {
		switch (pixel_format) {
			case V4L2_PIX_FMT_NV12:
				return libyuv::NV12ToABGR(
					raw_bytes,
					width,
					raw_bytes + width * height,
					width,
					out_abgr,
					width * 4,
					width,
					height
				);
			case V4L2_PIX_FMT_NV21:
				return libyuv::NV21ToABGR(
					raw_bytes,
					width,
					raw_bytes + width * height,
					width,
					out_abgr,
					width * 4,
					width,
					height
				);
			case V4L2_PIX_FMT_YUV420: {
				const int stride = width / 2;
				const int dimension = width * height;
				return libyuv::I420ToABGR(
					raw_bytes,
					width,
					raw_bytes + dimension,
					stride,
					raw_bytes + dimension + stride * (height / 2),
					stride,
					out_abgr,
					width * 4,
					width,
					height
				);
			}
			case V4L2_PIX_FMT_YUV422P: {
				const int stride = width / 2;
				const int dimension = width * height;
				return libyuv::I422ToABGR(
					raw_bytes,
					width,
					raw_bytes + dimension,
					stride,
					raw_bytes + dimension + stride * height,
					stride,
					out_abgr,
					width * 4,
					width,
					height
				);
			}
			default: {
				temp_buffer.resize(width * height * 4);
				int conversion_res = ConvertToARGB(
					raw_bytes,
					raw_length,
					pixel_format,
					width,
					height,
					temp_buffer.data()
				);
				if (conversion_res == 0) {
					return libyuv::ARGBToABGR(
						temp_buffer.data(),
						width * 4,
						out_abgr,
						width * 4,
						width,
						height
					);
				}
				return conversion_res;
			}
		}
	}

	/**
	 * @brief Destructor cleans up all active streams.
	 */
	StreamRepositoryImpl::~StreamRepositoryImpl() {
		std::lock_guard<std::mutex> lock(streams_mutex_);
		active_streams_.clear();
	}

	/**
	 * @brief Starts the video capture stream with the specified parameters.
	 *
	 * @param deviceNode The system file path to the camera device.
	 * @param width The target frame width in pixels.
	 * @param height The target frame height in pixels.
	 * @param pixelFormat The FourCC format specifier code.
	 * @param texture The Flutter texture object to render frames to.
	 * @param textureRegistrar The Flutter texture registrar for registration.
	 *
	 * @return true if streaming started successfully, false otherwise.
	 */
	bool StreamRepositoryImpl::StartStreaming(
		const std::string &deviceNode,
		uint32_t width,
		uint32_t height,
		uint32_t pixelFormat,
		XCameraTexture *texture,
		FlTextureRegistrar *textureRegistrar
	) {
		std::lock_guard<std::mutex> lock(streams_mutex_);

		int64_t texture_id = fl_texture_get_id(FL_TEXTURE(texture));

		// If already streaming on this texture, stop it first.
		auto it = active_streams_.find(texture_id);
		if (it != active_streams_.end()) {
			active_streams_.erase(it);
		}

		// Open the V4L2 device.
		int fd = Drivers::V4L2::V4L2Driver::Open(deviceNode.c_str());
		if (fd < 0) {
			return false;
		}

		// Ensure default hardware controls (Auto Exposure enabled = 3) on device start
		struct v4l2_control auto_exp_ctrl{};
		auto_exp_ctrl.id = V4L2_CID_EXPOSURE_AUTO;
		auto_exp_ctrl.value = 3;
		ioctl(fd, VIDIOC_S_CTRL, &auto_exp_ctrl);

		// Set video format.
		v4l2_format fmt{};
		fmt.type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
		fmt.fmt.pix.width = width;
		fmt.fmt.pix.height = height;
		fmt.fmt.pix.pixelformat = pixelFormat;
		fmt.fmt.pix.field = V4L2_FIELD_NONE;

		if (ioctl(fd, VIDIOC_S_FMT, &fmt) < 0) {
			if (ioctl(fd, VIDIOC_G_FMT, &fmt) < 0) {
				Drivers::V4L2::V4L2Driver::Close(fd);
				return false;
			}
		}

		// Request memory-mapped buffers.
		v4l2_requestbuffers req{};
		req.count = 4;
		req.type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
		req.memory = V4L2_MEMORY_MMAP;

		if (ioctl(fd, VIDIOC_REQBUFS, &req) < 0) {
			Drivers::V4L2::V4L2Driver::Close(fd);
			return false;
		}

		// Map all buffers.
		std::vector<Buffer> buffers(req.count);
		for (uint32_t i = 0; i < req.count; ++i) {
			v4l2_buffer buf{};
			buf.type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
			buf.memory = V4L2_MEMORY_MMAP;
			buf.index = i;

			if (ioctl(fd, VIDIOC_QUERYBUF, &buf) < 0) {
				for (uint32_t j = 0; j < i; ++j) {
					munmap(buffers[j].start, buffers[j].length);
				}
				Drivers::V4L2::V4L2Driver::Close(fd);
				return false;
			}

			buffers[i].length = buf.length;
			buffers[i].start = mmap(nullptr, buf.length, PROT_READ | PROT_WRITE,
			                        MAP_SHARED, fd, buf.m.offset);

			if (buffers[i].start == MAP_FAILED) {
				for (uint32_t j = 0; j < i; ++j) {
					munmap(buffers[j].start, buffers[j].length);
				}
				Drivers::V4L2::V4L2Driver::Close(fd);
				return false;
			}
		}

		// Queue all buffers.
		for (uint32_t i = 0; i < req.count; ++i) {
			v4l2_buffer buf{};
			buf.type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
			buf.memory = V4L2_MEMORY_MMAP;
			buf.index = i;

			if (ioctl(fd, VIDIOC_QBUF, &buf) < 0) {
				for (auto &b: buffers) {
					munmap(b.start, b.length);
				}
				Drivers::V4L2::V4L2Driver::Close(fd);
				return false;
			}
		}

		// Start streaming.
		v4l2_buf_type type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
		if (ioctl(fd, VIDIOC_STREAMON, &type) < 0) {
			for (auto &b: buffers) {
				munmap(b.start, b.length);
			}
			Drivers::V4L2::V4L2Driver::Close(fd);
			return false;
		}

		// Create and initialize the active stream.
		auto stream = std::make_unique<ActiveStream>();
		stream->fd = fd;
		stream->width = fmt.fmt.pix.width;
		stream->height = fmt.fmt.pix.height;
		stream->pixel_format = fmt.fmt.pix.pixelformat;
		stream->texture = texture;
		stream->texture_registrar = textureRegistrar;
		stream->buffers = std::move(buffers);
		stream->is_streaming = true;
		stream->capture_thread =
				std::thread(&ActiveStream::CaptureLoop, stream.get());

		active_streams_[texture_id] = std::move(stream);

		return true;
	}

	/**
	 * @brief Pauses the camera preview updates.
	 *
	 * This method temporarily suspends the rendering of camera frames to
	 * the texture without stopping the underlying capture stream. The preview
	 * can be resumed later with ResumePreview.
	 *
	 * This is useful for scenarios where the preview needs to be temporarily
	 * hidden, such as when navigating away from the camera screen or when
	 * the application goes into the background.
	 *
	 * @param textureId The target texture ID to pause preview for.
	 *
	 * @throws CameraException if the texture ID is not found.
	 */
	void StreamRepositoryImpl::PausePreview(int64_t textureId) {
		// Lock the streams mutex for thread-safe access.
		std::lock_guard<std::mutex> lock(streams_mutex_);

		// Find the active stream associated with the texture ID.
		auto it = active_streams_.find(textureId);
		if (it != active_streams_.end()) {
			// Set the preview paused flag to true to stop rendering.
			it->second->is_preview_paused = true;
			g_message("[XCamera] PausePreview: Preview paused successfully");
		}
	}

	/**
	 * @brief Resumes the camera preview updates after a pause.
	 *
	 * This method resumes rendering camera frames to the texture after a
	 * previous call to PausePreview. The capture stream continues running
	 * during the pause, so preview updates resume immediately.
	 *
	 * @param textureId The target texture ID to resume preview for.
	 *
	 * @throws CameraException if the texture ID is not found.
	 */
	void StreamRepositoryImpl::ResumePreview(int64_t textureId) {
		// Lock the streams mutex for thread-safe access.
		std::lock_guard<std::mutex> lock(streams_mutex_);

		// Find the active stream associated with the texture ID.
		auto it = active_streams_.find(textureId);
		if (it != active_streams_.end()) {
			// Clear the preview paused flag to resume rendering.
			it->second->is_preview_paused = false;
			g_message("[XCamera] ResumePreview: Preview resumed successfully");
		}
	}

	/**
	 * @brief Starts raw image streaming of video frames.
	 *
	 * This method registers a callback function that will be invoked for
	 * each captured video frame, delivering raw RGBA pixel data. The image
	 * stream is independent of the preview texture, allowing simultaneous
	 * preview rendering and raw frame processing.
	 *
	 * The callback is invoked from the capture thread and should return
	 * quickly to avoid blocking the frame capture loop. Heavy processing
	 * should be offloaded to a separate thread.
	 *
	 * @param textureId The target texture ID to start image stream for.
	 * @param callback The callback function invoked on every new frame.
	 *                 Receives RGBA pixel data, width, and height.
	 */
	void StreamRepositoryImpl::StartImageStream(
		int64_t textureId,
		std::function<void(const uint8_t * bytes, uint32_t width, uint32_t height, int64_t timestampUs, uintptr_t nativeBufferAddress)> callback
	) {
		// Lock the streams mutex for thread-safe access.
		std::lock_guard<std::mutex> lock(streams_mutex_);

		// Find the active stream associated with the texture ID.
		auto it = active_streams_.find(textureId);
		if (it != active_streams_.end()) {
			// Store the callback for use in the capture loop.
			it->second->image_stream_callback = callback;
			it->second->is_image_streaming_active = true;
			g_message("[XCamera] StartImageStream: Registered image stream callback.");
		}
	}

	/**
	 * @brief Stops raw image streaming of video frames.
	 *
	 * This method stops the image stream associated with the specified
	 * texture ID. The callback registered with StartImageStream will no
	 * longer be invoked after this call.
	 *
	 * Stopping the image stream conserves resources and prevents unnecessary
	 * frame processing when raw data is no longer needed.
	 *
	 * @param textureId The target texture ID to stop image stream for.
	 */
	void StreamRepositoryImpl::StopImageStream(int64_t textureId) {
		// Lock the streams mutex for thread-safe access.
		std::lock_guard<std::mutex> lock(streams_mutex_);

		// Find the active stream associated with the texture ID.
		auto it = active_streams_.find(textureId);
		if (it != active_streams_.end()) {
			// Clear the callback to stop receiving frames.
			it->second->image_stream_callback = nullptr;
			it->second->is_image_streaming_active = false;
			g_message("[XCamera] StopImageStream: Unregistered image stream callback.");
		}
	}

	/**
	 * @brief Captures a still snapshot from the active camera stream.
	 *
	 * @param textureId The target texture ID to capture from.
	 * @param outBuffer Output pointer to the captured RGBA data.
	 * @param outWidth Output pointer to the image width.
	 * @param outHeight Output pointer to the image height.
	 *
	 * @return true if the picture was captured successfully, false otherwise.
	 */
	bool StreamRepositoryImpl::TakePicture(
		int64_t textureId,
		uint8_t **outBuffer,
		uint32_t *outWidth,
		uint32_t *outHeight
	) {
		std::lock_guard<std::mutex> lock(streams_mutex_);

		auto it = active_streams_.find(textureId);
		if (it == active_streams_.end()) {
			return false;
		}

		return x_camera_texture_copy_buffer(
			it->second->texture,
			outBuffer,
			outWidth,
			outHeight
		);
	}

	/**
	 * @brief VisualOn AAC Encoder custom memory allocation operator.
	 *
	 * This function provides custom memory allocation for the VisualOn
	 * AAC encoder, allowing the encoder to use the application's memory
	 * management system.
	 *
	 * @param uID The encoder instance identifier.
	 * @param pMemInfo Pointer to the memory information structure containing
	 *                 the requested size and returning the allocated buffer.
	 *
	 * @return 0 on success, 1 on failure.
	 */
	static VO_U32 VO_API myAlloc(VO_S32 uID, VO_MEM_INFO* pMemInfo) {
	  if (!pMemInfo) return 1;
	  pMemInfo->VBuffer = malloc(pMemInfo->Size);
	  return pMemInfo->VBuffer != nullptr ? 0 : 1;
	}

	/**
	 * @brief VisualOn AAC Encoder custom memory deallocation operator.
	 *
	 * This function frees memory previously allocated by myAlloc.
	 *
	 * @param uID The encoder instance identifier.
	 * @param pBuff Pointer to the buffer to free.
	 *
	 * @return Always returns 0 (success).
	 */
	static VO_U32 VO_API myFree(VO_S32 uID, VO_PTR pBuff) {
	  free(pBuff);
	  return 0;
	}

	/**
	 * @brief VisualOn AAC Encoder custom memory set operator.
	 *
	 * This function sets a block of memory to a specified value, similar to memset.
	 *
	 * @param uID The encoder instance identifier.
	 * @param pBuff Pointer to the buffer to set.
	 * @param uValue The value to set (byte-wise).
	 * @param uSize The size of the buffer in bytes.
	 *
	 * @return Always returns 0 (success).
	 */
	static VO_U32 VO_API mySet(VO_S32 uID, VO_PTR pBuff, VO_U8 uValue, VO_U32 uSize) {
	  memset(pBuff, uValue, uSize);
	  return 0;
	}

	/**
	 * @brief VisualOn AAC Encoder custom memory copy operator.
	 *
	 * This function copies data from a source buffer to a destination buffer,
	 * similar to memcpy.
	 *
	 * @param uID The encoder instance identifier.
	 * @param pDest Pointer to the destination buffer.
	 * @param pSource Pointer to the source buffer.
	 * @param uSize The number of bytes to copy.
	 *
	 * @return Always returns 0 (success).
	 */
	static VO_U32 VO_API myCopy(VO_S32 uID, VO_PTR pDest, VO_PTR pSource, VO_U32 uSize) {
	  memcpy(pDest, pSource, uSize);
	  return 0;
	}

	/**
	 * @brief VisualOn AAC Encoder custom memory check operator.
	 *
	 * This function validates memory buffer integrity.
	 *
	 * @param uID The encoder instance identifier.
	 * @param pBuffer Pointer to the buffer to check.
	 * @param uSize The size of the buffer in bytes.
	 *
	 * @return Always returns 0 (success).
	 */
	static VO_U32 VO_API myCheck(VO_S32 uID, VO_PTR pBuffer, VO_U32 uSize) {
	  return 0;
	}

	/**
	 * @brief VisualOn AAC Encoder custom memory comparison operator.
	 *
	 * This function compares two memory buffers, similar to memcmp.
	 *
	 * @param uID The encoder instance identifier.
	 * @param pBuffer1 Pointer to the first buffer.
	 * @param pBuffer2 Pointer to the second buffer.
	 * @param uSize The number of bytes to compare.
	 *
	 * @return 0 if the buffers are equal, negative if buffer1 < buffer2,
	 *         positive if buffer1 > buffer2.
	 */
	static VO_S32 VO_API myCompare(VO_S32 uID, VO_PTR pBuffer1, VO_PTR pBuffer2, VO_U32 uSize) {
	  return memcmp(pBuffer1, pBuffer2, uSize);
	}

	/**
	 * @brief VisualOn AAC Encoder custom memory move operator.
	 *
	 * This function moves data from a source buffer to a destination buffer,
	 * handling overlapping regions safely, similar to memmove.
	 *
	 * @param uID The encoder instance identifier.
	 * @param pDest Pointer to the destination buffer.
	 * @param pSource Pointer to the source buffer.
	 * @param uSize The number of bytes to move.
	 *
	 * @return Always returns 0 (success).
	 */
	static VO_U32 VO_API myMove(VO_S32 uID, VO_PTR pDest, VO_PTR pSource, VO_U32 uSize) {
	  memmove(pDest, pSource, uSize);
	  return 0;
	}

	/**
	 * @brief Miniaudio audio capture callback for real-time audio recording.
	 *
	 * This callback is invoked by miniaudio when new audio samples are captured
	 * from the system microphone. It accumulates PCM samples and encodes them
	 * using the AAC encoder when enough samples are available.
	 *
	 * The callback processes audio in 1024-sample chunks (standard AAC frame size)
	 * and writes the encoded AAC data to the MP4 muxer.
	 *
	 * @param pDevice Pointer to the miniaudio device structure.
	 * @param pOutput Output buffer (unused for capture operations).
	 * @param pInput Input buffer containing captured PCM samples (16-bit signed).
	 * @param frameCount Number of audio frames captured.
	 */
	void StreamRepositoryImpl::AudioCaptureCallback(
	  ma_device* pDevice,
	  void* pOutput,
	  const void* pInput,
	  ma_uint32 frameCount
	) {
	  const auto stream = static_cast<ActiveStream *>(pDevice->pUserData);
	  if (!stream) return;

	  std::lock_guard<std::mutex> lock(stream->record_mutex);

	  if (!stream->is_recording || stream->is_recording_paused) {
	    return;
	  }

	  const int16_t* pcm_in = (const int16_t*)pInput;
	  if (pcm_in && frameCount > 0) {
	    stream->audio_input_buffer.insert(
	      stream->audio_input_buffer.end(),
	      pcm_in,
	      pcm_in + frameCount
	    );
	  }

	  while (stream->audio_input_buffer.size() >= 1024) {
	    int16_t frame_samples[1024];
	    std::copy(
	      stream->audio_input_buffer.begin(),
	      stream->audio_input_buffer.begin() + 1024,
	      frame_samples
	    );
	    stream->audio_input_buffer.erase(
	      stream->audio_input_buffer.begin(),
	      stream->audio_input_buffer.begin() + 1024
	    );

	    VO_CODECBUFFER input;
	    memset(&input, 0, sizeof(input));
	    input.Buffer = (VO_PBYTE)frame_samples;
	    input.Length = 1024 * sizeof(int16_t);

	    stream->audio_encoder_api.SetInputData(stream->audio_encoder, &input);

	    uint8_t aac_output_buffer[2048];
	    VO_CODECBUFFER output;
	    memset(&output, 0, sizeof(output));
	    output.Buffer = (VO_PBYTE)aac_output_buffer;
	    output.Length = sizeof(aac_output_buffer);

	    VO_AUDIO_OUTPUTINFO outInfo;
	    memset(&outInfo, 0, sizeof(outInfo));
	    VO_S32 status = stream->audio_encoder_api.GetOutputData(
	      stream->audio_encoder,
	      &output,
	      &outInfo
	    );

	    if (status == VO_ERR_NONE && output.Length > 0) {
	      MP4E_put_sample(
	        stream->mp4_mux,
	        stream->audio_track_id,
	        aac_output_buffer,
	        output.Length,
	        1024,
	        MP4E_SAMPLE_DEFAULT
	      );
	    }
	  }
	}

	/**
	 * @brief ActiveStream constructor initializes default state.
	 */
	StreamRepositoryImpl::ActiveStream::ActiveStream()
		: fd(-1), width(0), height(0), pixel_format(0), texture(nullptr),
		  texture_registrar(nullptr), is_streaming(false), is_preview_paused(false),
		  rotation(0), mirror(false),
		  is_recording(false), is_recording_paused(false), audio_enabled(false), video_encoder(nullptr),
		  mp4_mux(nullptr), mp4_file(nullptr), frame_index(0), checked_sps(false), start_time_ms(0),
		  last_frame_time_ms(0), record_thread_running(false), audio_device_initialized(false), audio_encoder(nullptr),
		  audio_track_id(-1), image_stream_callback(nullptr) {
		memset(&mp4_writer, 0, sizeof(mp4_writer));
		memset(&audio_device, 0, sizeof(ma_device));
		memset(&audio_encoder_api, 0, sizeof(audio_encoder_api));
		memset(&audio_mem_operator, 0, sizeof(audio_mem_operator));
	}

	/**
	 * @brief ActiveStream destructor cleans up all resources.
	 */
	StreamRepositoryImpl::ActiveStream::~ActiveStream() {
		// Stop the capture thread.
		is_streaming = false;
		if (capture_thread.joinable()) {
			capture_thread.join();
		}

		// Stop the recording thread.
		if (record_thread_running) {
			record_thread_running = false;
			record_queue_cv.notify_all();
		}
		if (record_thread.joinable()) {
			record_thread.join();
		}

		// Clean up recording resources.
		{
			std::lock_guard<std::mutex> lock(record_mutex);
			if (is_recording) {
				is_recording = false;
			}
			if (audio_device_initialized) {
				ma_device_uninit(&audio_device);
				audio_device_initialized = false;
			}
			if (audio_encoder) {
				audio_encoder_api.Uninit(audio_encoder);
				audio_encoder = nullptr;
			}
			if (video_encoder) {
				video_encoder->Uninitialize();
				video_encoder.reset();
			}
			if (mp4_mux) {
				mp4_h26x_write_close(&mp4_writer);
				MP4E_close(mp4_mux);
				mp4_mux = nullptr;
			}
			if (mp4_file) {
				fclose(mp4_file);
				mp4_file = nullptr;
			}
		}

		// Clean up V4L2 resources.
		if (fd >= 0) {
			v4l2_buf_type type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
			ioctl(fd, VIDIOC_STREAMOFF, &type);

			for (auto &buf: buffers) {
				if (buf.start && buf.start != MAP_FAILED) {
					munmap(buf.start, buf.length);
				}
			}

			Drivers::V4L2::V4L2Driver::Close(fd);
		}
	}

	/**
	 * @brief Main capture loop running in a background thread.
	 *
	 * Continuously captures frames from the V4L2 device, converts them
	 * to RGBA format, updates the texture, and handles video encoding
	 * if recording is active.
	 */
	void StreamRepositoryImpl::ActiveStream::CaptureLoop() {
		int last_buf_index = -1;
		while (is_streaming) {
			// Dequeue a buffer.
			v4l2_buffer buf{};
			buf.type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
			buf.memory = V4L2_MEMORY_MMAP;

			// Wait for a frame with select.
			fd_set fds;
			FD_ZERO(&fds);
			FD_SET(fd, &fds);
			struct timeval tv{};
			tv.tv_sec = 0;
			tv.tv_usec = 100000; // 100ms timeout.

			int r = select(fd + 1, &fds, nullptr, nullptr, &tv);
			if (r <= 0) {
				continue;
			}

			if (ioctl(fd, VIDIOC_DQBUF, &buf) < 0) {
				continue;
			}

			uint8_t *raw_bytes = static_cast<uint8_t *>(buffers[buf.index].start);
			size_t raw_length = buf.bytesused;
			bool conversion_success = false;

			int64_t frame_start_ms = getCurrentTimeMs();

			bool is_swapped = (rotation == 90 || rotation == 270);
			uint32_t dst_width = is_swapped ? height : width;
			uint32_t dst_height = is_swapped ? width : height;

			// Check if any CPU vision processors or callbacks are active.
			bool is_processing_active = is_recording || image_stream_callback || motion_callback ||
			    virtual_sink.IsOpen() || (rotation != 0 || mirror) ||
			    is_night_vision_active || is_chroma_key_active || is_fisheye_correction_active ||
			    is_focus_peaking_active || is_zebra_stripes_active ||
			    is_osd_timestamp_active || (zoom_level != 1.0) || (compositor_layout != 0);

			bool dma_buf_success = false;

			if (!is_processing_active && !is_preview_paused) {
				int dma_fd = XCamera::Data::Drivers::V4L2::DmaBufManager::ExportDmaBuf(fd, buf.index);
				if (dma_fd >= 0) {
					x_camera_texture_set_dma_buf(texture, dma_fd, dst_width, dst_height, dst_width * 4, pixel_format);
					close(dma_fd);
					fl_texture_registrar_mark_texture_frame_available(texture_registrar, FL_TEXTURE(texture));
					dma_buf_success = true;
				}
			}

			if (!dma_buf_success) {
				// Clear the DMA-BUF descriptor to force CPU rendering fallback
				x_camera_texture_set_dma_buf(texture, -1, dst_width, dst_height, 0, 0);

				uint8_t *out_abgr = x_camera_texture_get_back_buffer(texture, dst_width, dst_height);

				if (rotation != 0 || mirror) {
					if (rotated_abgr_buffer.size() < width * height * 4) {
						rotated_abgr_buffer.resize(width * height * 4);
					}
					int conversion_res = ConvertToABGR(raw_bytes, raw_length, pixel_format,
													   width, height, rotated_abgr_buffer.data(), temp_conversion_buffer);
					if (conversion_res == 0) {
						conversion_success = true;

						libyuv::RotationMode mode = libyuv::kRotate0;
						if (rotation == 90) mode = libyuv::kRotate90;
						else if (rotation == 180) mode = libyuv::kRotate180;
						else if (rotation == 270) mode = libyuv::kRotate270;

						libyuv::ARGBRotate(rotated_abgr_buffer.data(), width * 4, out_abgr, dst_width * 4, width, height, mode);

						if (mirror) {
							if (temp_conversion_buffer.size() < dst_width * dst_height * 4) {
								temp_conversion_buffer.resize(dst_width * dst_height * 4);
							}
							::memcpy(temp_conversion_buffer.data(), out_abgr, dst_width * dst_height * 4);
							libyuv::ARGBMirror(temp_conversion_buffer.data(), dst_width * 4, out_abgr, dst_width * 4, dst_width, dst_height);
						}
					}
				} else {
					int conversion_res = ConvertToABGR(raw_bytes, raw_length, pixel_format,
													   width, height, out_abgr, temp_conversion_buffer);
					if (conversion_res == 0) {
						conversion_success = true;
					}
				}

				if (conversion_success) {
					// Handle video recording: Queue processed frame to background thread.
					if (is_recording) {
						std::lock_guard<std::mutex> lock(record_mutex);
						if (is_recording && !is_recording_paused && record_thread_running) {
							// Deep-copy the processed frame for the background encoder.
							std::vector<uint8_t> frame_copy(out_abgr, out_abgr + (dst_width * dst_height * 4));
							{
								std::lock_guard<std::mutex> q_lock(record_queue_mutex);
								if (record_queue.size() < 30) {
									record_queue.push(std::move(frame_copy));
								} else {
									dropped_frames_count++;
								}
							}
							record_queue_cv.notify_one();
						}
					}

					// Phase 5.3: SIMD Multi-Camera Compositor
					multi_cam_compositor.ProcessFrame(out_abgr, dst_width, dst_height);

					// Phase 5.2: Night-Vision CLAHE Auto-Contrast Equalization
					clahe_enhancer.ProcessFrame(out_abgr, dst_width, dst_height);

					// Phase 5.2: Pure C++ Chroma Key Green Screen Removal
					chroma_key_engine.ProcessFrame(out_abgr, dst_width, dst_height);

					// Phase 5.2: Lens Fisheye Undistortion Engine
					fisheye_corrector.ProcessFrame(out_abgr, dst_width, dst_height);

					// Phase 5.1: Digital Zoom & Pan Crop ROI
					zoom_engine.ProcessFrame(out_abgr, dst_width, dst_height);

					// Phase 5.1: Focus Peaking & Zebra Stripes Overlays
					assist_overlays.ProcessFrame(out_abgr, dst_width, dst_height);

					// Phase 5.1: OSD Watermark & Microsecond Timestamp Burn-In
					osd_compositor.ProcessFrame(out_abgr, dst_width, dst_height);

					// Update the texture if preview is not paused.
					if (!is_preview_paused) {
						x_camera_texture_swap_buffers(texture);
						fl_texture_registrar_mark_texture_frame_available(texture_registrar,
																		  FL_TEXTURE(texture));
					}

					// If image stream callback is registered, invoke it with the frame.
					if (image_stream_callback) {
						int64_t timestamp_us = static_cast<int64_t>(buf.timestamp.tv_sec) * 1000000 + buf.timestamp.tv_usec;
						if (timestamp_us == 0) {
							timestamp_us = std::chrono::duration_cast<std::chrono::microseconds>(
								std::chrono::steady_clock::now().time_since_epoch()).count();
						}
						image_stream_callback(out_abgr, dst_width, dst_height, timestamp_us, reinterpret_cast<uintptr_t>(out_abgr));
					}

					// Phase 4: Motion Detection Processing
					if (motion_callback) {
						double score = motion_detector.ProcessFrame(out_abgr, dst_width, dst_height);
						motion_callback(score);
					}

					// Phase 4: Virtual Camera Output Sink
					if (virtual_sink.IsOpen()) {
						virtual_sink.WriteFrame(out_abgr, dst_width, dst_height);
					}
				}
			}

			// Update metrics
			int64_t frame_end_ms = getCurrentTimeMs();
			current_latency_ms.store(static_cast<double>(frame_end_ms - frame_start_ms));

			fps_frame_count++;
			if (last_fps_calc_time_ms == 0) {
				last_fps_calc_time_ms = frame_end_ms;
			} else if (frame_end_ms - last_fps_calc_time_ms >= 1000) {
				double elapsed = static_cast<double>(frame_end_ms - last_fps_calc_time_ms) / 1000.0;
				current_fps.store(static_cast<double>(fps_frame_count) / elapsed);
				fps_frame_count = 0;
				last_fps_calc_time_ms = frame_end_ms;
			}

			// Queue the buffer back or hold it if using zero-copy DMA-BUF.
			if (dma_buf_success) {
				if (last_buf_index >= 0) {
					v4l2_buffer qbuf{};
					qbuf.type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
					qbuf.memory = V4L2_MEMORY_MMAP;
					qbuf.index = last_buf_index;
					ioctl(fd, VIDIOC_QBUF, &qbuf);
				}
				last_buf_index = buf.index;
			} else {
				ioctl(fd, VIDIOC_QBUF, &buf);
				if (last_buf_index >= 0) {
					v4l2_buffer qbuf{};
					qbuf.type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
					qbuf.memory = V4L2_MEMORY_MMAP;
					qbuf.index = last_buf_index;
					ioctl(fd, VIDIOC_QBUF, &qbuf);
					last_buf_index = -1;
				}
			}
		}
	}

	/**
	 * @brief Starts an H.264 video recording session to a file.
	 *
	 * @param textureId The target texture ID to record from.
	 * @param enableAudio Whether to capture and encode audio from the microphone.
	 *
	 * @return true if recording started successfully, false otherwise.
	 */
	bool StreamRepositoryImpl::StartRecording(int64_t textureId, bool enableAudio) {
		std::lock_guard<std::mutex> lock(streams_mutex_);
		auto it = active_streams_.find(textureId);
		if (it == active_streams_.end()) {
			return false;
		}

		ActiveStream *stream = it->second.get();
		std::lock_guard<std::mutex> record_lock(stream->record_mutex);

		if (stream->is_recording) {
			return false;
		}

		// Determine output file path.
		std::string actualPath = "/tmp/rec_" + std::to_string(getCurrentTimeMs()) + ".mp4";

		// Open output file.
		FILE *f = fopen(actualPath.c_str(), "wb+");
		if (!f) {
			g_warning("[XCamera] StartRecording: Failed to open file: %s",
			          actualPath.c_str());
			return false;
		}

		// Initialize dynamic Video Encoder based on system capabilities, falling back to software if hardware fails.
		XCamera::Data::Encoders::HardwareCodecType preferred = XCamera::Data::Encoders::HwVideoEncoder::DetectBestAvailableEncoder();
		std::unique_ptr<XCamera::Data::Encoders::HwVideoEncoder> enc;
		uint32_t target_bitrate = stream->width * stream->height * 4;

		if (preferred == XCamera::Data::Encoders::HardwareCodecType::VaApi) {
			enc = std::make_unique<XCamera::Data::Encoders::VaApiVideoEncoder>();
			if (!enc->Initialize(stream->width, stream->height, target_bitrate, 30)) {
				g_warning("[XCamera] StartRecording: VA-API failed to initialize. Falling back to Software encoder.");
				enc = std::make_unique<XCamera::Data::Encoders::SoftwareVideoEncoder>();
				if (!enc->Initialize(stream->width, stream->height, target_bitrate, 30)) {
					g_warning("[XCamera] StartRecording: Software fallback encoder also failed to initialize");
					fclose(f);
					return false;
				}
			}
		} else if (preferred == XCamera::Data::Encoders::HardwareCodecType::V4L2M2M) {
			enc = std::make_unique<XCamera::Data::Encoders::V4L2M2MVideoEncoder>();
			if (!enc->Initialize(stream->width, stream->height, target_bitrate, 30)) {
				g_warning("[XCamera] StartRecording: V4L2 M2M failed to initialize. Falling back to Software encoder.");
				enc = std::make_unique<XCamera::Data::Encoders::SoftwareVideoEncoder>();
				if (!enc->Initialize(stream->width, stream->height, target_bitrate, 30)) {
					g_warning("[XCamera] StartRecording: Software fallback encoder also failed to initialize");
					fclose(f);
					return false;
				}
			}
		} else {
			enc = std::make_unique<XCamera::Data::Encoders::SoftwareVideoEncoder>();
			if (!enc->Initialize(stream->width, stream->height, target_bitrate, 30)) {
				g_warning("[XCamera] StartRecording: Software encoder failed to initialize");
				fclose(f);
				return false;
			}
		}

		// Initialize minimp4 Muxer.
		MP4E_mux_t *mux = MP4E_open(0, 0, f, minimp4_write_callback);
		if (!mux) {
			g_warning("[XCamera] StartRecording: Failed to open minimp4 muxer");
			enc->Uninitialize();
			fclose(f);
			return false;
		}

		memset(&stream->mp4_writer, 0, sizeof(stream->mp4_writer));
		if (mp4_h26x_write_init(&stream->mp4_writer, mux, stream->width,
		                        stream->height, 0) != MP4E_STATUS_OK) {
			g_warning("[XCamera] StartRecording: Failed to initialize h264 track");
			MP4E_close(mux);
			enc->Uninitialize();
			fclose(f);
			return false;
		}

		stream->audio_enabled = enableAudio;

		if (enableAudio) {
			// Initialize vo-aacenc Audio Encoder.
			voGetAACEncAPI(&stream->audio_encoder_api);

			stream->audio_mem_operator.Alloc = myAlloc;
			stream->audio_mem_operator.Copy = myCopy;
			stream->audio_mem_operator.Free = myFree;
			stream->audio_mem_operator.Set = mySet;
			stream->audio_mem_operator.Check = myCheck;
			stream->audio_mem_operator.Compare = myCompare;
			stream->audio_mem_operator.Move = myMove;

			VO_CODEC_INIT_USERDATA user_data;
			user_data.memflag = VO_IMF_USERMEMOPERATOR;
			user_data.memData = &stream->audio_mem_operator;

			if (stream->audio_encoder_api.Init(&stream->audio_encoder, VO_AUDIO_CodingAAC, &user_data) != VO_ERR_NONE) {
				g_warning("[XCamera] StartRecording: Failed to initialize AAC audio encoder");
				MP4E_close(mux);
				enc->Uninitialize();
				fclose(f);
				return false;
			}

			// Set audio params
			AACENC_PARAM audio_params;
			memset(&audio_params, 0, sizeof(audio_params));
			audio_params.sampleRate = 44100;
			audio_params.bitRate = 64000;
			audio_params.nChannels = 1;
			audio_params.adtsUsed = 0; // Raw AAC inside MP4 container

			if (stream->audio_encoder_api.SetParam(stream->audio_encoder, VO_PID_AAC_ENCPARAM, &audio_params) != VO_ERR_NONE) {
				g_warning("[XCamera] StartRecording: Failed to set audio encoder parameters");
				stream->audio_encoder_api.Uninit(stream->audio_encoder);
				stream->audio_encoder = nullptr;
				MP4E_close(mux);
				enc->Uninitialize();
				fclose(f);
				return false;
			}

			// Add audio track to MP4
			MP4E_track_t audio_track;
			memset(&audio_track, 0, sizeof(audio_track));
			audio_track.track_media_kind = e_audio;
			audio_track.object_type_indication = MP4_OBJECT_TYPE_AUDIO_ISO_IEC_14496_3;
			audio_track.time_scale = 44100;
			audio_track.u.a.channelcount = 1;
			stream->audio_track_id = MP4E_add_track(mux, &audio_track);
			if (stream->audio_track_id < 0) {
				g_warning("[XCamera] StartRecording: Failed to add audio track to muxer");
				stream->audio_encoder_api.Uninit(stream->audio_encoder);
				stream->audio_encoder = nullptr;
				mp4_h26x_write_close(&stream->mp4_writer);
				MP4E_close(mux);
				enc->Uninitialize();
				fclose(f);
				return false;
			}

			// Set AAC Decoder Specific Info (AudioSpecificConfig) in track.
			// AAC-LC (2), 44100Hz index (4), Mono (1).
			uint8_t dsi[2];
			dsi[0] = (2 << 3) | (4 >> 1); // 0x12
			dsi[1] = ((4 & 1) << 7) | (1 << 3); // 0x08
			MP4E_set_dsi(mux, stream->audio_track_id, dsi, sizeof(dsi));

			// Initialize and start miniaudio capture device.
			ma_device_config device_config = ma_device_config_init(ma_device_type_capture);
			device_config.capture.format = ma_format_s16;
			device_config.capture.channels = 1;
			device_config.sampleRate = 44100;
			device_config.dataCallback = AudioCaptureCallback;
			device_config.pUserData = stream;

			if (ma_device_init(NULL, &device_config, &stream->audio_device) != MA_SUCCESS) {
				g_warning("[XCamera] StartRecording: Failed to initialize miniaudio capture device");
				stream->audio_encoder_api.Uninit(stream->audio_encoder);
				stream->audio_encoder = nullptr;
				mp4_h26x_write_close(&stream->mp4_writer);
				MP4E_close(mux);
				enc->Uninitialize();
				fclose(f);
				return false;
			}
			stream->audio_device_initialized = true;

			if (ma_device_start(&stream->audio_device) != MA_SUCCESS) {
				g_warning("[XCamera] StartRecording: Failed to start miniaudio capture device");
				ma_device_uninit(&stream->audio_device);
				stream->audio_device_initialized = false;
				stream->audio_encoder_api.Uninit(stream->audio_encoder);
				stream->audio_encoder = nullptr;
				mp4_h26x_write_close(&stream->mp4_writer);
				MP4E_close(mux);
				enc->Uninitialize();
				fclose(f);
				return false;
			}

			stream->audio_input_buffer.clear();
		} else {
			stream->audio_track_id = -1;
			stream->audio_device_initialized = false;
			stream->audio_encoder = nullptr;
		}

		// Store recording state.
		stream->record_file_path = actualPath;
		stream->mp4_file = f;
		stream->mp4_mux = mux;
		stream->video_encoder = std::move(enc);
		stream->frame_index = 0;
		stream->checked_sps = false;
		stream->start_time_ms = getCurrentTimeMs();
		stream->last_frame_time_ms = stream->start_time_ms;

		// Start background recording thread.
		stream->record_thread_running = true;
		while (!stream->record_queue.empty()) {
			stream->record_queue.pop();
		}
		stream->record_thread = std::thread(&StreamRepositoryImpl::ActiveStream::RecordLoop, stream);

		// Resize YUV buffers.
		stream->y_plane.resize(stream->width * stream->height);
		stream->u_plane.resize((stream->width / 2) * (stream->height / 2));
		stream->v_plane.resize((stream->width / 2) * (stream->height / 2));

		stream->is_recording = true;

		g_message("[XCamera] StartRecording: Recording started successfully. "
		          "Resolution: %dx%d, Output: %s",
		          stream->width, stream->height, actualPath.c_str());

		return true;
	}

	/**
	 * @brief Pauses the active video recording session.
	 *
	 * @param textureId The target texture ID of the recording session to pause.
	 */
	void StreamRepositoryImpl::PauseRecording(int64_t textureId) {
		std::lock_guard<std::mutex> lock(streams_mutex_);
		auto it = active_streams_.find(textureId);
		if (it == active_streams_.end()) {
			return;
		}

		ActiveStream *stream = it->second.get();
		std::lock_guard<std::mutex> record_lock(stream->record_mutex);

		if (!stream->is_recording) {
			return;
		}

		stream->is_recording_paused = true;
		g_message("[XCamera] PauseRecording: Recording paused successfully");
	}

	/**
	 * @brief Resumes a paused video recording session.
	 *
	 * @param textureId The target texture ID of the recording session to resume.
	 */
	void StreamRepositoryImpl::ResumeRecording(int64_t textureId) {
		std::lock_guard<std::mutex> lock(streams_mutex_);
		auto it = active_streams_.find(textureId);
		if (it == active_streams_.end()) {
			return;
		}

		ActiveStream *stream = it->second.get();
		std::lock_guard<std::mutex> record_lock(stream->record_mutex);

		if (!stream->is_recording) {
			return;
		}

		stream->last_frame_time_ms = getCurrentTimeMs();
		stream->is_recording_paused = false;
		g_message("[XCamera] ResumeRecording: Recording resumed successfully");
	}

	/**
	 * @brief Stops the active video recording session.
	 *
	 * @param textureId The target texture ID of the recording session to stop.
	 *
	 * @return The file path of the recorded video.
	 */
	std::string StreamRepositoryImpl::StopRecording(int64_t textureId) {
		std::lock_guard<std::mutex> lock(streams_mutex_);
		auto it = active_streams_.find(textureId);
		if (it == active_streams_.end()) {
			return "";
		}

		ActiveStream *stream = it->second.get();

		// Stop the recording thread first (without holding record_mutex to avoid deadlock).
		if (stream->record_thread_running) {
			stream->record_thread_running = false;
			stream->record_queue_cv.notify_all();
		}
		if (stream->record_thread.joinable()) {
			stream->record_thread.join();
		}

		std::lock_guard<std::mutex> record_lock(stream->record_mutex);

		if (!stream->is_recording) {
			return "";
		}

		stream->is_recording = false;
		std::string filePath = stream->record_file_path;

		// Stop and uninit miniaudio device.
		if (stream->audio_device_initialized) {
			ma_device_stop(&stream->audio_device);
			ma_device_uninit(&stream->audio_device);
			stream->audio_device_initialized = false;
		}

		// Uninit vo-aacenc audio encoder.
		if (stream->audio_encoder) {
			stream->audio_encoder_api.Uninit(stream->audio_encoder);
			stream->audio_encoder = nullptr;
		}

		// Clean up encoder.
		if (stream->video_encoder) {
			stream->video_encoder->Uninitialize();
			stream->video_encoder.reset();
		}

		// Clean up MP4 muxer.
		if (stream->mp4_mux) {
			mp4_h26x_write_close(&stream->mp4_writer);
			MP4E_close(stream->mp4_mux);
			stream->mp4_mux = nullptr;
		}

		// Close output file.
		if (stream->mp4_file) {
			fclose(stream->mp4_file);
			stream->mp4_file = nullptr;
		}

		g_message("[XCamera] StopRecording: Video saved to '%s'", filePath.c_str());
		return filePath;
	}

  /**
   * @brief Configures frame rotation and horizontal mirroring.
   *
   * @param textureId The target texture ID.
   * @param rotation Rotation in degrees (0, 90, 180, or 270).
   * @param mirror True to enable horizontal mirroring, false to disable.
   */
  void StreamRepositoryImpl::SetRotationAndMirror(int64_t textureId, int rotation, bool mirror) {
    std::lock_guard<std::mutex> lock(streams_mutex_);
    auto it = active_streams_.find(textureId);
    if (it != active_streams_.end()) {
      it->second->rotation = rotation;
      it->second->mirror = mirror;
    }
  }

  /**
   * @brief Stops the active video streaming session.
   *
   * @param textureId The target texture ID to stop streaming.
   */
  void StreamRepositoryImpl::StopStreaming(int64_t textureId) {
    std::lock_guard<std::mutex> lock(streams_mutex_);
    active_streams_.erase(textureId);
  }

  /**
   * @brief Retrieves performance statistics for the active stream.
   *
   * @param textureId The target texture ID.
   * @param outFps Output pointer to copy current FPS value.
   * @param outLatencyMs Output pointer to copy frame processing latency in ms.
   * @param outDropped Output pointer to copy total dropped frames count.
   * @return True if metrics were successfully read, false otherwise.
   */
  bool StreamRepositoryImpl::GetPerformanceMetrics(int64_t textureId, double* outFps, double* outLatencyMs, uint32_t* outDropped) {
    std::lock_guard<std::mutex> lock(streams_mutex_);
    auto it = active_streams_.find(textureId);
    if (it != active_streams_.end()) {
      if (outFps) *outFps = it->second->current_fps.load();
      if (outLatencyMs) *outLatencyMs = it->second->current_latency_ms.load();
      if (outDropped) *outDropped = it->second->dropped_frames_count.load();
      return true;
    }
    return false;
  }

  /**
   * @brief Saves circular pre-roll video buffer to a specified output file path.
   *
   * @param textureId The target texture ID.
   * @param outputPath Output path to save the pre-roll MP4 file.
   * @param durationSeconds Duration of video to save in seconds.
   * @return Path to the saved video file or empty string on failure.
   */
  std::string StreamRepositoryImpl::SavePreRollVideo(int64_t textureId, const std::string& outputPath, uint32_t durationSeconds) {
    std::lock_guard<std::mutex> lock(streams_mutex_);
    auto it = active_streams_.find(textureId);
    if (it == active_streams_.end()) {
      return "";
    }

    auto frames = it->second->pre_roll_buffer.GetPreRollFrames(durationSeconds);
    if (frames.empty()) {
      return "";
    }

    FILE* f = fopen(outputPath.c_str(), "wb");
    if (!f) return "";

    MP4E_mux_t* mux = MP4E_open(0, 0, f, [](int64_t offset, const void* buffer, size_t size, void* token) -> int {
      FILE* f_ptr = static_cast<FILE*>(token);
      fseek(f_ptr, static_cast<long>(offset), SEEK_SET);
      return fwrite(buffer, 1, size, f_ptr) == size ? 0 : -1;
    });

    if (!mux) {
      fclose(f);
      return "";
    }

    mp4_h26x_writer_t writer;
    mp4_h26x_write_init(&writer, mux, it->second->width, it->second->height, 0);

    int64_t prev_ts = frames.front().timestamp_ms;
    for (const auto& frame : frames) {
      int64_t delta = frame.timestamp_ms - prev_ts;
      if (delta <= 0) delta = 33;
      prev_ts = frame.timestamp_ms;

      unsigned duration_90khz = static_cast<unsigned>(delta * 90);
      mp4_h26x_write_nal(&writer, frame.nalu_data.data(), frame.nalu_data.size(), duration_90khz);
    }

    MP4E_close(mux);
    fclose(f);

    g_message("[XCamera] SavePreRollVideo: Saved %zu pre-roll frames to '%s'", frames.size(), outputPath.c_str());
    return outputPath;
  }

  /**
   * @brief Starts real-time pixel differencing motion detection.
   *
   * @param textureId The target texture ID.
   * @param threshold Sensitivity threshold between 1 and 255.
   * @param callback Callback function invoked with the calculated motion score.
   */
  void StreamRepositoryImpl::StartMotionDetection(int64_t textureId, uint8_t threshold, std::function<void(double motionScore)> callback) {
    std::lock_guard<std::mutex> lock(streams_mutex_);
    auto it = active_streams_.find(textureId);
    if (it != active_streams_.end()) {
      it->second->motion_detector.SetThreshold(threshold);
      it->second->motion_callback = callback;
      it->second->is_motion_detection_active = true;
    }
  }

  /**
   * @brief Stops motion detection for the active stream.
   *
   * @param textureId The target texture ID.
   */
  void StreamRepositoryImpl::StopMotionDetection(int64_t textureId) {
    std::lock_guard<std::mutex> lock(streams_mutex_);
    auto it = active_streams_.find(textureId);
    if (it != active_streams_.end()) {
      it->second->motion_callback = nullptr;
      it->second->motion_detector.Reset();
      it->second->is_motion_detection_active = false;
    }
  }

  /**
   * @brief Initializes and starts streaming frame data to a V4L2 loopback virtual camera sink.
   *
   * @param textureId The target texture ID.
   * @param deviceNode The file path of the V4L2 loopback sink node (e.g. "/dev/video2").
   * @return True if virtual camera started successfully, false otherwise.
   */
  bool StreamRepositoryImpl::StartVirtualCamera(int64_t textureId, const std::string& deviceNode) {
    std::lock_guard<std::mutex> lock(streams_mutex_);
    auto it = active_streams_.find(textureId);
    if (it != active_streams_.end()) {
      return it->second->virtual_sink.Open(deviceNode, it->second->width, it->second->height);
    }
    return false;
  }

  /**
   * @brief Stops virtual camera sink streaming.
   *
   * @param textureId The target texture ID.
   */
  void StreamRepositoryImpl::StopVirtualCamera(int64_t textureId) {
    std::lock_guard<std::mutex> lock(streams_mutex_);
    auto it = active_streams_.find(textureId);
    if (it != active_streams_.end()) {
      it->second->virtual_sink.Close();
    }
  }

  /**
   * @brief Sets watermark configuration parameters.
   *
   * @param textureId The target texture ID.
   * @param text Text to display as a watermark overlay.
   * @param enableTimestamp True to burn timestamp, false to disable.
   */
  void StreamRepositoryImpl::SetWatermarkConfig(int64_t textureId, const std::string& text, bool enableTimestamp) {
    std::lock_guard<std::mutex> lock(streams_mutex_);
    auto it = active_streams_.find(textureId);
    if (it != active_streams_.end()) {
      it->second->osd_compositor.SetWatermarkText(text);
      it->second->osd_compositor.SetEnableTimestamp(enableTimestamp);
      it->second->is_osd_timestamp_active = enableTimestamp;
    }
  }

  /**
   * @brief Configures digital zoom level and pan offsets.
   *
   * @param textureId The target texture ID.
   * @param zoom Zoom multiplier level (1.0x to 8.0x).
   * @param panX Horizontal pan offset from -1.0 to 1.0.
   * @param panY Vertical pan offset from -1.0 to 1.0.
   */
  void StreamRepositoryImpl::SetDigitalZoom(int64_t textureId, double zoom, double panX, double panY) {
    std::lock_guard<std::mutex> lock(streams_mutex_);
    auto it = active_streams_.find(textureId);
    if (it != active_streams_.end()) {
      it->second->zoom_engine.SetZoomLevel(zoom);
      it->second->zoom_engine.SetPanOffset(panX, panY);
      it->second->zoom_level = zoom;
    }
  }

  /**
   * @brief Configures real-time camera assist overlays (Focus Peaking / Zebra Stripes).
   *
   * @param textureId The target texture ID.
   * @param focusPeaking True to draw focus peaking cyan outlines.
   * @param zebraStripes True to overlay moving diagonal stripes on overexposed pixels.
   */
  void StreamRepositoryImpl::SetCameraAssistOverlays(int64_t textureId, bool focusPeaking, bool zebraStripes) {
    std::lock_guard<std::mutex> lock(streams_mutex_);
    auto it = active_streams_.find(textureId);
    if (it != active_streams_.end()) {
      it->second->assist_overlays.SetEnableFocusPeaking(focusPeaking);
      it->second->assist_overlays.SetEnableZebraStripes(zebraStripes);
      it->second->is_focus_peaking_active = focusPeaking;
      it->second->is_zebra_stripes_active = zebraStripes;
    }
  }

  /**
   * @brief Configures night-vision contrast enhancement filter.
   *
   * @param textureId The target texture ID.
   * @param enable True to activate ClaheEnhancer night vision, false to deactivate.
   */
  void StreamRepositoryImpl::SetNightVision(int64_t textureId, bool enable) {
    std::lock_guard<std::mutex> lock(streams_mutex_);
    auto it = active_streams_.find(textureId);
    if (it != active_streams_.end()) {
      it->second->clahe_enhancer.SetEnableNightVision(enable);
      it->second->is_night_vision_active = enable;
    }
  }

  /**
   * @brief Configures chroma key green screen background removal filter.
   *
   * @param textureId The target texture ID.
   * @param enable True to replace green pixels with transparency, false to disable.
   */
  void StreamRepositoryImpl::SetChromaKey(int64_t textureId, bool enable) {
    std::lock_guard<std::mutex> lock(streams_mutex_);
    auto it = active_streams_.find(textureId);
    if (it != active_streams_.end()) {
      it->second->chroma_key_engine.SetEnableChromaKey(enable);
      it->second->is_chroma_key_active = enable;
    }
  }

  /**
   * @brief Configures radial barrel distortion correction.
   *
   * @param textureId The target texture ID.
   * @param enable True to undistort wide angle lens barrel curved lines, false to disable.
   */
  void StreamRepositoryImpl::SetFisheyeCorrection(int64_t textureId, bool enable) {
    std::lock_guard<std::mutex> lock(streams_mutex_);
    auto it = active_streams_.find(textureId);
    if (it != active_streams_.end()) {
      it->second->fisheye_corrector.SetEnableFisheyeCorrection(enable);
      it->second->is_fisheye_correction_active = enable;
    }
  }



  /**
   * @brief Exports V4L2 buffer file descriptor (DMA-BUF) for external zero-copy sharing.
   *
   * @param textureId The target texture ID.
   * @param bufferIndex V4L2 queue index of the buffer to export.
   * @return Exported file descriptor >= 0, or -1 on failure.
   */
  int StreamRepositoryImpl::ExportDmaBuf(int64_t textureId, uint32_t bufferIndex) {
    std::lock_guard<std::mutex> lock(streams_mutex_);
    auto it = active_streams_.find(textureId);
    if (it != active_streams_.end()) {
      return XCamera::Data::Drivers::V4L2::DmaBufManager::ExportDmaBuf(it->second->fd, bufferIndex);
    }
    return -1;
  }

	/**
	 * @brief Background thread video recording loop.
	 *
	 * Continuously dequeues captured video frames, encodes them to H.264
	 * using the active hardware or software encoder, and writes them to the MP4 file.
	 */
	void StreamRepositoryImpl::ActiveStream::RecordLoop() {
		g_message("[XCamera] RecordLoop: Background recording thread started.");

		while (record_thread_running) {
			std::vector<uint8_t> frame;

			// Dequeue a frame from the queue with cv wait
			{
				std::unique_lock<std::mutex> lock(record_queue_mutex);
				record_queue_cv.wait(lock, [this]() {
					return !record_thread_running || !record_queue.empty();
				});

				if (!record_thread_running && record_queue.empty()) {
					break;
				}

				if (!record_queue.empty()) {
					frame = std::move(record_queue.front());
					record_queue.pop();
				}
			}

			if (frame.empty()) {
				continue;
			}

			// Encode the frame using the hardware/software encoder
			std::vector<uint8_t> nalu_data;
			bool is_keyframe = false;

			bool encode_success = false;
			if (video_encoder) {
				encode_success = video_encoder->EncodeFrame(frame.data(), nalu_data, is_keyframe);
			}

			// Verify if the hardware encoder output actually contains the necessary H.264 SPS (type 7) headers.
			// If not, force software fallback so we can write a valid video stream.
			if (!checked_sps && encode_success && !nalu_data.empty() && 
			    dynamic_cast<XCamera::Data::Encoders::SoftwareVideoEncoder*>(video_encoder.get()) == nullptr) {
				bool has_sps = false;
				for (size_t i = 0; i + 4 < nalu_data.size(); ++i) {
					if (nalu_data[i] == 0 && nalu_data[i+1] == 0 && nalu_data[i+2] == 0 && nalu_data[i+3] == 1) {
						int nal_type = nalu_data[i+4] & 0x1F;
						if (nal_type == 7) {
							has_sps = true;
							break;
						}
					} else if (nalu_data[i] == 0 && nalu_data[i+1] == 0 && nalu_data[i+2] == 1) {
						int nal_type = nalu_data[i+3] & 0x1F;
						if (nal_type == 7) {
							has_sps = true;
							break;
						}
					}
				}
				checked_sps = true;
				if (!has_sps) {
					g_warning("[XCamera] RecordLoop: Hardware encoder did not produce H.264 SPS header. Falling back to Software encoder.");
					encode_success = false;
				}
			}

			// If the encoder failed or produced an empty bitstream, dynamically fall back to the Software encoder.
			if ((!encode_success || nalu_data.empty()) && video_encoder &&
			    dynamic_cast<XCamera::Data::Encoders::SoftwareVideoEncoder*>(video_encoder.get()) == nullptr) {
				g_warning("[XCamera] RecordLoop: Encoder failed to produce frames. Falling back to Software encoder.");
				video_encoder->Uninitialize();

				auto sw_enc = std::make_unique<XCamera::Data::Encoders::SoftwareVideoEncoder>();
				uint32_t target_bitrate = width * height * 4;
				if (sw_enc->Initialize(width, height, target_bitrate, 30)) {
					video_encoder = std::move(sw_enc);
					encode_success = video_encoder->EncodeFrame(frame.data(), nalu_data, is_keyframe);
				} else {
					g_warning("[XCamera] RecordLoop: Software fallback encoder also failed to initialize.");
				}
			}

			if (encode_success && !nalu_data.empty()) {
					int64_t current_time_ms = getCurrentTimeMs();
					
					// Push to pre-roll ring buffer
					pre_roll_buffer.PushFrame(current_time_ms, is_keyframe, nalu_data.data(), nalu_data.size());

					// Write to MP4 file via minimp4 muxer
					std::lock_guard<std::mutex> lock(record_mutex);
					if (is_recording && !is_recording_paused && mp4_mux) {
						// Calculate frame duration
						int64_t delta_ms = current_time_ms - last_frame_time_ms;
						if (delta_ms <= 0) {
							delta_ms = 1;
						}
						last_frame_time_ms = current_time_ms;
						unsigned frame_duration_90khz = static_cast<unsigned>(delta_ms * 90);

						mp4_h26x_write_nal(&mp4_writer, nalu_data.data(), nalu_data.size(), frame_duration_90khz);
						
						if (frame_index % 60 == 0) {
							g_message("[XCamera] Background EncodeFrame: index=%u, isKeyFrame=%d, bytes=%zu",
							          frame_index, is_keyframe, nalu_data.size());
						}
						frame_index++;
					}
				}
			}

		g_message("[XCamera] RecordLoop: Background recording thread stopped.");
	}
} // namespace XCamera::Data::Repositories
