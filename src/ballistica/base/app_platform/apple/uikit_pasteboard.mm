// Released under the MIT License. See LICENSE for details.

#if BA_PLATFORM_IOS

#import <UIKit/UIKit.h>

#include <dispatch/dispatch.h>

#include <utility>

#include "ballistica/base/app_platform/apple/uikit_pasteboard.h"

namespace {

auto ToNSString_(const std::string& value) -> NSString* {
  return [[NSString alloc] initWithBytes:value.data()
                                  length:value.size()
                                encoding:NSUTF8StringEncoding];
}

auto ToString_(NSString* value) -> std::optional<std::string> {
  if (value == nil || value.UTF8String == nullptr) {
    return {};
  }
  return std::string(value.UTF8String);
}

}  // namespace

auto UIKitPasteboardHasText() -> bool {
  return UIPasteboard.generalPasteboard.hasStrings;
}

void UIKitPasteboardSetText(const std::string& text) {
  NSString* value = ToNSString_(text);
  dispatch_async(dispatch_get_main_queue(), ^{
    UIPasteboard.generalPasteboard.string = value;
  });
}

void UIKitPasteboardGetTextAsync(
    std::function<void(std::optional<std::string>)> completion) {
  dispatch_async(dispatch_get_main_queue(), ^{
    completion(ToString_(UIPasteboard.generalPasteboard.string));
  });
}

#endif  // BA_PLATFORM_IOS
