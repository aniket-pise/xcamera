// linux/src/data/processors/effects/chroma_key_engine.h

#ifndef XCAMERA_DATA_PROCESSORS_CHROMA_KEY_ENGINE_H_
#define XCAMERA_DATA_PROCESSORS_CHROMA_KEY_ENGINE_H_

#include <cstdint>

namespace XCamera::Data::Processors::Effects {
  /**
   * @brief Fast C++ green screen chroma key background removal engine.
   *
   * Analyzes pixel color components to identify green pixels based on threshold heuristics
   * and marks them transparent (alpha = 0) in-place.
   */
  class ChromaKeyEngine {
    public:
      /**
       * @brief Default constructor.
       */
      ChromaKeyEngine() = default;

      /**
       * @brief Default destructor.
       */
      ~ChromaKeyEngine() = default;

      /**
       * @brief Enables or disables the chroma key background removal filter.
       *
       * @param enable True to enable chroma keying, false to disable.
       */
      void SetEnableChromaKey(bool enable);

      /**
       * @brief Processes an ABGR frame in-place, keying out green screen pixels to transparent black.
       *
       * @param abgr_data Pointer to the raw ABGR frame bytes.
       * @param width Width of the video frame.
       * @param height Height of the video frame.
       */
      void ProcessFrame(uint8_t* abgr_data, uint32_t width, uint32_t height);

    private:
      bool enable_chroma_key_{false}; ///< Flag indicating whether chroma keying filter is enabled.
  };
} // namespace XCamera::Data::Processors::Effects

#endif // XCAMERA_DATA_PROCESSORS_CHROMA_KEY_ENGINE_H_
