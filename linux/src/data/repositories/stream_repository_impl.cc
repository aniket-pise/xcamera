// linux/src/data/repositories/stream_repository_impl.cc

#include <fcntl.h>
#include <flutter_linux/flutter_linux.h>
#include <libyuv.h>
#include <linux/videodev2.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <sys/select.h>
#include <unistd.h>

#include "../../../src/data/drivers/v4l2/v4l2_driver.h"
#include "../../../src/presentation/texture/camera_texture.h"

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
		int fd = Drivers::V4L2::V4l2Driver::Open(deviceNode.c_str());
		if (fd < 0) {
			return false;
		}

		// Set video format.
		v4l2_format fmt{};
		fmt.type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
		fmt.fmt.pix.width = width;
		fmt.fmt.pix.height = height;
		fmt.fmt.pix.pixelformat = pixelFormat;
		fmt.fmt.pix.field = V4L2_FIELD_NONE;

		if (ioctl(fd, VIDIOC_S_FMT, &fmt) < 0) {
			if (ioctl(fd, VIDIOC_G_FMT, &fmt) < 0) {
				Drivers::V4L2::V4l2Driver::Close(fd);
				return false;
			}
		}

		// Request memory-mapped buffers.
		v4l2_requestbuffers req{};
		req.count = 4;
		req.type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
		req.memory = V4L2_MEMORY_MMAP;

		if (ioctl(fd, VIDIOC_REQBUFS, &req) < 0) {
			Drivers::V4L2::V4l2Driver::Close(fd);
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
				Drivers::V4L2::V4l2Driver::Close(fd);
				return false;
			}

			buffers[i].length = buf.length;
			buffers[i].start = mmap(nullptr, buf.length, PROT_READ | PROT_WRITE,
			                        MAP_SHARED, fd, buf.m.offset);

			if (buffers[i].start == MAP_FAILED) {
				for (uint32_t j = 0; j < i; ++j) {
					munmap(buffers[j].start, buffers[j].length);
				}
				Drivers::V4L2::V4l2Driver::Close(fd);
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
				Drivers::V4L2::V4l2Driver::Close(fd);
				return false;
			}
		}

		// Start streaming.
		v4l2_buf_type type = V4L2_BUF_TYPE_VIDEO_CAPTURE;
		if (ioctl(fd, VIDIOC_STREAMON, &type) < 0) {
			for (auto &b: buffers) {
				munmap(b.start, b.length);
			}
			Drivers::V4L2::V4l2Driver::Close(fd);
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
		std::function<void(const uint8_t * bytes, uint32_t width, uint32_t height)> callback
	) {
		// Lock the streams mutex for thread-safe access.
		std::lock_guard<std::mutex> lock(streams_mutex_);

		// Find the active stream associated with the texture ID.
		auto it = active_streams_.find(textureId);
		if (it != active_streams_.end()) {
			// Store the callback for use in the capture loop.
			it->second->image_stream_callback = callback;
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
		  is_recording(false), is_recording_paused(false), audio_enabled(false), encoder(nullptr),
		  mp4_mux(nullptr), mp4_file(nullptr), frame_index(0), start_time_ms(0),
		  last_frame_time_ms(0), audio_device_initialized(false), audio_encoder(nullptr),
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
			if (encoder) {
				encoder->Uninitialize();
				WelsDestroySVCEncoder(encoder);
				encoder = nullptr;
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

			Drivers::V4L2::V4l2Driver::Close(fd);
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

			uint8_t *out_abgr = x_camera_texture_get_back_buffer(texture, width, height);

			int conversion_res = ConvertToABGR(raw_bytes, raw_length, pixel_format,
			                                   width, height, out_abgr, temp_conversion_buffer);

			// If conversion succeeded, process the frame.
			if (conversion_res == 0) {
				conversion_success = true;

				// Handle video recording if active.
				if (is_recording) {
					std::lock_guard<std::mutex> lock(record_mutex);
					if (is_recording && !is_recording_paused && encoder) {
						// Convert ABGR to I420 for encoding.
						libyuv::ABGRToI420(out_abgr, width * 4, y_plane.data(),
						                   width, u_plane.data(), width / 2, v_plane.data(),
						                   width / 2, width, height);

						// Encode the frame.
						SSourcePicture pic{};
						pic.iPicWidth = width;
						pic.iPicHeight = height;
						pic.iColorFormat = videoFormatI420;
						pic.iStride[0] = width;
						pic.iStride[1] = width / 2;
						pic.iStride[2] = width / 2;
						pic.pData[0] = y_plane.data();
						pic.pData[1] = u_plane.data();
						pic.pData[2] = v_plane.data();

						SFrameBSInfo info{};
						int encode_res = encoder->EncodeFrame(&pic, &info);
						if (encode_res == 0) {
							// Log every 60th frame.
							if (frame_index % 60 == 0) {
								g_message(
									"[XCamera] EncodeFrame: index=%u, frameType=%d, layers=%d",
									frame_index, info.eFrameType, info.iLayerNum);
							}
							frame_index++;

							// Calculate frame duration.
							int64_t current_time_ms = getCurrentTimeMs();
							int64_t delta_ms = current_time_ms - last_frame_time_ms;
							if (delta_ms <= 0) {
								delta_ms = 1;
							}
							last_frame_time_ms = current_time_ms;
							unsigned frame_duration_90khz =
									static_cast<unsigned>(delta_ms * 90);

							// Write encoded data to MP4.
							for (int i = 0; i < info.iLayerNum; ++i) {
								SLayerBSInfo &layer = info.sLayerInfo[i];
								int layer_len = 0;
								for (int j = 0; j < layer.iNalCount; ++j) {
									layer_len += layer.pNalLengthInByte[j];
								}
								if (layer_len > 0) {
									mp4_h26x_write_nal(&mp4_writer, layer.pBsBuf, layer_len,
									                   frame_duration_90khz);
								}
							}
						} else {
							g_warning("[XCamera] EncodeFrame failed: res=%d", encode_res);
						}
					}
				}
			}

			// Update the texture if conversion succeeded and preview is not paused.
			if (conversion_success && !is_preview_paused) {
				x_camera_texture_swap_buffers(texture);
				fl_texture_registrar_mark_texture_frame_available(texture_registrar,
				                                                  FL_TEXTURE(texture));
			}

			// If image stream callback is registered, invoke it with the frame.
			if (conversion_success && image_stream_callback) {
				image_stream_callback(out_abgr, width, height);
			}

			// Queue the buffer back.
			ioctl(fd, VIDIOC_QBUF, &buf);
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

		// Initialize OpenH264 Encoder.
		ISVCEncoder *enc = nullptr;
		if (WelsCreateSVCEncoder(&enc) != 0 || enc == nullptr) {
			g_warning("[XCamera] StartRecording: Failed to create SVC encoder");
			fclose(f);
			return false;
		}

		SEncParamBase param;
		memset(&param, 0, sizeof(SEncParamBase));
		param.iUsageType = CAMERA_VIDEO_REAL_TIME;
		param.iRCMode = RC_BITRATE_MODE;
		param.iPicWidth = stream->width;
		param.iPicHeight = stream->height;
		param.iTargetBitrate = stream->width * stream->height * 4;
		param.fMaxFrameRate = 30.0f;

		if (enc->Initialize(&param) != 0) {
			g_warning("[XCamera] StartRecording: Failed to initialize SVC encoder");
			WelsDestroySVCEncoder(enc);
			fclose(f);
			return false;
		}

		// Initialize minimp4 Muxer.
		MP4E_mux_t *mux = MP4E_open(0, 0, f, minimp4_write_callback);
		if (!mux) {
			g_warning("[XCamera] StartRecording: Failed to open minimp4 muxer");
			enc->Uninitialize();
			WelsDestroySVCEncoder(enc);
			fclose(f);
			return false;
		}

		memset(&stream->mp4_writer, 0, sizeof(stream->mp4_writer));
		if (mp4_h26x_write_init(&stream->mp4_writer, mux, stream->width,
		                        stream->height, 0) != MP4E_STATUS_OK) {
			g_warning("[XCamera] StartRecording: Failed to initialize h264 track");
			MP4E_close(mux);
			enc->Uninitialize();
			WelsDestroySVCEncoder(enc);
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
				mp4_h26x_write_close(&stream->mp4_writer);
				MP4E_close(mux);
				enc->Uninitialize();
				WelsDestroySVCEncoder(enc);
				fclose(f);
				return false;
			}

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
				mp4_h26x_write_close(&stream->mp4_writer);
				MP4E_close(mux);
				enc->Uninitialize();
				WelsDestroySVCEncoder(enc);
				fclose(f);
				return false;
			}

			// Add Audio Track to minimp4 Muxer.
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
				WelsDestroySVCEncoder(enc);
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
				WelsDestroySVCEncoder(enc);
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
				WelsDestroySVCEncoder(enc);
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
		stream->encoder = enc;
		stream->frame_index = 0;
		stream->start_time_ms = getCurrentTimeMs();
		stream->last_frame_time_ms = stream->start_time_ms;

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
		if (stream->encoder) {
			stream->encoder->Uninitialize();
			WelsDestroySVCEncoder(stream->encoder);
			stream->encoder = nullptr;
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

		g_message(
			"[XCamera] StopRecording: Recording stopped successfully. Output: %s",
			filePath.c_str());

		return filePath;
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
} // namespace XCamera::Data::Repositories
