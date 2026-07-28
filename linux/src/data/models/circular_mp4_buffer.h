// linux/src/data/models/circular_mp4_buffer.h

#ifndef XCAMERA_DATA_REPOSITORIES_CIRCULAR_MP4_BUFFER_H_
#define XCAMERA_DATA_REPOSITORIES_CIRCULAR_MP4_BUFFER_H_

#include <cstdint>
#include <deque>
#include <mutex>
#include <vector>

namespace XCamera::Data::Models {
  /**
   * @brief Represents an encoded H.264 NAL unit frame in the circular buffer.
   *
   * This structure holds a single encoded video frame along with its
   * timestamp and keyframe status.
   */
  struct EncodedNaluFrame {
    int64_t timestamp_ms;              ///< Frame timestamp in milliseconds.
    bool is_keyframe;                  ///< Whether this frame is a keyframe (I-frame).
    std::vector<uint8_t> nalu_data;    ///< Encoded H.264 NAL unit data.
  };

  /**
   * @brief In-memory circular ring buffer holding H.264 encoded NAL units
   *        for pre-event incident recording.
   *
   * This buffer maintains a fixed-duration sliding window of encoded video
   * frames in memory. It enables pre-roll recording, where video is continuously
   * buffered and can be saved retroactively when an event occurs.
   *
   * Key features:
   * - Fixed-duration sliding window (default: 30 seconds)
   * - Thread-safe with mutex protection
   * - Automatic eviction of old frames
   * - Frame retrieval starting from the nearest keyframe
   *
   * Typical use cases:
   * - Security camera event recording (save footage before an event)
   * - Sports replay (keep the last X seconds of action)
   * - Dashcam recording (save pre-accident footage)
   */
  class CircularMp4Buffer {
    public:
      /**
       * @brief Constructs a CircularMp4Buffer with the specified duration.
       *
       * @param max_duration_seconds The maximum duration of the buffer in seconds.
       *                             Defaults to 30 seconds.
       */
      explicit CircularMp4Buffer(size_t max_duration_seconds = 30);

      /**
       * @brief Default destructor.
       */
      ~CircularMp4Buffer() = default;

      /**
       * @brief Pushes a newly encoded H.264 NAL unit into the circular buffer.
       *
       * This method adds a new encoded frame to the buffer. If the buffer
       * exceeds its maximum duration, old frames are automatically evicted.
       *
       * @param timestamp_ms The frame timestamp in milliseconds.
       * @param is_keyframe Whether the frame is a keyframe (I-frame).
       * @param data Pointer to the encoded NAL unit data.
       * @param size The size of the NAL unit data in bytes.
       */
      void PushFrame(
        int64_t timestamp_ms,
        bool is_keyframe,
        const uint8_t* data,
        size_t size
      );

      /**
       * @brief Retrieves frames covering the last `duration_seconds`.
       *
       * This method returns all frames within the specified duration. The
       * returned frames start at the closest preceding IDR keyframe to
       * preserve valid MP4 decoding.
       *
       * @param duration_seconds The duration of frames to retrieve in seconds.
       *
       * @return A vector of EncodedNaluFrame objects representing the
       *         requested pre-roll footage.
       */
      std::vector<EncodedNaluFrame> GetPreRollFrames(size_t duration_seconds);

      /**
       * @brief Clears all buffered frames.
       *
       * This method empties the buffer, removing all stored frames.
       * Useful when resetting the recording session.
       */
      void Clear();

    private:
      /**
       * @brief Evicts old frames that exceed the maximum buffer duration.
       *
       * This method removes frames from the front of the buffer until the
       * total duration falls within the configured maximum.
       */
      void EvictOldFrames();

      size_t max_duration_ms_;                          ///< Maximum buffer duration in milliseconds.
      std::deque<EncodedNaluFrame> buffer_;             ///< Circular buffer storing encoded frames.
      std::mutex mutex_;                                ///< Mutex for thread-safe access.
  };
} // namespace XCamera::Data::Models

#endif // XCAMERA_DATA_REPOSITORIES_CIRCULAR_MP4_BUFFER_H_
