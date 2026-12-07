// Released under the MIT License. See LICENSE for details.

#if BA_PLATFORM_IOS

#import <CoreText/CoreText.h>
#import <UIKit/UIKit.h>

#include <dispatch/dispatch.h>

#include <algorithm>
#include <filesystem>
#include <mutex>
#include <string>
#include <utility>
#include <vector>

#include "ballistica/base/app_platform/apple/from_swift.h"

namespace {

auto ToNSString_(const std::string& value) -> NSString* {
  return [[NSString alloc] initWithBytes:value.data()
                                  length:value.size()
                                encoding:NSUTF8StringEncoding];
}

auto ToString_(NSString* value) -> std::string {
  if (value == nil) {
    return {};
  }
  const char* utf8 = value.UTF8String;
  return utf8 != nullptr ? std::string(utf8) : std::string{};
}

auto DirectoryPath_(NSSearchPathDirectory directory) -> std::string {
  NSArray<NSString*>* paths =
      NSSearchPathForDirectoriesInDomains(directory, NSUserDomainMask, YES);
  NSString* path = paths.firstObject;
  if (path == nil) {
    return {};
  }
  NSError* error = nil;
  [[NSFileManager defaultManager] createDirectoryAtPath:path
                            withIntermediateDirectories:YES
                                             attributes:nil
                                                  error:&error];
  if (error != nil) {
    NSLog(@"Could not create app directory %@: %@", path, error);
  }
  return ToString_(path);
}

std::mutex g_device_identity_mutex;
bool g_device_identity_cached{};
bool g_is_tablet{};
std::string g_device_name;
std::string g_device_uuid;

auto SystemFont_(float size) -> CTFontRef {
  UIFont* font = [UIFont systemFontOfSize:size];
  return CTFontCreateWithName((__bridge CFStringRef)font.fontName, size, nullptr);
}

}  // namespace

