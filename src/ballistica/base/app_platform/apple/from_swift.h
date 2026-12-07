// Released under the MIT License. See LICENSE for details.

#ifndef BALLISTICA_BASE_APP_PLATFORM_APPLE_FROM_SWIFT_H_
#define BALLISTICA_BASE_APP_PLATFORM_APPLE_FROM_SWIFT_H_

#if BA_PLATFORM_IOS

#include <array>
#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "ballistica/shared/generic/runnable.h"

namespace BallisticaKit {

class FromCpp {
 public:
  static void pushRawRunnableToMain(ballistica::Runnable* runnable);
  static void playControllerHaptic(int controller_id, float low, float high,
                                   float duration);
  static void stopControllerHaptic(int controller_id);
  static auto getOSVersion() -> std::string;
  static auto getCacheDirectoryPath() -> std::string;
  static auto getApplicationSupportDirectoryPath() -> std::string;
  static auto getDocumentsDirectoryPath() -> std::string;
  static auto getResourcesPath() -> std::string;
  static auto getBaLocale() -> std::string;
  static auto getLocaleTag() -> std::string;
  static void startNetAvailabilityMonitoring();
};

class UIKitFromCpp {
 public:
  static void cacheDeviceIdentity();
  static auto isTablet() -> bool;
  static void closeScene();
  static auto getDeviceName() -> std::string;
  static auto getLegacyDeviceUUID() -> std::string;
  static auto deviceHapticsSupported() -> bool;
  static void playDeviceHaptic(int style, float intensity);
  static auto haveGyro() -> bool;
  static void openURL(const std::string& url);
  static auto haveOverlayWebBrowser() -> bool;
  static void openURLInOverlayWebBrowser(const std::string& url);
  static void closeOverlayWebBrowser();
  static void openDirExternally(const std::string& path);
  static void invokeStringEditor(const std::string& title,
                                 const std::string& value, int max_chars,
                                 bool is_password, const std::string& kind);
};

struct FloatValues {
  std::array<float, 5> values{};
  auto getCount() const -> size_t { return values.size(); }
  auto operator[](size_t index) const -> float { return values[index]; }
};

class TextTextureData {
 public:
  static auto init(int width, int height,
                   const std::vector<std::string>& strings,
                   const std::vector<float>& positions,
                   const std::vector<float>& widths, float scale)
      -> TextTextureData;
  static auto getTextBoundsAndWidth(const std::string& text) -> FloatValues;
  auto getTextTextureData() -> uint8_t*;

 private:
  std::vector<uint8_t> pixels_;
};

}  // namespace BallisticaKit

#endif  // BA_PLATFORM_IOS

#endif  // BALLISTICA_BASE_APP_PLATFORM_APPLE_FROM_SWIFT_H_
