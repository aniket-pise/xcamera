// linux/src/data/models/circular_mp4_buffer.cc

#include "circular_mp4_buffer.h"

namespace XCamera::Data::Models {
  /**
   * @brief Constructs a CircularMp4Buffer with the specified duration.
   *
   * @param max_duration_seconds The maximum duration of the buffer in seconds.
   */
  CircularMp4Buffer::CircularMp4Buffer(
    size_t max_duration_seconds
  ) : max_duration_ms_(max_duration_seconds * 1000) {}

  /**
   * @brief Pushes a newly encoded H.264 NAL unit into the circular buffer.
   *
   * This method adds a new encoded frame to the buffer and automatically
   * evicts old frames if the buffer exceeds its maximum duration.
   *
   * @param timestamp_ms The frame timestamp in milliseconds.
   * @param is_keyframe Whether the frame is a keyframe (I-frame).
   * @param data Pointer to the encoded NAL unit data.
   * @param size The size of the NAL unit data in bytes.
   */
  void CircularMp4Buffer::PushFrame(
    int64_t timestamp_ms,
    bool is_keyframe,
    const uint8_t* data,
    size_t size
  ) {
    // Lock the mutex for thread-safe access.
    std::lock_guard<std::mutex> lock(mutex_);

    // Create and populate the frame structure.
    EncodedNaluFrame frame;
    frame.timestamp_ms = timestamp_ms;
    frame.is_keyframe = is_keyframe;
    frame.nalu_data.assign(data, data + size);

    // Add the frame to the buffer and evict old frames.
    buffer_.push_back(std::move(frame));
    EvictOldFrames();
  }

  /**
   * @brief Evicts old frames that exceed the maximum buffer duration.
   *
   * This method removes frames from the front of the buffer until the
   * total duration falls within the configured maximum.
   */
  void CircularMp4Buffer::EvictOldFrames() {
    if (buffer_.empty()) return;

    // Get the timestamp of the most recent frame.
    int64_t latest_ts = buffer_.back().timestamp_ms;

    // Remove frames from the front until the buffer duration is within limits.
    while (buffer_.size() > 1 && (latest_ts - buffer_.front().timestamp_ms) > static_cast<int64_t>(max_duration_ms_)) {
      buffer_.pop_front();
    }
  }

  /**
   * @brief Retrieves frames covering the last `duration_seconds`.
   *
   * This method returns all frames within the specified duration, starting
   * from the closest preceding keyframe to ensure valid MP4 decoding.
   *
   * @param duration_seconds The duration of frames to retrieve in seconds.
   *
   * @return A vector of EncodedNaluFrame objects representing the
   *         requested pre-roll footage.
   */
  std::vector<EncodedNaluFrame> CircularMp4Buffer::GetPreRollFrames(size_t duration_seconds) {
    // Lock the mutex for thread-safe access.
    std::lock_guard<std::mutex> lock(mutex_);

    // Return empty vector if the buffer is empty.
    if (buffer_.empty()) return {};

    // Calculate the target start timestamp.
    int64_t latest_ts = buffer_.back().timestamp_ms;
    int64_t target_start_ts = latest_ts - static_cast<int64_t>(duration_seconds * 1000);

    // Find the first frame at or after the target start timestamp.
    size_t start_idx = 0;
    for (size_t i = 0; i < buffer_.size(); ++i) {
      if (buffer_[i].timestamp_ms >= target_start_ts) {
        start_idx = i;
        break;
      }
    }

    // Rewind to the nearest preceding keyframe to ensure valid MP4 decoding.
    // This ensures the output video can be properly decoded from the start.
    while (start_idx > 0 && !buffer_[start_idx].is_keyframe) {
      --start_idx;
    }

    // Build the result vector with frames from start_idx to the end.
    std::vector<EncodedNaluFrame> result;
    result.reserve(buffer_.size() - start_idx);
    for (size_t i = start_idx; i < buffer_.size(); ++i) {
      result.push_back(buffer_[i]);
    }

    return result;
  }

  /**
   * @brief Clears all buffered frames.
   *
   * This method empties the buffer, removing all stored frames.
   */
  void CircularMp4Buffer::Clear() {
    std::lock_guard<std::mutex> lock(mutex_);
    buffer_.clear();
  }
} // namespace XCamera::Data::Models