namespace BallisticaKit {

void FromCpp::pushRawRunnableToMain(ballistica::Runnable* runnable) {
  dispatch_async(dispatch_get_main_queue(), ^{
    runnable->RunAndLogErrors();
    delete runnable;
  });
}

void FromCpp::playControllerHaptic(int controller_id, float low, float high,
                                   float duration) {}

void FromCpp::stopControllerHaptic(int controller_id) {}

auto FromCpp::getOSVersion() -> std::string {
  return ToString_([UIDevice currentDevice].systemVersion);
}

auto FromCpp::getCacheDirectoryPath() -> std::string {
  return DirectoryPath_(NSCachesDirectory);
}

auto FromCpp::getApplicationSupportDirectoryPath() -> std::string {
  return DirectoryPath_(NSApplicationSupportDirectory);
}

auto FromCpp::getDocumentsDirectoryPath() -> std::string {
  std::string path = DirectoryPath_(NSDocumentDirectory);
  if (!path.empty()) {
    std::error_code error;
    std::filesystem::create_directories(path + "/mods", error);
    if (error) {
      NSLog(@"Could not create Documents/mods: %@", ToNSString_(error.message()));
    }
  }
  return path;
}

auto FromCpp::getResourcesPath() -> std::string {
  return ToString_([NSBundle mainBundle].resourcePath);
}

auto FromCpp::getBaLocale() -> std::string {
  NSString* language = [NSLocale preferredLanguages].firstObject;
  if (language == nil) {
    return "en";
  }
  return ToString_([[language componentsSeparatedByString:@"-"] firstObject]);
}

auto FromCpp::getLocaleTag() -> std::string {
  return ToString_([[NSLocale currentLocale] localeIdentifier]);
}

void FromCpp::startNetAvailabilityMonitoring() {}

void UIKitFromCpp::cacheDeviceIdentity() {
  std::lock_guard lock(g_device_identity_mutex);
  if (g_device_identity_cached) {
    return;
  }
  UIDevice* device = [UIDevice currentDevice];
  g_is_tablet = device.userInterfaceIdiom == UIUserInterfaceIdiomPad;
  g_device_name = ToString_(device.name);
  NSUUID* vendor_id = device.identifierForVendor;
  if (vendor_id != nil) {
    g_device_uuid = ToString_(vendor_id.UUIDString);
  } else {
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    NSString* saved_uuid = [defaults stringForKey:@"ballistica-device-uuid"];
    if (saved_uuid == nil) {
      saved_uuid = [NSUUID UUID].UUIDString;
      [defaults setObject:saved_uuid forKey:@"ballistica-device-uuid"];
    }
    g_device_uuid = ToString_(saved_uuid);
  }
  g_device_identity_cached = true;
}

auto UIKitFromCpp::isTablet() -> bool {
  cacheDeviceIdentity();
  std::lock_guard lock(g_device_identity_mutex);
  return g_is_tablet;
}

void UIKitFromCpp::closeScene() {}

auto UIKitFromCpp::getDeviceName() -> std::string {
  cacheDeviceIdentity();
  std::lock_guard lock(g_device_identity_mutex);
  return g_device_name;
}

auto UIKitFromCpp::getLegacyDeviceUUID() -> std::string {
  cacheDeviceIdentity();
  std::lock_guard lock(g_device_identity_mutex);
  return g_device_uuid;
}

auto UIKitFromCpp::deviceHapticsSupported() -> bool { return true; }

void UIKitFromCpp::playDeviceHaptic(int style, float intensity) {
  if (style == 5) {
    UINotificationFeedbackGenerator* generator =
        [[UINotificationFeedbackGenerator alloc] init];
    [generator notificationOccurred:UINotificationFeedbackTypeError];
    return;
  }
  UIImpactFeedbackStyle impact_style = UIImpactFeedbackStyleMedium;
  switch (style) {
    case 0:
      impact_style = UIImpactFeedbackStyleLight;
      break;
    case 1:
      impact_style = UIImpactFeedbackStyleMedium;
      break;
    case 2:
      impact_style = UIImpactFeedbackStyleHeavy;
      break;
    case 4:
      impact_style = UIImpactFeedbackStyleRigid;
      break;
    default:
      break;
  }
  UIImpactFeedbackGenerator* generator =
      [[UIImpactFeedbackGenerator alloc] initWithStyle:impact_style];
  [generator impactOccurredWithIntensity:std::clamp(intensity, 0.0f, 1.0f)];
}

auto UIKitFromCpp::haveGyro() -> bool { return false; }

void UIKitFromCpp::openURL(const std::string& url) {
  NSURL* nsurl = [NSURL URLWithString:ToNSString_(url)];
  if (nsurl != nil) {
    dispatch_async(dispatch_get_main_queue(), ^{
      [[UIApplication sharedApplication] openURL:nsurl
                                        options:@{}
                              completionHandler:nil];
    });
  }
}

auto UIKitFromCpp::haveOverlayWebBrowser() -> bool { return false; }

void UIKitFromCpp::openURLInOverlayWebBrowser(const std::string& url) {}

void UIKitFromCpp::closeOverlayWebBrowser() {}

void UIKitFromCpp::openDirExternally(const std::string& path) {
  NSLog(@"Open this app's Documents folder in Files to access: %@",
        ToNSString_(path));
}

void UIKitFromCpp::invokeStringEditor(const std::string& title,
                                      const std::string& value, int max_chars,
                                      bool is_password,
                                      const std::string& kind) {}

auto TextTextureData::init(int width, int height,
                           const std::vector<std::string>& strings,
                           const std::vector<float>& positions,
                           const std::vector<float>& widths, float scale)
    -> TextTextureData {
  TextTextureData out;
  if (width <= 0 || height <= 0) {
    return out;
  }
  out.pixels_.resize(static_cast<size_t>(width) * height * 4);
  CGColorSpaceRef color_space = CGColorSpaceCreateDeviceRGB();
  CGContextRef context = CGBitmapContextCreate(
      out.pixels_.data(), width, height, 8, static_cast<size_t>(width) * 4,
      color_space, kCGBitmapByteOrder32Big | kCGImageAlphaPremultipliedLast);
  CGColorSpaceRelease(color_space);
  if (context == nullptr) {
    out.pixels_.clear();
    return out;
  }
  CGContextSetTextMatrix(context, CGAffineTransformIdentity);
  CGContextSetRGBFillColor(context, 1.0, 1.0, 1.0, 1.0);
  size_t count = std::min(strings.size(), positions.size());
  for (size_t i = 0; i < count; ++i) {
    NSString* string = ToNSString_(strings[i]);
    if (string == nil) {
      continue;
    }
    CTFontRef font = SystemFont_(std::max(1.0f, 26.0f * scale));
    NSDictionary* attributes = @{
      (__bridge id)kCTFontAttributeName : (__bridge id)font,
      (__bridge id)kCTForegroundColorAttributeName :
          (__bridge id)CGColorGetConstantColor(kCGColorWhite),
    };
    NSAttributedString* attributed =
        [[NSAttributedString alloc] initWithString:string attributes:attributes];
    CTLineRef line = CTLineCreateWithAttributedString(
        (__bridge CFAttributedStringRef)attributed);
    CGContextSetTextPosition(context, 0, height - positions[i]);
    CTLineDraw(line, context);
    CFRelease(line);
    CFRelease(font);
  }
  CGContextRelease(context);
  return out;
}

auto TextTextureData::getTextBoundsAndWidth(const std::string& text)
    -> FloatValues {
  FloatValues out;
  NSString* ns_text = ToNSString_(text);
  if (ns_text == nil) {
    return out;
  }
  CTFontRef font = SystemFont_(26.0f);
  NSDictionary* attributes = @{
    (__bridge id)kCTFontAttributeName : (__bridge id)font,
  };
  NSAttributedString* attributed =
      [[NSAttributedString alloc] initWithString:ns_text attributes:attributes];
  CTLineRef line = CTLineCreateWithAttributedString(
      (__bridge CFAttributedStringRef)attributed);
  CGFloat ascent{};
  CGFloat descent{};
  CGFloat leading{};
  double width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading);
  out.values = {0.0f, static_cast<float>(width),
                -static_cast<float>(descent), static_cast<float>(ascent),
                static_cast<float>(width)};
  CFRelease(line);
  CFRelease(font);
  return out;
}

auto TextTextureData::getTextTextureData() -> uint8_t* {
  return pixels_.data();
}

}  // namespace BallisticaKit

#endif  // BA_PLATFORM_IOS
